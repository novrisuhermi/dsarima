# Forecasts with prediction intervals

Forecasts from a fitted model on the original scale. For log- or
square-root-transformed fits the point forecasts are the
back-transformed forecasts (medians) and the interval limits are
back-transformed limits.

## Usage

``` r
# S3 method for class 'dsarima'
forecast(object, h = NULL, level = c(80, 95), xreg = NULL,
  ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- h:

  forecast horizon; by default the longest seasonal period.

- level:

  confidence levels in percent.

- xreg:

  future values of the regressors.

- ...:

  unused.

## Value

An object of class `"dsforecast"`: a list with `mean`, `lower`, `upper`
(matrices with one column per level), `se` (on the transformed scale),
`level`, the series `x` and the `model`.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
fc <- forecast(fit, h = 48)
fc
#> Forecasts from ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] 
#> 
#>  Step Forecast Std Error   Lo 80   Hi 80   Lo 95   Hi 95
#>     1  8.32098 0.0105799 8.30742 8.33454 8.30025 8.34172
#>     2  8.24103 0.0193701 8.21621 8.26585 8.20307 8.27900
#>     3  8.16791 0.0252679 8.13553 8.20030 8.11839 8.21744
#>     4  8.13293 0.0300289 8.09445 8.17142 8.07408 8.19179
#>     5  8.14729 0.0341322 8.10355 8.19103 8.08039 8.21419
#>     6  8.22826 0.0377925 8.17982 8.27669 8.15419 8.30233
#>     7  8.41475 0.0411283 8.36205 8.46746 8.33414 8.49536
#>     8  8.54569 0.0442132 8.48903 8.60236 8.45904 8.63235
#>     9  8.58655 0.0470964 8.52619 8.64690 8.49424 8.67885
#>    10  8.56408 0.0498131 8.50024 8.62792 8.46645 8.66171
#>    11  8.52731 0.0523890 8.46017 8.59445 8.42463 8.62999
#>    12  8.50406 0.0548441 8.43377 8.57434 8.39657 8.61155
#>    13  8.48311 0.0571939 8.40981 8.55640 8.37101 8.59521
#>    14  8.47384 0.0594509 8.39765 8.55003 8.35732 8.59036
#>    15  8.46452 0.0616253 8.38554 8.54349 8.34373 8.58530
#>    16  8.46180 0.0637255 8.38013 8.54346 8.33690 8.58670
#>    17  8.49483 0.0657587 8.41055 8.57910 8.36594 8.62371
#>    18  8.55147 0.0677309 8.46467 8.63827 8.41872 8.68422
#>    19  8.62680 0.0696473 8.53754 8.71605 8.49029 8.76330
#>    20  8.60972 0.0715123 8.51807 8.70137 8.46956 8.74988
#> ... 28 more rows
autoplot(fc, n.history = 336)
```
