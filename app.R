library(shiny)
library(dplyr)
library(ggplot2)
library(randomForest)

# Load models and data
rf_model <- readRDS("data/rf_model.rds")
log_model <- readRDS("data/log_model.rds")
data <- read.csv("data/marketing.csv") %>%
  mutate(
    source = factor(source),
    converted = factor(converted, levels = c(0,1))
  )

ui <- fluidPage(
  titlePanel("Conversion Predictor Dashboard"),
  sidebarLayout(
    sidebarPanel(
      selectInput("source", "Traffic Source", choices = levels(data$source)),
      numericInput("age", "Age", value = 30, min = 18, max = 100),
      numericInput("pages", "Pages Viewed", value = 5, min = 1, max = 20),
      numericInput("time", "Time on Site (minutes)", value = 60, min = 1, max = 300),
      actionButton("predict", "Predict Conversion"),
      br(), br(),
      downloadButton("download", "Download Filtered Data"),
      br(), br(),
      textOutput("warning")  # Warning message area
    ),
    mainPanel(
      h4("Predicted Probability of Conversion"),
      verbatimTextOutput("prediction"),
      br(),
      h4("Preview of Data"),
      tableOutput("preview"),
      br(),
      h4("Conversion Rate vs. Time on Site"),
      plotOutput("conversion_plot")
    )
  )
)

server <- function(input, output, session) {
  
  # Reactive user input with clamping and warning
  user_input <- reactive({
    age   <- as.numeric(input$age)
    pages <- as.numeric(input$pages)
    time  <- as.numeric(input$time)
    
    warnings <- c()
    
    if (age < 18) { age <- 18; warnings <- c(warnings, "Age was below minimum and set to 18.") }
    if (age > 100) { age <- 100; warnings <- c(warnings, "Age was above maximum and set to 100.") }
    
    if (pages < 1) { pages <- 1; warnings <- c(warnings, "Pages Viewed was below minimum and set to 1.") }
    if (pages > 20) { pages <- 20; warnings <- c(warnings, "Pages Viewed was above maximum and set to 20.") }
    
    if (time < 1) { time <- 1; warnings <- c(warnings, "Time on Site was below minimum and set to 1.") }
    if (time > 300) { time <- 300; warnings <- c(warnings, "Time on Site was above maximum and set to 300.") }
    
    output$warning <- renderText({
      if (length(warnings) > 0) {
        paste(warnings, collapse = "\n")
      } else {
        ""
      }
    })
    
    data.frame(
      source = factor(input$source, levels = levels(data$source)),
      age = age,
      pages_viewed = pages,
      time_on_site = time,
      converted = factor(0, levels = c(0,1))
    )
  })
  
  observeEvent(input$predict, {
    new_data <- isolate(user_input())
    
    log_prob <- predict(log_model, new_data, type = "response")
    rf_prob  <- predict(rf_model, new_data, type = "prob")[, 2]
    
    output$prediction <- renderText({
      paste0(
        "Logistic Regression: ", sprintf("%.2f", log_prob * 100), "% chance\n",
        "Random Forest: ", sprintf("%.2f", rf_prob * 100), "% chance"
      )
    })
    
    filtered <- data %>%
      mutate(
        log_prob = predict(log_model, data, type = "response"),
        rf_prob  = predict(rf_model, data, type = "prob")[, 2]
      ) %>%
      filter(
        source == input$source,
        age == new_data$age,
        pages_viewed == new_data$pages_viewed,
        time_on_site == new_data$time_on_site
      )
    
    output$preview <- renderTable(head(filtered, 10))
    
    output$download <- downloadHandler(
      filename = function() paste("filtered_data_", Sys.Date(), ".csv", sep = ""),
      content = function(file) write.csv(filtered, file, row.names = FALSE)
    )
  })
  
  output$conversion_plot <- renderPlot({
    data %>%
      group_by(time_on_site) %>%
      summarise(avg_conversion = mean(as.numeric(as.character(converted)))) %>%
      ggplot(aes(x = time_on_site, y = avg_conversion)) +
      geom_line(color = "#0072B2", linewidth = 1.2) +
      labs(
        title = "Conversion Probability vs. Time on Site",
        x = "Time on Site (minutes)",
        y = "Average Conversion Rate"
      ) +
      theme_minimal()
  })
}

shinyApp(ui = ui, server = server)