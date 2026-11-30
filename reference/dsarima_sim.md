# Simulate a double (or multiple) seasonal ARIMA process

Generates a series from \$\$\phi(B)\\\Phi(B^{s_1})\\\Omega(B^{s_2})\\W_t
= \theta(B)\\\Theta(B^{s_1})\\\Psi(B^{s_2})\\a_t\$\$ with \\W_t =
\nabla^{d}\nabla\_{s_1}^{D_1}\nabla\_{s_2}^{D_2} Y_t - \mu\\ (written
here for two periods) and Gaussian shocks \\a_t\\, discarding a burn-in
period so that the start-up values do not matter.

## Usage

``` r
dsarima_sim(n, period, ar = NULL, ma = NULL, sar = NULL, sma = NULL, d = 0L,
  D = NULL, mean = 0, sd = 1, n.burn = NULL, seed = NULL)
```

## Arguments

- n:

  length of the simulated series.

- period:

  seasonal periods, for example `c(24, 168)`.

- ar, ma:

  non-seasonal AR and MA coefficients (R sign convention, \\\phi(B) =
  1 - \phi_1 B - \dots\\ and \\\theta(B) = 1 + \theta_1 B + \dots\\).

- sar, sma:

  lists with one vector of seasonal AR (MA) coefficients per period; use
  `NULL` elements for periods without such terms.

- d:

  number of regular differences.

- D:

  seasonal differences, one per period.

- mean:

  mean \\\mu\\ of the stationary (differenced) series; for an
  undifferenced model this is the level of the series.

- sd:

  standard deviation of the shocks.

- n.burn:

  length of the burn-in period; by default ten times the longest period.

- seed:

  optional seed for the random number generator.

## Value

A time series of length `n` with frequency `period[1]` and attribute
`"periods"`.

## Examples

``` r
y <- dsarima_sim(2016, period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5),
                 d = 1, D = c(1, 1), seed = 1)
fit <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
coef(fit)
#>        ma1    sma24_1   sma168_1 
#> -0.3621210 -0.5811872 -0.4854729 
```
