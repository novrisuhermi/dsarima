# The fitted model as one explicit equation ------------------------------------

#' The fitted model as an explicit equation
#'
#' Multiplies out the autoregressive factors, the differences and the moving
#' average factors of a fitted model, so that the model is written as one
#' equation in the past values of the series and of the shocks:
#' \deqn{Z_t = c + \sum_j \pi_j Z_{t-j} + a_t + \sum_k \vartheta_k a_{t-k}.}{Z_t = c + sum_j pi_j Z[t-j] + a_t + sum_k vartheta_k a[t-k].}
#' Every coefficient carries its own sign, so the equation reads the same
#' whichever sign convention is used for the factors: R writes a moving average
#' factor as \eqn{1 + \theta_1 B + \dots}{1 + theta_1 B + ...}, Box and Jenkins
#' as \eqn{1 - \theta_1 B - \dots}{1 - theta_1 B - ...}, and both give the
#' same equation.
#'
#' \eqn{Z_t} is the series on the scale of the fit: \eqn{Y_t} itself,
#' \eqn{\log Y_t} with \code{transform = "log"} or \eqn{\sqrt{Y_t}}{sqrt(Y_t)}
#' with \code{transform = "sqrt"}. The constant is \eqn{c = \mu\,\phi^*(1)}{c = mu phi*(1)},
#' where \eqn{\mu} is the estimated mean of the working (differenced) series
#' and \eqn{\phi^*(1)}{phi*(1)} is the product of the autoregressive factors at
#' \eqn{B = 1}; it is the "Constant Estimate" of the classic report. With
#' regressors the model is \eqn{Z_t = x_t'\beta + N_t}{Z_t = x_t'beta + N_t},
#' and the explicit equation is written for the regression error \eqn{N_t}.
#'
#' The equation of every fit is stored as \code{fit$equation}. It is printed by
#' \code{\link{summary.dsarima}()} in the R layout and in the classic report,
#' and \code{\link{ds_latex}()} writes it as a numbered LaTeX equation.
#'
#' @param object a \code{"dsarima"} fit.
#' @param x a \code{"ds_equation"} object.
#' @param digits number of decimals of the coefficients; a coefficient that
#'   would round to zero is shown with two significant digits instead.
#'   Coefficients equal to one (from the differences) are not written.
#' @param style \code{"text"} or \code{"latex"}. The LaTeX layout is an
#'   \code{equation} with a \code{split} environment, which needs
#'   \code{\\usepackage{amsmath}}, followed by a line that defines the symbols.
#' @param width maximum line width: characters for the text layout (by default
#'   \code{getOption("width")}), ems for the LaTeX layout (by default 27, which
#'   fits a single-column page; use about 18 for a two-column journal).
#' @param label optional label of the LaTeX equation.
#' @param ... unused.
#' @return \code{ds_equation()} returns an object of class \code{"ds_equation"},
#'   a list with
#'   \item{ar}{data frame with the lags \code{lag} and the coefficients
#'     \code{coef} (\eqn{\pi_j}) of the past values of the series (of
#'     \eqn{N_t} with regressors).}
#'   \item{ma}{data frame with the lags and the coefficients
#'     (\eqn{\vartheta_k}{vartheta_k}) of the past shocks.}
#'   \item{constant}{the constant \eqn{c}, zero without a mean.}
#'   \item{mean}{the estimated mean \eqn{\mu}, or \code{NA}.}
#'   \item{xreg}{the regression coefficients \eqn{\beta}, named after the
#'     regressors.}
#'   and the transformation, the series name, the model label and the residual
#'   variance. \code{format()} returns the lines of the equation as text or as
#'   LaTeX source, and \code{print()} prints the text layout.
#' @seealso \code{\link{summary.dsarima}}, \code{\link{ds_latex}}.
#' @examples
#' fit <- dsarima(elec_vic, order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
#' fit$equation
#' fit$equation$ma
#' cat(format(fit$equation, style = "latex", label = "eq:airline"), sep = "\n")
#' @export
ds_equation <- function(object) {
  if (!inherits(object, "dsarima")) stop("'object' must be a dsarima fit", call. = FALSE)
  sp <- object$spec
  k <- sp$k
  ex <- ds_expand(sp$fac, object$coef[seq_len(k)], sp$idx, sp$supp)
  arp <- ex$ar$poly
  full <- poly_mul(arp, ds_diff_poly(sp$d, sp$D, sp$period))
  terms <- function(p, sgn) {
    j <- which(abs(p[-1L]) > 1e-12)
    data.frame(lag = as.integer(j), coef = sgn * p[j + 1L])
  }
  mu <- if (sp$include.mean) unname(object$coef[k + 1L]) else NA_real_
  nx <- sp$r - as.integer(sp$include.mean)
  structure(list(
    ar = terms(full, -1), ma = terms(ex$ma$poly, 1),
    constant = if (sp$include.mean) mu * sum(arp) else 0, mean = mu,
    xreg = if (nx > 0L) object$coef[k + sp$include.mean + seq_len(nx)] else numeric(0),
    transform = sp$transform, series = object$series, label = object$label, sigma2 = object$sigma2
  ), class = "ds_equation")
}

