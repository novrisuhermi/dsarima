# Automatic modelling with auto.dsarima

``` r

library(dsarima)
library(ggplot2)
```

[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
(also available as
[`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md))
identifies, estimates and selects a double seasonal ARIMA model without
manual intervention, in the spirit of `forecast::auto.arima()`. Because
one fit takes a few milliseconds, it can afford an exhaustive search
instead of a stepwise one.

## The procedure

1.  **Seasonal differences.** The strength F_k of each cycle is measured
    by a multiple seasonal decomposition, longest period first. A
    difference at period s_k is taken when F_k \> 0.64; the shorter
    cycle is then judged on the series already differenced at the longer
    period, because \nabla\_{s_2} contains \nabla\_{s_1} when s_1
    divides s_2.
2.  **Regular difference.** The Phillips–Perron test on the seasonally
    differenced series decides on \nabla.
3.  **Exhaustive search.** All combinations of p, q \in \\0, 1, 2\\ and
    P_k, Q_k \in \\0, 1\\ for each period, that is 3 \times 3 \times 2^4
    = 144 models for two periods, are fitted with the same residuals;
    the stationary and invertible model with the smallest SBC is kept.
4.  **Unit-root refinement.** If the chosen model has an autoregressive
    factor whose coefficients sum to 0.9 or more where no difference was
    taken, the difference is added and the search is repeated, as a
    Box–Jenkins analyst would do.

``` r

fit <- auto.dsarima(elec_vic, transform = "log", trace = TRUE)
#> Differences: d = 0, D = (0, 1)
#>                                model k       SBC n.insig         LB.p
#>  ARIMA(2,0,1)(1,0,1)[24](0,1,1)[168] 6 -11844.76       0 1.641314e-05
#>  ARIMA(2,0,2)(1,0,1)[24](0,1,1)[168] 7 -11837.98       2 1.431042e-05
#>  ARIMA(2,0,1)(1,0,1)[24](1,1,1)[168] 7 -11837.24       1 1.297664e-05
#> Differences: d = 1, D = (1, 1)
#>                                model k       SBC n.insig         LB.p
#>  ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 5 -11436.12       0 2.540457e-11
#>  ARIMA(2,1,0)(1,1,1)[24](0,1,1)[168] 5 -11433.14       0 2.556622e-12
#>  ARIMA(0,1,2)(1,1,1)[24](0,1,1)[168] 5 -11430.40       0 1.902922e-13
fit$differences
#>  d D1 D2 
#>  1  1  1
ds_check(fit)$verdict
#> all_significant     white_noise          normal 
#>            TRUE           FALSE           FALSE
```

## A simulation study

How often does the procedure find the model that generated the data? Six
double seasonal models with s_1 = 24 and s_2 = 168 were simulated with
[`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md),
20 series of 2016 hourly observations (twelve weeks) each, plus 24
further observations to evaluate forecasts:

| Model | True model | Coefficients |
|----|----|----|
| M1 | ARIMA(1,0,0)(1,0,0)\_{24}(1,0,0)\_{168} | \phi = 0.5, \Phi = 0.4, \Omega = 0.5, mean 50 |
| M2 | ARIMA(0,0,1)(0,0,1)\_{24}(0,0,1)\_{168} | \theta = 0.5, \Theta = 0.6, \Psi = 0.4, mean 50 |
| M3 | ARIMA(1,0,0)(0,0,1)\_{24}(1,0,0)\_{168} | \phi = 0.6, \Theta = 0.5, \Omega = 0.4, mean 50 |
| M4 | ARIMA(0,1,1)(0,1,1)\_{24}(0,1,1)\_{168} | \theta = -0.4, \Theta = -0.6, \Psi = -0.5 |
| M5 | ARIMA(1,0,0)(0,1,1)\_{24}(0,1,1)\_{168} | \phi = 0.5, \Theta = -0.5, \Psi = -0.6 |
| M6 | ARIMA(1,0,1)(1,0,0)\_{24}(0,1,1)\_{168} | \phi = 0.6, \theta = 0.3, \Phi = 0.5, \Psi = -0.6 |

For each series
[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
was run with its defaults, and the model with the true orders was also
fitted (the “oracle”). The results are stored with this article; the
code that produced them is at the end.

``` r

res <- readRDS("auto-study.rds")
rate <- function(v) sprintf("%d/%d", sum(v), length(v))
tab <- do.call(rbind, lapply(split(res, res$model), function(r) data.frame(
  model = r$model[1], exact = rate(r$exact), differences = rate(r$differences),
  `non-seasonal orders` = rate(r$nonseasonal), `seasonal orders` = rate(r$seasonal),
  `RMSE ratio (auto / oracle)` = round(mean(r$rmse_auto / r$rmse_true), 4),
  `seconds per series` = round(mean(r$seconds), 1), check.names = FALSE)))
tab
#>    model exact differences non-seasonal orders seasonal orders
#> M1    M1 19/20       20/20               20/20           19/20
#> M2    M2 19/20       20/20               19/20           20/20
#> M3    M3 20/20       20/20               20/20           20/20
#> M4    M4 20/20       20/20               20/20           20/20
#> M5    M5 20/20       20/20               20/20           20/20
#> M6    M6 19/20       20/20               19/20           20/20
#>    RMSE ratio (auto / oracle) seconds per series
#> M1                     1.0007                2.8
#> M2                     0.9998                2.7
#> M3                     1.0000                2.8
#> M4                     1.0000                6.9
#> M5                     1.0000                2.4
#> M6                     0.9998                2.2
c(exact = mean(res$exact), differences = mean(res$differences))
#>       exact differences 
#>       0.975       1.000
```

[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
recovered the **exact model in 117 of 120 series** and the **differences
in all of them**, including the double seasonal airline model M4 with
three differences. The 24-step forecasts of the selected models were as
accurate as those of the oracle (mean RMSE ratio 1).

``` r

d <- aggregate(cbind(exact, differences) ~ model, data = res, FUN = mean)
d <- rbind(data.frame(model = d$model, what = "exact model", rate = d$exact),
           data.frame(model = d$model, what = "differences", rate = d$differences))
ggplot(d, aes(model, rate, fill = what)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  scale_fill_manual(values = c("exact model" = "#233D80", "differences" = "#A9BEE3"), name = NULL) +
  labs(title = "Correct identification by auto.dsarima()", x = NULL, y = NULL) +
  theme_dsarima()
```

![](auto-dsarima_files/figure-html/plot-1.png)

The three misidentified series are close to the truth: one extra
seasonal or non-seasonal coefficient, or an AR(2) in place of an
ARMA(1,1):

``` r

res[!res$exact, c("model", "rep", "true", "chosen")]
#>     model rep      true    chosen
#> 20     M1  20 100100100 100100101
#> 40     M2  20 001001001 200001001
#> 109    M6   9 101100011 200100011
```

(The orders are written as p\\d\\q\\P_1 D_1 Q_1\\P_2 D_2 Q_2.)

## Reproducing the study

``` r

# Simulation study of auto_dsarima(): run with arguments <model names> <reps>
args <- commandArgs(trailingOnly = TRUE)
library(dsarima)
models <- list(
  M1 = list(order = c(1, 0, 0), seasonal = list(c(1, 0, 0), c(1, 0, 0)), args = list(ar = 0.5, sar = list(0.4, 0.5), mean = 50)),
  M2 = list(order = c(0, 0, 1), seasonal = list(c(0, 0, 1), c(0, 0, 1)), args = list(ma = 0.5, sma = list(0.6, 0.4), mean = 50)),
  M3 = list(order = c(1, 0, 0), seasonal = list(c(0, 0, 1), c(1, 0, 0)), args = list(ar = 0.6, sma = list(0.5, NULL), sar = list(NULL, 0.4), mean = 50)),
  M4 = list(order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)), args = list(ma = -0.4, sma = list(-0.6, -0.5), d = 1, D = c(1, 1))),
  M5 = list(order = c(1, 0, 0), seasonal = list(c(0, 1, 1), c(0, 1, 1)), args = list(ar = 0.5, sma = list(-0.5, -0.6), D = c(1, 1))),
  M6 = list(order = c(1, 0, 1), seasonal = list(c(1, 0, 0), c(0, 1, 1)), args = list(ar = 0.6, ma = 0.3, sar = list(0.5, NULL), sma = list(NULL, -0.6), D = c(0, 1))))
out_file <- "/home/claude/study/results.rds"
res <- if (file.exists(out_file)) readRDS(out_file) else NULL
reps <- as.integer(args[length(args)])
for (nm in args[-length(args)]) for (r in seq_len(reps)) {
  if (!is.null(res) && any(res$model == nm & res$rep == r)) next
  M <- models[[nm]]
  seed <- 10000 + 100 * match(nm, names(models)) + r
  yy <- do.call(dsarima_sim, c(list(n = 2016 + 24, period = c(24, 168), seed = seed), M$args))
  y <- stats::ts(as.numeric(yy)[1:2016], frequency = 24); attr(y, "periods") <- c(24L, 168L)
  test <- as.numeric(yy)[2017:2040]
  t0 <- proc.time()[["elapsed"]]
  fa <- auto_dsarima(y)
  el <- proc.time()[["elapsed"]] - t0
  sp <- fa$spec
  ch <- c(sp$order, unlist(sp$seasonal))
  tr <- c(M$order, unlist(M$seasonal))
  ft <- dsarima(y, order = M$order, seasonal = M$seasonal)
  rmse <- function(f) sqrt(mean((test - as.numeric(forecast(f, h = 24)$mean))^2))
  row <- data.frame(model = nm, rep = r, seed = seed, true = paste(tr, collapse = ""), chosen = paste(ch, collapse = ""),
                    label = fa$label, exact = all(ch == tr), differences = all(ch[c(2, 5, 8)] == tr[c(2, 5, 8)]),
                    nonseasonal = all(ch[c(1, 3)] == tr[c(1, 3)]), seasonal = all(ch[c(4, 6, 7, 9)] == tr[c(4, 6, 7, 9)]),
                    rmse_auto = rmse(fa), rmse_true = rmse(ft), seconds = el, stringsAsFactors = FALSE)
  res <- rbind(res, row)
  saveRDS(res, out_file)
}
tab <- aggregate(cbind(exact, differences, nonseasonal, seasonal) ~ model, data = res, FUN = mean)
print(tab); cat("runs:", nrow(res), " mean seconds:", round(mean(res$seconds), 2), "\n")
```
