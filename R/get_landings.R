#' Download FOSS Landings Data
#'
#' @param year_start The first or only year of a time range expressed as a numeric vector with one element.
#' @param year_end The last or only year of a time range expressed as a numeric vector with one element.
#' @param collection The type of landings data to pull expressed as character vector. Accepts "Commercial" or "Recreational". Defaults to "Commercial".
#'
#' @returns A data frame of landings data.
#' @import dplyr, httr, jsonlite, stringr
#' @export
#'
#' @examples
#' # data <- get_landings(year_start = 2016, year_end = 2020, collection = 'Recreational')
get_landings <- function(year_start = NULL, year_end = NULL,
                         collection = 'Commercial') {
  # earliest year in FOSS is 1950 for landings
  if (any(unique(c(year_start, year_end)) < 1950)) {
    stop('year parameter(s) contain no data; constrict time frames between 1950 and 2025')
  }

  # most recent year in FOSS is 2025 for landings
  if (any(unique(c(year_start, year_end)) > 2025)) {
    stop('year parameter(s) contain no data; constrict time frames between 1950 and 2025')
  }

  if (!(stringr::str_to_title(collection) %in% c('Commercial', 'Recreational'))) {
    stop('collection parameter must be "Commercial" or "Recreational"')
  }

  # function for api connection
  landings_api <- function(year, collection) {
    collection <- stringr::str_to_title(collection)
    # split up the url call into different objects
    url <- 'https://apps-st.fisheries.noaa.gov/ods/foss/landings/'
    # in the filter call, must start with ?q={} to establish query language
    # any columns we wish to index by must be in quotations "" NOT ''
    filter <- paste0('?q={"year":', year,
                     ',"collection":"', collection, '"}')

    # get data from FOSS
    res <- httr::GET(paste0(url, filter),
               # high limit so we don't lose data to a cutoff
               query = list(limit = 100000))
    # for when FOSS is unavailable
    if (res$status_code == 503) {
      stop('FOSS is temporarily unavailable via API. Try accessing in browser at https://www.fisheries.noaa.gov/foss/f?p=215:200::::::.', call. = F)
    }

    df <- httr::content(res, as = "text", encoding = "UTF-8")
    df <- jsonlite::fromJSON(df, flatten = TRUE)
    df$links <- NULL
    df <- df %>% data.frame()

    if (any(df$hasMore)) {
      partial_yr_pull <- df[which(df$hasMore == T), 6] %>%
        distinct() %>%
        pull()

      cat('Warning: Data from', partial_yr_pull, 'incomplete due to download limit reached. Visit https://www.fisheries.noaa.gov/foss/f?p=215:200:::::: to download complete data.\n')
    }

    # our data is embedded in content of object, translate from JSON (default)
    # data <- fromJSON(rawToChar(res$content))

    # data stored in items field as a df
    output <- df %>%
      rename_with(toupper) %>%
      rename_with(~ str_remove(.x, 'ITEMS.'))

    return(output)
  }

  # set empty data frame
  df <- data.frame()
  if (!is.null(year_start) & !is.null(year_end)) {
    for (i in year_start:year_end) {
      data <- landings_api(i, collection)
      df <- bind_rows(df, data)
    }
  } else {
    # in case user sets both year_start and year_end as equal, or only inputs 1
    year <- unique(c(year_start, year_end))
    df <- landings_api(year, collection)
  }

  return(df)
}