#' @rdname ds_equation
#' @export
format.ds_equation <- function(x, digits = 4L, style = c("text", "latex"), width = NULL, label = NULL, ...) {
  style <- match.arg(style)
  tex <- style == "latex"
  if (is.null(width)) width <- if (tex) 27 else getOption("width")
  rec <- if (length(x$xreg)) "N" else if (x$transform == "none") "Y" else "Z"
  lhs <- if (x$transform == "none") "Y" else "Z"
  # the terms of the recursion: constant and past values, then the shocks
  ar <- data.frame(value = x$ar$coef, sym = rep(rec, nrow(x$ar)), lag = x$ar$lag)
  if (!is.na(x$mean)) ar <- rbind(data.frame(value = x$constant, sym = "", lag = NA_integer_), ar)
  ma <- data.frame(value = c(1, x$ma$coef), sym = "a", lag = c(0L, x$ma$lag))
  all <- rbind(ar, ma)
  txt <- eq_render(all$value, all$sym, all$lag, digits, tex, first = seq_len(nrow(all)) == 1L)
  em <- eq_width(all$value, all$sym, all$lag, digits, first = seq_len(nrow(all)) == 1L)
  groups <- list(seq_len(nrow(ar)), nrow(ar) + seq_len(nrow(ma)))
  groups <- groups[lengths(groups) > 0L]
  rec_lines <- eq_wrap(txt, em, groups, width, tex, lhs = rec)
  reg_lines <- character(0)
  if (length(x$xreg)) {
    nm <- names(x$xreg)
    xv <- c(unname(x$xreg), 1)
    xs <- c(nm, "N")
    rt <- eq_render(xv, xs, rep(0L, length(xv)), digits, tex, first = seq_along(xv) == 1L, names = c(rep(TRUE, length(nm)), FALSE))
    rw <- eq_width(xv, xs, rep(0L, length(xv)), digits, first = seq_along(xv) == 1L)
    reg_lines <- eq_wrap(rt, rw, list(seq_along(xv)), width, tex, lhs = lhs)
  }
  where <- eq_where(x, tex)
  if (!tex) {
    lines <- c(reg_lines, rec_lines)
    return(c(lines, strwrap(where, width = width)))
  }
  if (length(reg_lines)) reg_lines[length(reg_lines)] <- paste0(reg_lines[length(reg_lines)], ", \\\\")
  body <- c(reg_lines, rec_lines)
  n <- length(body)
  if (n > 1L) body[-n] <- ifelse(endsWith(body[-n], "\\\\"), body[-n], paste(body[-n], "\\\\"))
  c("\\begin{equation}", if (!is.null(label)) paste0("  \\label{", label, "}"), "  \\begin{split}",
    paste0("    ", body), "  \\end{split}", "\\end{equation}", where)
}

#' @rdname ds_equation
#' @export
print.ds_equation <- function(x, digits = 4L, ...) {
  cat("Fitted ", x$label, " written out in full", if (x$transform != "none") paste0(" (", x$transform, " scale)"),
      ":\n\n", sep = "")
  cat(paste0("  ", format(x, digits = digits, style = "text", width = getOption("width") - 2L)), sep = "\n")
  invisible(x)
}

# A coefficient as a number of fixed decimals; one that would round to zero
# gets two significant digits.
eq_num <- function(v, digits) {
  s <- formatC(abs(v), digits = digits, format = "f")
  tiny <- abs(v) > 0 & suppressWarnings(as.numeric(s)) == 0
  if (any(tiny)) s[tiny] <- trimws(formatC(abs(v[tiny]), digits = 2L, format = "fg"))
  s
}

