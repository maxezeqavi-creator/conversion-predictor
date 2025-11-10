# Load required libraries
library(tidyverse)     # includes readr, dplyr, ggplot2, etc.
library(randomForest)  # for training the Random Forest model

# -------------------------------
# Load dataset and enforce factor types
# -------------------------------
df <- read_csv("data/marketing.csv") %>%   # read the marketing dataset
  mutate(
    source = factor(source),               # convert 'source' to a factor (categorical)
    converted = as.factor(converted)       # convert 'converted' to a factor (needed for RF)
  )

# -------------------------------
# Train logistic regression model
# -------------------------------
log_model <- glm(
  converted ~ source + age + pages_viewed + time_on_site, # predictors
  data = df,
  family = binomial                                       # logistic regression
)

# Predict probabilities using logistic regression
df$log_prob <- predict(log_model, type = "response")

# -------------------------------
# Train random forest model
# -------------------------------
rf_model <- randomForest(
  converted ~ source + age + pages_viewed + time_on_site, # predictors
  data = df,
  ntree = 100                                             # number of trees
)

# Predict probabilities using random forest
df$rf_prob <- predict(rf_model, type = "prob")[, 2]       # probability of class "1"

# -------------------------------
# Save models and enriched dataset
# -------------------------------
saveRDS(log_model, "data/log_model.rds")      # save logistic regression model
saveRDS(rf_model, "data/rf_model.rds")        # save random forest model
write_csv(df, "data/predicted_output.csv")    # save dataset with predictions