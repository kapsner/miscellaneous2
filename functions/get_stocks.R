get_stocks <- function(index, csv_path) {
  stopifnot(dir.exists(csv_path))

  if (index == "nasdaq") {
    url <- "https://stockanalysis.com/list/nasdaq-100-stocks"
  } else if (index == "dowjones") {
    url <- "https://stockanalysis.com/list/dow-jones-stocks"
  } else if (index == "snp500") {
    url <- "https://stockanalysis.com/list/sp-500-stocks"
  }
  url <- url |>
    URLencode()

  # https://stackoverflow.com/a/78338993
  UA <- httr::user_agent("Mozilla/5.0 Firefox")

  webpage <- httr::GET(url, UA) |>
    rvest::read_html() |>
    rvest::html_table()

  webpage <- data.table::as.data.table(webpage)

  webpage <- webpage[, .(Symbol)][order(Symbol)]
  colnames(webpage) <- "ric"

  if (index == "snp500") {
    webpage$ric <- gsub("BRK\\.B", "BRK-B", webpage$ric)
    webpage$ric <- gsub("BF\\.B", "BF-B", webpage$ric)
  }

  data.table::fwrite(
    x = webpage,
    file = file.path(csv_path, paste0("ric_", index, ".csv"))
  )
}

get_dax_stocks <- function(csv_path) {

  #url <- "https://finance.yahoo.com/quote/^GDAXI/components/?guccounter=2" |>
  url <- "https://de.finance.yahoo.com/quote/^GDAXI/components/" |>
  #url <- "https://de.finance.yahoo.com/quote/%5EGDAXI/components/" |>
    URLencode()
  url <- "https://en.wikipedia.org/wiki/DAX"

  # https://stackoverflow.com/a/78338993
  UA <- httr::user_agent(
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:133.0) Gecko/20100101 Firefox/133.0")


  response <- httr::GET(url, UA, httr::accept("text/html"), httr::timeout(30))
  webpage <- httr::content(response, as = "text", encoding = "UTF-8") |>
    rvest::read_html() |>
    rvest::html_table()

  webpage <- data.table::as.data.table(webpage[[5]])[,1]
  colnames(webpage) <- "ric"

  data.table::fwrite(
    x = webpage[order(ric)],
    file = file.path(csv_path, "ric_dax.csv")
  )
}
