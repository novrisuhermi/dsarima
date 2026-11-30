# Simulated double seasonal ARIMA series

Six hourly series of twelve weeks (2016 observations) simulated with
[`dsarima_sim`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md)
from known models with a daily period of 24 and a weekly period of 168,
for teaching and for checking estimators:

- ar:

  ARIMA(1,0,0)(1,0,0)\[24\](1,0,0)\[168\], mean 50.

- ma:

  ARIMA(0,0,1)(0,0,1)\[24\](0,0,1)\[168\], mean 50.

- mixed:

  ARIMA(1,0,0)(0,0,1)\[24\](1,0,0)\[168\], mean 50.

- airline:

  ARIMA(0,1,1)(0,1,1)\[24\](0,1,1)\[168\], the double seasonal airline
  model.

- seasonal_diff:

  ARIMA(1,0,0)(0,1,1)\[24\](0,1,1)\[168\].

- weekly_diff:

  ARIMA(1,0,1)(1,0,0)\[24\](0,1,1)\[168\].

Each element has an attribute `model` (the label) and `true` (the
coefficients, named as in
[`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md));
the code that generated them is in the `data-raw` folder of the source
package.

## Usage

``` r
dssim
```

## Format

A named list of six time series of length 2016 with frequency 24 and
attribute `periods = c(24, 168)`.

## Examples

``` r
y <- dssim$airline
attr(y, "true")
#>      ma1  sma24_1 sma168_1 
#>     -0.4     -0.6     -0.5 
fit <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
cbind(estimate = coef(fit), true = attr(y, "true"))
#>            estimate true
#> ma1      -0.4204054 -0.4
#> sma24_1  -0.5805642 -0.6
#> sma168_1 -0.5012259 -0.5
```
