# Call arrivals at a bank call centre

Number of calls per half hour between 7:00 and 21:00 on weekdays at the
call centre of a large North American commercial bank, for the twelve
weeks from Monday 3 March 2003. The original five-minute counts were
summed to half-hours (the last five minutes of each day, 21:00 to 21:05,
are left out), giving a daily period of 28 and a weekly period of 140.

## Usage

``` r
calls_bank
```

## Format

A time series of length 1680 with frequency 28 and attributes
`periods = c(28, 140)`, `time` (the start of each half hour as POSIXct)
and `units`.

## Source

The R package fpp2 (data set `calls`, GPL-3).

## References

Weinberg, J., Brown, L. D. and Stroud, J. R. (2007). Bayesian
forecasting of an inhomogeneous Poisson process with applications to
call center data. *Journal of the American Statistical Association*,
102(480), 1185-1198.
[doi:10.1198/016214506000001455](https://doi.org/10.1198/016214506000001455)

## Examples

``` r
seasonal_strength(calls_bank, transform = "sqrt")
#>   period  strength D
#> 1     28 0.9813503 1
#> 2    140 0.5310975 0
```
