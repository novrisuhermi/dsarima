# Normality tests of the residuals

Jarque-Bera, Shapiro-Wilk and Anderson-Darling tests of the hypothesis
that the residuals of a fit (or any numeric vector) are normally
distributed.

## Usage

``` r
normality_test(x)
```

## Arguments

- x:

  a `"dsarima"` fit or a numeric vector.

## Value

A data frame with the test, its statistic, degrees of freedom (for
Jarque-Bera), p-value and a note (skewness and kurtosis for
Jarque-Bera).

## Details

The Jarque-Bera statistic is \\JB = n\\S^2/6 + (K-3)^2/24\\\\ with
skewness \\S\\ and kurtosis \\K\\, compared with a chi-squared
distribution on 2 degrees of freedom. The Shapiro-Wilk test uses
[`shapiro.test`](https://rdrr.io/r/stats/shapiro.test.html) and is
available for 3 to 5000 observations. The Anderson-Darling statistic
\\A^2\\ is computed with the estimated mean and standard deviation, and
its p-value uses the approximation of D'Agostino and Stephens (1986) for
the modified statistic \\A^2(1 + 0.75/n + 2.25/n^2)\\. With thousands of
residuals these tests reject for small departures from normality, so
they are best read together with the histogram and the Q-Q plot of
`autoplot(fit)`.

## References

D'Agostino, R. B. and Stephens, M. A. (1986). *Goodness-of-Fit
Techniques*. Marcel Dekker.

Jarque, C. M. and Bera, A. K. (1987). A test for normality of
observations and regression residuals. *International Statistical
Review*, 55(2), 163-172.
[doi:10.2307/1403192](https://doi.org/10.2307/1403192)

## Examples

``` r
fit <- dsarima(elec_vic, order = c(1, 1, 1),
               seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
normality_test(fit)
#>               test   statistic df      p.value                            note
#> 1      Jarque-Bera 311.6254934  2 2.144786e-68 skewness -0.055, kurtosis 5.022
#> 2     Shapiro-Wilk   0.9792201 NA 1.285897e-15                                
#> 3 Anderson-Darling   7.7787156 NA 5.709968e-19                                
normality_test(rnorm(500))
#>               test statistic df   p.value                            note
#> 1      Jarque-Bera 1.7420589  2 0.4185205 skewness -0.108, kurtosis 3.192
#> 2     Shapiro-Wilk 0.9961465 NA 0.2663779                                
#> 3 Anderson-Darling 0.4407474 NA 0.2893870                                
```
