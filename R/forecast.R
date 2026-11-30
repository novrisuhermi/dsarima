future_time <- function(y, h) {
  if (stats::is.ts(y)) {
    tsp0 <- stats::tsp(y)
    return(list(start = tsp0[2] + 1 / tsp0[3], frequency = tsp0[3]))
  }
  list(start = length(y) + 1, frequency = 1)
}

#' Predictions from a double seasonal ARIMA fit
#'
#' Point forecasts and their standard errors on the transformed scale. Future
#' shocks are set to zero in the difference equation of the fitted model, and
#' the standard error of the \eqn{h}-step forecast is
#' \eqn{\sigma\sqrt{\sum_{j<h}\psi_j^2}}{sigma sqrt(sum psi_j^2)} with the
#' \eqn{\psi}{psi}-weights of the full model including the differences.
#'
#' @param object a \code{"dsarima"} fit.
#' @param n.ahead forecast horizon.
#' @param newxreg future values of the regressors, one row per step.
#' @param se.fit return standard errors?
#' @param ... unused.
#' @return A list with time series \code{pred} and (if \code{se.fit})
#'   \code{se}, on the transformed scale.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' p <- predict(fit, n.ahead = 24)
#' exp(p$pred)
#' @export
predict.dsarima <- function(object, n.ahead = 1L, newxreg = NULL, se.fit = TRUE, ...) {
  sp <- object$spec
  h <- as.integer(n.ahead)
  if (h < 1L) stop("'n.ahead' must be at least 1", call. = FALSE)
  ex <- object$expansion
  nw <- sp$nw
  # regression part of the working series in the future
  xr <- setdiff(sp$xnames, "intercept")
  reg_future <- rep(0, h)
  if (length(xr)) {
    if (is.null(newxreg)) stop("'newxreg' is needed for a model with regressors", call. = FALSE)
    newxreg <- as.matrix(newxreg)
    if (nrow(newxreg) != h || ncol(newxreg) != length(xr)) stop("'newxreg' must have n.ahead rows and one column per regressor", call. = FALSE)
    allx <- rbind(as.matrix(sp$xreg), newxreg)
    Xw <- matrix(apply(allx, 2L, ds_difference, d = sp$d, D = sp$D, period = sp$period), ncol = length(xr))
    beta <- object$coef[sp$k + sp$include.mean + seq_along(xr)]
    reg_future <- drop(Xw[nw + seq_len(h), , drop = FALSE] %*% beta)
  }
  mu <- if (sp$include.mean) object$coef[sp$k + 1L] else 0
  u <- c(object$u, numeric(h))
  u <- arma_forecast(u, object$e, nw, ex$ar$lags, ex$ar$coef, ex$ma$lags, ex$ma$coef)
  wf <- u[nw + seq_len(h)] + mu + reg_future
  # undo the differences: delta(B) z_t = w_t
  dp <- ds_diff_poly(sp$d, sp$D, sp$period)
  z <- c(object$z, numeric(h))
  n <- sp$n
  for (i in seq_len(h)) {
    t <- n + i
    s <- wf[i]
    if (length(dp) > 1L) {
      lagv <- seq_len(length(dp) - 1L)
      s <- s - sum(dp[-1L] * z[t - lagv])
    }
    z[t] <- s
  }
  ft <- future_time(object$x, h)
  pred <- stats::ts(z[n + seq_len(h)], start = ft$start, frequency = ft$frequency)
  if (!se.fit) return(list(pred = pred))
  phistar <- poly_mul(ex$ar$poly, dp)
  psi <- if (h > 1L) stats::ARMAtoMA(ar = -phistar[-1L], ma = ex$ma$poly[-1L], lag.max = h - 1L) else numeric(0)
  se <- sqrt(object$sigma2 * cumsum(c(1, psi^2)))
  list(pred = pred, se = stats::ts(se, start = ft$start, frequency = ft$frequency))
}

#' @importFrom generics forecast
#' @export
generics::forecast

