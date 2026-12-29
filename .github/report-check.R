# Turns the NOTEs, WARNINGs and ERRORs of R CMD check into GitHub annotations.
esc <- function(x) gsub("\n", "%0A", gsub("\r", "%0D", gsub("%", "%25", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
f <- c(Sys.glob("check/*.Rcheck/00check.log"), Sys.glob("*.Rcheck/00check.log"))
if (!length(f)) {
  cat("::notice::no 00check.log found\n")
} else {
  x <- readLines(f[1], warn = FALSE)
  st <- grep("^\\* ", x)
  n <- 0L
  for (i in seq_along(st)) {
    end <- if (i < length(st)) st[i + 1L] - 1L else length(x)
    b <- x[st[i]:end]
    if (grepl("\\.\\.\\..*(NOTE|WARNING|ERROR) *$", b[1])) {
      n <- n + 1L
      cat("::notice::", esc(paste(b[seq_len(min(length(b), 40L))], collapse = "\n")), "\n", sep = "")
    }
  }
  status <- grep("^Status:", x, value = TRUE)
  if (!length(status)) {
    cat("::notice::", esc(paste(c("end of 00check.log:", utils::tail(x, 12L)), collapse = "\n")), "\n", sep = "")
    if (file.exists("check-console.log")) {
      cat("::notice::", esc(paste(c("end of the console output:", utils::tail(readLines("check-console.log", warn = FALSE), 30L)), collapse = "\n")), "\n", sep = "")
    }
  }
  cat("::notice::", esc(paste0("R ", R.version$major, ".", R.version$minor, " ", R.version$status, " on ",
                               R.version$platform, " | ", if (length(status)) status else "no status line",
                               " | issues listed: ", n)), "\n", sep = "")
}
