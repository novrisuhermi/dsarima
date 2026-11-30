plot_corr <- function(r, period, ylab, main, n = NULL, theoretical = FALSE, ...) {
  L <- length(r)
  yl <- range(c(r, 0, if (!is.null(n)) c(-2, 2) / sqrt(n)), na.rm = TRUE)
  graphics::plot(seq_len(L), r, type = "h", lwd = if (L > 300) 1 else 1.5, col = "#233D80", ylim = yl,
                 xlab = "Lag", ylab = ylab, main = main, ...)
  graphics::abline(h = 0, col = "grey40")
  cols <- c("#E8A20C", "#0E7C86", "#B23A48", "#6B4FA0")
  for (k in seq_along(period)) {
    mult <- seq_len(floor(L / period[k])) * period[k]
    if (length(mult)) graphics::abline(v = mult, col = cols[(k - 1L) %% length(cols) + 1L], lty = 3, lwd = 1.2)
  }
  if (!is.null(n) && !theoretical) graphics::abline(h = c(-2, 2) / sqrt(n), col = "#B23A48", lty = 2)
  invisible(NULL)
}

#' Sample ACF and PACF with the seasonal lags marked
#'
#' @param x a numeric vector or time series (typically a differenced series or
#'   residuals).
#' @param lag.max maximum lag.
#' @param period seasonal periods whose multiples are marked by dotted lines.
#' @param type \code{"acf"}, \code{"pacf"} or \code{"both"}.
#' @param plot draw the plot?
#' @param main plot title.
#' @return A list with the sample autocorrelations \code{acf} and partial
#'   autocorrelations \code{pacf} (lags 1 to \code{lag.max}), invisibly when
#'   plotted.
#' @examples
#' w <- diff(diff(diff(log(elec_vic)), lag = 24), lag = 168)
#' ds_acf(w, lag.max = 400, period = c(24, 168), type = "both")
#' @export
ds_acf <- function(x, lag.max = NULL, period = NULL, type = c("both", "acf", "pacf"), plot = TRUE, main = NULL) {
  type <- match.arg(type)
  period <- ds_periods(x, period)
  x <- as.numeric(x)
  n <- length(x)
  if (is.null(lag.max)) lag.max <- min(n - 1L, max(48L, 3L * max(c(period, 1L))))
  ac <- if (type != "pacf") stats::acf(x, lag.max = lag.max, plot = FALSE)$acf[-1L] else NULL
  pc <- if (type != "acf") stats::pacf(x, lag.max = lag.max, plot = FALSE)$acf[, 1, 1] else NULL
  if (plot) {
    if (type == "both") {
      op <- graphics::par(mfrow = c(2L, 1L), mar = c(4, 4, 2.5, 1))
      on.exit(graphics::par(op))
    }
    if (!is.null(ac)) plot_corr(ac, period, "ACF", if (is.null(main)) "Sample ACF" else main, n)
    if (!is.null(pc)) plot_corr(pc, period, "PACF", if (is.null(main) || type == "both") "Sample PACF" else main, n)
    return(invisible(list(acf = ac, pacf = pc)))
  }
  list(acf = ac, pacf = pc)
}

ds_coef_list <- function(period, ar, ma, sar, sma) {
  np <- length(period)
  norm <- function(v) if (is.null(v)) rep(list(numeric(0)), np) else {
    if (!is.list(v)) v <- list(v)
    if (length(v) != np) stop("'sar' and 'sma' need one element per seasonal period", call. = FALSE)
    lapply(v, function(z) if (is.null(z)) numeric(0) else as.numeric(z))
  }
  list(ar = if (is.null(ar)) numeric(0) else as.numeric(ar), ma = if (is.null(ma)) numeric(0) else as.numeric(ma),
       sar = norm(sar), sma = norm(sma))
}

# Factors and coefficient vector from explicit coefficient lists.
ds_model_from_coef <- function(period, cl) {
  seasonal <- lapply(seq_along(period), function(k) c(length(cl$sar[[k]]), 0L, length(cl$sma[[k]])))
  fac <- ds_factors(c(length(cl$ar), 0L, length(cl$ma)), seasonal, period)
  beta <- c(cl$ar, cl$ma, unlist(lapply(seq_along(period), function(k) c(cl$sar[[k]], cl$sma[[k]]))))
  list(fac = fac, idx = ds_index(fac), beta = beta, seasonal = seasonal)
}

