# Validation

``` r

library(dsarima)
library(ggplot2)
```

## Agreement with stats::arima for one seasonal period

With `conditioning = "css"`, dsarima uses the conditioning of
`arima(method = "CSS")`, so the two must agree when there is one
seasonal period.

``` r

y <- log(AirPassengers)
a <- dsarima(y, order = c(0, 1, 1), seasonal = c(0, 1, 1), period = 12, conditioning = "css")
b <- arima(y, order = c(0, 1, 1), seasonal = list(order = c(0, 1, 1), period = 12), method = "CSS")
rbind(dsarima = coef(a), arima = coef(b))
#>                ma1    sma12_1
#> dsarima -0.3771624 -0.5723789
#> arima   -0.3771624 -0.5723791
pa <- predict(a, n.ahead = 12)
pb <- predict(b, n.ahead = 12)
max(abs(pa$se / sqrt(a$sigma2) - pb$se / sqrt(b$sigma2)))
#> [1] 1.558516e-06
```

## Recovery of known models

The simulated series in `dssim` come from known double seasonal models:

``` r

orders <- list(
  ar = list(c(1, 0, 0), list(c(1, 0, 0), c(1, 0, 0))),
  ma = list(c(0, 0, 1), list(c(0, 0, 1), c(0, 0, 1))),
  mixed = list(c(1, 0, 0), list(c(0, 0, 1), c(1, 0, 0))),
  airline = list(c(0, 1, 1), list(c(0, 1, 1), c(0, 1, 1))),
  seasonal_diff = list(c(1, 0, 0), list(c(0, 1, 1), c(0, 1, 1))),
  weekly_diff = list(c(1, 0, 1), list(c(1, 0, 0), c(0, 1, 1))))
res <- do.call(rbind, lapply(names(orders), function(nm) {
  y <- dssim[[nm]]
  f <- dsarima(y, order = orders[[nm]][[1]], seasonal = orders[[nm]][[2]])
  td <- tidy(f)
  td$true <- attr(y, "true")[td$term]
  cbind(series = nm, td[, c("term", "estimate", "std.error", "true")])
}))
res
#>           series      term   estimate  std.error true
#> 1             ar       ar1  0.4574472 0.01985798  0.5
#> 2             ar   sar24_1  0.3567994 0.02103101  0.4
#> 3             ar  sar168_1  0.4938509 0.02054492  0.5
#> 4             ar intercept 50.1391073 0.11061011 50.0
#> 5             ma       ma1  0.5097757 0.01919672  0.5
#> 6             ma   sma24_1  0.5802806 0.01840226  0.6
#> 7             ma  sma168_1  0.4195708 0.02144740  0.4
#> 8             ma intercept 50.0142345 0.07234052 50.0
#> 9          mixed       ar1  0.5655256 0.01839763  0.6
#> 10         mixed   sma24_1  0.5202714 0.01922007  0.5
#> 11         mixed  sar168_1  0.3977084 0.02144696  0.4
#> 12         mixed intercept 50.0350413 0.11628093 50.0
#> 13       airline       ma1 -0.4204054 0.02129673 -0.4
#> 14       airline   sma24_1 -0.5805642 0.01930427 -0.6
#> 15       airline  sma168_1 -0.5012259 0.02154323 -0.5
#> 16 seasonal_diff       ar1  0.5093947 0.02020027  0.5
#> 17 seasonal_diff   sma24_1 -0.4971585 0.02061276 -0.5
#> 18 seasonal_diff  sma168_1 -0.5410814 0.02118825 -0.6
#> 19   weekly_diff       ar1  0.6449799 0.02335213  0.6
#> 20   weekly_diff       ma1  0.2322214 0.02972605  0.3
#> 21   weekly_diff   sar24_1  0.5217437 0.02004653  0.5
#> 22   weekly_diff  sma168_1 -0.5555713 0.02043001 -0.6
```

## A small Monte Carlo study

Two hundred series from the double seasonal airline model with \theta =
-0.4, \Theta = -0.6 and \Psi = -0.5:

``` r

set.seed(2026)
est <- t(replicate(200, {
  y <- dsarima_sim(2016, period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5), d = 1, D = c(1, 1))
  coef(dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1))))
}))
true <- c(ma1 = -0.4, sma24_1 = -0.6, sma168_1 = -0.5)
data.frame(true = true, mean = colMeans(est), bias = colMeans(est) - true,
           sd = apply(est, 2, sd))
#>          true       mean          bias         sd
#> ma1      -0.4 -0.4001923 -0.0001923446 0.02116453
#> sma24_1  -0.6 -0.5860580  0.0139419651 0.01869101
#> sma168_1 -0.5 -0.4779029  0.0220970931 0.02203561
d <- data.frame(term = rep(colnames(est), each = nrow(est)), estimate = as.vector(est))
ggplot(d, aes(estimate)) +
  geom_histogram(bins = 30, fill = "#A9BEE3", colour = "white") +
  geom_vline(data = data.frame(term = names(true), value = true), aes(xintercept = value),
             colour = "#D95F02") +
  facet_wrap(~term, scales = "free_x") +
  labs(title = "Sampling distribution of the estimates", x = NULL, y = NULL) +
  theme_dsarima()
```

![](validation_files/figure-html/mc-1.png)

## Speed

``` r

y <- log(elec_taylor)
system.time(for (i in 1:20) dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1))))
#>    user  system elapsed 
#>   0.152   0.000   0.152
```
