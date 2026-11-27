#' Download FOSS Foreign Trade Data
#'
#' @param year_start The first or only year of a time range expressed as a numeric vector with one element.
#' @param year_end The last or only year of a time range expressed as a numeric vector with one element.
#' @param exports Logical. If TRUE, specifies Exports in the pull. Requires both imports and re_exports to be FALSE or NULL. Defaults to FALSE.
#' @param imports Logical. If TRUE, specifies Imports in the pull. Requires both exports and re_exports to be FALSE or NULL. Defaults to FALSE.
#' @param re_exports Logical. If TRUE, specifies Re-Exports in the pull. Requires both exports and imports to be FALSE or NULL. Defaults to NULL.
#'
#' @returns A data frame of foreign trade data.
#' @import dplyr, httr, jsonlite, stringr
#' @export
#'
#' @examples
#' data <- get_trade(year_start = 2016, year_end = 2020, imports = TRUE)
get_trade <- function(year_start = NULL, year_end = NULL,
                      exports = F, imports = F, re_exports = NULL) {
  # earliest year in FOSS for trade data is 1972
  if (any(unique(c(year_start, year_end)) < 1972)) {
    stop('year parameter(s) contain no data, please enter a more recent time frame')
  }

  # apply export or import argument
  if (exports == T & imports == F & is.null(re_exports)) {
    type <- 'EXP'
  } else if (exports == F & imports == T & is.null(re_exports)) {
    type <- 'IMP'
  } else if (exports == F & imports == F & re_exports == T) {
    type <- 'REX'
  } else if (exports == F & imports == F & is.null(re_exports)) {
    stop('Please set either the "exports" or "imports" or "re_exports" argument to be TRUE.')
  } else {
    stop('Specify only ONE of either the "exports" or "imports" or "re_exports" argument to be TRUE.')
  }

  # function for api connection
  trade_api <- function(year, type) {
    # the data is too large to download in a single call, so need to pull on a
    # month to month basis
    months <- c("01", "02", "03", "04", "05", "06",
                "07", "08", "09", "10", "11", "12")

    # create empty data frame for the loop
    df <- data.frame()
    # loop for months to download per month
    for (i in months) {
      # split up the url call into different objects
      url <- 'https://apps-st.fisheries.noaa.gov/ods/foss/trade_data/'
      # in the filter call, must start with ?q={} to establish query language
      # any columns we wish to index by must be in quotations "" NOT ''
      filter <- paste0('?q={"year":', year,',"source":"',
                       type, '","month":"', i, '"}')

      # get data from FOSS
      res <- GET(paste0(url, filter),
                 # high limit so we don't lose data to a cutoff
                 query = list(limit = 100000))

      pull <- content(res, as = "text", encoding = "UTF-8")
      pull <- fromJSON(pull, flatten = TRUE)
      pull$links <- NULL
      pull <- pull %>% data.frame()

      # our data is embedded in content of object, translate from JSON (default)
      # data <- fromJSON(rawToChar(res$content))

      df <- bind_rows(df, pull)
    }

    if (any(df$hasMore)) {
      partial_yr_pull <- df[which(df$hasMore == T), c(items.year)] %>%
        distinct() %>%
        pull()

      cat('Warning: Data from', partial_yr_pull, 'incomplete due download limit reached. Visit https://www.fisheries.noaa.gov/foss/f?p=215:200:::::: to download complete data.\n')
    }

    # data stored in items field as a df
    output <- df %>%
      select(!c(items.links, hasMore, limit, offset, count)) %>%
      # coerce names
      rename(YEAR = items.year,
             MONTH = items.month,
             HTS_NUMBER = items.hts_number,
             PRODUCT_NAME = items.name,
             FUS_GROUP_CODE_1 = items.fus_group_code1,
             FUS_GROUP_CODE_2 = items.fus_group_code2,
             FUS_GROUP_1 = items.fus_group1,
             FUS_GROUP_2 = items.fus_group2,
             COUNTRY_CODE = items.cntry_code,
             COUNTRY_NAME = items.cntry_name,
             CONTINENT = items.continent,
             FAO_COUNTRY_CODE = items.fao,
             US_CUSTOMS_DISTRICT_CODE = items.custom_district_code,
             US_CUSTOMS_DISTRICT = items.custom_district_name,
             EDIBLE_CODE = items.edible_code,
             SOURCE = items.source,
             VOLUME_KG = items.kilos,
             VALUE_USD = items.val,
             ASSOCIATION = items.association,
             RFMO = items.rfmo,
             NMFS_REGION_CODE = items.nmfs_region_code) %>%
      # clean data
      # remove leading zeroes in HTS to match other data sources
      mutate(# HTS_NUMBER = ifelse(str_sub(HTS_NUMBER, 1, 1) == '0',
        #                     str_sub(HTS_NUMBER, 2, -1),
        #                     HTS_NUMBER),
        # create a state column from customs district info
        STATE = substr(US_CUSTOMS_DISTRICT, nchar(US_CUSTOMS_DISTRICT) - 1,
                       nchar(US_CUSTOMS_DISTRICT)),
        # for Low value shipments and other non-cities, set state as NA
        STATE = ifelse(STATE %in% c('NT', 'DS'), NA, STATE),
        # remove state from customs district string
        US_CUSTOMS_DISTRICT = ifelse(is.na(STATE), US_CUSTOMS_DISTRICT,
                                     substr(US_CUSTOMS_DISTRICT, 0,
                                            nchar(US_CUSTOMS_DISTRICT) - 4)))

    return(output)
  }

  # set empty data frame
  df <- data.frame()
  if (!is.null(year_start) & !is.null(year_end)) {
    for (i in year_start:year_end) {
      data <- trade_api(i, type)
      df <- bind_rows(df, data)
    }
  } else {
    # in case user sets both year_start and year_end as equal, or only inputs 1
    year <- unique(c(year_start, year_end))
    df <- trade_api(year, type)
  }


  return(df)
}
