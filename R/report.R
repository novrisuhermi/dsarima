# Classic estimation report ----------------------------------------------
#
# The report is plain text built from blocks of lines. Every block is laid
# out with exact column widths (numbers right-aligned with a common number of
# decimals, so that the decimal points line up), every block and title is
# centred on the width of the widest block, and no line has trailing blanks.

fmt_p_classic <- function(p) {
  ifelse(is.na(p), ".", ifelse(p < 1e-4, "<.0001", sub("^0\\.", ".", formatC(p, digits = 4L, format = "f"))))
}

# A common number of decimals (at most `digits`) within `width` characters.
fmt_fixed <- function(x, digits = 5L, width = 12L) {
  out <- rep(".", length(x))
  ok <- is.finite(x)
  if (!any(ok)) return(out)
  for (d in seq.int(digits, 0L)) {
    s <- formatC(x[ok], digits = d, format = "f")
    if (max(nchar(s)) <= width) {
      out[ok] <- s
      return(out)
    }
  }
  out[ok] <- formatC(x[ok], digits = max(1L, width - 7L), format = "e")
  out
}

# A single statistic with up to seven significant digits in at most 12
# characters, in fixed notation when it fits.
fmt_g <- function(x, digits = 7L) {
  if (!is.finite(x)) return(".")
  s <- format(signif(x, digits), scientific = FALSE, trim = TRUE)
  if (nchar(s) > 12L) s <- formatC(x, digits = 6L, format = "g")
  s
}

rtrim <- function(x) sub(" +$", "", x)

# Pads strings to width w (left- or right-aligned), counting characters.
pad_str <- function(x, w, align = "r") {
  x <- as.character(x)
  x[is.na(x)] <- ""
  fill <- strrep(" ", pmax(0L, w - nchar(x)))
  if (align == "l") paste0(x, fill) else paste0(fill, x)
}

# Columns of cells under (possibly multi-line, bottom-aligned) headers.
txt_table <- function(cols, header, align = rep("r", length(cols)), sep = "  ") {
  hl <- max(lengths(header))
  header <- lapply(header, function(h) c(rep("", hl - length(h)), h))
  w <- vapply(seq_along(cols), function(j) max(nchar(c(cols[[j]], header[[j]]))), 0L)
  cell <- function(v, j) pad_str(v, w[j], align[j])
  row <- function(i, src) rtrim(paste(vapply(seq_along(cols), function(j) cell(src[[j]][i], j), ""), collapse = sep))
  c(vapply(seq_len(hl), row, "", src = header), vapply(seq_along(cols[[1]]), row, "", src = cols))
}

# Label-value pairs; the values are right-aligned, and a footnote (if any)
# ends at the same column as the values.
txt_pairs <- function(labels, values, note = NULL, sep = "    ", values.align = "r") {
  if (!length(labels)) return(note)
  wv <- max(nchar(values))
  wl <- max(nchar(labels))
  if (!is.null(note)) wl <- max(wl, max(nchar(note)) - nchar(sep) - wv)
  c(rtrim(paste0(pad_str(labels, wl, "l"), sep, pad_str(values, wv, values.align))), note)
}

center_line <- function(x, W) rtrim(paste0(strrep(" ", max(0L, (W - nchar(x)) %/% 2L)), x))

# Prints blocks list(title, lines), all centred on the widest block.
print_blocks <- function(blocks) {
  W <- max(unlist(lapply(blocks, function(b) c(nchar(b$title), nchar(b$lines)))), 0L)
  for (b in blocks) {
    if (!is.null(b$title)) cat(center_line(b$title, W), "\n\n", sep = "")
    ind <- strrep(" ", max(0L, (W - max(nchar(b$lines), 0L)) %/% 2L))
    cat(rtrim(paste0(ind, b$lines)), sep = "\n")
    cat("\n")
  }
  invisible(W)
}

# Parameter table of the classic report: names, signs and ordering MU, MA, AR, NUM.
classic_table <- function(fit) {
  sp <- fit$spec
  fac <- sp$fac
  cf <- fit$coef
  se <- sqrt(pmax(diag(fit$var.coef), 0))
  df <- fit$n.used - length(cf)
  # one entry per parameter: name, index, sign, lag, variable
  ent <- list()
  if (sp$include.mean) ent <- c(ent, list(list("MU", sp$k + 1L, 1, 0L, "")))
  for (type in c("ma", "ar")) {
    fi <- which(vapply(fac, function(f) f$type, "") == type)
    for (jj in seq_along(fi)) {
      f <- fac[[fi[jj]]]
      for (l in seq_along(f$lags)) {
        ent <- c(ent, list(list(sprintf("%s%d,%d", toupper(type), jj, l), sp$idx[[fi[jj]]][l],
                                if (type == "ma") -1 else 1, f$lags[l], "")))
      }
    }
  }
  xr <- setdiff(sp$xnames, "intercept")
  for (i in seq_along(xr)) ent <- c(ent, list(list(sprintf("NUM%d", i), sp$k + sp$include.mean + i, 1, 0L, xr[i])))
  if (!length(ent)) return(data.frame())
  j <- vapply(ent, function(e) as.integer(e[[2]]), 1L)
  sg <- vapply(ent, function(e) e[[3]], 1)
  est <- sg * unname(cf[j])
  data.frame(Parameter = vapply(ent, function(e) e[[1]], ""), Estimate = est, StdError = unname(se[j]),
             tValue = est / unname(se[j]), p = 2 * stats::pt(-abs(est / unname(se[j])), df),
             Lag = vapply(ent, function(e) as.integer(e[[4]]), 1L), Variable = vapply(ent, function(e) e[[5]], ""),
             index = j, stringsAsFactors = FALSE)
}

