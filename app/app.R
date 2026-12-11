# app.R
# A base dashboard to edit for your final project. See "Using the Dashboard Template."
# Based on "Hello Shiny!" https://shiny.posit.co/r/gallery/start-simple/faithful/

library(shiny)
library(tidyverse)


# The Data ---------------------------------------------------------------------------------------

# Save your cleaned data in app/data/, then delete the # below.
# Yes, you will have cleaned data in two places in your repo.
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
    viol_crime_per_pop_2018 = viol_crime_2018/pop_2018*1000,
    viol_crime_per_pop_2019 = viol_crime_2019/pop_2019*1000,
    viol_crime_per_pop_2020 = viol_crime_2020/pop_2020*1000,
    pop_density_2018 = pop_2018/area_2018/1000,
    pop_density_2019 = pop_2019/area_2019/1000,
    pop_density_2020 = pop_2020/area_2020/1000,
    pop_density_2021 = pop_2021/area_2021/1000,
  )|>
  mutate(
    pop_density_avg = (pop_density_2018 + pop_density_2019 + pop_density_2020 + pop_density_2021)
  )

# Giving towns a label ------------------------------------------------------------

mean_viol_per_pop_2018 <- munic_clean_plus |>
  select(county, viol_crime_per_pop_2018)|>
  filter(!is.na(viol_crime_per_pop_2018)) |>
  group_by(county)|>
  summarise_at(vars(viol_crime_per_pop_2018),
               list(mean = mean)
              )|>
  rename(
    "2018" = mean
  )
mean_viol_per_pop_2019 <- munic_clean_plus |>
  select(county, viol_crime_per_pop_2019)|>
  filter(!is.na(viol_crime_per_pop_2019)) |>
  group_by(county)|>
  summarise_at(vars(viol_crime_per_pop_2019),
               list(mean = mean)
  )|>
  rename(
    "2019" = mean
  )
mean_viol_per_pop_2020 <- munic_clean_plus |>
  select(county, viol_crime_per_pop_2020)|>
  filter(!is.na(viol_crime_per_pop_2020)) |>
  group_by(county)|>
  summarise_at(vars(viol_crime_per_pop_2020),
               list(mean = mean)
  )|>
  rename(
    "2020" = mean
  )
mean_viol_per_pop <- munic_clean_plus |>
  group_by(county) |> 
  summarise(total_pop_2018 = sum(pop_2018,na.rm=TRUE),
            total_pop_2019 = sum(pop_2019,na.rm=TRUE),
            total_pop_2020 = sum(pop_2020,na.rm=TRUE),
            total_pop_2021 = sum(pop_2021,na.rm=TRUE),
            total_viol_crime_2018 = sum(viol_crime_2018,na.rm=TRUE),
            total_viol_crime_2019 = sum(viol_crime_2019,na.rm=TRUE),
            total_viol_crime_2020 = sum(viol_crime_2020,na.rm=TRUE),
            viol_crime_per_pop_2018 = sum(pop_2018, na.rm=TRUE)/sum(viol_crime_2018,na.rm=TRUE),
            viol_crime_per_pop_2019 = sum(pop_2019)/sum(viol_crime_2019,na.rm=TRUE),
            viol_crime_per_pop_2020 = sum(pop_2020)/sum(viol_crime_2020,na.rm=TRUE)
            )
#mean_viol_per_pop <- mean_viol_per_pop_2018 |>
  #left_join(mean_viol_per_pop_2019, join_by(county))|>
  #left_join(mean_viol_per_pop_2020, join_by(county))

pop_density <- munic_clean_plus |>
  select(county, pop_density_avg) |>
  pivot_longer(-county, names_to = "measure", values_to = "value")

mean_viol_per_pop_clean_prep <- mean_viol_per_pop |>
  select(county, viol_crime_per_pop_2018, viol_crime_per_pop_2019, viol_crime_per_pop_2020)
mean_viol_per_pop_clean <- mean_viol_per_pop_clean_prep|>
  pivot_longer(-county, names_to = "measure", values_to = "value")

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


# The Figure  ----------------------------------------------------------------------------

# Expect 16 rows: 4 sections x 4 measures
mean_viol_per_pop_clean
pick_colors <- c("TRUE" = "gold", "FALSE" = "grey70")


# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(

  titlePanel("Best County to Raise Kids"),
  p("For: New Parents With Jobs in or Around New Jersey"),
  p("The decision: Which County Best Suits the Way they Wish to Raise their Children"),

  selectInput(inputId = "pick", label = "Choose A County:", choices = county_choices),
  picked = 
  
  h3("Violent Crimes per 1000 Residents in Each County in Years 2018 to 2020"),
  plotOutput(outputId = "fig_1"),
  p("A longer bar means a larger violent crime rate per 1000 residents. The
    numbers on the bottom are the rates. Three years' rates are shown since the values
    notably vary year to year."),
  p(strong(textOutput(outputId = "text_1", inline = TRUE))),
  
  h3("Population Density in Each County in Years 2018 to 2021"),
  plotOutput(outputId = "fig_2"),
  #p("a sentence or two saying what the figure shows."),

  h3("What this dashboard can not tell you"),
  p("Municipality level analysis."),
  p("Anything on topics of education, health, demographic, or traffic."),
  p("Data on years after 2021.")
  
  
  # The Figure -------------------------------------------------------------------------------------
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  output$fig_1 <- renderPlot({
    ggplot(mean_viol_per_pop_clean, aes(x = value, y = county, fill = county == input$pick) ) +
      geom_col() +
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
    
    picked <- mean_viol_per_pop_clean_prep |>
      filter(county == input$pick)
    
    paste0(
      "In ", input$pick, ", ", (picked$viol_crime_per_pop_2018+picked$viol_crime_per_pop_2019+picked$viol_crime_per_pop_2020)/3, 
      " was the average violent crimerate per year per 1000 residents over the years 2018 to 2020 (",
      picked$viol_crime_per_pop_2018, ", then ", picked$viol_crime_per_pop_2019, ", then ", 
      picked$viol_crime_per_pop_2020,
      " by year)."
    )
  })
  output$fig_2 <- renderPlot({
    ggplot(pop_density, aes(x = value, y = county, fill = county == input$pick)) +
      geom_col() +
      scale_fill_manual(values = pick_colors) +
      facet_wrap(~ measure, scales = "free_x") +
      labs(
        title = "Population Density",
        subtitle = "Average for each NJ county across the years 2018, 2019, 2020, and 2021",
        x = "population per square mile (thousands)",
        y = "County",
        caption = "Data from New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu "
      ) +
      theme_minimal()
    
  })

}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)

