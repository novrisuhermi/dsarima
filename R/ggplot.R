#' Plot double seasonal ARIMA results with ggplot2
#'
#' \code{autoplot()} methods that return ggplot2 plots, which can be modified
#' with the usual ggplot2 functions, saved with \code{ggplot2::ggsave()} or
#' combined with other plots; \code{plot()} draws the same plots.
#'
#' For a fit from \code{\link{dsarima}} the plot shows the residual
#' diagnostics (standardised residuals, their autocorrelations with the
#' multiples of the seasonal periods marked, a histogram with the standard
#' normal density and a normal Q-Q plot) or, with \code{type = "fitted"}, the
#' series with its one-step fitted values. For a forecast it shows the recent
#' history, the point forecasts and the prediction intervals. Correlograms
#' from \code{\link{ds_acf}} and \code{\link{ds_identify}} and the
#' decomposition behind \code{\link{seasonal_strength}} have methods as well.
#' When the series carries its time stamps (attribute \code{"time"}, as the
#' data sets of the package do), the time axis is in dates and times.
#'
#' @param object,x an object from \code{dsarima()}, \code{forecast()},
#'   \code{ds_acf()}, \code{ds_identify()} or \code{seasonal_strength()}.
#' @param type for a fit: \code{"diagnostics"} or \code{"fitted"}.
#' @param lag.max maximum lag of the residual ACF; by default twice the
#'   longest seasonal period (at least 48, at most a fifth of the residuals).
#' @param n.history number of past observations shown with a forecast or with
#'   \code{type = "fitted"}; by default two of the longest seasonal periods.
#' @param ... further arguments passed to \code{autoplot()} by the
#'   \code{plot()} methods.
#' @return \code{autoplot()} returns a \code{ggplot} object; the \code{plot()}
#'   methods draw it and return their argument invisibly.
#' @examples
#' fit <- dsarima(elec_vic, order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
#' autoplot(fit)
#' autoplot(fit, type = "fitted")
#' autoplot(forecast(fit, h = 48), n.history = 336)
#' autoplot(ds_acf(diff(diff(diff(log(elec_vic)), lag = 24), lag = 168),
#'                 lag.max = 400, plot = FALSE))
#' autoplot(seasonal_strength(elec_vic, transform = "log"))
#' @name dsarima-autoplot
#' @importFrom ggplot2 autoplot .data
NULL

ds_navy <- "#233D80"
ds_orange <- "#D95F02"
ds_period_cols <- c("#D95F02", "#1B9E77", "#7570B3", "#E7298A")

#' A ggplot2 theme for dsarima plots
#'
#' A minimal theme with the legend at the bottom and bold titles, used by all
#' plots of the package.
#'
#' @param base_size base font size.
#' @return A ggplot2 theme object.
#' @examples
#' library(ggplot2)
#' ggplot(data.frame(t = 1:168, y = as.numeric(elec_vic)[1:168]), aes(t, y)) +
#'   geom_line() + theme_dsarima()
#' @export
theme_dsarima <- function(base_size = 11) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(legend.position = "bottom",
                   panel.grid.minor = ggplot2::element_blank(),
                   plot.title = ggplot2::element_text(face = "bold"),
                   plot.title.position = "plot",
                   strip.text = ggplot2::element_text(face = "bold", hjust = 0))
}

# Time stamps of a series: the attribute "time" if present, else time(x).
ds_time <- function(x) {
  tm <- attr(x, "time")
  if (!is.null(tm) && length(tm) == length(x)) return(tm)
  as.numeric(stats::time(x))
}

# Time stamps of h future observations. With time stamps and a seasonal
# period P, step n + j has the time stamp of step n + j - P shifted by the
# span of one period, which also handles series observed on weekdays only.
ds_time_future <- function(x, h, periods = attr(x, "periods")) {
  n <- length(x)
  j <- seq_len(h)
  tm <- attr(x, "time")
  if (!is.null(tm) && length(tm) == n) {
    P <- if (length(periods)) max(periods) else 1L
    if (P > 1L && P < n) {
      span <- tm[n] - tm[n - P]
      base <- tm[(n - P + 1L):n]
      return(base[((j - 1L) %% P) + 1L] + span * (((j - 1L) %/% P) + 1L))
    }
    return(tm[n] + (tm[n] - tm[n - 1L]) * j)
  }
  tsp0 <- stats::tsp(stats::as.ts(x))
  tsp0[2] + j / tsp0[3]
}

