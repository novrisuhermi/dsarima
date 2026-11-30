# Theoretical ACF and PACF of a double seasonal ARMA process

Expands the multiplicative factors and computes the autocorrelations of
the stationary part with
[`ARMAacf`](https://rdrr.io/r/stats/ARMAacf.html). This shows the
"satellite" lags created by the products of the factors, for example
lags \\s_1 \pm 1\\, \\s_2 \pm 1\\ and \\s_2 \pm s_1\\.

## Usage

``` r
ds_acf_theory(object = NULL, period = NULL, ar = NULL, ma = NULL, sar = NULL,
  sma = NULL, lag.max = NULL, pacf = FALSE, plot = TRUE)
```

## Arguments

- object:

  optional `"dsarima"` fit whose estimated ARMA part is used.

- period:

  seasonal periods (ignored when `object` is given).

- ar, ma:

  non-seasonal AR and MA coefficients (R sign convention).

- sar, sma:

  lists with one vector of seasonal AR (MA) coefficients per period, for
  example `sma = list(-0.6, -0.5)`.

- lag.max:

  maximum lag.

- pacf:

  return partial autocorrelations instead?

- plot:

  draw the result?

## Value

The theoretical autocorrelations (or partial autocorrelations) at lags 1
to `lag.max`, invisibly when plotted.

## Examples

``` r
ds_acf_theory(period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5), lag.max = 200)
```
