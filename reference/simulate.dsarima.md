# Simulate from a fitted double seasonal ARIMA model

Simulate from a fitted double seasonal ARIMA model

## Usage

``` r
# S3 method for class 'dsarima'
simulate(object, nsim = 1, seed = NULL, ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- nsim:

  number of series.

- seed:

  optional seed.

- ...:

  unused.

## Value

A matrix with one simulated series of the original length per column, on
the original scale (transformed back if the model was fitted to log or
square-root data).

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
sims <- simulate(fit, nsim = 2, seed = 1)
dim(sims)
#> [1] 2016    2
```
