cond_text <- function(x) {
  if (x$spec$conditioning == "zero") "pre-sample values set to zero" else "conditional on the first observations, as arima CSS"
}

#' @export
print.dsarima <- function(x, digits = max(3L, getOption("digits") - 3L), ...) {
  cat(x$label, if (x$spec$transform != "none") paste0(" on the ", x$spec$transform, " scale"), "\n", sep = "")
  cat("Series: ", x$series, "\n", sep = "")
  cat("Method: conditional least squares (", cond_text(x), ")\n\n", sep = "")
  if (length(x$coef)) {
    se <- sqrt(pmax(diag(x$var.coef), 0))
    tab <- rbind(x$coef, s.e. = se)
    rownames(tab)[1L] <- ""
    cat("Coefficients:\n")
    print.default(round(tab, digits = digits), print.gap = 2L)
    cat("\n")
  }
  cat(sprintf("sigma^2 = %s,  conditional log likelihood = %s\n", format(signif(x$sigma2, digits + 1L)),
              format(round(x$loglik, 2L), nsmall = 2L)))
  cat(sprintf("AIC = %s   AICc = %s   BIC = %s\n", format(round(x$aic, 2L), nsmall = 2L),
              format(round(x$aicc, 2L), nsmall = 2L), format(round(x$bic, 2L), nsmall = 2L)))
  cat(sprintf("%d residuals; %d observations used for differencing and conditioning\n", x$n.used, x$n.cond))
  if (!x$converged) cat("Warning: the optimiser did not converge\n")
  invisible(x)
}

#' Summarise a fitted double seasonal ARIMA model
#'
#' Coefficient tests, fit statistics and residual autocorrelation checks,
#' printed either in the usual R layout or as a classic Box-Jenkins report
#' (conditional least squares estimation table, variance estimate, AIC, SBC,
#' correlations of the estimates, autocorrelation check of the residuals and
#' the estimated factors).
#'
#' In the classic report, moving average coefficients follow the Box-Jenkins
#' sign convention \eqn{1 - \theta_1 B - \dots}{1 - theta_1 B - ...}, so they
#' have the opposite sign of \code{coef(object)}. Parameters are named
#' \code{MU} for the mean, \code{MAf,j} and \code{ARf,j} for the \code{j}-th
#' coefficient of the \code{f}-th moving average or autoregressive factor, and
#' \code{NUMi} for regressors.
#'
#' @param object a \code{"dsarima"} fit.
#' @param style \code{"R"} or \code{"classic"}.
#' @param lags lags of the Ljung-Box residual check.
#' @param ... unused.
#' @return An object of class \code{"summary.dsarima"}: a list with the
#'   coefficient table \code{coefficients} (estimate, standard error, t value
#'   and p-value with \eqn{m - k} degrees of freedom), the parameter table of
#'   the classic report \code{classic_table}, the residual check \code{lb}, the fit
#'   statistics and the fitted object.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' summary(fit)
#' summary(fit, style = "classic")
#' @export
summary.dsarima <- function(object, style = c("R", "classic"), lags = seq(6, 48, by = 6), ...) {
  style <- match.arg(style)
  K <- length(object$coef)
  m <- object$n.used
  se <- sqrt(pmax(diag(object$var.coef), 0))
  tv <- object$coef / se
  pv <- 2 * stats::pt(-abs(tv), df = m - K)
  coefs <- cbind(Estimate = object$coef, `Std. Error` = se, `t value` = tv, `Pr(>|t|)` = pv)
  structure(list(fit = object, style = style, coefficients = coefs, classic_table = classic_table(object),
                 lb = lb_table(object, lags = lags)), class = "summary.dsarima")
}

