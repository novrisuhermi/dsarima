# Package index

## Estimation

Conditional least squares in compiled code and its reports, including
LaTeX tables.

- [`dsarima()`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md)
  : Fit a double (or multiple) seasonal ARIMA model by conditional least
  squares
- [`summary(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/summary.dsarima.md)
  : Summarise a fitted double seasonal ARIMA model
- [`ds_equation()`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)
  [`format(`*`<ds_equation>`*`)`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)
  [`print(`*`<ds_equation>`*`)`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)
  : The fitted model as an explicit equation
- [`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
  [`toLatex(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
  : LaTeX equation and tables of a fitted model
- [`residuals(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/residuals.dsarima.md)
  [`fitted(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/residuals.dsarima.md)
  : Residuals and fitted values of a double seasonal ARIMA fit

## Diagnostic checking

t tests of the coefficients, Ljung-Box tests, normality tests and
overfitting.

- [`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md)
  : Complete diagnostic check of a fitted model
- [`lb_table()`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md)
  : Ljung-Box tables at several lags
- [`normality_test()`](https://novrisuhermi.github.io/dsarima/reference/normality_test.md)
  : Normality tests of the residuals
- [`overfit()`](https://novrisuhermi.github.io/dsarima/reference/overfit.md)
  : Overfitting check

## Identification

Differencing, correlograms with the seasonal and satellite lags, and
seasonal strength.

- [`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md)
  : Identification report for the working series
- [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md)
  : Sample ACF and PACF with the seasonal lags marked
- [`ds_acf_theory()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf_theory.md)
  : Theoretical ACF and PACF of a double seasonal ARMA process
- [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)
  : Strength of each seasonal cycle

## Automatic modelling and model selection

- [`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
  [`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
  : Automatic double seasonal ARIMA modelling
- [`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md)
  : Grid of double seasonal ARIMA models

## Forecasting and simulation

- [`forecast(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/forecast.dsarima.md)
  : Forecasts with prediction intervals
- [`predict(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/predict.dsarima.md)
  : Predictions from a double seasonal ARIMA fit
- [`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md)
  : Simulate a double (or multiple) seasonal ARIMA process
- [`simulate(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/simulate.dsarima.md)
  : Simulate from a fitted double seasonal ARIMA model

## Graphics and tidy summaries

- [`autoplot(`*`<dsforecast>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`autoplot(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`autoplot(`*`<ds_acf>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`autoplot(`*`<ds_identify>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`autoplot(`*`<ds_strength>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`plot(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  [`plot(`*`<dsforecast>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md)
  : Plot double seasonal ARIMA results with ggplot2
- [`tidy(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-tidiers.md)
  [`glance(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-tidiers.md)
  [`augment(`*`<dsarima>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-tidiers.md)
  [`tidy(`*`<dsforecast>`*`)`](https://novrisuhermi.github.io/dsarima/reference/dsarima-tidiers.md)
  : Tidy summaries of double seasonal ARIMA fits and forecasts
- [`theme_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/theme_dsarima.md)
  : A ggplot2 theme for dsarima plots

## Data

- [`elec_taylor`](https://novrisuhermi.github.io/dsarima/reference/elec_taylor.md)
  : Half-hourly electricity demand in England and Wales
- [`elec_vic`](https://novrisuhermi.github.io/dsarima/reference/elec_vic.md)
  : Hourly electricity demand in Victoria, Australia
- [`calls_bank`](https://novrisuhermi.github.io/dsarima/reference/calls_bank.md)
  : Call arrivals at a bank call centre
- [`ped_bourke`](https://novrisuhermi.github.io/dsarima/reference/pedestrians.md)
  [`ped_southern_cross`](https://novrisuhermi.github.io/dsarima/reference/pedestrians.md)
  : Hourly pedestrian counts in Melbourne
- [`m4_h410`](https://novrisuhermi.github.io/dsarima/reference/m4_h410.md)
  : Hourly series H410 of the M4 competition
- [`dssim`](https://novrisuhermi.github.io/dsarima/reference/dssim.md) :
  Simulated double seasonal ARIMA series

## Re-exported

- [`reexports`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  [`autoplot`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  [`forecast`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  [`tidy`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  [`glance`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  [`augment`](https://novrisuhermi.github.io/dsarima/reference/reexports.md)
  : Objects exported from other packages
