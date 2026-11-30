# Renders the README example of summary(fit, style = "latex"), the fitted
# equation and the two tables, as it looks in a compiled document:
# man/figures/README-latex.svg. Run from the package root. Needs pdflatex
# (with the amsmath, booktabs, standalone and varwidth packages) and
# pdftocairo (poppler).
library(dsarima)

fit <- auto.dsarima(elec_vic, transform = "log")
dir <- tempfile("readme-latex")
dir.create(dir)
ds_latex(fit, file = file.path(dir, "tables.tex"))

# The equation comes first. The tables are floats; set them in place, one
# below the other, on a text width of 345pt (that of the article class), so
# that the equation and the captions break as in a paper. The negative space
# takes out the empty line that a display opening a paragraph leaves above it.
writeLines(c(
  "\\documentclass[varwidth=345pt, border=14pt]{standalone}",
  "\\usepackage{amsmath}",
  "\\usepackage{booktabs}",
  "\\makeatletter",
  "\\renewenvironment{table}[1][]{\\par\\bigskip\\def\\@captype{table}\\centering}{\\par}",
  "\\makeatother",
  "\\begin{document}",
  "\\vspace*{-\\baselineskip}",
  "\\input{tables.tex}",
  "\\end{document}"), file.path(dir, "doc.tex"))
owd <- setwd(dir)
tools::texi2pdf("doc.tex", clean = TRUE)
system2("pdftocairo", c("-svg", "doc.pdf", "doc.svg"))
setwd(owd)

# A white page with a thin frame, so the image reads as a page in both the
# light and the dark theme of the website.
svg <- readLines(file.path(dir, "doc.svg"))
i <- grep("<svg ", svg)[1]
vb <- as.numeric(strsplit(sub('.*viewBox="([^"]+)".*', "\\1", svg[i]), " ")[[1]])
frame <- sprintf('<rect x="0.5" y="0.5" width="%.2f" height="%.2f" fill="#ffffff" stroke="#d0d7de"/>',
                 vb[3] - 1, vb[4] - 1)
svg <- append(svg, frame, after = i)
# two decimals of a point are plenty for glyph outlines and cut the file by a quarter
svg <- gsub("([0-9]+\\.[0-9]{2})[0-9]+", "\\1", svg)
writeLines(svg, "man/figures/README-latex.svg")
