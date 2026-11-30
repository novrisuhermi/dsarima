quiet_fit <- function(...) {
  withCallingHandlers(tryCatch(dsarima(...), error = function(e) NULL),
                      warning = function(w) invokeRestart("muffleWarning"))
}

fit_row <- function(fit, lb.lag) {
  K <- length(fit$coef)
  se <- sqrt(pmax(diag(fit$var.coef), 0))
  pv <- 2 * stats::pt(-abs(fit$coef / se), df = fit$n.used - K)
  armaj <- seq_len(fit$spec$k)
  e <- residuals(fit, type = "used")
  L <- min(lb.lag, floor(length(e) / 5))
  lbp <- if (L > fit$spec$k) stats::Box.test(e, lag = L, type = "Ljung-Box", fitdf = fit$spec$k)$p.value else NA_real_
  data.frame(model = fit$label, k = K, sigma2 = fit$sigma2, AIC = fit$criteria$aic, SBC = fit$criteria$sbc,
             AICc = fit$aicc, n.insig = sum(pv[armaj] > 0.05, na.rm = TRUE), LB.p = lbp,
             stationary = all(vapply(fit$roots, function(r) r$type != "ar" || r$min_mod > 1, TRUE)),
             invertible = all(vapply(fit$roots, function(r) r$type != "ma" || r$min_mod > 1, TRUE)),
             converged = fit$converged, stringsAsFactors = FALSE)
}

