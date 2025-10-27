library(shiny)
library(tidyverse)

# Cargamos los modelos generados en el notebook de modelado
modelo_h <- readRDS("../data/procesados/modelo_heating_load.rds")
modelo_c <- readRDS("../data/procesados/modelo_cooling_load.rds")

# Interfaz de usuario
ui <- fluidPage(
  titlePanel("Predicción de consumo energético en edificios"),
  
  sidebarLayout(
    sidebarPanel(
      sliderInput("wall", "Superficie de paredes (Wall Area):", min = 240, max = 400, value = 300),
      sliderInput("roof", "Superficie de techo (Roof Area):", min = 100, max = 220, value = 150),
      sliderInput("height", "Altura total (Overall Height):", min = 3.5, max = 7, value = 5.5, step = 0.01),
      sliderInput("compactness", "Compacidad relativa (Relative Compactness):", min = 0.5, max = 1.0, value = 0.75, step = 0.01),
      actionButton("predict", "Predecir Consumo Energético")
    ),
    
    mainPanel(
      h3("Resultados de la Predicción"),
      h4("Consumo de Calefacción (Heating Load):"),
      verbatimTextOutput("heating_load"),
      h4("Consumo de Refrigeración (Cooling Load):"),
      verbatimTextOutput("cooling_load")
    )
  )
)

server <- function(input, output) {
  observeEvent(input$predict, {
    new_data <- data.frame(
      Wall_Area = input$wall,
      Roof_Area = input$roof,
      Overall_Height = input$height,
      Relative_Compactness = input$compactness
    )
    
    heating_pred <- predict(modelo_h, newdata = new_data)
    cooling_pred <- predict(modelo_c, newdata = new_data)
    
    output$heating_load <- renderText({
      round(heating_pred, 2)
    })
    
    output$cooling_load <- renderText({
      round(cooling_pred, 2)
    })
  })
}



shinyApp(ui = ui, server = server)
