#' LaTeX equation and tables of a fitted model
#'
#' Writes the fitted model as a numbered equation with all factors and
#' differences multiplied out, the estimates as a LaTeX table with the rules
#' of the booktabs package and, optionally, the diagnostic tests of the
#' residuals as a second table, ready to be pasted into a manuscript.
#' \code{summary(fit, style = "latex")} and \code{toLatex(fit)} give the same
#' output.
#'
#' The equation (see \code{\link{ds_equation}}) is set in an \code{equation}
#' environment with \code{split}, so it needs \code{\\usepackage{amsmath}};
#' its label is that of the table with the prefix \code{eq:} instead of
#' \code{tab:} (\code{eq:dsarima} by default), and a line after it defines
#' the symbols. Its coefficients carry their own signs, so it does not depend
#' on \code{sign}. The lines are broken for a single-column page; for a
#' narrower column, use \code{format(fit$equation, style = "latex", width = 18)}.
#'
#' Parameters are written with the usual symbols: \eqn{\mu}{mu} for the mean,
#' \eqn{\phi_j}{phi_j} and \eqn{\theta_j}{theta_j} for the non-seasonal
#' coefficients, \eqn{\Phi^{(s)}_j}{Phi^(s)_j} and \eqn{\Theta^{(s)}_j}{Theta^(s)_j}
#' for the seasonal coefficients of period \eqn{s}, and \eqn{\beta_j}{beta_j}
#' with the variable name for the regressors. With \code{sign = "box-jenkins"}
#' (the default) the moving average factors are written
#' \eqn{1 - \theta_1 B - \dots}{1 - theta_1 B - ...}, as in most textbooks, so
#' the moving average estimates have the opposite sign of \code{coef(object)};
#' a note under the table states the convention. Numbers are set in math mode
#' with a common number of decimals per column, so that they line up, and the
#' LaTeX source itself is aligned for easy editing. The tables need
#' \code{\\usepackage{booktabs}} in the preamble.
#'
#' @param object a \code{"dsarima"} fit.
#' @param diagnostics add a second table with the Ljung-Box tests and the
#'   normality tests of the residuals?
#' @param lags lags of the Ljung-Box tests; by default those of
#'   \code{\link{ds_check}}.
#' @param digits number of decimals of the estimates and standard errors.
#' @param sign \code{"box-jenkins"} or \code{"R"}, the sign convention of the
#'   moving average coefficients.
#' @param caption caption of the table of estimates, used as LaTeX code (so
#'   special characters such as \code{&} or \code{_} must be escaped); by
#'   default it names the model and the series.
#' @param label label of the table of estimates; the table of diagnostics
#'   gets the same label with the suffix \code{"-diag"}.
#' @param file optional file name; the LaTeX code is then also written to it.
#' @param equation start with the fitted model written out in full as a
#'   numbered equation?
#' @param ... further arguments of \code{ds_latex()} (for \code{toLatex()}).
#' @return A character vector of class \code{"Latex"} with the LaTeX code (it
#'   is printed line by line); invisibly when \code{file} is given.
#' @examples
#' fit <- dsarima(elec_vic, order = c(1, 1, 1),
#'                seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
#' ds_latex(fit)
#' ds_latex(fit, equation = FALSE, diagnostics = FALSE, sign = "R", digits = 3)
#' tex <- tempfile(fileext = ".tex")
#' ds_latex(fit, file = tex)
#' @export
ds_latex <- function(object, diagnostics = TRUE, lags = NULL, digits = 4L, sign = c("box-jenkins", "R"),
                     caption = NULL, label = "tab:dsarima", file = NULL, equation = TRUE) {
  if (!inherits(object, "dsarima")) stop("'object' must be a dsarima fit", call. = FALSE)
  sign <- match.arg(sign)
  sp <- object$spec
  K <- length(object$coef)
  m <- object$n.used
  # symbols, lags and signs of the coefficients
  sym <- character(K)
  lag <- rep("", K)
  sgn <- rep(1, K)
  for (i in seq_along(sp$fac)) {
    f <- sp$fac[[i]]
    for (l in seq_along(f$lags)) {
      j <- sp$idx[[i]][l]
      if (f$period == 1L) {
        sym[j] <- sprintf("$\\%s_{%d}$", if (f$type == "ar") "phi" else "theta", f$lags[l])
      } else {
        sym[j] <- sprintf("$\\%s^{(%d)}_{%d}$", if (f$type == "ar") "Phi" else "Theta", f$period, f$lags[l] %/% f$period)
      }
      lag[j] <- as.character(f$lags[l])
      if (f$type == "ma" && sign == "box-jenkins") sgn[j] <- -1
    }
  }
  xr <- setdiff(sp$xnames, "intercept")
  if (sp$include.mean) sym[sp$k + 1L] <- "$\\mu$"
  for (i in seq_along(xr)) sym[sp$k + sp$include.mean + i] <- sprintf("$\\beta_{%d}$ (\\texttt{%s})", i, latex_escape(xr[i]))
  est <- sgn * object$coef
  se <- sqrt(pmax(diag(object$var.coef), 0))
  tv <- est / se
  pv <- 2 * stats::pt(-abs(tv), df = m - K)
  mth <- function(x) ifelse(x == ".", "", paste0("$", x, "$"))
  rows <- cbind(sym, lag, mth(fmt_fixed(est, digits, 15L)), mth(fmt_fixed(se, digits, 15L)),
                mth(ifelse(is.finite(tv), formatC(tv, digits = 2L, format = "f"), ".")), fmt_p_latex(pv))
  model <- latex_model(object)
  if (is.null(caption)) {
    caption <- sprintf("%s model for \\texttt{%s}%s: conditional least squares estimates.", model,
                       latex_escape(object$series), if (sp$transform != "none") paste0(" (", sp$transform, " scale)") else "")
  }
  notes <- sprintf("$\\hat\\sigma_a^2 = %s$, AIC $= %s$, SBC $= %s$, $m = %d$ residuals%s.",
                   fmt_g(object$sigma2), formatC(object$criteria$aic, digits = 2L, format = "f"),
                   formatC(object$criteria$sbc, digits = 2L, format = "f"), m,
                   if (any(vapply(sp$fac, function(f) f$type == "ma", TRUE)))
                     paste0("; moving average factors written as ",
                            if (sign == "box-jenkins") "$1 - \\theta_1 B - \\cdots$" else "$1 + \\theta_1 B + \\cdots$")
                   else "")
  out <- c(sprintf("%% %s, conditional least squares (dsarima); needs \\usepackage{booktabs}", object$label),
           "\\begin{table}[htbp]", "  \\centering",
           paste0("  \\caption{", caption, "}"), paste0("  \\label{", label, "}"),
           "  \\begin{tabular}{lrrrrr}", "    \\toprule",
           tex_rows(rbind(c("Parameter", "Lag", "Estimate", "Std.\\ error", "$t$ value", "$p$-value"), rows),
                    head = 1L, indent = "    "),
           "    \\bottomrule", "  \\end{tabular}", "  \\par\\smallskip",
           paste0("  {\\footnotesize ", notes, "\\par}"), "\\end{table}")
  if (diagnostics) {
    ck <- ds_check(object, lags = lags)
    lb <- ck$ljung_box
    nt <- ck$normality
    lbrows <- cbind(paste0("\\quad lag ", lb$lag), mth(formatC(lb$statistic, digits = 2L, format = "f")),
                    mth(as.character(lb$df)), fmt_p_latex(lb$p.value))
    ntrows <- cbind(paste0("\\quad ", c("Jarque--Bera", "Shapiro--Wilk", "Anderson--Darling")),
                    mth(fmt_fixed(nt$statistic, 4L, 12L)), c("$2$", "", ""), fmt_p_latex(nt$p.value))
    body <- rbind(c("Test", "Statistic", "df", "$p$-value"), c("\\multicolumn{4}{l}{\\emph{Ljung--Box}}", "", "", ""),
                  lbrows, c("\\multicolumn{4}{l}{\\emph{Normality}}", "", "", ""), ntrows)
    lines <- tex_rows(body, head = 1L, indent = "    ", multi = c(2L, 3L + nrow(lbrows)))
    out <- c(out, "",
             sprintf("%% Diagnostic tests of the residuals of %s (dsarima)", object$label),
             "\\begin{table}[htbp]", "  \\centering",
             paste0("  \\caption{", model, " model for \\texttt{", latex_escape(object$series),
                    "}: Ljung--Box tests of no autocorrelation up to each lag and normality tests of the residuals.}"),
             paste0("  \\label{", label, "-diag}"),
             "  \\begin{tabular}{lrrr}", "    \\toprule", lines, "    \\bottomrule", "  \\end{tabular}",
             sprintf("  \\par\\smallskip{\\footnotesize Skewness $%s$, kurtosis $%s$.\\par}",
                     formatC(attr(nt, "skewness"), digits = 3L, format = "f"), formatC(attr(nt, "kurtosis"), digits = 3L, format = "f")),
             "\\end{table}")
  }
  if (equation) {
    eq <- if (is.null(object$equation)) ds_equation(object) else object$equation
    eqlabel <- if (startsWith(label, "tab:")) sub("^tab:", "eq:", label) else paste0(label, "-eq")
    out <- c(sprintf("%% %s written out in full (dsarima); needs \\usepackage{amsmath}", object$label),
             format(eq, digits = digits, style = "latex", label = eqlabel), "", out)
  }
  out <- structure(out, class = "Latex")
  if (!is.null(file)) {
    writeLines(out, file)
    return(invisible(out))
  }
  out
}

