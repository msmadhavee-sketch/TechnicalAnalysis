# Run 01_load_and_statistics.R first, from Assignment01 directory.
if (!exists("stock_data") || !exists("statistics")) source("01_load_and_statistics.R")
display_stock_data <- function(data, n=6L) {
  for (symbol in names(data)) {
    cat("\n=====", symbol, "=====\n")
    print(utils::head(data[[symbol]],n), row.names=FALSE)
    cat("Rows:",nrow(data[[symbol]])," Date range:",
        as.character(min(data[[symbol]]$Date)),"to",
        as.character(max(data[[symbol]]$Date)),"\n")
    cat("Summary of adjusted close:\n")
    print(summary(data[[symbol]]$Adjusted))
  }
}
display_stock_data(stock_data)
print(statistics, row.names=FALSE)
for (symbol in names(stock_data)) {
  df <- stock_data[[symbol]]
  df$MA20 <- TTR::SMA(df$Adjusted,n=20)
  file <- paste0(symbol,"_price_chart.png")
  png(file,width=1100,height=650,res=130)
  plot(df$Date,df$Adjusted,type="l",col="navy",lwd=2,
       xlab="Date",ylab="Adjusted closing price (USD)",
       main=paste(symbol,"Adjusted Close and 20-Day SMA"))
  lines(df$Date,df$MA20,col="firebrick",lwd=2)
  legend("topleft",legend=c("Adjusted close","20-day SMA"),
         col=c("navy","firebrick"),lty=1,lwd=2,bty="n")
  dev.off()
  cat("Saved",file,"\n")
}
