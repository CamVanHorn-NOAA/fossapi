
<!-- README.md is generated from README.Rmd. Please edit that file -->

# fossapi: A Package for NOAA Fisheries R Users

<!-- badges: start -->

<!-- badges: end -->

The purpose of fossapi is to enable rapid access to publicly available
fisheries data and provide these directly to the R environment.
Utilizing an API connection, this package connects R to the [NOAA
Fisheries One-Stop Shop
(FOSS)](https://www.fisheries.noaa.gov/foss/f?p=215:200::::::), an
online repository of federally managed fisheries data. Specifically,
fossapi outputs commercial landings, processed products, and foreign
trade data from FOSS into the R environment as user-friendly data
frames.

## Installation

You can install the development version of fossapi from
[GitHub](https://github.com/CamVanHorn-NOAA/fossapi) with:

``` r
# install.packages("fossapi")
```

Use fossapi to download exports, imports, re-exports, commercial
landings, recreational landings, and processed products data from a wide
range of years. Foreign trade data is available from 1972 to 2025;
landings data is available from 1950 to 2025; and processed products
data is available from 1969 to 2024. Below are examples of how to call
fossapi functions to pull FOSS data into your R environment:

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

All data pull functions in fossapi output raw data frames with minimal
structural changes:

``` r
head(exports[, 1:4])
#>   YEAR MONTH HTS_NUMBER                          NAME
#> 1 2008    01 0303220000 SALMON ATLANTIC,DANUBE FROZEN
#> 2 2008    01 0303220000 SALMON ATLANTIC,DANUBE FROZEN
#> 3 2008    01 0303290000        SALMONIDAE NSPF FROZEN
#> 4 2008    01 0303290000        SALMONIDAE NSPF FROZEN
#> 5 2008    01 0303290000        SALMONIDAE NSPF FROZEN
#> 6 2008    01 0303290000        SALMONIDAE NSPF FROZEN
```

For more information on FOSS and its data, visit the [FOSS
webpage](https://www.fisheries.noaa.gov/foss/f?p=215:200::::::).