#' @export
print.summary.dsarima <- function(x, digits = max(3L, getOption("digits") - 3L), ...) {
  fit <- x$fit
  if (x$style == "classic") {
    print_classic(fit, x$classic_table, x$lb)
    return(invisible(x))
  }
  cat("Model: ", fit$label, if (fit$spec$transform != "none") paste0(" on the ", fit$spec$transform, " scale"), "\n", sep = "")
  cat("Series: ", fit$series, "\n", sep = "")
  cat("Estimation: conditional least squares (", cond_text(fit), "), ", fit$iterations, " Levenberg-Marquardt iterations, ", format(round(fit$time, 3L)), " s\n\n", sep = "")
  if (nrow(x$coefficients)) {
    stats::printCoefmat(x$coefficients, digits = digits, signif.stars = TRUE, P.values = TRUE, has.Pvalue = TRUE)
    cat("\n")
  }
  cat(sprintf("Residual variance: %s (standard error %s) on %d degrees of freedom\n",
              format(signif(fit$sigma2, digits + 1L)), format(signif(sqrt(fit$sigma2), digits + 1L)),
              fit$n.used - length(fit$coef)))
  cat(sprintf("Conditional log likelihood: %s   AIC: %s   AICc: %s   BIC: %s\n", format(round(fit$loglik, 2L), nsmall = 2L),
              format(round(fit$aic, 2L), nsmall = 2L), format(round(fit$aicc, 2L), nsmall = 2L), format(round(fit$bic, 2L), nsmall = 2L)))
  cat(sprintf("Counting the coefficients only:  AIC: %s   SBC: %s   (%d residuals)\n\n", format(round(fit$criteria$aic, 2L), nsmall = 2L),
              format(round(fit$criteria$sbc, 2L), nsmall = 2L), fit$n.used))
  cat("Ljung-Box test of the residuals:\n")
  lb <- x$lb
  lb$p.value <- format.pval(lb$p.value, digits = 3L, eps = 1e-4)
  print(lb[, c("lag", "statistic", "df", "p.value")], row.names = FALSE, digits = digits)
  invisible(x)
}

#' @export
coef.dsarima <- function(object, ...) object$coef

#' @export
vcov.dsarima <- function(object, ...) object$var.coef

#' Residuals and fitted values of a double seasonal ARIMA fit
#'
#' @param object a \code{"dsarima"} fit.
#' @param type \code{"full"} returns a series of the original length with
#'   \code{NA} for observations lost to differencing and conditioning;
#'   \code{"used"} returns only the \eqn{m} residuals in the sum of squares.
#' @param ... unused.
#' @return A numeric vector or time series on the transformed scale.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' head(residuals(fit, type = "used"))
#' @export
residuals.dsarima <- function(object, type = c("full", "used"), ...) {
  type <- match.arg(type)
  if (type == "full") object$residuals else as.numeric(object$residuals)[!is.na(object$residuals)]
}

#' @rdname residuals.dsarima
#' @export
fitted.dsarima <- function(object, ...) object$fitted

#' @export
logLik.dsarima <- function(object, ...) {
  structure(object$loglik, df = length(object$coef) + 1L, nobs = object$n.used, class = "logLik")
}

#' @export
nobs.dsarima <- function(object, ...) object$n.used

#' Diagnostic plots for a double seasonal ARIMA fit
#'
#' Four panels: standardised residuals over time, their autocorrelation
#' function with the seasonal lags marked, a histogram with the normal
#' density, and a normal Q-Q plot.
#'
#' @param x a \code{"dsarima"} fit.
#' @param lag.max maximum lag of the residual ACF; by default the larger of
#'   48 and twice the longest seasonal period (at most a fifth of the
#'   residuals).
#' @param ... further graphical parameters passed to \code{plot}.
#' @return \code{x}, invisibly.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' plot(fit)
#' @export
plot.dsarima <- function(x, lag.max = NULL, ...) {
  e <- residuals(x, type = "used")
  sd <- sqrt(x$sigma2)
  per <- x$spec$period
  if (is.null(lag.max)) lag.max <- min(max(48L, 2L * max(c(per, 1L))), floor(length(e) / 5))
  op <- graphics::par(mfrow = c(2L, 2L), mar = c(4, 4, 2.5, 1))
  on.exit(graphics::par(op))
  graphics::plot(e / sd, type = "l", xlab = "Residual index", ylab = "Standardised residual",
                 main = "Standardised residuals", col = "#233D80", ...)
  graphics::abline(h = c(-3, 0, 3), lty = c(2, 1, 2), col = "grey60")
  ds_acf(e, lag.max = lag.max, period = per, type = "acf", main = "Residual ACF")
  graphics::hist(e / sd, breaks = "FD", freq = FALSE, main = "Histogram", xlab = "Standardised residual",
                 col = "#DCE3F0", border = "white")
  graphics::curve(stats::dnorm(x), add = TRUE, col = "#E8A20C", lwd = 2)
  stats::qqnorm(e / sd, main = "Normal Q-Q plot", pch = 20, col = "#233D80")
  stats::qqline(e / sd, col = "#E8A20C", lwd = 2)
  invisible(x)
}
