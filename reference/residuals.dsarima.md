# Residuals and fitted values of a double seasonal ARIMA fit

Residuals and fitted values of a double seasonal ARIMA fit

## Usage

``` r
# S3 method for class 'dsarima'
residuals(object, type = c("full", "used"), ...)

# S3 method for class 'dsarima'
fitted(object, ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- type:

  `"full"` returns a series of the original length with `NA` for
  observations lost to differencing and conditioning; `"used"` returns
  only the \\m\\ residuals in the sum of squares.

- ...:

  unused.

## Value

A numeric vector or time series on the transformed scale.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
head(residuals(fit, type = "used"))
#> [1]  1.305159e-05 -1.626859e-02  2.442029e-02 -9.269250e-04  8.775089e-03
#> [6]  1.491598e-02
```
