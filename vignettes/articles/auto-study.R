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