#' Forecasts with prediction intervals
#'
#' Forecasts from a fitted model on the original scale. For log- or
#' square-root-transformed fits the point forecasts are the back-transformed
#' forecasts (medians) and the interval limits are back-transformed limits.
#'
#' @param object a \code{"dsarima"} fit.
#' @param h forecast horizon; by default the longest seasonal period.
#' @param level confidence levels in percent.
#' @param xreg future values of the regressors.
#' @param ... unused.
#' @return An object of class \code{"dsforecast"}: a list with \code{mean},
#'   \code{lower}, \code{upper} (matrices with one column per level),
#'   \code{se} (on the transformed scale), \code{level}, the series \code{x}
#'   and the \code{model}.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' fc <- forecast(fit, h = 48)
#' fc
#' plot(fc, n.history = 336)
#' @export
forecast.dsarima <- function(object, h = NULL, level = c(80, 95), xreg = NULL, ...) {
  if (is.null(h)) h <- if (length(object$spec$period)) max(object$spec$period) else 10L
  p <- predict(object, n.ahead = h, newxreg = xreg)
  tr <- object$spec$transform
  zq <- stats::qnorm(0.5 + level / 200)
  lo <- sapply(zq, function(q) transform_inv(p$pred - q * p$se, tr))
  hi <- sapply(zq, function(q) transform_inv(p$pred + q * p$se, tr))
  lo <- matrix(lo, ncol = length(level))
  hi <- matrix(hi, ncol = length(level))
  colnames(lo) <- colnames(hi) <- paste0(level, "%")
  ft <- stats::tsp(p$pred)
  mk <- function(v) stats::ts(v, start = ft[1], frequency = ft[3])
  structure(list(mean = mk(transform_inv(as.numeric(p$pred), tr)), lower = mk(lo), upper = mk(hi), se = p$se,
                 level = level, x = object$x, model = object, method = object$label), class = "dsforecast")
}

#' @export
print.dsforecast <- function(x, n = 20L, ...) {
  cat("Forecasts from", x$method, if (x$model$spec$transform != "none") paste0("(", x$model$spec$transform, " scale)"), "\n\n")
  h <- length(x$mean)
  out <- data.frame(Step = seq_len(h), Forecast = as.numeric(x$mean), `Std Error` = as.numeric(x$se), check.names = FALSE)
  for (j in seq_along(x$level)) {
    out[[paste0("Lo ", x$level[j])]] <- x$lower[, j]
    out[[paste0("Hi ", x$level[j])]] <- x$upper[, j]
  }
  print(utils::head(out, n), row.names = FALSE, digits = 6L)
  if (h > n) cat("... ", h - n, " more rows\n", sep = "")
  if (x$model$spec$transform != "none") cat("(Std Error on the ", x$model$spec$transform, " scale)\n", sep = "")
  invisible(x)
}

#' Plot forecasts
#'
#' @param x a \code{"dsforecast"} object.
#' @param n.history number of past observations shown.
#' @param main plot title.
#' @param ... further graphical parameters passed to \code{plot}.
#' @return \code{x}, invisibly.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' plot(forecast(fit, h = 168), n.history = 336)
#' @export
plot.dsforecast <- function(x, n.history = NULL, main = NULL, ...) {
  y <- as.numeric(x$x)
  n <- length(y)
  per <- x$model$spec$period
  if (is.null(n.history)) n.history <- min(n, 2L * max(c(per, 24L)))
  h <- length(x$mean)
  tt <- seq_len(n.history + h)
  hist <- y[(n - n.history + 1L):n]
  yl <- range(c(hist, x$lower, x$upper), na.rm = TRUE)
  graphics::plot(seq_len(n.history), hist, type = "l", xlim = range(tt), ylim = yl, col = "grey35",
                 xlab = "Time (steps)", ylab = "", main = if (is.null(main)) paste("Forecasts from", x$method) else main, ...)
  fx <- n.history + seq_len(h)
  shades <- c("#C9D6EE", "#97AEDB")
  ord <- order(x$level, decreasing = TRUE)
  for (j in seq_along(ord)) {
    jj <- ord[j]
    graphics::polygon(c(fx, rev(fx)), c(x$lower[, jj], rev(x$upper[, jj])), col = shades[(j - 1L) %% 2L + 1L], border = NA)
  }
  graphics::lines(fx, x$mean, col = "#233D80", lwd = 2)
  graphics::abline(v = n.history + 0.5, lty = 3, col = "grey50")
  invisible(x)
}