#' Grid of double seasonal ARIMA models
#'
#' Fits every combination of the given non-seasonal and seasonal orders with
#' the same differencing and reports the information criteria AIC and SBC.
#' With the default \code{conditioning = "zero"} all models use the same
#' residuals, so the criteria are comparable; with \code{conditioning = "css"} a common
#' conditioning (the largest AR lag of the grid) is imposed for the same
#' reason. Thanks to the compiled recursion a grid of 144 models for hourly
#' data takes about a second.
#'
#' @param y a numeric vector or time series.
#' @param period seasonal periods; see \code{\link{dsarima}}.
#' @param d,D regular and seasonal differences (\code{D} one per period).
#' @param p,q candidate non-seasonal orders.
#' @param P,Q candidate seasonal orders, used for every period.
#' @param criterion criterion used to sort the table: \code{"SBC"} (BIC),
#'   \code{"AIC"} or \code{"AICc"}.
#' @param ... further arguments to \code{\link{dsarima}}, such as
#'   \code{transform} or \code{include.mean}.
#' @return A data frame with one row per model, sorted by the criterion, with
#'   the orders, the number of parameters, the residual variance, AIC, SBC,
#'   AICc, the number of non-significant ARMA coefficients at 5\%, the
#'   Ljung-Box p-value at the longest seasonal lag (at most a fifth of the
#'   residuals) and flags for stationarity, invertibility and convergence.
#' @examples
#' g <- ds_grid(log(elec_vic), d = 1, D = c(1, 1), p = 0:1, q = 0:1)
#' head(g)
#' @export
ds_grid <- function(y, period = NULL, d = 0L, D = NULL, p = 0:2, q = 0:2, P = 0:1, Q = 0:1,
                    criterion = c("SBC", "AIC", "AICc"), ...) {
  criterion <- match.arg(criterion)
  period <- ds_periods(y, period)
  np <- length(period)
  if (is.null(D)) D <- rep(0L, np)
  D <- as.integer(rep_len(D, np))
  dots <- list(...)
  cond <- if (is.null(dots$conditioning)) "zero" else dots$conditioning
  args <- list(p = p, q = q)
  for (k in seq_len(np)) {
    args[[paste0("P", k)]] <- P
    args[[paste0("Q", k)]] <- Q
  }
  grid <- expand.grid(args, KEEP.OUT.ATTRS = FALSE)
  ncond <- if (cond == "css") max(grid$p) + sum(max(P) * period) else NULL
  lb.lag <- if (np) max(period) else 24L
  rows <- vector("list", nrow(grid))
  for (i in seq_len(nrow(grid))) {
    g <- grid[i, ]
    seas <- lapply(seq_len(np), function(k) c(g[[paste0("P", k)]], D[k], g[[paste0("Q", k)]]))
    fit <- do.call(quiet_fit, c(list(y = y, order = c(g$p, d, g$q), seasonal = seas, period = period, n.cond = ncond), dots))
    rows[[i]] <- if (is.null(fit)) NULL else cbind(g, fit_row(fit, lb.lag))
  }
  out <- do.call(rbind, rows[!vapply(rows, is.null, TRUE)])
  out <- out[order(out[[criterion]]), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Seasonal differences chosen sequentially, longest period first: a weekly
# difference also removes a fixed daily pattern, so the daily cycle is judged
# on the weekly-differenced series.
ds_select_D <- function(z, period, threshold = 0.64) {
  D <- integer(length(period))
  x <- as.numeric(z)
  remaining <- period
  for (k in order(period, decreasing = TRUE)) {
    pk <- period[k]
    if (length(x) > 2L * max(remaining) + 1L) {
      ss <- seasonal_strength(x, period = remaining)
      Fk <- ss$strength[match(pk, ss$period)]
      if (!is.na(Fk) && Fk > threshold) {
        D[k] <- 1L
        x <- diff(x, lag = pk)
      }
    }
    remaining <- setdiff(remaining, pk)
  }
  D
}

ds_select_d <- function(z, D, period) {
  w <- ds_difference(z, 0L, D, period)
  as.integer(suppressWarnings(stats::PP.test(w)$p.value) > 0.05)
}

#' Automatic double seasonal ARIMA modelling
#'
#' Identifies, estimates and selects a double (or multiple) seasonal ARIMA
#' model automatically, in the spirit of \code{forecast::auto.arima()};
#' \code{auto.dsarima()} is the same function under the familiar name.
#'
#' The procedure has three steps.
#' \enumerate{
#'   \item Seasonal differences are chosen from the strength of each cycle
#'     (\code{\link{seasonal_strength}}, threshold 0.64), longest period
#'     first: because \eqn{1 - B^{s_2}} contains \eqn{1 - B^{s_1}} when
#'     \eqn{s_1} divides \eqn{s_2}, the shorter cycle is judged on the
#'     series already differenced at the longer period. The regular
#'     difference is chosen with the Phillips-Perron test on the seasonally
#'     differenced series.
#'   \item All combinations of \eqn{p \le} \code{max.p}, \eqn{q \le}
#'     \code{max.q}, \eqn{P_k \le} \code{max.P} and \eqn{Q_k \le} \code{max.Q}
#'     for every period are fitted by \code{\link{ds_grid}} with the same
#'     residuals, and the stationary and invertible model with the smallest
#'     criterion is kept.
#'   \item If the selected model has an autoregressive factor close to a unit
#'     root (sum of its coefficients at least \code{unit.root}) where no
#'     difference was taken, that difference is added and the search is
#'     repeated, as a Box-Jenkins analyst would do.
#' }
#' Because a fit takes milliseconds, the complete search over 144 models for
#' hourly data runs in a few seconds. The article "Automatic modelling" on the
#' package website reports how often the procedure recovers known models in a
#' simulation study.
#'
#' @inheritParams ds_grid
#' @param d,D differences; chosen automatically when \code{NULL}.
#' @param max.p,max.q,max.P,max.Q largest orders searched.
#' @param transform \code{"none"}, \code{"log"} or \code{"sqrt"}.
#' @param unit.root threshold for the near-unit-root refinement (step 3);
#'   use \code{Inf} to switch it off.
#' @param trace print the chosen differences and the best models?
#' @param ... further arguments to \code{\link{dsarima}}.
#' @return The selected \code{"dsarima"} fit, with the table of all fitted
#'   models of the last search as component \code{selection} and the chosen
#'   differences as component \code{differences}.
#' @examples
#' # a quick search over 64 models
#' fit <- auto.dsarima(m4_h410, transform = "log", max.p = 1, max.q = 1)
#' fit
#' fit$differences
#' head(fit$selection[, c("model", "k", "SBC", "n.insig", "LB.p")])
#' \donttest{
#' # hourly electricity demand (the default search covers 144 models)
#' auto.dsarima(elec_vic, transform = "log", max.p = 1, max.q = 1)
#' }
#' @export
auto_dsarima <- function(y, period = NULL, d = NULL, D = NULL, max.p = 2L, max.q = 2L, max.P = 1L, max.Q = 1L,
                         criterion = c("SBC", "AIC", "AICc"), transform = c("none", "log", "sqrt"),
                         unit.root = 0.9, trace = FALSE, ...) {
  criterion <- match.arg(criterion)
  transform <- match.arg(transform)
  series <- paste(deparse(substitute(y), width.cutoff = 500L), collapse = " ")
  period <- ds_periods(y, period)
  z <- transform_fwd(y, transform)
  fixD <- !is.null(D)
  fixd <- !is.null(d)
  if (!fixD) D <- if (length(period)) ds_select_D(z, period) else integer(0)
  D <- as.integer(rep_len(D, length(period)))
  if (!fixd) d <- ds_select_d(z, D, period)
  for (round in 1:4) {
    if (trace) cat(sprintf("Differences: d = %d, D = (%s)\n", d, paste(D, collapse = ", ")))
    g <- ds_grid(y, period = period, d = d, D = D, p = 0:max.p, q = 0:max.q, P = 0:max.P, Q = 0:max.Q,
                 criterion = criterion, transform = transform, ...)
    ok <- g[g$converged & g$stationary & g$invertible, , drop = FALSE]
    if (!nrow(ok)) ok <- g
    best <- ok[1L, ]
    if (trace) print(utils::head(ok[, c("model", "k", criterion, "n.insig", "LB.p")], 3L), row.names = FALSE)
    seas <- lapply(seq_along(period), function(k) c(best[[paste0("P", k)]], D[k], best[[paste0("Q", k)]]))
    fit <- dsarima(y, order = c(best$p, d, best$q), seasonal = seas, period = period, transform = transform, ...)
    changed <- FALSE
    if (!fixD) {
      for (k in seq_along(period)) {
        Pk <- best[[paste0("P", k)]]
        if (D[k] == 0L && Pk >= 1L && sum(fit$coef[paste0("sar", period[k], "_", seq_len(Pk))]) >= unit.root) {
          D[k] <- 1L
          changed <- TRUE
        }
      }
    }
    if (!fixd && d == 0L && best$p >= 1L && sum(fit$coef[paste0("ar", seq_len(best$p))]) >= unit.root) {
      d <- 1L
      changed <- TRUE
    }
    if (!changed) break
  }
  fit$series <- series
  fit$equation$series <- series
  fit$selection <- g
  fit$differences <- c(d = d, stats::setNames(D, paste0("D", seq_along(D))))
  fit
}

#' @rdname auto_dsarima
#' @export
auto.dsarima <- function(y, ...) {
  fit <- auto_dsarima(y, ...)
  fit$series <- paste(deparse(substitute(y), width.cutoff = 500L), collapse = " ")
  fit$equation$series <- fit$series
  fit
}

#' Overfitting check
#'
#' Adds one extra coefficient to each factor of the model in turn (the next
#' non-seasonal AR or MA lag, or the next seasonal AR or MA lag of each
#' period), refits, and reports the extra coefficient with its t test and the
#' change in the information criteria. If the model is adequate the extra
#' coefficients are not significant and the criteria increase.
#'
#' @param object a \code{"dsarima"} fit.
#' @return A data frame with one row per extended model: the added term, its
#'   estimate, standard error, t value and p-value, and the changes in AIC and
#'   SBC relative to \code{object}.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' overfit(fit)
#' @export
overfit <- function(object) {
  sp <- object$spec
  base_order <- sp$order
  ext <- list(list(term = "AR", order = base_order + c(1L, 0L, 0L), seasonal = sp$seasonal),
              list(term = "MA", order = base_order + c(0L, 0L, 1L), seasonal = sp$seasonal))
  for (k in seq_along(sp$period)) {
    s1 <- sp$seasonal; s1[[k]] <- s1[[k]] + c(1L, 0L, 0L)
    s2 <- sp$seasonal; s2[[k]] <- s2[[k]] + c(0L, 0L, 1L)
    ext[[length(ext) + 1L]] <- list(term = paste0("SAR(", sp$period[k], ")"), order = base_order, seasonal = s1)
    ext[[length(ext) + 1L]] <- list(term = paste0("SMA(", sp$period[k], ")"), order = base_order, seasonal = s2)
  }
  if (!is.null(sp$ar.lags) || !is.null(sp$ma.lags)) ext <- ext[-(1:2)]
  rows <- lapply(ext, function(e) {
    ncond <- NULL
    base <- object
    if (sp$conditioning == "css") {
      fac2 <- ds_factors(e$order, e$seasonal, sp$period, sp$ar.lags, sp$ma.lags)
      sup2 <- ds_support(fac2)
      ncond <- if (length(sup2$ar)) max(sup2$ar) else 0L
      base <- quiet_fit(y = object$x, order = sp$order, seasonal = sp$seasonal, period = sp$period, xreg = sp$xreg,
                        include.mean = sp$include.mean, transform = sp$transform, ar.lags = sp$ar.lags, ma.lags = sp$ma.lags,
                        conditioning = sp$conditioning, n.cond = ncond)
    }
    f <- quiet_fit(y = object$x, order = e$order, seasonal = e$seasonal, period = sp$period, xreg = sp$xreg,
                   include.mean = sp$include.mean, transform = sp$transform, ar.lags = sp$ar.lags, ma.lags = sp$ma.lags,
                   conditioning = sp$conditioning, n.cond = ncond)
    if (is.null(f) || is.null(base)) return(NULL)
    new <- setdiff(names(f$coef), names(base$coef))
    j <- match(new[1L], names(f$coef))
    se <- sqrt(f$var.coef[j, j])
    tv <- f$coef[j] / se
    data.frame(model = f$label, added = paste0(e$term, ": ", new[1L]), estimate = unname(f$coef[j]), std.error = se,
               t.value = unname(tv), p.value = 2 * stats::pt(-abs(unname(tv)), df = f$n.used - length(f$coef)),
               dAIC = f$criteria$aic - base$criteria$aic, dSBC = f$criteria$sbc - base$criteria$sbc, stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}
