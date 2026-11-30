test_that("ds_latex writes valid booktabs tables", {
  fit <- dsarima(elec_vic, order = c(1, 1, 1), seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
  tex <- ds_latex(fit)
  expect_s3_class(tex, "Latex")
  expect_equal(sum(grepl("\\\\begin\\{tabular\\}", tex)), 2L)
  expect_equal(sum(grepl("\\\\toprule", tex)), 2L)
  expect_true(any(grepl("elec\\_vic", tex, fixed = TRUE)))
  body <- tex[grepl("^    \\$\\\\(phi|theta|Phi|Theta)", tex)]
  expect_length(body, length(coef(fit)))
  # source columns line up
  amp <- lapply(strsplit(body, ""), function(ch) which(ch == "&"))
  expect_equal(length(unique(amp)), 1L)
  # braces balance once escaped braces are removed
  txt <- gsub("\\\\[{}]", "", paste(tex, collapse = "\n"))
  expect_equal(lengths(regmatches(txt, gregexpr("\\{", txt))), lengths(regmatches(txt, gregexpr("\\}", txt))))
  # sign convention of the moving average coefficients
  th <- tex[grepl("^    \\$\\\\theta_\\{1\\}\\$", tex)]
  expect_true(grepl(sprintf("$%.4f$", -coef(fit)[["ma1"]]), th, fixed = TRUE))
  thr <- ds_latex(fit, sign = "R", diagnostics = FALSE)
  expect_equal(sum(grepl("\\\\begin\\{tabular\\}", thr)), 1L)
  expect_true(any(grepl(sprintf("$%.4f$", coef(fit)[["ma1"]]), thr, fixed = TRUE)))
  f <- tempfile(fileext = ".tex")
  ds_latex(fit, file = f)
  expect_true(file.exists(f))
  expect_identical(unclass(toLatex(fit)), unclass(tex))
  expect_output(print(summary(fit, style = "latex")), "booktabs")
})