eq_sym <- function(sym, lag, tex, names = FALSE) {
  if (tex) {
    s <- ifelse(names, paste0("\\mathrm{", latex_escape(sym), "}"), sym)
    ifelse(lag == 0L, paste0(s, "_t"), paste0(s, "_{t-", lag, "}"))
  } else {
    ifelse(lag == 0L, paste0(sym, "[t]"), paste0(sym, "[t-", lag, "]"))
  }
}

# Terms with their signs: the first one carries a minus only (in braces for
# LaTeX, so that it stays a unary minus after the alignment point), the others
# "+ " or "- ". Unit coefficients are not written, the constant has no symbol.
eq_render <- function(value, sym, lag, digits, tex, first, names = rep(FALSE, length(value))) {
  const <- is.na(lag)
  unit <- !const & abs(abs(value) - 1) < 1e-12
  num <- eq_num(value, digits)
  s <- eq_sym(sym, ifelse(const, 0L, lag), tex, names)
  body <- ifelse(const, num, ifelse(unit, s, paste0(num, if (tex) "\\," else " ", s)))
  neg1 <- if (tex) paste0("{-", body, "}") else paste0("-", body)
  ifelse(first, ifelse(value < 0, neg1, body), paste(ifelse(value < 0, "-", "+"), body))
}

# Approximate typeset width of each term in ems (Computer Modern, 10 pt):
# digits 0.5, the decimal point 0.28, a symbol 0.7, subscripts at 70 percent.
eq_width <- function(value, sym, lag, digits, first) {
  const <- is.na(lag)
  unit <- !const & abs(abs(value) - 1) < 1e-12
  num <- eq_num(value, digits)
  w_num <- ifelse(unit, 0, nchar(gsub("[^0-9]", "", num)) * 0.5 + 0.28)
  w_sym <- ifelse(const, 0, pmax(nchar(sym), 1L) * 0.7 + ifelse(unit, 0, 0.17))
  w_sub <- ifelse(const, 0, ifelse(lag == 0L | is.na(lag), 0.3, 0.3 + 0.55 + nchar(lag) * 0.35))
  w_op <- ifelse(first, ifelse(value < 0, 0.78, 0), 1.2)
  w_num + w_sym + w_sub + w_op
}

# Lines of "lhs = terms". An equation that fits on one line stays on one line;
# otherwise a group of more than one term (the shocks with moving average
# terms) starts on a new line.
eq_wrap <- function(txt, em, groups, width, tex, lhs) {
  start <- if (tex) paste0(lhs, "_t ={}& ") else paste0(lhs, "[t] = ")
  cont <- if (tex) "&{}" else strrep(" ", nchar(start))
  sizes <- if (tex) em else nchar(txt) + 1L
  limit <- if (tex) width else width - nchar(start)
  if (sum(sizes[unlist(groups)]) <= limit) groups <- list(unlist(groups))
  lines <- character(0)
  line <- start
  used <- 0
  for (g in seq_along(groups)) {
    for (i in groups[[g]]) {
      new_group <- g > 1L && i == groups[[g]][1L] && length(groups[[g]]) > 1L
      if (used > 0 && (new_group || used + sizes[i] > limit)) {
        lines <- c(lines, line)
        line <- cont
        used <- 0
      }
      line <- if (used == 0) paste0(line, txt[i]) else paste(line, txt[i])
      used <- used + sizes[i]
    }
  }
  c(lines, line)
}

# The sentence that defines the symbols.
eq_where <- function(x, tex) {
  parts <- character(0)
  if (tex) {
    if (x$transform == "log") parts <- c(parts, "$Z_t = \\log Y_t$")
    if (x$transform == "sqrt") parts <- c(parts, "$Z_t = \\sqrt{Y_t}$")
    if (length(x$xreg)) parts <- c(parts, "$N_t$ is the regression error")
    parts <- c(parts, "$a_t$ is white noise")
    return(paste0("where ", eq_join(parts), "."))
  }
  if (x$transform == "log") parts <- c(parts, "Z[t] = log(Y[t])")
  if (x$transform == "sqrt") parts <- c(parts, "Z[t] = sqrt(Y[t])")
  parts <- c(parts, paste0("Y[t] is ", x$series))
  if (length(x$xreg)) parts <- c(parts, "N[t] is the regression error")
  parts <- c(parts, paste0("a[t] is white noise with variance ", fmt_g(x$sigma2)))
  paste0("where ", eq_join(parts), ".")
}

eq_join <- function(parts) {
  if (length(parts) == 1L) return(parts)
  paste0(paste(parts[-length(parts)], collapse = ", "), " and ", parts[length(parts)])
}
