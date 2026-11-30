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

#' Automatic double seasonal ARIMA modelling
#'
#' Chooses the seasonal differences from the strength of each cycle
#' (\code{\link{seasonal_strength}}), the regular difference with the
#' Phillips-Perron unit root test on the seasonally differenced series, and
#' the ARMA orders by an exhaustive search with \code{\link{ds_grid}}; the best
#' model by the chosen criterion is refitted and returned.
#'
#' @inheritParams ds_grid
#' @param d,D differences; estimated when \code{NULL}.
#' @param max.p,max.q,max.P,max.Q largest orders searched.
#' @param transform \code{"none"}, \code{"log"} or \code{"sqrt"}.
#' @param trace print the chosen differences and the best models?
#' @param ... further arguments to \code{\link{dsarima}}.
#' @return The selected \code{"dsarima"} fit, with the grid as component
#'   \code{selection}.
#' @examples
#' \donttest{
#' fit <- auto_dsarima(elec_vic, transform = "log", max.p = 1, max.q = 1)
#' fit
#' head(fit$selection)
#' }
#' @export
auto_dsarima <- function(y, period = NULL, d = NULL, D = NULL, max.p = 2L, max.q = 2L, max.P = 1L, max.Q = 1L,
                         criterion = c("SBC", "AIC", "AICc"), transform = c("none", "log", "sqrt"), trace = FALSE, ...) {
  criterion <- match.arg(criterion)
  transform <- match.arg(transform)
  series <- paste(deparse(substitute(y), width.cutoff = 500L), collapse = " ")
  period <- ds_periods(y, period)
  if (is.null(D)) {
    ss <- if (length(period)) seasonal_strength(y, period, transform) else NULL
    D <- if (length(period)) ss$D[match(period, ss$period)] else integer(0)
    D[is.na(D)] <- 0L
  }
  D <- as.integer(rep_len(D, length(period)))
  if (is.null(d)) {
    w <- ds_difference(transform_fwd(y, transform), 0L, D, period)
    pp <- suppressWarnings(stats::PP.test(w)$p.value)
    d <- as.integer(pp > 0.05)
  }
  if (trace) cat(sprintf("Differences: d = %d, D = (%s)\n", d, paste(D, collapse = ", ")))
  g <- ds_grid(y, period = period, d = d, D = D, p = 0:max.p, q = 0:max.q, P = 0:max.P, Q = 0:max.Q,
               criterion = criterion, transform = transform, ...)
  ok <- g[g$converged & g$stationary & g$invertible, , drop = FALSE]
  if (!nrow(ok)) ok <- g
  best <- ok[1L, ]
  if (trace) print(utils::head(ok[, c("model", "k", criterion, "n.insig", "LB.p")], 5L), row.names = FALSE)
  seas <- lapply(seq_along(period), function(k) c(best[[paste0("P", k)]], D[k], best[[paste0("Q", k)]]))
  fit <- dsarima(y, order = c(best$p, d, best$q), seasonal = seas, period = period, transform = transform, ...)
  fit$series <- series
  fit$selection <- g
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
