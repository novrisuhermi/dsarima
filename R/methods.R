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
#' Both layouts also show the fitted model written out in full, with all
#' factors and differences multiplied out (see \code{\link{ds_equation}}).
#' Its coefficients carry their own signs, so it reads the same whatever sign
#' convention the factors use.
#'
#' In the classic report, moving average coefficients follow the Box-Jenkins
#' sign convention \eqn{1 - \theta_1 B - \dots}{1 - theta_1 B - ...}, so they
#' have the opposite sign of \code{coef(object)}. Parameters are named
#' \code{MU} for the mean, \code{MAf,j} and \code{ARf,j} for the \code{j}-th
#' coefficient of the \code{f}-th moving average or autoregressive factor, and
#' \code{NUMi} for regressors.
#'
#' @param object a \code{"dsarima"} fit.
#' @param style \code{"R"}, \code{"classic"} or \code{"latex"} (LaTeX tables
#'   for a manuscript, see \code{\link{ds_latex}}).
#' @param ... further arguments to \code{\link{ds_latex}} for
#'   \code{style = "latex"}.
#' @param lags lags of the Ljung-Box residual check.
#' @return An object of class \code{"summary.dsarima"}: a list with the
#'   coefficient table \code{coefficients} (estimate, standard error, t value
#'   and p-value with \eqn{m - k} degrees of freedom), the parameter table of
#'   the classic report \code{classic_table}, the residual check \code{lb}, the
#'   normality tests \code{normality} (see \code{\link{normality_test}}), the
#'   explicit equation \code{equation} (see \code{\link{ds_equation}}), the fit
#'   statistics and the fitted object.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' summary(fit)
#' summary(fit, style = "classic")
#' summary(fit, style = "latex")
#' @export
summary.dsarima <- function(object, style = c("R", "classic", "latex"), lags = seq(6, 48, by = 6), ...) {
  style <- match.arg(style)
  if (style == "latex") {
    return(structure(list(fit = object, style = style,
                          latex = ds_latex(object, lags = if (missing(lags)) NULL else lags, ...)),
                     class = "summary.dsarima"))
  }
  K <- length(object$coef)
  m <- object$n.used
  se <- sqrt(pmax(diag(object$var.coef), 0))
  tv <- object$coef / se
  pv <- 2 * stats::pt(-abs(tv), df = m - K)
  coefs <- cbind(Estimate = object$coef, `Std. Error` = se, `t value` = tv, `Pr(>|t|)` = pv)
  eq <- if (is.null(object$equation)) ds_equation(object) else object$equation
  structure(list(fit = object, style = style, coefficients = coefs, classic_table = classic_table(object),
                 lb = lb_table(object, lags = lags), normality = normality_test(object), equation = eq),
            class = "summary.dsarima")
}

#' @export
print.summary.dsarima <- function(x, digits = max(3L, getOption("digits") - 3L), ...) {
  fit <- x$fit
  if (x$style == "latex") {
    print(x$latex)
    return(invisible(x))
  }
  eq <- if (is.null(x$equation)) ds_equation(fit) else x$equation
  if (x$style == "classic") {
    print_classic(fit, x$classic_table, x$lb, x$normality, eq)
    return(invisible(x))
  }
  cat("Model: ", fit$label, if (fit$spec$transform != "none") paste0(" on the ", fit$spec$transform, " scale"), "\n", sep = "")
  cat("Series: ", fit$series, "\n", sep = "")
  cat("Estimation: conditional least squares (", cond_text(fit), "), ", fit$iterations, " Levenberg-Marquardt iterations, ", format(round(fit$time, 3L)), " s\n\n", sep = "")
  if (nrow(x$coefficients)) {
    stats::printCoefmat(x$coefficients, digits = digits, signif.stars = TRUE, P.values = TRUE, has.Pvalue = TRUE)
    cat("\n")
  }
  cat("Fitted model written out in full:\n")
  cat(paste0("  ", format(eq, style = "text", width = getOption("width") - 2L)), sep = "\n")
  cat("\n")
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
  cat("\nNormality tests of the residuals:\n")
  nt <- x$normality
  nt$p.value <- format.pval(nt$p.value, digits = 3L, eps = 1e-4)
  print(nt[, c("test", "statistic", "p.value", "note")], row.names = FALSE, digits = digits)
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