classic_param_lines <- function(tab) {
  if (!nrow(tab)) return("No parameters were estimated.")
  hasvar <- any(nzchar(tab$Variable))
  tv <- ifelse(is.finite(tab$tValue), formatC(tab$tValue, digits = 2L, format = "f"), ".")
  cols <- list(tab$Parameter, fmt_fixed(tab$Estimate, 5L, 15L), fmt_fixed(tab$StdError, 5L, 15L), tv,
               fmt_p_classic(tab$p), as.character(tab$Lag))
  header <- list("Parameter", "Estimate", c("Standard", "Error"), "t Value", c("Approx", "Pr > |t|"), "Lag")
  align <- c("l", "r", "r", "r", "r", "r")
  if (hasvar) {
    cols <- c(cols, list(tab$Variable))
    header <- c(header, list("Variable"))
    align <- c(align, "l")
  }
  txt_table(cols, header, align)
}

classic_corr_lines <- function(C, names, maxw = 76L) {
  vals <- matrix(ifelse(is.finite(C), formatC(C, digits = 3L, format = "f"), "."), nrow(C))
  nmw <- max(nchar(c(names, "Parameter")))
  colw <- pmax(nchar(names), 6L)
  chunks <- list()
  cur <- integer(0)
  width <- nmw
  for (j in seq_along(names)) {
    if (length(cur) && width + 2L + colw[j] > maxw) {
      chunks <- c(chunks, list(cur))
      cur <- integer(0)
      width <- nmw
    }
    cur <- c(cur, j)
    width <- width + 2L + colw[j]
  }
  chunks <- c(chunks, list(cur))
  out <- character(0)
  for (ci in seq_along(chunks)) {
    cc <- chunks[[ci]]
    tb <- txt_table(c(list(names), lapply(cc, function(j) vals[, j])), c(list("Parameter"), as.list(names[cc])),
                    c("l", rep("r", length(cc))))
    out <- c(out, if (ci > 1L) "", tb)
  }
  out
}

# Ljung-Box table with the autocorrelations under a dashed spanning header.
classic_lb_lines <- function(lb) {
  lb <- lb[!is.na(lb$p.value), , drop = FALSE]
  if (!nrow(lb)) return("No lag with positive degrees of freedom.")
  left <- txt_table(list(as.character(lb$lag), formatC(lb$statistic, digits = 2L, format = "f"), as.character(lb$df),
                         fmt_p_classic(lb$p.value)),
                    list(c("To", "Lag"), c("Chi-", "Square"), "DF", c("Pr >", "ChiSq")))
  acs <- lapply(lb$acf, function(a) formatC(a, digits = 3L, format = "f"))
  wa <- max(nchar(unlist(acs)), 6L)
  na <- max(lengths(acs))
  right <- vapply(acs, function(a) paste(pad_str(c(a, rep("", na - length(a))), wa), collapse = " "), "")
  span <- na * wa + na - 1L
  lab <- "Autocorrelations"
  nd <- max(span - nchar(lab), 2L)
  head2 <- paste0(strrep("-", nd %/% 2L), lab, strrep("-", nd - nd %/% 2L))
  wl <- max(nchar(left))
  pad <- function(x) pad_str(x, wl, "l")
  c(left[1L], paste0(pad(left[2L]), "   ", head2), rtrim(paste0(pad(left[-(1:2)]), "   ", right)))
}

classic_normality_lines <- function(nt) {
  tb <- txt_table(list(nt$test, fmt_fixed(nt$statistic, 4L, 12L), fmt_p_classic(nt$p.value)),
                  list("Test", "Statistic", c("Approx", "p Value")), c("l", "r", "r"))
  sk <- attr(nt, "skewness")
  ku <- attr(nt, "kurtosis")
  extra <- if (!is.null(sk)) c("", txt_pairs(c("Skewness", "Kurtosis"), fmt_fixed(c(sk, ku), 4L, 12L))) else character(0)
  note <- if (any(is.na(nt$p.value))) c("", "* Shapiro-Wilk is computed for at most 5000 residuals.") else character(0)
  c(tb, extra, note)
}

