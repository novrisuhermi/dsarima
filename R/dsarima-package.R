#' dsarima: double and multiple seasonal ARIMA models
#'
#' Box-Jenkins modelling of series with nested seasonal cycles, such as
#' hourly data with a daily and a weekly cycle. The main functions are
#' \code{\link{ds_identify}}, \code{\link{seasonal_strength}} and
#' \code{\link{ds_acf}} for identification, \code{\link{dsarima}} for
#' conditional least squares estimation in compiled code (with a classic
#' report through \code{summary(fit, style = "classic")}), \code{\link{lb_table}} and
#' \code{\link{overfit}} for diagnostic checking, \code{\link{ds_grid}} and
#' \code{\link{auto_dsarima}} for order selection, \code{\link{forecast.dsarima}}
#' for forecasting and \code{\link{dsarima_sim}} for simulation.
#'
#' @keywords internal
#' @useDynLib dsarima, .registration = TRUE
#' @importFrom Rcpp sourceCpp
#' @importFrom stats coef fitted logLik nobs predict residuals simulate vcov
"_PACKAGE"

#' Half-hourly electricity demand in England and Wales
#'
#' Electricity demand in megawatts every half hour from Monday 5 June to
#' Sunday 27 August 2000: twelve weeks with a daily period of 48 and a weekly
#' period of 336 half-hours. This is the series analysed by Taylor (2003).
#'
#' @format A time series of length 4032 with frequency 48 (one unit is one
#'   day) and attributes \code{periods = c(48, 336)}, \code{time} (local
#'   clock times of the observations as POSIXct) and \code{units}.
#' @source National Grid, via the R package \pkg{forecast} (data set
#'   \code{taylor}, GPL-3).
#' @references Taylor, J. W. (2003). Short-term electricity demand forecasting
#'   using double seasonal exponential smoothing. \emph{Journal of the
#'   Operational Research Society}, 54(8), 799-805.
#'   \doi{10.1057/palgrave.jors.2601589}
#' @examples
#' seasonal_strength(elec_taylor)
"elec_taylor"

#' Hourly electricity demand in Victoria, Australia
#'
#' Mean electricity demand in megawatts in each hour from Monday 16 June 2014
#' 00:00 to Sunday 7 September 2014 23:00 (twelve weeks), with a daily period
#' of 24 and a weekly period of 168 hours. The half-hourly operational demand
#' was averaged to hours.
#'
#' @format A time series of length 2016 with frequency 24 and attributes
#'   \code{periods = c(24, 168)}, \code{time} (local clock times as POSIXct)
#'   and \code{units}.
#' @source Australian Energy Market Operator, via the R package
#'   \pkg{tsibbledata} (data set \code{vic_elec}, GPL-3).
#' @examples
#' ds_identify(log(elec_vic), d = 1, D = c(1, 1), plot = FALSE)
"elec_vic"

#' Call arrivals at a bank call centre
#'
#' Number of calls per half hour between 7:00 and 21:00 on weekdays at the
#' call centre of a large North American commercial bank, for the twelve
#' weeks from Monday 3 March 2003. The original five-minute counts were summed
#' to half-hours (the last five minutes of each day, 21:00 to 21:05, are
#' left out), giving a daily period of 28 and a weekly period of 140.
#'
#' @format A time series of length 1680 with frequency 28 and attributes
#'   \code{periods = c(28, 140)}, \code{time} (the start of each half hour as
#'   POSIXct) and \code{units}.
#' @source The R package \pkg{fpp2} (data set \code{calls}, GPL-3).
#' @references Weinberg, J., Brown, L. D. and Stroud, J. R. (2007). Bayesian
#'   forecasting of an inhomogeneous Poisson process with applications to call
#'   center data. \emph{Journal of the American Statistical Association},
#'   102(480), 1185-1198. \doi{10.1198/016214506000001455}
#' @examples
#' seasonal_strength(calls_bank, transform = "sqrt")
"calls_bank"

#' Hourly pedestrian counts in Melbourne
#'
#' Hourly counts of pedestrians at two sensors of the City of Melbourne from
#' Monday 15 June 2015 00:00 to Sunday 6 September 2015 23:00 (twelve weeks):
#' Bourke Street Mall (North) and Southern Cross Station. The Southern Cross
#' series is a commuter pattern with zero counts at night and on some
#' weekend hours, so a square-root transformation is natural.
#'
#' @format Two time series of length 2016 with frequency 24 and attributes
#'   \code{periods = c(24, 168)}, \code{time} (local clock times as POSIXct)
#'   and \code{units}.
#' @source City of Melbourne pedestrian counting system, via the R package
#'   \pkg{tsibble} (data set \code{pedestrian}, GPL-3).
#' @examples
#' seasonal_strength(ped_bourke, transform = "sqrt")
#' @name pedestrians
#' @aliases ped_bourke ped_southern_cross
NULL

#' @rdname pedestrians
"ped_bourke"

#' @rdname pedestrians
"ped_southern_cross"

#' Hourly series H410 of the M4 competition
#'
#' The training part of the hourly series H410 of the M4 forecasting
#' competition (40 days). The first observation is at hour 13 of the first
#' day, which is stored in the start of the time series.
#'
#' @format A time series of length 960 with frequency 24 and attribute
#'   \code{periods = c(24, 168)}.
#' @source M4 competition data, via the R package \pkg{timetk} (data set
#'   \code{m4_hourly}).
#' @references Makridakis, S., Spiliotis, E. and Assimakopoulos, V. (2020).
#'   The M4 Competition: 100,000 time series and 61 forecasting methods.
#'   \emph{International Journal of Forecasting}, 36(1), 54-74.
#'   \doi{10.1016/j.ijforecast.2019.04.014}
#' @examples
#' seasonal_strength(m4_h410, transform = "log")
"m4_h410"

#' Simulated double seasonal ARIMA series
#'
#' Six hourly series of twelve weeks (2016 observations) simulated with
#' \code{\link{dsarima_sim}} from known models with a daily period of 24 and a
#' weekly period of 168, for teaching and for checking estimators:
#' \describe{
#'   \item{ar}{ARIMA(1,0,0)(1,0,0)[24](1,0,0)[168], mean 50.}
#'   \item{ma}{ARIMA(0,0,1)(0,0,1)[24](0,0,1)[168], mean 50.}
#'   \item{mixed}{ARIMA(1,0,0)(0,0,1)[24](1,0,0)[168], mean 50.}
#'   \item{airline}{ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168], the double seasonal
#'     airline model.}
#'   \item{seasonal_diff}{ARIMA(1,0,0)(0,1,1)[24](0,1,1)[168].}
#'   \item{weekly_diff}{ARIMA(1,0,1)(1,0,0)[24](0,1,1)[168].}
#' }
#' Each element has an attribute \code{model} (the label) and \code{true}
#' (the coefficients, named as in \code{\link{dsarima}}); the code that
#' generated them is in the \code{data-raw} folder of the source package.
#'
#' @format A named list of six time series of length 2016 with frequency 24
#'   and attribute \code{periods = c(24, 168)}.
#' @examples
#' y <- dssim$airline
#' attr(y, "true")
#' fit <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
#' cbind(estimate = coef(fit), true = attr(y, "true"))
"dssim"
