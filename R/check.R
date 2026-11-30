#' Normality tests of the residuals
#'
#' Jarque-Bera, Shapiro-Wilk and Anderson-Darling tests of the hypothesis that
#' the residuals of a fit (or any numeric vector) are normally distributed.
#'
#' The Jarque-Bera statistic is \eqn{JB = n\{S^2/6 + (K-3)^2/24\}}{JB = n(S^2/6 + (K-3)^2/24)}
#' with skewness \eqn{S} and kurtosis \eqn{K}, compared with a chi-squared
#' distribution on 2 degrees of freedom. The Shapiro-Wilk test uses
#' \code{\link[stats]{shapiro.test}} and is available for 3 to 5000
#' observations. The Anderson-Darling statistic \eqn{A^2} is computed with
#' the estimated mean and standard deviation, and its p-value uses the
#' approximation of D'Agostino and Stephens (1986) for the modified statistic
#' \eqn{A^2(1 + 0.75/n + 2.25/n^2)}{A^2 (1 + 0.75/n + 2.25/n^2)}. With
#' thousands of residuals these tests reject for small departures from
#' normality, so they are best read together with the histogram and the Q-Q
#' plot of \code{autoplot(fit)}.
#'
#' @param x a \code{"dsarima"} fit or a numeric vector.
#' @return A data frame with the test, its statistic, degrees of freedom (for
#'   Jarque-Bera), p-value and a note (skewness and kurtosis for Jarque-Bera).
#' @references D'Agostino, R. B. and Stephens, M. A. (1986).
#'   \emph{Goodness-of-Fit Techniques}. Marcel Dekker.
#'
#'   Jarque, C. M. and Bera, A. K. (1987). A test for normality of
#'   observations and regression residuals. \emph{International Statistical
#'   Review}, 55(2), 163-172. \doi{10.2307/1403192}
#' @examples
#' fit <- dsarima(elec_vic, order = c(1, 1, 1),
#'                seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
#' normality_test(fit)
#' normality_test(rnorm(500))
#' @export
normality_test <- function(x) {
  e <- if (inherits(x, "dsarima")) residuals(x, type = "used") else as.numeric(x)
  e <- e[is.finite(e)]
  n <- length(e)
  if (n < 8L) stop("at least 8 values are needed", call. = FALSE)
  z <- e - mean(e)
  s2 <- mean(z^2)
  sk <- mean(z^3) / s2^1.5
  ku <- mean(z^4) / s2^2
  jb <- n * (sk^2 / 6 + (ku - 3)^2 / 24)
  sw <- if (n <= 5000L) stats::shapiro.test(e) else NULL
  xs <- sort(e)
  pz <- stats::pnorm((xs - mean(xs)) / stats::sd(xs))
  pz <- pmin(pmax(pz, 1e-300), 1 - 1e-16)
  i <- seq_len(n)
  A <- -n - mean((2 * i - 1) * (log(pz) + log(1 - rev(pz))))
  AA <- A * (1 + 0.75 / n + 2.25 / n^2)
  p_ad <- if (AA < 0.2) 1 - exp(-13.436 + 101.14 * AA - 223.73 * AA^2)
          else if (AA < 0.34) 1 - exp(-8.318 + 42.796 * AA - 59.938 * AA^2)
          else if (AA < 0.6) exp(0.9177 - 4.279 * AA - 1.38 * AA^2)
          else if (AA < 10) exp(1.2937 - 5.709 * AA + 0.0186 * AA^2)
          else 3.7e-24
  out <- data.frame(test = c("Jarque-Bera", "Shapiro-Wilk", "Anderson-Darling"),
             statistic = c(jb, if (is.null(sw)) NA_real_ else unname(sw$statistic), A),
             df = c(2L, NA_integer_, NA_integer_),
             p.value = c(stats::pchisq(jb, 2, lower.tail = FALSE), if (is.null(sw)) NA_real_ else sw$p.value, min(1, max(0, p_ad))),
             note = c(sprintf("skewness %.3f, kurtosis %.3f", sk, ku), if (is.null(sw)) "not computed for n > 5000" else "", ""),
             stringsAsFactors = FALSE)
  attr(out, "skewness") <- sk
  attr(out, "kurtosis") <- ku
  attr(out, "n") <- n
  out
}

