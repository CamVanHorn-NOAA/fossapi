#' Title
#'
#' @param year_start The first or only year of a time range expressed as a numeric vector with one element.
#' @param year_end The last or only year of a time range expressed as a numeric vector with one element.
#'
#' @returns A data frame of processed products data.
#' @import dplyr, httr, jsonlite, stringr
#' @export
#'
#' @examples
#' # data <- get_products(year_start = 2012, year_end = 2015)
get_products <- function(year_start = NULL, year_end = NULL) {
  # earliest year in FOSS is 1969 for processed products
  if (any(unique(c(year_start, year_end)) < 1969)) {
    stop('year parameter(s) contain no data, please enter a more recent time frame')
  }

  # most recent year in FOSS is 2025 for landings
  if (any(unique(c(year_start, year_end)) > 2024)) {
    stop('year parameter(s) contain no data; constrict time frames between 1950 and 2024')
  }

  products_api <- function(year) {
    # split up the url call into different objects
    url <- 'https://apps-st.fisheries.noaa.gov/ods/foss/processed_products/'
    # in the filter call, must start with ?q={} to establish query language
    # any columns we wish to index by must be in quotations "" NOT ''
    filter <- list(year = year)

    # get data from FOSS
    res <- GET(url, query = list(q = toJSON(filter, auto_unbox = T),
                                 limit = 100000))
    if (res$status_code == 503) {
      stop('FOSS is temporarily unavailable via API. Try accessing in browser at https://www.fisheries.noaa.gov/foss/f?p=215:3:6169448813278:::::.', call. = F)
    }

    df <- content(res, as = "text", encoding = "UTF-8")
    df <- fromJSON(df, flatten = TRUE)
    df$links <- NULL
    df <- df %>% data.frame()

    if (any(df$hasMore)) {
      partial_yr_pull <- df[which(df$hasMore == T), 1] %>%
        distinct() %>%
        pull()

      cat('Warning: Data from', partial_yr_pull, 'incomplete due download limit reached. https://www.fisheries.noaa.gov/foss/f?p=215:3:5129207871273::::: to download complete data.\n')
    }

    output <- df %>%
      rename_with(toupper) %>%
      rename_with(~ str_remove(.x, 'ITEMS.'))

    return(output)
  }

  # set empty data frame
  df <- data.frame()
  if (!is.null(year_start) & !is.null(year_end)) {
    for (i in year_start:year_end) {
      data <- products_api(i)
      df <- bind_rows(df, data)
    }
  } else {
    # in case user sets both year_start and year_end as equal, or only inputs 1
    year <- unique(c(year_start, year_end))
    df <- products_api(year)
  }

  return(df)
}