ds_xlab <- function(t) if (inherits(t, "POSIXt")) NULL else "Time"

# Groups of consecutive time stamps, so that lines and ribbons are broken at
# gaps such as nights and weekends of a series observed on weekdays only.
ds_segments <- function(t) {
  v <- as.numeric(t)
  if (length(v) < 3L) return(rep(1L, length(v)))
  dv <- diff(v)
  cumsum(c(TRUE, dv > 1.5 * stats::median(dv)))
}

ds_units <- function(x) {
  u <- attr(x, "units")
  if (is.null(u)) "" else u
}

#' @rdname dsarima-autoplot
#' @export
autoplot.dsforecast <- function(object, n.history = NULL, ...) {
  x <- object$x
  n <- length(x)
  per <- object$model$spec$period
  if (is.null(n.history)) n.history <- min(n, 2L * max(c(per, 24L)))
  n.history <- min(n, as.integer(n.history))
  h <- length(object$mean)
  tm <- ds_time(x)
  keep <- (n - n.history + 1L):n
  hist <- data.frame(time = tm[keep], value = as.numeric(x)[keep])
  hist$seg <- ds_segments(hist$time)
  ft <- ds_time_future(x, h, per)
  fc <- data.frame(time = ft, mean = as.numeric(object$mean), seg = ds_segments(ft))
  lev <- object$level
  labs_lev <- paste0(lev, "%")
  rib <- do.call(rbind, lapply(seq_along(lev), function(j) {
    data.frame(time = ft, lower = as.numeric(object$lower[, j]), upper = as.numeric(object$upper[, j]), level = labs_lev[j],
               seg = paste(labs_lev[j], ds_segments(ft)))
  }))
  ord <- labs_lev[order(lev, decreasing = TRUE)]
  rib$level <- factor(rib$level, levels = ord)
  fills <- stats::setNames(c("#D4DFF2", "#A9BEE3", "#7F9CD3", "#5B7FC4")[seq_along(ord)], ord)
  tr <- object$model$spec$transform
  sub <- paste0(h, " steps ahead with ", paste(labs_lev, collapse = " and "), " prediction intervals",
                if (tr != "none") paste0("; model fitted on the ", tr, " scale") else "")
  ggplot2::ggplot() +
    ggplot2::geom_ribbon(data = rib, ggplot2::aes(x = .data$time, ymin = .data$lower, ymax = .data$upper, fill = .data$level,
                                                  group = .data$seg)) +
    ggplot2::geom_line(data = hist, ggplot2::aes(x = .data$time, y = .data$value, group = .data$seg), colour = "grey30", linewidth = 0.4) +
    ggplot2::geom_line(data = fc, ggplot2::aes(x = .data$time, y = .data$mean, group = .data$seg), colour = ds_navy, linewidth = 0.8) +
    ggplot2::geom_vline(data = hist[nrow(hist), , drop = FALSE], ggplot2::aes(xintercept = .data$time),
                        linetype = "dashed", colour = "grey55") +
    ggplot2::scale_fill_manual(values = fills, name = "Prediction interval") +
    ggplot2::labs(title = paste("Forecasts from", object$method), subtitle = sub, x = ds_xlab(tm), y = ds_units(x)) +
    theme_dsarima()
}

