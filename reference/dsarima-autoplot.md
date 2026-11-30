# Plot double seasonal ARIMA results with ggplot2

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
methods that return ggplot2 plots, which can be modified with the usual
ggplot2 functions, saved with
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html)
or combined with other plots;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the same
plots.

## Usage

``` r
# S3 method for class 'dsforecast'
autoplot(object, n.history = NULL, ...)

# S3 method for class 'dsarima'
autoplot(object, type = c("diagnostics", "fitted"),
  lag.max = NULL, n.history = NULL, ...)

# S3 method for class 'ds_acf'
autoplot(object, ...)

# S3 method for class 'ds_identify'
autoplot(object, ...)

# S3 method for class 'ds_strength'
autoplot(object, ...)

# S3 method for class 'dsarima'
plot(x, ...)

# S3 method for class 'dsforecast'
plot(x, ...)
```

## Arguments

- object, x:

  an object from
  [`dsarima()`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md),
  [`forecast()`](https://generics.r-lib.org/reference/forecast.html),
  [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md),
  [`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md)
  or
  [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md).

- n.history:

  number of past observations shown with a forecast or with
  `type = "fitted"`; by default two of the longest seasonal periods.

- ...:

  further arguments passed to
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  by the [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  methods.

- type:

  for a fit: `"diagnostics"` or `"fitted"`.

- lag.max:

  maximum lag of the residual ACF; by default twice the longest seasonal
  period (at least 48, at most a fifth of the residuals).

## Value

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
returns a `ggplot` object; the
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods draw it
and return their argument invisibly.

## Details

For a fit from
[`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md)
the plot shows the residual diagnostics (standardised residuals, their
autocorrelations with the multiples of the seasonal periods marked, a
histogram with the standard normal density and a normal Q-Q plot) or,
with `type = "fitted"`, the series with its one-step fitted values. For
a forecast it shows the recent history, the point forecasts and the
prediction intervals. Correlograms from
[`ds_acf`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md)
and
[`ds_identify`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md)
and the decomposition behind
[`seasonal_strength`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)
have methods as well. When the series carries its time stamps (attribute
`"time"`, as the data sets of the package do), the time axis is in dates
and times.

## Examples

``` r
fit <- dsarima(elec_vic, order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
autoplot(fit)

autoplot(fit, type = "fitted")

autoplot(forecast(fit, h = 48), n.history = 336)

autoplot(ds_acf(diff(diff(diff(log(elec_vic)), lag = 24), lag = 168),
                lag.max = 400, plot = FALSE))

autoplot(seasonal_strength(elec_vic, transform = "log"))
```
