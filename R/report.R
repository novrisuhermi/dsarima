# Classic estimation report ----------------------------------------------

fmt_p_classic <- function(p) {
  out <- ifelse(is.na(p), ".", ifelse(p < 1e-4, "<.0001", sub("^0\\.", ".", formatC(p, digits = 4L, format = "f"))))
  out
}

fmt_num <- function(x, digits = 5L) {
  out <- formatC(x, digits = digits, format = "f")
  big <- abs(x) >= 1e5 | (abs(x) < 1e-3 & x != 0)
  out[big & !is.na(x)] <- formatC(x[big & !is.na(x)], digits = 6L, format = "g")
  out[is.na(x)] <- "."
  out
}

# Parameter table of the classic report: names, signs and ordering MU, MA, AR, NUM.
classic_table <- function(fit) {
  sp <- fit$spec
  fac <- sp$fac
  cf <- fit$coef
  se <- sqrt(pmax(diag(fit$var.coef), 0))
  K <- length(cf)
  df <- fit$n.used - K
  rows <- list()
  addrow <- function(name, j, sign, lag, var = "") {
    est <- sign * cf[j]
    rows[[length(rows) + 1L]] <<- data.frame(Parameter = name, Estimate = est, StdError = se[j], tValue = est / se[j],
                                             p = 2 * stats::pt(-abs(est / se[j]), df), Lag = lag, Variable = var,
                                             index = j, stringsAsFactors = FALSE)
  }
  if (sp$include.mean) addrow("MU", sp$k + 1L, 1, 0L)
  for (type in c("ma", "ar")) {
    f_no <- 0L
    for (i in seq_along(fac)) {
      if (fac[[i]]$type != type) next
      f_no <- f_no + 1L
      for (l in seq_along(fac[[i]]$lags)) {
        addrow(sprintf("%s%d,%d", toupper(type), f_no, l), sp$idx[[i]][l], if (type == "ma") -1 else 1, fac[[i]]$lags[l])
      }
    }
  }
  xr <- setdiff(sp$xnames, "intercept")
  for (i in seq_along(xr)) addrow(sprintf("NUM%d", i), sp$k + sp$include.mean + i, 1, 0L, xr[i])
  if (!length(rows)) return(data.frame())
  do.call(rbind, rows)
}

