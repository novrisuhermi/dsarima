# A ggplot2 theme for dsarima plots

A minimal theme with the legend at the bottom and bold titles, used by
all plots of the package.

## Usage

``` r
theme_dsarima(base_size = 11)
```

## Arguments

- base_size:

  base font size.

## Value

A ggplot2 theme object.

## Examples

``` r
library(ggplot2)
ggplot(data.frame(t = 1:168, y = as.numeric(elec_vic)[1:168]), aes(t, y)) +
  geom_line() + theme_dsarima()
```
