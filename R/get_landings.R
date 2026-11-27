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
#' data <- get_landings(year_start = 2016, year_end = 2020, collection = 'Recreational')
get_landings <- function(year_start = NULL, year_end = NULL,
                         collection = 'Commercial') {
  # earliest year in FOSS is 1950 for landings
  if (any(unique(c(year_start, year_end)) < 1950)) {
    stop('year parameter(s) contain no data, please enter a more recent time frame')
  }

  if (!(str_to_title(collection) %in% c('Commercial', 'Recreational'))) {
    stop('collection parameter must be "Commercial" or "Recreational"')
  }

  # function for api connection
  landings_api <- function(year, collection) {
    collection <- str_to_title(collection)
    # split up the url call into different objects
    url <- 'https://apps-st.fisheries.noaa.gov/ods/foss/landings/'
    # in the filter call, must start with ?q={} to establish query language
    # any columns we wish to index by must be in quotations "" NOT ''
    filter <- paste0('?q={"year":', year,
                     ',"collection":"', collection, '"}')

    # get data from FOSS
    res <- GET(paste0(url, filter),
               # high limit so we don't lose data to a cutoff
               query = list(limit = 100000))

    df <- content(res, as = "text", encoding = "UTF-8")
    df <- fromJSON(df, flatten = TRUE)
    df$links <- NULL
    df <- df %>% data.frame()

    if (any(df$hasMore)) {
      partial_yr_pull <- df[which(df$hasMore == T), c(items.year)] %>%
        distinct() %>%
        pull()

      cat('Warning: Data from', partial_yr_pull, 'incomplete due download limit reached. Visit https://www.fisheries.noaa.gov/foss/f?p=215:200:::::: to download complete data.\n')
    }

    # our data is embedded in content of object, translate from JSON (default)
    # data <- fromJSON(rawToChar(res$content))

    # data stored in items field as a df
    output <- df %>%
      select(!c(items.tot_count, items.links, hasMore, limit, offset, count)) %>%
      rename(TSN = items.tsn,
             YEAR = items.year,
             NMFS_NAME = items.ts_afs_name,
             SCIENTIFIC_NAME = items.ts_scientific_name,
             NMFS_REGION = items.region_name,
             STATE = items.state_name,
             POUNDS = items.pounds,
             DOLLARS = items.dollars,
             SOURCE = items.source,
             COLLECTION = items.collection) %>%
      # fix error where POLLOCK, WALLEYE and SEA HARES have extra space in string
      mutate(NMFS_NAME = ifelse(NMFS_NAME == 'POLLOCK, WALLEYE ',
                                'POLLOCK, WALLEYE',
                                NMFS_NAME),
             NMFS_NAME = ifelse(NMFS_NAME == 'SEA HARES ',
                                'SEA HARES',
                                NMFS_NAME))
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
