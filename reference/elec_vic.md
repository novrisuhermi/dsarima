# Hourly electricity demand in Victoria, Australia

Mean electricity demand in megawatts in each hour from Monday 16 June
2014 00:00 to Sunday 7 September 2014 23:00 (twelve weeks), with a daily
period of 24 and a weekly period of 168 hours. The half-hourly
operational demand was averaged to hours.

## Usage

``` r
elec_vic
```

## Format

A time series of length 2016 with frequency 24 and attributes
`periods = c(24, 168)`, `time` (local clock times as POSIXct) and
`units`.

## Source

Australian Energy Market Operator, via the R package tsibbledata (data
set `vic_elec`, GPL-3).

## Examples

``` r
ds_identify(log(elec_vic), d = 1, D = c(1, 1), plot = FALSE)
#> 
#>                     Name of Variable = log(elec_vic)
#> 
#>         Period(s) of Differencing                        1,24,168
#>         Mean of Working Series                       -2.82577e-05
#>         Standard Deviation                              0.0176219
#>         Number of Observations                               1823
#>         Observation(s) eliminated by differencing             193
#> 
#>                     Autocorrelation Check for White Noise
#> 
#>     To       Chi-            Pr >   
#>    Lag     Square    DF     ChiSq   --------------------Autocorrelations--------------------
#>      6     645.74     6    <.0001     0.505   0.173   0.021  -0.083  -0.141  -0.203
#>     12     723.98    12    <.0001    -0.151  -0.095  -0.078  -0.066  -0.008  -0.020
#>     18     783.29    18    <.0001    -0.072  -0.070  -0.051  -0.012   0.057   0.127
#>     24    1153.42    24    <.0001     0.130   0.145   0.084  -0.002  -0.133  -0.371
#>     30    1299.95    30    <.0001    -0.202  -0.137  -0.126  -0.052  -0.008   0.034
#>     36    1325.46    36    <.0001     0.028   0.031   0.062   0.066   0.045   0.041
#>     42    1385.44    42    <.0001     0.096   0.120   0.077   0.045   0.022  -0.011
#>     48    1481.70    48    <.0001    -0.067  -0.117  -0.078  -0.074  -0.115  -0.091
```
