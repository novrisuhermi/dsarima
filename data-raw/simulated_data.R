# Code that creates the simulated data set dssim (run from the package root
# after installing dsarima).
library(dsarima)

sim <- function(label, true, seed, ...) {
  y <- dsarima_sim(2016, period = c(24, 168), seed = seed, ...)
  attr(y, "model") <- label
  attr(y, "true") <- true
  y
}

dssim <- list(
  ar = sim("ARIMA(1,0,0)(1,0,0)[24](1,0,0)[168]",
           c(ar1 = 0.5, sar24_1 = 0.4, sar168_1 = 0.5, intercept = 50), 101,
           ar = 0.5, sar = list(0.4, 0.5), mean = 50),
  ma = sim("ARIMA(0,0,1)(0,0,1)[24](0,0,1)[168]",
           c(ma1 = 0.5, sma24_1 = 0.6, sma168_1 = 0.4, intercept = 50), 102,
           ma = 0.5, sma = list(0.6, 0.4), mean = 50),
  mixed = sim("ARIMA(1,0,0)(0,0,1)[24](1,0,0)[168]",
              c(ar1 = 0.6, sma24_1 = 0.5, sar168_1 = 0.4, intercept = 50), 103,
              ar = 0.6, sma = list(0.5, NULL), sar = list(NULL, 0.4), mean = 50),
  airline = sim("ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]",
                c(ma1 = -0.4, sma24_1 = -0.6, sma168_1 = -0.5), 104,
                ma = -0.4, sma = list(-0.6, -0.5), d = 1, D = c(1, 1)),
  seasonal_diff = sim("ARIMA(1,0,0)(0,1,1)[24](0,1,1)[168]",
                      c(ar1 = 0.5, sma24_1 = -0.5, sma168_1 = -0.6), 106,
                      ar = 0.5, sma = list(-0.5, -0.6), D = c(1, 1)),
  weekly_diff = sim("ARIMA(1,0,1)(1,0,0)[24](0,1,1)[168]",
                    c(ar1 = 0.6, ma1 = 0.3, sar24_1 = 0.5, sma168_1 = -0.6), 108,
                    ar = 0.6, ma = 0.3, sar = list(0.5, NULL), sma = list(NULL, -0.6), D = c(0, 1))
)
save(dssim, file = "data/dssim.rda", compress = "xz")
