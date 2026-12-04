
<!-- README.md is generated from README.Rmd. Please edit that file -->

# fossapi: A Package for NOAA Fisheries R Users

<!-- badges: start -->

<!-- badges: end -->

fossapi enables R users to download U.S. fisheries economic data from
the publicly available [NOAA Fisheries One-Stop Shop
(FOSS)](https://www.fisheries.noaa.gov/foss/f?p=215:200::::::) directly
to their R environment. As the name implies, fossapi functions connect
to FOSS via API and thus requires a stable internet connection. Data
available for download include foreign trade (exports, imports, and
re-exports), landings (commercial and recreational), and processed
products. For more information on data collection as well as further
data resources, visit the FOSS webpage link above.

## Installation

You can install the development version of fossapi from
[GitHub](https://github.com/CamVanHorn-NOAA/fossapi) with:

``` r
# remotes::install_github("CamVanHorn-NOAA/fossapi")
```

## Examples

``` r
library(fossapi)
# download foreign trade data
exports <- get_trade(year_start = 2008, year_end = 2012, exports = T)
imports <- get_trade(year_start = 2000, year_end = 2002, imports = T)

# download commercial landings data
com_landings <- get_landings(year_start = 1980, year_end = 1985,
                             collection = 'Commercial')

# download processed products data
products <- get_products(year_start = 2010, year_end = 2015)
```
