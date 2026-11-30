fit_readme <- function() {
  dsarima(elec_vic, order = c(1, 1, 1), seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
}

# Residuals recomputed from the explicit equation, compared with those of the fit.
eq_residual_gap <- function(fit, xreg = NULL) {
  eq <- fit$equation
  N <- if (length(eq$xreg)) fit$z - drop(as.matrix(xreg) %*% eq$xreg) else fit$z
  a <- as.numeric(fit$residuals)
  maxpi <- if (nrow(eq$ar)) max(eq$ar$lag) else 0L
  maxma <- if (nrow(eq$ma)) max(eq$ma$lag) else 0L
  idx <- (max(maxpi, fit$n.cond + maxma) + 1L):length(N)
  rec <- vapply(idx, function(i) {
    N[i] - eq$constant - sum(eq$ar$coef * N[i - eq$ar$lag]) - sum(eq$ma$coef * a[i - eq$ma$lag])
  }, 0)
  max(abs(rec - a[idx]))
}

test_that("the explicit equation reproduces the fitted residuals", {
  expect_lt(eq_residual_gap(fit_readme()), 1e-10)
  expect_lt(eq_residual_gap(dsarima(dssim[[1]], order = c(1, 0, 0),
                                    seasonal = list(c(1, 0, 0), c(1, 0, 0)))), 1e-10)
  expect_lt(eq_residual_gap(dsarima(elec_vic, order = c(0, 1, 0), ar.lags = c(1, 2, 23),
                                    seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "sqrt")), 1e-10)
  expect_lt(eq_residual_gap(dsarima(elec_vic, order = c(1, 1, 1), seasonal = list(c(1, 1, 1), c(0, 1, 1)),
                                    transform = "log", conditioning = "css")), 1e-10)
  set.seed(1)
  x <- cbind(spike = as.numeric(seq_along(elec_vic) %in% c(500, 1203, 1777)),
             temp = sin(seq_along(elec_vic) / 7) + stats::rnorm(length(elec_vic), sd = 0.1))
  fx <- dsarima(elec_vic, order = c(1, 1, 0), seasonal = list(c(0, 1, 1), c(0, 0, 1)), xreg = x,
                include.mean = TRUE, transform = "log")
  expect_lt(eq_residual_gap(fx, x), 1e-10)
  expect_named(fx$equation$xreg, c("spike", "temp"))
})

test_that("the expanded coefficients are the products of the factors", {
  air <- dsarima(log(elec_vic), order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
  eq <- air$equation
  lags <- c(1L, 24L, 25L, 168L, 169L, 192L, 193L)
  expect_equal(eq$ar$lag, lags)
  expect_equal(eq$ar$coef, c(1, 1, -1, 1, -1, -1, 1))
  th <- unname(coef(air))
  expect_equal(eq$ma$lag, lags)
  expect_equal(eq$ma$coef, c(th[1], th[2], th[1] * th[2], th[3], th[1] * th[3], th[2] * th[3], prod(th)))
  expect_identical(eq$constant, 0)
  expect_true(is.na(eq$mean))
  ar <- dsarima(dssim[[1]], order = c(1, 0, 0), seasonal = list(c(1, 0, 0), c(1, 0, 0)))
  cf <- coef(ar)
  expect_equal(ar$equation$constant,
               unname(cf[["intercept"]] * (1 - cf[["ar1"]]) * (1 - cf[["sar24_1"]]) * (1 - cf[["sar168_1"]])))
})

test_that("the equation is printed, summarised and written as LaTeX", {
  fit <- fit_readme()
  expect_s3_class(fit$equation, "ds_equation")
  expect_identical(fit$equation, ds_equation(fit))
  expect_output(print(fit$equation), "Z[t] = 1.2674 Z[t-1] - 0.2674 Z[t-2]", fixed = TRUE)
  txt <- format(fit$equation, width = 60)
  expect_true(all(nchar(txt) <= 60))
  expect_true(any(grepl("+ Z[t-168]", txt, fixed = TRUE)))
  expect_output(print(summary(fit)), "Fitted model written out in full")
  expect_output(print(summary(fit, style = "classic")), "Fitted Model Written Out in Full")
  tex <- format(fit$equation, style = "latex", label = "eq:test")
  expect_true(any(grepl("\\label{eq:test}", tex, fixed = TRUE)))
  expect_equal(sum(grepl("\\begin{split}", tex, fixed = TRUE)), 1L)
  rows <- tex[grepl("&", tex, fixed = TRUE)]
  expect_true(all(endsWith(rows[-length(rows)], "\\\\")))
  expect_false(endsWith(rows[length(rows)], "\\\\"))
  expect_true(any(grepl("where $Z_t = \\log Y_t$", tex, fixed = TRUE)))
  # the equation does not depend on the sign convention of the tables
  bj <- ds_latex(fit)
  r <- ds_latex(fit, sign = "R")
  upto <- function(x) unclass(x)[seq_len(which(x == "\\end{equation}"))]
  expect_identical(upto(bj), upto(r))
  expect_true(any(grepl("\\label{eq:dsarima}", bj, fixed = TRUE)))
  expect_false(any(grepl("\\begin{equation}", ds_latex(fit, equation = FALSE), fixed = TRUE)))
  # a leading negative term keeps a unary minus after the alignment point
  set.seed(2)
  neg <- dsarima(-10 + stats::arima.sim(list(ar = 0.5), 300), order = c(1, 0, 0))
  first <- grep("={}&", format(neg$equation, style = "latex"), fixed = TRUE, value = TRUE)
  expect_match(first, "={}& {-", fixed = TRUE)
})
