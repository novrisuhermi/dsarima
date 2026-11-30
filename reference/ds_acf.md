# Sample ACF and PACF with the seasonal lags marked

Sample ACF and PACF with the seasonal lags marked

## Usage

``` r
ds_acf(x, lag.max = NULL, period = NULL, type = c("both", "acf", "pacf"),
  plot = TRUE, main = NULL)
```

## Arguments

- x:

  a numeric vector or time series (typically a differenced series or
  residuals).

- lag.max:

  maximum lag.

- period:

  seasonal periods whose multiples are marked by dotted lines.

- type:

  `"acf"`, `"pacf"` or `"both"`.

- plot:

  draw the plot (with ggplot2)?

- main:

  plot title.

## Value

An object of class `"ds_acf"`: a list with the sample autocorrelations
`acf` and partial autocorrelations `pacf` (lags 1 to `lag.max`),
returned invisibly when plotted. Its
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method draws the correlogram with ggplot2 and its print method lists the
values at the key lags.

## Examples

``` r
w <- diff(diff(diff(log(elec_vic)), lag = 24), lag = 168)
ds_acf(w, lag.max = 400, period = c(24, 168), type = "both")
```
