# Half-hourly electricity demand in England and Wales

Electricity demand in megawatts every half hour from Monday 5 June to
Sunday 27 August 2000: twelve weeks with a daily period of 48 and a
weekly period of 336 half-hours. This is the series analysed by Taylor
(2003).

## Usage

``` r
elec_taylor
```

## Format

A time series of length 4032 with frequency 48 (one unit is one day) and
attributes `periods = c(48, 336)`, `time` (local clock times of the
observations as POSIXct) and `units`.

## Source

National Grid, via the R package forecast (data set `taylor`, GPL-3).

## References

Taylor, J. W. (2003). Short-term electricity demand forecasting using
double seasonal exponential smoothing. *Journal of the Operational
Research Society*, 54(8), 799-805.
[doi:10.1057/palgrave.jors.2601589](https://doi.org/10.1057/palgrave.jors.2601589)

## Examples

``` r
seasonal_strength(elec_taylor)
#>   period  strength D
#> 1     48 0.9966408 1
#> 2    336 0.9898156 1
```
