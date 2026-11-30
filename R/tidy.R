#' Tidy summaries of double seasonal ARIMA fits and forecasts
#'
#' Methods for the \code{tidy()}, \code{glance()} and \code{augment()}
#' generics that return tibbles, so that results can be joined, filtered,
#' plotted with ggplot2 or exported like any other data frame.
#'
#' \code{tidy()} on a fit gives one row per coefficient (R sign convention)
#' with its standard error, t statistic and p-value on \eqn{m - k} degrees of
#' freedom; \code{glance()} gives one row with the fit statistics, including
#' the p-values of the Ljung-Box test at the longest seasonal lag and of the
#' Jarque-Bera normality test;
#' \code{augment()} gives one row per observation with the time stamp, the
#' observation, the one-step fitted value (on the original scale) and the
#' residual (on the scale of the fit). \code{tidy()} on a forecast gives one
#' row per step with the time stamp, the point forecast, its standard error and
#' the interval limits.
#'
#' @param x a \code{"dsarima"} fit or a \code{"dsforecast"} forecast.
#' @param conf.int add confidence intervals for the coefficients?
#' @param conf.level their confidence level.
#' @param ... unused.
#' @return A tibble.
#' @examples
#' fit <- dsarima(elec_vic, order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
#' tidy(fit, conf.int = TRUE)
#' glance(fit)
#' augment(fit)
#' tidy(forecast(fit, h = 24))
#' @name dsarima-tidiers
NULL

#' @rdname dsarima-tidiers
#' @export
tidy.dsarima <- function(x, conf.int = FALSE, conf.level = 0.95, ...) {
  K <- length(x$coef)
  se <- sqrt(pmax(diag(x$var.coef), 0))
  df <- x$n.used - K
  out <- tibble::tibble(term = names(x$coef), estimate = unname(x$coef), std.error = unname(se),
                        statistic = unname(x$coef / se), p.value = unname(2 * stats::pt(-abs(x$coef / se), df)))
  if (conf.int) {
    q <- stats::qt(0.5 + conf.level / 2, df)
    out$conf.low <- out$estimate - q * out$std.error
    out$conf.high <- out$estimate + q * out$std.error
  }
  out
}

#' @rdname dsarima-tidiers
#' @export
glance.dsarima <- function(x, ...) {
  e <- residuals(x, type = "used")
  L <- min(if (length(x$spec$period)) max(x$spec$period) else 24L, floor(length(e) / 5))
  lbp <- if (L > x$spec$k) stats::Box.test(e, lag = L, type = "Ljung-Box", fitdf = x$spec$k)$p.value else NA_real_
  tibble::tibble(model = x$label, transform = x$spec$transform, sigma2 = x$sigma2, logLik = x$loglik,
                 AIC = x$aic, AICc = x$aicc, BIC = x$bic, SBC = x$criteria$sbc, nobs = x$n.used,
                 n.cond = x$n.cond, lb.lag = L, lb.p.value = lbp, jb.p.value = normality_test(x)$p.value[1],
                 iterations = x$iterations, converged = x$converged, time = x$time)
}

#' @rdname dsarima-tidiers
#' @export
augment.dsarima <- function(x, ...) {
  e <- as.numeric(x$residuals)
  tibble::tibble(time = ds_time(x$x), .observed = as.numeric(x$x),
                 .fitted = transform_inv(as.numeric(x$fitted), x$spec$transform),
                 .resid = e, .std.resid = e / sqrt(x$sigma2))
}

#' @rdname dsarima-tidiers
#' @export
tidy.dsforecast <- function(x, ...) {
  h <- length(x$mean)
  out <- tibble::tibble(time = ds_time_future(x$x, h, x$model$spec$period), step = seq_len(h),
                        .mean = as.numeric(x$mean), .se = as.numeric(x$se))
  for (j in seq_along(x$level)) {
    out[[paste0(".lower_", x$level[j])]] <- as.numeric(x$lower[, j])
    out[[paste0(".upper_", x$level[j])]] <- as.numeric(x$upper[, j])
  }
  out
}
