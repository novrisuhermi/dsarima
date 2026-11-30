fit_air <- function() dsarima(log(elec_vic), order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))

test_that("the classic report has its sections, names and signs", {
  fit <- fit_air()
  out <- capture.output(summary(fit, style = "classic"))
  expect_true(any(grepl("Conditional Least Squares Estimation", out)))
  expect_true(any(grepl("Autocorrelation Check of Residuals", out)))
  expect_true(any(grepl("Period\\(s\\) of Differencing +1,24,168", out)))
  tab <- dsarima:::classic_table(fit)
  expect_equal(tab$Parameter, c("MA1,1", "MA2,1", "MA3,1"))
  expect_equal(tab$Estimate, -unname(coef(fit)))
  expect_equal(tab$Lag, c(1L, 24L, 168L))
})

test_that("the information criteria follow their formulas", {
  fit <- fit_air()
  m <- fit$n.used; k <- length(coef(fit))
  ll2 <- m * (log(2 * pi * fit$sse / m) + 1)
  expect_equal(fit$criteria$aic, ll2 + 2 * k)
  expect_equal(fit$criteria$sbc, ll2 + log(m) * k)
  expect_equal(fit$sigma2, fit$sse / (m - k))
})

test_that("Ljung-Box tables agree with Box.test", {
  fit <- fit_air()
  lb <- lb_table(fit, lags = c(12, 24))
  e <- residuals(fit, type = "used")
  bt <- stats::Box.test(e, lag = 24, type = "Ljung-Box", fitdf = 3)
  expect_equal(lb$statistic[2], unname(bt$statistic))
  expect_equal(lb$p.value[2], bt$p.value)
})

test_that("summary, print and identification run", {
  fit <- fit_air()
  expect_output(print(fit), "ARIMA\\(0,1,1\\)\\(0,1,1\\)\\[24\\]\\(0,1,1\\)\\[168\\]")
  expect_output(print(summary(fit)), "Ljung-Box")
  idn <- ds_identify(log(elec_vic), d = 1, D = c(1, 1), plot = FALSE)
  expect_s3_class(idn, "ds_identify")
  expect_equal(idn$n, 1823L)
  expect_output(print(idn), "Autocorrelation Check for White Noise")
})

test_that("the classic report is tidy plain text", {
  set.seed(1)
  x <- rnorm(length(dssim$mixed))
  fits <- list(fit_air(),
               dsarima(1e6 * (dssim$mixed + 2 * x), order = c(1, 0, 0), seasonal = list(c(0, 0, 1), c(1, 0, 0)),
                       xreg = cbind(temperature = x)),
               dsarima(log(elec_vic), order = c(0, 1, 0), seasonal = list(c(0, 1, 1), c(0, 1, 1)),
                       ar.lags = c(1:8, 23, 25, 47, 49)),
               dsarima(log(elec_vic), order = c(0, 1, 0), seasonal = list(c(0, 1, 0), c(0, 1, 0))))
  for (f in fits) {
    out <- capture.output(print(summary(f, style = "classic")))
    expect_false(any(grepl(" $", out)))
    expect_lte(max(nchar(out)), 80L)
    lines <- dsarima:::classic_param_lines(dsarima:::classic_table(f))
    if (length(lines) > 2L) {
      w <- regexpr("Estimate", lines[2L]) + 7L
      dots <- regexpr(".", substr(lines[-(1:2)], 1L, w), fixed = TRUE)
      expect_equal(length(unique(dots)), 1L)
    }
  }
  out <- capture.output(print(ds_identify(log(elec_vic), d = 1, D = c(1, 1), plot = FALSE)))
  expect_false(any(grepl(" $", out)))
})
