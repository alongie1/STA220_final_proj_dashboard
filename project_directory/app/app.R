# app.R

library(shiny)
library(tidyverse)


# The Data ---------------------------------------------------------------------------------------
munic_clean <- read_csv(
  "data/munic_clean.csv",
  col_types = cols(
    .default = col_double(),
    county = col_character(),
    municipality = col_character(),
  )
)
munic_clean_plus <- munic_clean |>
  select(county, viol_crime_2018, viol_crime_2019, viol_crime_2020,
         pop_2018, pop_2019, pop_2020, pop_2021,
         area_2018, area_2019, area_2020, area_2021)|>
  mutate(
    avg_viol_crime = ifelse(is.na(viol_crime_2018+viol_crime_2019+viol_crime_2020), -1, (viol_crime_2018+viol_crime_2019+viol_crime_2020)/3),
    avg_pop_3 = ifelse(is.na(pop_2018+pop_2019+pop_2020), -1, (pop_2018+pop_2019+pop_2020)/3),
    avg_pop_4 = ifelse(is.na(pop_2018+pop_2019+pop_2020+pop_2021), -1, (pop_2018+pop_2019+pop_2020+pop_2021)/4),
    avg_area = (area_2018+area_2019+area_2020+area_2021)/4,
    pop_density_2018 = pop_2018/area_2018/1000,
    pop_density_2019 = pop_2019/area_2019/1000,
    pop_density_2020 = pop_2020/area_2020/1000,
    pop_density_2021 = pop_2021/area_2021/1000,
  )|>
  mutate(
    pop_density_avg = (pop_density_2018 + pop_density_2019 + pop_density_2020 + pop_density_2021)
  )

mean_viol_per_pop <- munic_clean_plus |>
  group_by(county) |> 
  summarise(viol_crime_per_pop = sum(ifelse(avg_viol_crime==-1, 0, avg_viol_crime)/sum((ifelse(avg_viol_crime==-1, 0, avg_pop_3)))))

mean_pop_density <- munic_clean_plus |>
  group_by(county) |> 
  summarise(pop_density = sum(ifelse(avg_pop_4==-1, 0, avg_pop_4))/sum((ifelse(avg_pop_4==-1, 0, avg_area))))

county_choices <- c(
  "Atlantic", 
  "Bergen", 
  "Burlington", 
  "Camden", 
  "Cape May", 
  "Cumberland", 
  "Essex", 
  "Gloucester", 
  "Hudson", 
  "Hunterton", 
  "Mercer", 
  "Middlesex", 
  "Monmouth", 
  "Morris", 
  "Ocean", 
  "Passaic", 
  "Salem", 
  "Somerset", 
  "Sussex", 
  "Union", 
  "Warren")

pick_colors <- c("TRUE" = "gold", "FALSE" = "grey70")
graph_viol <- mean_viol_per_pop |>
  pivot_longer(-county, names_to = "measure", values_to = "value")