print_classic <- function(fit, tab = classic_table(fit), lb = lb_table(fit), nt = normality_test(fit)) {
  sp <- fit$spec
  w <- 78L
  ctr <- function(s) cat(formatC(s, width = (w + nchar(s)) %/% 2L), "\n", sep = "")
  ctr("Conditional Least Squares Estimation")
  cat("\n")
  if (nrow(tab)) {
    hasvar <- any(nzchar(tab$Variable))
    cat(sprintf("%-11s %12s %12s %9s %9s %6s%s\n", "", "", "Standard", "", "Approx", "", if (hasvar) "" else ""))
    cat(sprintf("%-11s %12s %12s %9s %9s %6s%s\n", "Parameter", "Estimate", "Error", "t Value", "Pr > |t|", "Lag",
                if (hasvar) "  Variable" else ""))
    for (i in seq_len(nrow(tab))) {
      cat(sprintf("%-11s %12s %12s %9s %9s %6d%s\n", tab$Parameter[i], fmt_num(tab$Estimate[i]), fmt_num(tab$StdError[i]),
                  formatC(tab$tValue[i], digits = 2L, format = "f"), fmt_p_classic(tab$p[i]), tab$Lag[i],
                  if (hasvar) paste0("  ", tab$Variable[i]) else ""))
    }
    cat("\n")
  }
  stat <- function(lab, val) cat(sprintf("%28s%-24s %14s\n", "", lab, val))
  ex <- fit$expansion
  if (sp$include.mean) {
    mu <- fit$coef[sp$k + 1L]
    stat("Constant Estimate", formatC(mu * (1 - sum(ex$ar$coef)), digits = 6L, format = "g"))
  }
  stat("Variance Estimate", formatC(fit$sigma2, digits = 6L, format = "g"))
  stat("Std Error Estimate", formatC(sqrt(fit$sigma2), digits = 6L, format = "g"))
  stat("AIC", formatC(fit$criteria$aic, digits = 2L, format = "f"))
  stat("SBC", formatC(fit$criteria$sbc, digits = 2L, format = "f"))
  stat("Number of Residuals", format(fit$n.used))
  cat(sprintf("%28s%s\n\n", "", "* AIC and SBC from the conditional likelihood."))
  if (nrow(tab) > 1L) {
    ctr("Correlations of Parameter Estimates")
    cat("\n")
    V <- fit$var.coef[tab$index, tab$index, drop = FALSE]
    C <- suppressWarnings(stats::cov2cor(V))
    nmw <- max(9L, max(nchar(tab$Parameter)) + 1L)
    cols <- split(seq_len(nrow(tab)), ceiling(seq_len(nrow(tab)) / 7L))
    for (cc in cols) {
      cat(formatC("Parameter", width = -nmw), paste(formatC(tab$Parameter[cc], width = 9L), collapse = ""), "\n", sep = "")
      for (i in seq_len(nrow(tab))) cat(formatC(tab$Parameter[i], width = -nmw), paste(formatC(C[i, cc], digits = 3L, format = "f", width = 9L), collapse = ""), "\n", sep = "")
      cat("\n")
    }
  }
  print_lb_classic(lb, "Autocorrelation Check of Residuals")
  cat("\n")
  ctr("Normality Tests of Residuals")
  cat("\n")
  cat(sprintf("%-22s %12s %10s   %s\n", "Test", "Statistic", "Pr > Stat", ""))
  for (i in seq_len(nrow(nt))) {
    cat(sprintf("%-22s %12s %10s   %s\n", nt$test[i], if (is.na(nt$statistic[i])) "." else formatC(nt$statistic[i], digits = 4L, format = "f"),
                fmt_p_classic(nt$p.value[i]), nt$note[i]))
  }
  cat("\n")
  ctr(paste0("Model for variable ", fit$series))
  cat("\n")
  if (sp$include.mean) stat("Estimated Mean", formatC(fit$coef[sp$k + 1L], digits = 6L, format = "g"))
  difl <- c(rep(1L, sp$d), unlist(lapply(seq_along(sp$period), function(k) rep(sp$period[k], sp$D[k]))))
  if (length(difl)) stat("Period(s) of Differencing", paste(difl, collapse = ","))
  if (!sp$include.mean) cat(sprintf("%28s%s\n", "", "No mean term in this model."))
  if (sp$transform != "none") cat(sprintf("%28s%s\n", "", paste0("Variable transformed by ", sp$transform, "().")))
  cat("\n")
  for (type in c("ar", "ma")) {
    fi <- which(vapply(sp$fac, function(f) f$type, "") == type)
    if (!length(fi)) next
    ctr(if (type == "ar") "Autoregressive Factors" else "Moving Average Factors")
    cat("\n")
    for (jj in seq_along(fi)) {
      f <- sp$fac[[fi[jj]]]
      cf <- fit$coef[sp$idx[[fi[jj]]]]
      term <- if (type == "ar") -cf else cf
      txt <- paste0(ifelse(term < 0, " - ", " + "), formatC(abs(term), digits = 5L, format = "f"), " B**(", f$lags, ")", collapse = "")
      cat(sprintf("%12sFactor %d:  1%s\n", "", jj, txt))
    }
    cat("\n")
  }
  invisible(fit)
}

print_lb_classic <- function(lb, title) {
  w <- 78L
  cat(formatC(title, width = (w + nchar(title)) %/% 2L), "\n\n", sep = "")
  cat(sprintf("%6s %10s %5s %9s   %s\n", "To", "Chi-", "", "Pr >", ""))
  cat(sprintf("%6s %10s %5s %9s   %s\n", "Lag", "Square", "DF", "ChiSq", "--------------------Autocorrelations--------------------"))
  for (i in seq_len(nrow(lb))) {
    ac <- lb$acf[[i]]
    cat(sprintf("%6d %10.2f %5d %9s   %s\n", lb$lag[i], lb$statistic[i], lb$df[i], fmt_p_classic(lb$p.value[i]),
                paste(formatC(ac, digits = 3L, format = "f", width = 7L), collapse = " ")))
  }
}

