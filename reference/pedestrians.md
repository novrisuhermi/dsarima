# Hourly pedestrian counts in Melbourne

Hourly counts of pedestrians at two sensors of the City of Melbourne
from Monday 15 June 2015 00:00 to Sunday 6 September 2015 23:00 (twelve
weeks): Bourke Street Mall (North) and Southern Cross Station. The
Southern Cross series is a commuter pattern with zero counts at night
and on some weekend hours, so a square-root transformation is natural.

## Usage

``` r
ped_bourke

ped_southern_cross
```

## Format

Two time series of length 2016 with frequency 24 and attributes
`periods = c(24, 168)`, `time` (local clock times as POSIXct) and
`units`.

## Source

City of Melbourne pedestrian counting system, via the R package tsibble
(data set `pedestrian`, GPL-3).

## Examples

``` r
seasonal_strength(ped_bourke, transform = "sqrt")
#>   period  strength D
#> 1     24 0.9957657 1
#> 2    168 0.9017680 1
```
