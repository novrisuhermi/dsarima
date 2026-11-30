# Ljung-Box tables at several lags

Portmanteau tests of the residuals of a fit (or of any series) at a set
of lags, as in the "Autocorrelation Check of Residuals" of the classic
report: for each lag \\L\\ the statistic \\Q(L) = m(m+2)\sum\_{j=1}^{L}
r_j^2/(m-j)\\ is compared with a chi-squared distribution on \\L\\ minus
the number of ARMA parameters degrees of freedom.

## Usage

``` r
lb_table(x, lags = seq(6, 48, by = 6), fitdf = NULL)
```

## Arguments

- x:

  a `"dsarima"` fit or a numeric vector.

- lags:

  the lags \\L\\; by default 6, 12, ..., 48. For hourly data it is
  useful to add the seasonal lags, for example `c(24, 48, 168)`.

- fitdf:

  number of fitted ARMA parameters subtracted from the degrees of
  freedom; for a fit, the number of AR and MA coefficients.

## Value

A data frame with columns `lag`, `statistic`, `df`, `p.value` and a list
column `acf` with the six autocorrelations ending at each lag.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
lb_table(fit, lags = c(6, 12, 24, 48, 168))
#>   lag statistic  df      p.value
#> 1   6  77.12174   3 1.271398e-16
#> 2  12 124.87430   9 1.339455e-22
#> 3  24 165.52949  21 1.875547e-24
#> 4  48 227.32155  45 3.517926e-26
#> 5 168 444.49542 165 1.672935e-27
#>                                                                                 acf
#> 1        0.06908524, 0.12717229, -0.02240507, -0.04796127, -0.06893735, -0.11693504
#> 2  -0.116526423, -0.087958908, -0.044850567, -0.051489162, 0.008391867, 0.002443152
#> 3     0.007051799, -0.001749280, 0.054593379, 0.008046790, 0.053975909, 0.088935003
#> 4 -0.023940596, -0.059260210, 0.009669236, -0.044464384, -0.064162318, -0.075209873
#> 5   0.039337322, 0.003308577, 0.057378566, -0.039982093, -0.004976030, -0.003297984
```
