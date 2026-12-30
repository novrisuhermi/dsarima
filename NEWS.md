# dsarima (development version)

* DESCRIPTION: references written as authors (year) <doi:...> and authors
  (year, ISBN:...), and the acronyms ARIMA, AIC and SBC spelled out, as
  requested by CRAN.
* The compiled routines are registered with `R_forceSymbols()`, as the
  native routine registration check of R-devel asks.

# dsarima 0.1.0

* First release, published on CRAN on 29 December 2026.
* `dsarima()`: double and multiple seasonal ARIMA(X) models by conditional
  least squares, with the residual recursion and its exact Jacobian in C++,
  Levenberg-Marquardt optimisation, zero or CSS conditioning, subset lags and
  regression with seasonal ARIMA errors.
* `summary(fit, style = "classic")`: a classic Box-Jenkins estimation report with
  t tests, Ljung-Box tests and normality tests.
* `summary(fit, style = "latex")`, `ds_latex()` and `toLatex()`: booktabs
  tables of the estimates and of the diagnostic tests for manuscripts.
* `fit$equation` and `ds_equation()`: the fitted model written out in full,
  with all factors and differences multiplied out, as one explicit equation
  whose coefficients carry their own signs (so it does not depend on the R or
  the Box-Jenkins sign convention of the factors). `summary()` prints it in
  both text layouts, and `ds_latex()` writes it as a numbered LaTeX equation
  (`equation = TRUE`, needs amsmath).
* `ds_check()`: complete diagnostic check (t tests of the coefficients,
  Ljung-Box tests at short and seasonal lags, Jarque-Bera, Shapiro-Wilk and
  Anderson-Darling normality tests) with decisions; `normality_test()`.
* `auto.dsarima()` (alias of `auto_dsarima()`): seasonal differences chosen
  longest period first, exhaustive order search and unit-root refinement; it
  recovered the exact model in 117 of 120 simulated series.
* ggplot2 graphics with `autoplot()` and tidy summaries with `tidy()`,
  `glance()` and `augment()`.
* Identification: `ds_identify()`, `ds_acf()`, `ds_acf_theory()`,
  `seasonal_strength()`.
* Selection and checking: `ds_grid()`, `overfit()`, `lb_table()`.
* Forecasting with psi-weight intervals (`predict()`, `forecast()`), and
  simulation (`dsarima_sim()`, `simulate()`).
* Data: `elec_taylor`, `elec_vic`, `calls_bank`, `ped_bourke`,
  `ped_southern_cross`, `m4_h410` and the simulated `dssim`.