graph_pop <- mean_pop_density |>
  pivot_longer(-county, names_to = "measure", values_to = "value")

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(

  titlePanel("Best County to Raise Kids"),
  p("For: New Parents With Jobs in or Around New Jersey"),
  p("The decision: Which County Best Suits the Way they Wish to Raise their Children"),

  selectInput(inputId = "pick", label = "Choose A County:", choices = county_choices),
  
  h3("Violent Crimes per 1000 Residents in Each County in Years 2018 to 2020"),
  plotOutput(outputId = "fig_1"),
  p("A longer bar means a larger violent crime rate per 1000 residents. The
    numbers on the bottom are the rates. The average over 3 years is shown since the values
    do not notably vary year to year."),
  p(strong(textOutput(outputId = "text_1", inline = TRUE))),
  
  h3("Population Density in Each County in Years 2018 to 2021"),
  plotOutput(outputId = "fig_2"),
  p("A longer bar means a larger population density. The 
    numbers on the bottom are the densities.The average over 4 years is shown since the values
    do not notably vary year to year."),
  p(strong(textOutput(outputId = "text_2", inline = TRUE))),

  h3("What this dashboard can not tell you"),
  p("Municipality level analysis."),
  p("Anything on topics of education, health, demographic, or traffic."),
  p("Data on years after 2021.")
  
  
  # The Figure -------------------------------------------------------------------------------------
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  output$fig_1 <- renderPlot({
    picked_viol <- mean_viol_per_pop|>
      filter(county==input$pick)
    ggplot(graph_viol, aes(x = value*1000, y = county, fill = county == input$pick) ) +
      geom_col() +
      geom_vline(xintercept = (sum(ifelse(munic_clean_plus$avg_viol_crime==-1, 0, munic_clean_plus$avg_viol_crime))/sum((ifelse(munic_clean_plus$avg_viol_crime==-1, 0, munic_clean_plus$avg_pop_3))))*1000, linetype = "dashed") +
      scale_fill_manual(values = pick_colors) +
      facet_wrap(~ measure, scales = "free_x") +
      labs(
        title = "Violent Crimes Per 1000 Residents",
        subtitle = "For each NJ county in the years 2018, 2019, and 2020",
        x = NULL,
        y = NULL,
        caption = "Data from New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu"
      ) +
      theme_minimal()
  })
  output$text_1 <- renderText({
    
    picked <- munic_clean_plus |>
      filter(county == input$pick)
    
    paste0(
      "In ", input$pick, " county, ", round(sum(ifelse(picked$avg_viol_crime==-1, 0, picked$avg_viol_crime)/sum((ifelse(picked$avg_viol_crime==-1, 0, picked$avg_pop_3))))*1000, digits=2), 
      " was the average violent crime rate per year per 1000 residents over the years 2018 to 2020 (",
      round(sum(ifelse(is.na(picked$viol_crime_2018), 0, picked$viol_crime_2018)/sum((ifelse(is.na(picked$viol_crime_2018), 0, picked$pop_2018))))*1000, digits=2), 
      " for 2018, ", round(sum(ifelse(is.na(picked$viol_crime_2019), 0, picked$viol_crime_2019)/sum((ifelse(is.na(picked$viol_crime_2019), 0, picked$pop_2019))))*1000, digits=2), 
      " for 2019, and ", round(sum(ifelse(is.na(picked$viol_crime_2020), 0, picked$viol_crime_2020)/sum((ifelse(is.na(picked$viol_crime_2020), 0, picked$pop_2020))))*1000, digits=2),
      " for 2020). The benchmark is the overall violent crime rate per population of 1000 of the municipalities with valid data (", 
      round((sum(ifelse(munic_clean_plus$avg_viol_crime==-1, 0, munic_clean_plus$avg_viol_crime))/sum((ifelse(munic_clean_plus$avg_viol_crime==-1, 0, munic_clean_plus$avg_pop_3))))*1000, digits=2), ")."
    )
  })
  output$fig_2 <- renderPlot({
    ggplot(graph_pop, aes(x = value, y = county, fill = county == input$pick)) +
      geom_col() +
      scale_fill_manual(values = pick_colors) +
      facet_wrap(~ measure, scales = "free_x") +
      geom_vline(xintercept = sum(ifelse(munic_clean_plus$avg_pop_4==-1, 0, munic_clean_plus$avg_pop_4))/sum((ifelse(munic_clean_plus$avg_pop_4==-1, 0, munic_clean_plus$avg_area))), linetype = "dashed") +
      labs(
        title = "Population Density",
        subtitle = "Average for each NJ county across the years 2018, 2019, 2020, and 2021",
        x = "population per square mile (thousands)",
        y = "County",
        caption = "Data from New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu "
      ) +
      theme_minimal()
    
  })
  output$text_2 <- renderText({
    
    picked <- munic_clean_plus |>
      filter(county == input$pick)
    
    paste0(
      "In ", input$pick, " county, ", round(sum(ifelse(picked$avg_pop_4==-1, 0, picked$avg_pop_4)/sum((ifelse(picked$avg_pop_4==-1, 0, picked$avg_area)))), digits=2), 
      " people per square mile was the average populstion density over the years 2018 to 2021 (",
      round(sum(ifelse(is.na(picked$pop_2018), 0, picked$pop_2018)/sum((ifelse(is.na(picked$pop_2018), 0, picked$area_2018)))), digits=2), 
      " in 2018, ", round(sum(ifelse(is.na(picked$pop_2019), 0, picked$pop_2019)/sum((ifelse(is.na(picked$pop_2019), 0, picked$area_2019)))), digits=2), 
      " in 2019, ", round(sum(ifelse(is.na(picked$pop_2020), 0, picked$pop_2020)/sum((ifelse(is.na(picked$pop_2020), 0, picked$area_2020)))), digits=2), 
      " in 2020, and ", round(sum(ifelse(is.na(picked$pop_2021), 0, picked$pop_2021)/sum((ifelse(is.na(picked$pop_2021), 0, picked$area_2021)))), digits=2), 
      " in 2021). The benchmark is the overall population density of the municipalities with valid data (", 
      round(sum(ifelse(munic_clean_plus$avg_pop_4==-1, 0, munic_clean_plus$avg_pop_4))/sum((ifelse(munic_clean_plus$avg_pop_4==-1, 0, munic_clean_plus$avg_area))), digits=2) ," people per square mile)."
    )
  })

}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)

