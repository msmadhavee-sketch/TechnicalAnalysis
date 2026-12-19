# BDA400 Assignment 01 — Technical Analysis

## Setup
1. Install Git, R, and RStudio Desktop on your computer.
2. Create a public or private GitHub repository named `TechnicalAnalysis`.
3. Place this `Assignment01` directory inside your local clone.
4. In RStudio, use **Session > Set Working Directory > Choose Directory** and select `Assignment01`.
5. Run `source("01_load_and_statistics.R")`, then `source("02_display_and_visualize.R")`.
6. Review console output, `stock_statistics.csv`, and the generated PNG charts.
7. Capture **your own** screenshots of installation, repository, package installation, console output, charts and GitHub upload; insert them in the Word report.
8. Commit and push files to GitHub; add your actual repository URL to the report.

Data: Yahoo Finance via quantmod; downloads require internet. Price statistics use adjusted closing prices in USD. 20-day simple moving average is based on trading sessions. Mode is NA when no unique repeated price exists. The requested date window is the past 365 calendar days; actual available trading days vary. Yahoo Finance may change availability or columns.

Commands for a local clone after creating the empty GitHub repository:
```
git clone https://github.com/YOUR_USERNAME/TechnicalAnalysis.git
cd TechnicalAnalysis
git add Assignment01
git commit -m "Complete BDA400 assignment 01"
git push origin main
```
Replace `YOUR_USERNAME` and verify the default branch name.
