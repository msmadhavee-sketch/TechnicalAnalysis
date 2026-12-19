# BDA400 Assignment 01: import and statistics
# Run from the Assignment01 directory; requires internet for Yahoo Finance.
required <- c("quantmod", "TTR")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly=TRUE)]
if (length(missing)) install.packages(missing, repos="https://cloud.r-project.org")
suppressPackageStartupMessages(library(quantmod))
suppressPackageStartupMessages(library(TTR))

load_stock_data <- function(portfolio_file="portfolio.txt", from=Sys.Date()-365, to=Sys.Date()) {
  if (!file.exists(portfolio_file)) stop("Missing portfolio file: ", portfolio_file)
  symbols <- unique(trimws(readLines(portfolio_file, warn=FALSE)))
  symbols <- symbols[nzchar(symbols) & !grepl("^#",symbols)]
  if (!length(symbols)) stop("No stock symbols found")
  result <- list()
  for (symbol in symbols) {
    tryCatch({
      xt <- quantmod::getSymbols(symbol, src="yahoo", from=from, to=to,
                                 auto.assign=FALSE, warnings=FALSE)
      if (NROW(xt)==0) stop("No rows returned")
      df <- data.frame(Date=as.Date(zoo::index(xt)),
                       Open=as.numeric(quantmod::Op(xt)),
                       High=as.numeric(quantmod::Hi(xt)),
                       Low=as.numeric(quantmod::Lo(xt)),
                       Close=as.numeric(quantmod::Cl(xt)),
                       Volume=as.numeric(quantmod::Vo(xt)),
                       Adjusted=as.numeric(quantmod::Ad(xt)))
      result[[symbol]] <- df
    }, error=function(e) warning(sprintf("%s: %s",symbol,conditionMessage(e))))
  }
  if (!length(result)) stop("No stock data could be downloaded")
  result
}

# For continuous prices, exact modes often do not exist; ties return NA.
price_mode <- function(x) {
  x <- x[is.finite(x)]
  if (!length(x)) return(NA_real_)
  freq <- table(x); if (max(freq)==1L) return(NA_real_)
  modes <- as.numeric(names(freq)[freq==max(freq)])
  if (length(modes)!=1L) return(NA_real_)
  modes
}

calculate_statistics <- function(stock_df, symbol="Unknown", ma_window=20L) {
  if (!is.data.frame(stock_df) || !"Adjusted" %in% names(stock_df))
    stop("Expected data frame with Adjusted column")
  if (length(ma_window)!=1 || is.na(ma_window) || ma_window<1 || ma_window!=as.integer(ma_window))
    stop("ma_window must be a positive integer")
  x <- stock_df$Adjusted
  valid <- x[is.finite(x)]
  if (!length(valid)) stop("No valid adjusted closing prices")
  ma <- TTR::SMA(x, n=as.integer(ma_window))
  last_ma <- tail(ma[is.finite(ma)],1)
  data.frame(Symbol=symbol, Observations=length(valid),
             Mean=mean(valid), Median=median(valid), Mode=price_mode(valid),
             StdDev=if(length(valid)>1) sd(valid) else NA_real_,
             MovingAverage=if(length(last_ma)) as.numeric(last_ma) else NA_real_,
             MA_Window=ma_window)
}

stock_data <- load_stock_data()
statistics <- do.call(rbind, Map(function(df,s) calculate_statistics(df,s),
                                 stock_data,names(stock_data)))
print(statistics, row.names=FALSE)
write.csv(statistics,"stock_statistics.csv",row.names=FALSE)
