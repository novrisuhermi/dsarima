# Strength of each seasonal cycle

Decomposes the series into a trend, one seasonal component per period
and a remainder by iterated STL (MSTL), and reports the seasonal
strength \\F_s = \max(0, 1 - Var(R_t)/Var(S\_{s,t} + R_t))\\ of each
cycle (Wang, Smith and Hyndman, 2006). A seasonal difference at period
\\s\\ is suggested when \\F_s \> 0.64\\, the rule used by
`forecast::nsdiffs()`.

## Usage

``` r
seasonal_strength(y, period = NULL, transform = c("none", "log", "sqrt"),
  threshold = 0.64)
```

## Arguments

- y:

  a numeric vector or time series.

- period:

  seasonal periods; see
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

- transform:

  `"none"`, `"log"` or `"sqrt"`.

- threshold:

  strength above which a seasonal difference is suggested.

## Value

A data frame (class `"ds_strength"`) with the period, the strength and
the suggested number of seasonal differences `D`; the decomposition is
attached as attribute `"components"` and is drawn by
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html).

## References

Bandara, K., Hyndman, R. J. and Bergmeir, C. (2025). MSTL: a
seasonal-trend decomposition algorithm for time series with multiple
seasonal patterns. *International Journal of Operational Research*,
52(1), 79-98.
[doi:10.1504/IJOR.2025.143957](https://doi.org/10.1504/IJOR.2025.143957)

Wang, X., Smith, K. A. and Hyndman, R. J. (2006). Characteristic-based
clustering for time series data. *Data Mining and Knowledge Discovery*,
13(3), 335-364.
[doi:10.1007/s10618-005-0039-x](https://doi.org/10.1007/s10618-005-0039-x)

## Examples

``` r
seasonal_strength(elec_vic, transform = "log")
#>   period  strength D
#> 1     24 0.9675969 1
#> 2    168 0.9111854 1
```