#' Theoretical ACF and PACF of a double seasonal ARMA process
#'
#' Expands the multiplicative factors and computes the autocorrelations of the
#' stationary part with \code{\link[stats]{ARMAacf}}. This shows the
#' "satellite" lags created by the products of the factors, for example lags
#' \eqn{s_1 \pm 1}, \eqn{s_2 \pm 1} and \eqn{s_2 \pm s_1}.
#'
#' @param object optional \code{"dsarima"} fit whose estimated ARMA part is used.
#' @param period seasonal periods (ignored when \code{object} is given).
#' @param ar,ma non-seasonal AR and MA coefficients (R sign convention).
#' @param sar,sma lists with one vector of seasonal AR (MA) coefficients per
#'   period, for example \code{sma = list(-0.6, -0.5)}.
#' @param lag.max maximum lag.
#' @param pacf return partial autocorrelations instead?
#' @param plot draw the result?
#' @return The theoretical autocorrelations (or partial autocorrelations) at
#'   lags 1 to \code{lag.max}, invisibly when plotted.
#' @examples
#' ds_acf_theory(period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5), lag.max = 200)
#' @export
ds_acf_theory <- function(object = NULL, period = NULL, ar = NULL, ma = NULL, sar = NULL, sma = NULL,
                          lag.max = NULL, pacf = FALSE, plot = TRUE) {
  if (!is.null(object)) {
    period <- object$spec$period
    ex <- object$expansion
  } else {
    if (is.null(period)) stop("give 'period' or a fitted model", call. = FALSE)
    period <- as.integer(period)
    mod <- ds_model_from_coef(period, ds_coef_list(period, ar, ma, sar, sma))
    ex <- ds_expand(mod$fac, mod$beta, mod$idx)
  }
  if (is.null(lag.max)) lag.max <- max(48L, 2L * max(c(period, 1L)) + max(c(period, 1L)) %/% 2L)
  arv <- -ex$ar$poly[-1L]
  mav <- ex$ma$poly[-1L]
  if (is.null(object) && !ds_stationary(mod$fac, mod$beta, mod$idx)) stop("the AR part is not stationary", call. = FALSE)
  r <- stats::ARMAacf(ar = arv, ma = mav, lag.max = lag.max, pacf = pacf)
  if (!pacf) r <- r[-1L]
  r <- as.numeric(r)
  if (plot) {
    plot_corr(r, period, if (pacf) "PACF" else "ACF", if (pacf) "Theoretical PACF" else "Theoretical ACF", theoretical = TRUE)
    return(invisible(r))
  }
  r
}

# Multiple seasonal decomposition by iterated STL (Bandara, Hyndman and
# Bergmeir, 2025): each seasonal component is re-estimated from the series
# with the other components removed.
mstl_ds <- function(x, period, iterate = 2L, s.window = NULL) {
  x <- as.numeric(x)
  period <- sort(as.integer(period))
  period <- period[period < length(x) / 2]
  if (!length(period)) stop("the series is too short for the seasonal periods", call. = FALSE)
  if (is.null(s.window)) s.window <- 7L + 4L * seq_along(period)
  seas <- matrix(0, length(x), length(period))
  deseas <- x
  for (it in seq_len(iterate)) {
    for (k in seq_along(period)) {
      deseas <- deseas + seas[, k]
      fit <- stats::stl(stats::ts(deseas, frequency = period[k]), s.window = s.window[k], robust = FALSE)
      seas[, k] <- as.numeric(fit$time.series[, "seasonal"])
      deseas <- deseas - seas[, k]
    }
  }
  trend <- as.numeric(stats::supsmu(seq_along(deseas), deseas)$y)
  list(period = period, seasonal = seas, trend = trend, remainder = deseas - trend)
}

#' Strength of each seasonal cycle
#'
#' Decomposes the series into a trend, one seasonal component per period and
#' a remainder by iterated STL (MSTL), and reports the seasonal strength
#' \eqn{F_s = \max(0, 1 - Var(R_t)/Var(S_{s,t} + R_t))}{F_s = max(0, 1 - Var(R)/Var(S_s + R))}
#' of each cycle (Wang, Smith and Hyndman, 2006). A seasonal difference at
#' period \eqn{s} is suggested when \eqn{F_s > 0.64}, the rule used by
#' \code{forecast::nsdiffs()}.
#'
#' @param y a numeric vector or time series.
#' @param period seasonal periods; see \code{\link{dsarima}}.
#' @param transform \code{"none"}, \code{"log"} or \code{"sqrt"}.
#' @param threshold strength above which a seasonal difference is suggested.
#' @return A data frame with the period, the strength and the suggested
#'   number of seasonal differences \code{D}; the decomposition is attached
#'   as attribute \code{"components"}.
#' @references
#' Bandara, K., Hyndman, R. J. and Bergmeir, C. (2025). MSTL: a seasonal-trend
#' decomposition algorithm for time series with multiple seasonal patterns.
#' \emph{International Journal of Operational Research}, 52(1), 79-98.
#' \doi{10.1504/IJOR.2025.143957}
#'
#' Wang, X., Smith, K. A. and Hyndman, R. J. (2006). Characteristic-based
#' clustering for time series data. \emph{Data Mining and Knowledge
#' Discovery}, 13(3), 335-364. \doi{10.1007/s10618-005-0039-x}
#' @examples
#' seasonal_strength(elec_vic, transform = "log")
#' @export
seasonal_strength <- function(y, period = NULL, transform = c("none", "log", "sqrt"), threshold = 0.64) {
  transform <- match.arg(transform)
  period <- ds_periods(y, period)
  if (!length(period)) stop("no seasonal period given", call. = FALSE)
  z <- transform_fwd(y, transform)
  dc <- mstl_ds(z, period)
  rem <- dc$remainder
  F <- vapply(seq_along(dc$period), function(k) {
    v <- stats::var(dc$seasonal[, k] + rem)
    if (v <= 0) 0 else max(0, 1 - stats::var(rem) / v)
  }, 0)
  out <- data.frame(period = dc$period, strength = F, D = as.integer(F > threshold))
  attr(out, "components") <- dc
  out
}