#' @rdname dsarima-autoplot
#' @export
autoplot.dsarima <- function(object, type = c("diagnostics", "fitted"), lag.max = NULL, n.history = NULL, ...) {
  type <- match.arg(type)
  per <- object$spec$period
  if (type == "fitted") {
    x <- object$x
    n <- length(x)
    if (is.null(n.history)) n.history <- min(n, 2L * max(c(per, 24L)))
    keep <- (n - min(n, n.history) + 1L):n
    tm <- ds_time(x)
    fv <- transform_inv(as.numeric(object$fitted), object$spec$transform)
    d <- rbind(data.frame(time = tm[keep], value = as.numeric(x)[keep], series = "observed"),
               data.frame(time = tm[keep], value = fv[keep], series = "one-step fitted"))
    d$series <- factor(d$series, levels = c("observed", "one-step fitted"))
    d$seg <- paste(d$series, ds_segments(tm[keep]))
    return(ggplot2::ggplot(d, ggplot2::aes(x = .data$time, y = .data$value, colour = .data$series, linewidth = .data$series,
                                           group = .data$seg)) +
             ggplot2::geom_line(na.rm = TRUE) +
             ggplot2::scale_colour_manual(values = c("observed" = "grey55", "one-step fitted" = ds_navy), name = NULL) +
             ggplot2::scale_linewidth_manual(values = c("observed" = 0.9, "one-step fitted" = 0.45), name = NULL) +
             ggplot2::labs(title = paste("Fitted values of", object$label), x = ds_xlab(tm), y = ds_units(x)) +
             theme_dsarima())
  }
  e <- residuals(object, type = "used")
  m <- length(e)
  z <- e / sqrt(object$sigma2)
  if (is.null(lag.max)) lag.max <- min(max(48L, 2L * max(c(per, 1L))), floor(m / 5))
  lv <- c("Standardised residuals", "Autocorrelation of the residuals", "Histogram and N(0, 1) density", "Normal Q-Q plot")
  pan <- function(i, k) factor(rep(lv[i], k), levels = lv)
  ac <- stats::acf(e, lag.max = lag.max, plot = FALSE)$acf[-1L]
  d1 <- data.frame(panel = pan(1, m), x = seq_len(m), y = z)
  d1h <- data.frame(panel = pan(1, 3), y = c(-3, 0, 3))
  d2 <- data.frame(panel = pan(2, length(ac)), x = seq_along(ac), y = ac)
  d2b <- data.frame(panel = pan(2, 2), y = c(-2, 2) / sqrt(m))
  d2v <- ds_season_lines(per, lag.max, panel = pan(2, 1))
  grid <- seq(min(-4, min(z)), max(4, max(z)), length.out = 200)
  br <- pretty(range(z), 40)
  cnt <- tabulate(findInterval(z, br, rightmost.closed = TRUE, all.inside = TRUE), nbins = length(br) - 1L)
  d3 <- data.frame(panel = pan(3, length(cnt)), xmin = br[-length(br)], xmax = br[-1L], y = cnt / (m * diff(br)))
  d3d <- data.frame(panel = pan(3, length(grid)), x = grid, y = stats::dnorm(grid))
  q <- stats::qnorm(stats::ppoints(m))
  d4 <- data.frame(panel = pan(4, m), x = q, y = sort(z))
  d4l <- data.frame(panel = pan(4, 2), x = range(q), y = range(q))
  p <- ggplot2::ggplot() +
    ggplot2::geom_hline(data = d1h, ggplot2::aes(yintercept = .data$y), colour = "grey65", linetype = c("dashed", "solid", "dashed")) +
    ggplot2::geom_line(data = d1, ggplot2::aes(x = .data$x, y = .data$y), colour = ds_navy, linewidth = 0.25)
  if (!is.null(d2v)) {
    p <- p + ggplot2::geom_vline(data = d2v, ggplot2::aes(xintercept = .data$x, colour = .data$period), linetype = "dotted") +
      ggplot2::scale_colour_manual(values = ds_period_cols, name = "Multiples of the period")
  }
  p +
    ggplot2::geom_hline(data = data.frame(panel = pan(2, 1), y = 0), ggplot2::aes(yintercept = .data$y), colour = "grey40", linewidth = 0.3) +
    ggplot2::geom_segment(data = d2, ggplot2::aes(x = .data$x, xend = .data$x, y = 0, yend = .data$y), colour = ds_navy, linewidth = 0.4) +
    ggplot2::geom_hline(data = d2b, ggplot2::aes(yintercept = .data$y), linetype = "dashed", colour = ds_orange) +
    ggplot2::geom_rect(data = d3, ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = 0, ymax = .data$y),
                       fill = "#A9BEE3", colour = "white", linewidth = 0.2) +
    ggplot2::geom_line(data = d3d, ggplot2::aes(x = .data$x, y = .data$y), colour = ds_orange, linewidth = 0.7) +
    ggplot2::geom_line(data = d4l, ggplot2::aes(x = .data$x, y = .data$y), colour = ds_orange, linewidth = 0.6) +
    ggplot2::geom_point(data = d4, ggplot2::aes(x = .data$x, y = .data$y), colour = ds_navy, size = 0.5, alpha = 0.7) +
    ggplot2::facet_wrap(~panel, scales = "free", ncol = 2) +
    ggplot2::labs(title = paste("Residual diagnostics of", object$label), x = NULL, y = NULL) +
    theme_dsarima()
}