#' Complete diagnostic check of a fitted model
#'
#' Collects the three groups of tests of the Box-Jenkins diagnostic step with
#' a decision at level \code{alpha}: t tests of the significance of every
#' coefficient, Ljung-Box tests of the residuals at several lags (including
#' the seasonal lags), and normality tests of the residuals.
#'
#' @param object a \code{"dsarima"} fit.
#' @param alpha significance level of the decisions.
#' @param lags lags of the Ljung-Box tests; by default 12, 24, 48, each
#'   seasonal period and twice each period (those below a fifth of the
#'   residuals).
#' @return An object of class \code{"ds_check"}: a list with the tables
#'   \code{coefficients} (estimate, standard error, t value, p-value with
#'   \eqn{m - k} degrees of freedom and decision), \code{ljung_box} and
#'   \code{normality}, and the overall \code{verdict}; it has a print method.
#' @seealso \code{\link{lb_table}}, \code{\link{normality_test}},
#'   \code{\link{overfit}}, \code{\link{dsarima-autoplot}}.
#' @examples
#' fit <- dsarima(elec_vic, order = c(1, 1, 1),
#'                seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
#' ds_check(fit)
#' @export
ds_check <- function(object, alpha = 0.05, lags = NULL) {
  if (!inherits(object, "dsarima")) stop("'object' must be a dsarima fit", call. = FALSE)
  m <- object$n.used
  K <- length(object$coef)
  per <- object$spec$period
  if (is.null(lags)) lags <- c(12L, 24L, 48L, per, 2L * per)
  lags <- sort(unique(as.integer(lags)))
  lags <- lags[lags > object$spec$k & lags < m / 5]
  se <- sqrt(pmax(diag(object$var.coef), 0))
  tv <- object$coef / se
  pv <- 2 * stats::pt(-abs(tv), df = m - K)
  tt <- data.frame(term = names(object$coef), estimate = unname(object$coef), std.error = unname(se),
                   t.value = unname(tv), p.value = unname(pv), df = m - K,
                   decision = ifelse(pv < alpha, "significant", "not significant"), stringsAsFactors = FALSE)
  lb <- lb_table(object, lags = lags)[, c("lag", "statistic", "df", "p.value")]
  lb$decision <- ifelse(is.na(lb$p.value), "", ifelse(lb$p.value > alpha, "white noise", "autocorrelated"))
  nt <- normality_test(object)
  nt$decision <- ifelse(is.na(nt$p.value), "", ifelse(nt$p.value > alpha, "normal", "not normal"))
  verdict <- c(all_significant = all(pv[seq_len(object$spec$k)] < alpha),
               white_noise = all(lb$p.value > alpha, na.rm = TRUE),
               normal = nt$p.value[1] > alpha)
  structure(list(label = object$label, series = object$series, alpha = alpha, coefficients = tt, ljung_box = lb,
                 normality = nt, verdict = verdict), class = "ds_check")
}

#' @export
print.ds_check <- function(x, digits = 4L, ...) {
  yn <- function(v) if (isTRUE(v)) "yes" else "no"
  cat("Diagnostic check of ", x$label, " for ", x$series, " (alpha = ", x$alpha, ")\n\n", sep = "")
  cat("1. Significance of the coefficients (t tests, ", x$coefficients$df[1], " degrees of freedom)\n", sep = "")
  tt <- x$coefficients
  tt$p.value <- format.pval(tt$p.value, digits = 3L, eps = 1e-4)
  print(tt[, c("term", "estimate", "std.error", "t.value", "p.value", "decision")], row.names = FALSE, digits = digits)
  cat("\n2. Ljung-Box tests of the residuals (H0: no autocorrelation up to the lag)\n")
  lb <- x$ljung_box
  lb$p.value <- format.pval(lb$p.value, digits = 3L, eps = 1e-4)
  print(lb, row.names = FALSE, digits = digits)
  cat("\n3. Normality of the residuals (H0: normal distribution)\n")
  nt <- x$normality
  nt$p.value <- format.pval(nt$p.value, digits = 3L, eps = 1e-4)
  print(nt[, c("test", "statistic", "p.value", "decision", "note")], row.names = FALSE, digits = digits)
  cat(sprintf("\nAll ARMA coefficients significant: %s | residuals white noise at all lags: %s | residuals normal (Jarque-Bera): %s\n",
              yn(x$verdict["all_significant"]), yn(x$verdict["white_noise"]), yn(x$verdict["normal"])))
  invisible(x)
}
