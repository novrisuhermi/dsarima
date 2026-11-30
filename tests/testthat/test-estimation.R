test_that("CLS with R conditioning reproduces arima(method = 'CSS') with one seasonal period", {
  y <- log(AirPassengers)
  a <- dsarima(y, order = c(0, 1, 1), seasonal = c(0, 1, 1), period = 12, conditioning = "css")
  b <- stats::arima(y, order = c(0, 1, 1), seasonal = list(order = c(0, 1, 1), period = 12), method = "CSS")
  expect_equal(unname(coef(a)), unname(coef(b)), tolerance = 1e-5)
  a2 <- dsarima(y, order = c(1, 0, 0), seasonal = c(1, 0, 0), period = 12, conditioning = "css")
  b2 <- stats::arima(y, order = c(1, 0, 0), seasonal = list(order = c(1, 0, 0), period = 12), method = "CSS")
  expect_equal(unname(coef(a2)), unname(coef(b2)), tolerance = 2e-3)
  # the Levenberg-Marquardt solution is at least as good as optim's
  ssr_b <- sum(stats::residuals(b2)^2, na.rm = TRUE)
  expect_lte(a2$sse, ssr_b * (1 + 1e-8))
})

test_that("double seasonal airline model gives the reference estimates", {
  fit <- dsarima(log(elec_vic), order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
  expect_true(fit$converged)
  expect_equal(unname(coef(fit)), c(0.5336, -0.6848, -0.7362), tolerance = 1e-3)
  expect_equal(fit$n.used, 2016L - 193L)
  ft <- dsarima(log(elec_taylor), order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
  expect_equal(unname(coef(ft)), c(0.0282, -0.6100, -0.5824), tolerance = 2e-3)
})

test_that("the analytic Jacobian matches numerical derivatives", {
  set.seed(2)
  x <- rnorm(length(dssim$mixed))
  y <- dssim$mixed + x
  fit <- dsarima(y, order = c(1, 0, 1), seasonal = list(c(1, 0, 1), c(1, 0, 0)), xreg = cbind(x = x))
  th <- coef(fit) + 0.02
  ev <- dsarima:::cls_eval(fit, th)
  num <- sapply(seq_along(th), function(i) {
    h <- 1e-6
    tp <- th; tm <- th
    tp[i] <- tp[i] + h; tm[i] <- tm[i] - h
    (dsarima:::cls_eval(fit, tp, FALSE)$resid - dsarima:::cls_eval(fit, tm, FALSE)$resid) / (2 * h)
  })
  expect_lt(max(abs(ev$jacobian - num)), 1e-5)
})

test_that("both conditioning conventions agree for moving average models", {
  y <- log(elec_vic)
  a <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)), conditioning = "zero")
  b <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)), conditioning = "css")
  expect_equal(coef(a), coef(b), tolerance = 1e-6)
})

test_that("simulated models are recovered", {
  y <- dssim$airline
  fit <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
  expect_lt(max(abs(coef(fit) - attr(y, "true")[names(coef(fit))])), 0.06)
  y <- dssim$ar
  fit <- dsarima(y, order = c(1, 0, 0), seasonal = list(c(1, 0, 0), c(1, 0, 0)))
  expect_lt(max(abs(coef(fit)[1:3] - attr(y, "true")[1:3])), 0.06)
})

test_that("subset lags and regressors are estimated", {
  fs <- dsarima(log(elec_vic), order = c(0, 1, 0), seasonal = list(c(0, 1, 1), c(0, 1, 1)), ar.lags = c(1, 2, 24))
  expect_named(coef(fs), c("ar1", "ar2", "ar24", "sma24_1", "sma168_1"))
  set.seed(1)
  x <- rnorm(length(dssim$mixed))
  fm <- dsarima(dssim$mixed + 2 * x, order = c(1, 0, 0), seasonal = list(c(0, 0, 1), c(1, 0, 0)), xreg = cbind(x = x))
  expect_equal(unname(coef(fm)["x"]), 2, tolerance = 0.05)
})