ds_season_lines <- function(period, lag.max, panel = NULL) {
  if (!length(period)) return(NULL)
  rows <- lapply(seq_along(period), function(k) {
    mult <- seq_len(floor(lag.max / period[k])) * period[k]
    if (!length(mult)) return(NULL)
    data.frame(x = mult, period = paste0("s = ", period[k]))
  })
  d <- do.call(rbind, rows)
  if (is.null(d)) return(NULL)
  d$period <- factor(d$period, levels = paste0("s = ", period))
  if (!is.null(panel)) d$panel <- panel[1]
  d
}

#' @rdname dsarima-autoplot
#' @export
autoplot.ds_acf <- function(object, ...) {
  types <- c(if (!is.null(object$acf)) "ACF", if (!is.null(object$pacf)) "PACF")
  d <- do.call(rbind, lapply(types, function(tp) {
    v <- if (tp == "ACF") object$acf else object$pacf
    data.frame(type = tp, lag = seq_along(v), value = as.numeric(v))
  }))
  d$type <- factor(d$type, levels = types)
  sl <- ds_season_lines(object$period, object$lag.max)
  p <- ggplot2::ggplot(d)
  if (!is.null(sl)) {
    p <- p + ggplot2::geom_vline(data = sl, ggplot2::aes(xintercept = .data$x, colour = .data$period), linetype = "dotted") +
      ggplot2::scale_colour_manual(values = ds_period_cols, name = "Multiples of the period")
  }
  p <- p + ggplot2::geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
    ggplot2::geom_segment(ggplot2::aes(x = .data$lag, xend = .data$lag, y = 0, yend = .data$value), colour = ds_navy,
                          linewidth = if (object$lag.max > 300) 0.3 else 0.5)
  if (!isTRUE(object$theoretical) && !is.null(object$n)) {
    p <- p + ggplot2::geom_hline(yintercept = c(-2, 2) / sqrt(object$n), linetype = "dashed", colour = ds_orange)
  }
  p + ggplot2::facet_wrap(~type, ncol = 1, scales = "free_y") +
    ggplot2::labs(title = if (is.null(object$title)) "Autocorrelations" else object$title, x = "Lag", y = NULL) +
    theme_dsarima()
}

#' @rdname dsarima-autoplot
#' @export
autoplot.ds_identify <- function(object, ...) {
  autoplot(structure(list(acf = object$acf, pacf = object$pacf, n = object$n, period = object$period,
                          lag.max = length(object$acf), theoretical = FALSE,
                          title = paste("Working series of", object$series)), class = "ds_acf"))
}

#' @rdname dsarima-autoplot
#' @export
autoplot.ds_strength <- function(object, ...) {
  dc <- attr(object, "components")
  tm <- attr(object, "time")
  n <- length(dc$remainder)
  if (is.null(tm) || length(tm) != n) tm <- seq_len(n)
  data <- dc$trend + rowSums(dc$seasonal) + dc$remainder
  comp <- c(list(Data = data, Trend = dc$trend),
            stats::setNames(lapply(seq_along(dc$period), function(k) dc$seasonal[, k]), paste0("Seasonal ", dc$period)),
            list(Remainder = dc$remainder))
  sg <- ds_segments(tm)
  d <- do.call(rbind, lapply(names(comp), function(nm) data.frame(time = tm, value = comp[[nm]], component = nm, seg = sg)))
  d$component <- factor(d$component, levels = names(comp))
  sub <- paste0("Seasonal strength: ", paste0(object$period, ": ", formatC(object$strength, digits = 2, format = "f"), collapse = ", "))
  ggplot2::ggplot(d, ggplot2::aes(x = .data$time, y = .data$value, group = .data$seg)) +
    ggplot2::geom_line(colour = ds_navy, linewidth = 0.3) +
    ggplot2::facet_grid(component ~ ., scales = "free_y") +
    ggplot2::labs(title = "Multiple seasonal decomposition (MSTL)", subtitle = sub, x = ds_xlab(tm), y = NULL) +
    theme_dsarima() +
    ggplot2::theme(strip.text.y = ggplot2::element_text(angle = 0, hjust = 0))
}

#' @rdname dsarima-autoplot
#' @export
plot.dsarima <- function(x, ...) {
  print(autoplot(x, ...))
  invisible(x)
}

#' @rdname dsarima-autoplot
#' @export
plot.dsforecast <- function(x, ...) {
  print(autoplot(x, ...))
  invisible(x)
}