classic_model_lines <- function(fit, maxw = 72L) {
  sp <- fit$spec
  labs <- character(0)
  vals <- character(0)
  if (sp$include.mean) {
    labs <- c(labs, "Estimated Mean")
    vals <- c(vals, fmt_g(fit$coef[sp$k + 1L]))
  }
  difl <- c(rep(1L, sp$d), unlist(lapply(seq_along(sp$period), function(k) rep(sp$period[k], sp$D[k]))))
  if (length(difl)) {
    labs <- c(labs, "Period(s) of Differencing")
    vals <- c(vals, paste(difl, collapse = ","))
  }
  if (sp$transform != "none") {
    labs <- c(labs, "Transformation")
    vals <- c(vals, paste0(sp$transform, "(y)"))
  }
  out <- txt_pairs(labs, vals, values.align = "l")
  if (!sp$include.mean) out <- c(out, "No mean term in this model.")
  for (type in c("ar", "ma")) {
    fi <- which(vapply(sp$fac, function(f) f$type, "") == type)
    if (!length(fi)) next
    out <- c(out, "", if (type == "ar") "Autoregressive Factors" else "Moving Average Factors")
    nw <- nchar(length(fi))
    for (jj in seq_along(fi)) {
      f <- sp$fac[[fi[jj]]]
      cf <- fit$coef[sp$idx[[fi[jj]]]]
      term <- if (type == "ar") -cf else cf
      terms <- paste0(ifelse(term < 0, "- ", "+ "), formatC(abs(term), digits = 5L, format = "f"), " B**(", f$lags, ")")
      prefix <- sprintf("Factor %*d:  ", nw, jj)
      line <- paste0(prefix, "1")
      for (tm in terms) {
        cand <- paste(line, tm)
        if (nchar(cand) > maxw && nchar(line) > nchar(prefix) + 1L) {
          out <- c(out, line)
          line <- paste0(strrep(" ", nchar(prefix) + 2L), tm)
        } else {
          line <- cand
        }
      }
      out <- c(out, line)
    }
  }
  out
}

print_classic <- function(fit, tab = classic_table(fit), lb = lb_table(fit), nt = normality_test(fit),
                          eq = ds_equation(fit)) {
  sp <- fit$spec
  labs <- c("Variance Estimate", "Std Error Estimate", "AIC", "SBC", "Number of Residuals")
  vals <- c(fmt_g(fit$sigma2), fmt_g(sqrt(fit$sigma2)), formatC(fit$criteria$aic, digits = 2L, format = "f"),
            formatC(fit$criteria$sbc, digits = 2L, format = "f"), format(fit$n.used))
  if (sp$include.mean) {
    labs <- c("Constant Estimate", labs)
    vals <- c(fmt_g(fit$coef[sp$k + 1L] * (1 - sum(fit$expansion$ar$coef))), vals)
  }
  blocks <- list(list(title = "Conditional Least Squares Estimation", lines = classic_param_lines(tab)),
                 list(title = NULL, lines = txt_pairs(labs, vals, note = "* AIC and SBC from the conditional likelihood.")))
  if (nrow(tab) > 1L) {
    C <- suppressWarnings(stats::cov2cor(fit$var.coef[tab$index, tab$index, drop = FALSE]))
    blocks <- c(blocks, list(list(title = "Correlations of Parameter Estimates", lines = classic_corr_lines(C, tab$Parameter))))
  }
  blocks <- c(blocks, list(list(title = "Autocorrelation Check of Residuals", lines = classic_lb_lines(lb)),
                           list(title = "Normality Tests of Residuals", lines = classic_normality_lines(nt)),
                           list(title = paste("Model for variable", fit$series), lines = classic_model_lines(fit)),
                           list(title = "Fitted Model Written Out in Full", lines = format(eq, digits = 5L, width = 72L))))
  print_blocks(blocks)
  invisible(fit)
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
  difl <- c(rep(1L, x$d), unlist(lapply(seq_along(x$period), function(k) rep(x$period[k], x$D[k]))))
  labs <- c(if (length(difl)) "Period(s) of Differencing", if (x$transform != "none") "Transformation",
            "Mean of Working Series", "Standard Deviation", "Number of Observations",
            if (x$n.diff > 0) "Observation(s) eliminated by differencing")
  vals <- c(if (length(difl)) paste(difl, collapse = ","), if (x$transform != "none") paste0(x$transform, "(y)"),
            fmt_g(x$mean), fmt_g(x$sd), format(x$n), if (x$n.diff > 0) format(x$n.diff))
  print_blocks(list(list(title = paste("Name of Variable =", x$series), lines = txt_pairs(labs, vals)),
                    list(title = "Autocorrelation Check for White Noise", lines = classic_lb_lines(x$white_noise))))
  invisible(x)
}