#' @rdname ds_latex
#' @importFrom utils toLatex
#' @export
toLatex.dsarima <- function(object, ...) ds_latex(object, ...)

latex_escape <- function(x) {
  map <- c("\\" = "\\textbackslash{}", "#" = "\\#", "$" = "\\$", "%" = "\\%", "&" = "\\&", "_" = "\\_",
           "{" = "\\{", "}" = "\\}", "~" = "\\textasciitilde{}", "^" = "\\textasciicircum{}")
  vapply(x, function(s) {
    ch <- strsplit(s, "")[[1]]
    hit <- ch %in% names(map)
    ch[hit] <- map[ch[hit]]
    paste(ch, collapse = "")
  }, "", USE.NAMES = FALSE)
}

fmt_p_latex <- function(p) ifelse(is.na(p), "", ifelse(p < 1e-4, "$<0.0001$", paste0("$", formatC(p, digits = 4L, format = "f"), "$")))

latex_model <- function(fit) {
  sp <- fit$spec
  o <- sp$order
  pp <- if (!is.null(sp$ar.lags)) paste0("[", paste(sp$ar.lags, collapse = ","), "]") else o[1]
  qq <- if (!is.null(sp$ma.lags)) paste0("[", paste(sp$ma.lags, collapse = ","), "]") else o[3]
  s <- sprintf("ARIMA$(%s,%d,%s)", pp, o[2], qq)
  for (k in seq_along(sp$period)) s <- paste0(s, sprintf("(%d,%d,%d)_{%d}", sp$seasonal[[k]][1], sp$seasonal[[k]][2], sp$seasonal[[k]][3], sp$period[k]))
  paste0(s, "$")
}

# Rows of a tabular with the columns of the LaTeX source aligned. Rows listed
# in `multi` hold a \multicolumn in their first cell and are not split.
tex_rows <- function(cells, head = 1L, indent = "", multi = integer(0)) {
  normal <- setdiff(seq_len(nrow(cells)), multi)
  w <- apply(cells[normal, , drop = FALSE], 2L, function(v) max(nchar(v)))
  out <- vapply(seq_len(nrow(cells)), function(i) {
    if (i %in% multi) return(paste0(indent, cells[i, 1L], " \\\\"))
    padded <- vapply(seq_along(w), function(j) pad_str(cells[i, j], w[j], "l"), "")
    paste0(indent, sub(" +$", "", paste(padded, collapse = " & ")), " \\\\")
  }, "")
  if (head > 0L) out <- append(out, paste0(indent, "\\midrule"), after = head)
  out
}
