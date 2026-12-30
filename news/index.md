# Changelog

## dsarima (development version)

- DESCRIPTION: references written as authors (year) \<doi:…\> and
  authors (year, ISBN:…), and the acronyms ARIMA, AIC and SBC spelled
  out, as requested by CRAN.
- The compiled routines are registered with `R_forceSymbols()`, as the
  native routine registration check of R-devel asks.

## dsarima 0.1.0

CRAN release: 2026-12-29

- First release, published on CRAN on 29 December 2026.
- [`dsarima()`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md):
  double and multiple seasonal ARIMA(X) models by conditional least
  squares, with the residual recursion and its exact Jacobian in C++,
  Levenberg-Marquardt optimisation, zero or CSS conditioning, subset
  lags and regression with seasonal ARIMA errors.
- `summary(fit, style = "classic")`: a classic Box-Jenkins estimation
  report with t tests, Ljung-Box tests and normality tests.
- `summary(fit, style = "latex")`,
  [`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
  and [`toLatex()`](https://rdrr.io/r/utils/toLatex.html): booktabs
  tables of the estimates and of the diagnostic tests for manuscripts.
- `fit$equation` and
  [`ds_equation()`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md):
  the fitted model written out in full, with all factors and differences
  multiplied out, as one explicit equation whose coefficients carry
  their own signs (so it does not depend on the R or the Box-Jenkins
  sign convention of the factors).
  [`summary()`](https://rdrr.io/r/base/summary.html) prints it in both
  text layouts, and
  [`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
  writes it as a numbered LaTeX equation (`equation = TRUE`, needs
  amsmath).
- [`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md):
  complete diagnostic check (t tests of the coefficients, Ljung-Box
  tests at short and seasonal lags, Jarque-Bera, Shapiro-Wilk and
  Anderson-Darling normality tests) with decisions;
  [`normality_test()`](https://novrisuhermi.github.io/dsarima/reference/normality_test.md).
- [`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
  (alias of
  [`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)):
  seasonal differences chosen longest period first, exhaustive order
  search and unit-root refinement; it recovered the exact model in 117
  of 120 simulated series.
- ggplot2 graphics with
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and tidy summaries with
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html) and
  [`augment()`](https://generics.r-lib.org/reference/augment.html).
- Identification:
  [`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md),
  [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md),
  [`ds_acf_theory()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf_theory.md),
  [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md).
- Selection and checking:
  [`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md),
  [`overfit()`](https://novrisuhermi.github.io/dsarima/reference/overfit.md),
  [`lb_table()`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md).
- Forecasting with psi-weight intervals
  ([`predict()`](https://rdrr.io/r/stats/predict.html),
  [`forecast()`](https://generics.r-lib.org/reference/forecast.html)),
  and simulation
  ([`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md),
  [`simulate()`](https://rdrr.io/r/stats/simulate.html)).
- Data: `elec_taylor`, `elec_vic`, `calls_bank`, `ped_bourke`,
  `ped_southern_cross`, `m4_h410` and the simulated `dssim`.