#' Ljung-Box tables at several lags
#'
#' Portmanteau tests of the residuals of a fit (or of any series) at a set of
#' lags, as in the "Autocorrelation Check of Residuals" of the classic report:
#' for each lag \eqn{L} the statistic
#' \eqn{Q(L) = m(m+2)\sum_{j=1}^{L} r_j^2/(m-j)}{Q(L) = m(m+2) sum r_j^2/(m-j)}
#' is compared with a chi-squared distribution on \eqn{L} minus the number of
#' ARMA parameters degrees of freedom.
#'
#' @param x a \code{"dsarima"} fit or a numeric vector.
#' @param lags the lags \eqn{L}; by default 6, 12, ..., 48. For hourly data it
#'   is useful to add the seasonal lags, for example \code{c(24, 48, 168)}.
#' @param fitdf number of fitted ARMA parameters subtracted from the degrees of
#'   freedom; for a fit, the number of AR and MA coefficients.
#' @return A data frame with columns \code{lag}, \code{statistic}, \code{df},
#'   \code{p.value} and a list column \code{acf} with the six autocorrelations
#'   ending at each lag.
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' lb_table(fit, lags = c(6, 12, 24, 48, 168))
#' @export
lb_table <- function(x, lags = seq(6, 48, by = 6), fitdf = NULL) {
  if (inherits(x, "dsarima")) {
    e <- residuals(x, type = "used")
    if (is.null(fitdf)) fitdf <- x$spec$k
  } else {
    e <- as.numeric(x)
    if (is.null(fitdf)) fitdf <- 0L
  }
  m <- length(e)
  lags <- sort(unique(as.integer(lags[lags >= 1 & lags < m])))
  if (!length(lags)) stop("no valid lags", call. = FALSE)
  r <- stats::acf(e, lag.max = max(lags), plot = FALSE, demean = TRUE)$acf[-1L]
  q <- vapply(lags, function(L) m * (m + 2) * sum(r[seq_len(L)]^2 / (m - seq_len(L))), 0)
  df <- lags - as.integer(fitdf)
  p <- ifelse(df > 0L, stats::pchisq(q, pmax(df, 1L), lower.tail = FALSE), NA_real_)
  out <- data.frame(lag = lags, statistic = q, df = df, p.value = p)
  out$acf <- lapply(lags, function(L) r[max(1L, L - 5L):L])
  out
}

#' Identification report for the working series
#'
#' Differences the (optionally transformed) series, reports the summary of
#' the working series and an autocorrelation check for white noise, and plots
#' the sample ACF and PACF with the seasonal lags marked.
#'
#' @param y a numeric vector or time series.
#' @param period seasonal periods; see \code{\link{dsarima}}.
#' @param d number of regular differences.
#' @param D number of seasonal differences, one per period.
#' @param transform \code{"none"}, \code{"log"} or \code{"sqrt"}.
#' @param lag.max maximum lag for the ACF and PACF plots.
#' @param lags lags of the white noise check.
#' @param plot draw the ACF and PACF (with ggplot2)?
#' @return An object of class \code{"ds_identify"} with the working series,
#'   its summary statistics, the white noise check and the sample ACF and
#'   PACF; it is printed as a classic identification report.
#' @examples
#' ds_identify(log(elec_vic), d = 1, D = c(1, 1), lag.max = 400)
#' @export
ds_identify <- function(y, period = NULL, d = 0L, D = NULL, transform = c("none", "log", "sqrt"),
                        lag.max = NULL, lags = seq(6, 48, by = 6), plot = TRUE) {
  transform <- match.arg(transform)
  series <- paste(deparse(substitute(y), width.cutoff = 500L), collapse = " ")
  period <- ds_periods(y, period)
  if (is.null(D)) D <- rep(0L, length(period))
  D <- as.integer(rep_len(D, length(period)))
  z <- transform_fwd(y, transform)
  w <- ds_difference(z, as.integer(d), D, period)
  nd <- as.integer(d) + sum(D * period)
  if (is.null(lag.max)) lag.max <- min(length(w) - 1L, max(48L, 3L * max(c(period, 1L))))
  ac <- stats::acf(w, lag.max = lag.max, plot = FALSE)$acf[-1L]
  pc <- stats::pacf(w, lag.max = lag.max, plot = FALSE)$acf[, 1, 1]
  out <- structure(list(series = series, w = w, period = period, d = as.integer(d), D = D, n.diff = nd,
                        mean = mean(w), sd = stats::sd(w) * sqrt((length(w) - 1) / length(w)), n = length(w),
                        transform = transform, white_noise = lb_table(w, lags = lags, fitdf = 0L),
                        acf = ac, pacf = pc), class = "ds_identify")
  if (plot) print(autoplot(out))
  out
}

#' @export
print.ds_identify <- function(x, ...) {
  stat <- function(lab, val) cat(sprintf("%8s%-42s %14s\n", "", lab, val))
  cat("\n", formatC(paste("Name of Variable =", x$series), width = 52L), "\n\n", sep = "")
  difl <- c(rep(1L, x$d), unlist(lapply(seq_along(x$period), function(k) rep(x$period[k], x$D[k]))))
  if (length(difl)) stat("Period(s) of Differencing", paste(difl, collapse = ","))
  if (x$transform != "none") stat("Transformation", x$transform)
  stat("Mean of Working Series", formatC(x$mean, digits = 6L, format = "g"))
  stat("Standard Deviation", formatC(x$sd, digits = 6L, format = "g"))
  stat("Number of Observations", format(x$n))
  if (x$n.diff > 0) stat("Observation(s) eliminated by differencing", format(x$n.diff))
  cat("\n")
  print_lb_classic(x$white_noise, "Autocorrelation Check for White Noise")
  invisible(x)
}
