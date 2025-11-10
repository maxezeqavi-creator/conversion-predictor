# Conversion Predictor Dashboard

A Shiny app that predicts the probability of user conversion using **Logistic Regression** and **Random Forest** models.  
Built for marketing analytics and portfolio demonstration.

## Features
- Interactive inputs: traffic source, age, pages viewed, time on site
- Predictions from two models side by side
- Preview of filtered data
- Download filtered data as CSV
- Conversion rate vs. time on site plot
- **Clamping + warnings**: extreme inputs are automatically reset to valid ranges with clear messages

## Example Runs
**Default run (Email, Age 30, Pages 5, Time 60):**
- Logistic Regression: 100%
- Random Forest: 63%

**Extreme low input (Facebook, Age 5, Pages 0, Time 0):**
- Clamped to Age 18, Pages 1, Time 1
- Warning: "Age was below minimum and set to 18. Pages Viewed was below minimum and set to 1. Time on Site was below minimum and set to 1."
- Predictions: Logistic Regression 0%, Random Forest 0%

**Extreme high input (Email, Age 999, Pages 500000000000, Time 9999):**
- Clamped to Age 100, Pages 20, Time 300
- Warning: "Age was above maximum and set to 100. Pages Viewed was above maximum and set to 20. Time on Site was above maximum and set to 300."
- Predictions: values based on corrected inputs

## Requirements
Install the following R packages:
shiny dplyr ggplot2 randomForest
## Run
```r
shiny::runApp("app.R")

## Installation
Install required packages:
```r
install.packages(c("shiny", "dplyr", "ggplot2", "randomForest"))