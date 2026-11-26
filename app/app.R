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
    county = col_character(),
    municipality = col_character(),
    dlgs = col_double(),
    ld = col_double(),
    cd = col_double(),
    area_2018 = col_double(),
    area_2019 = col_double(),
    area_2020 = col_double(),
    area_2021 = col_double(),
    pop_2018 = col_double(),
    pop_2019 = col_double(),
    pop_2020 = col_double(),
    pop_2021 = col_double(),
    over_age_25_2018 = col_double(),
    over_age_25_2019 = col_double(),
    over_age_25_2020 = col_double(),
    over_age_25_2021 = col_double(),
    col_grad_2018 = col_double(),
    col_grad_2019 = col_double(),
    col_grad_2020 = col_double(),
    col_grad_2021 = col_double(),
    perc_col_grad_2018 = col_double(),
    perc_col_grad_2019 = col_double(),
    perc_col_grad_2020 = col_double(),
    perc_col_grad_2021 = col_double(),
    foreign_born_2018 = col_double(),
    foreign_born_2019 = col_double(),
    foreign_born_2020 = col_double(),
    foreign_born_2021 = col_double(),
    perc_foreign_born_2018 = col_double(),
    perc_foreign_born_2019 = col_double(),
    perc_foreign_born_2020 = col_double(),
    perc_foreign_born_2021 = col_double(),
    afr_american_2018 = col_double(),
    afr_american_2019 = col_double(),
    afr_american_2020 = col_double(),
    afr_american_2021 = col_double(),
    perc_afr_american_2018 = col_double(),
    perc_afr_american_2019 = col_double(),
    perc_afr_american_2020 = col_double(),
    perc_afr_american_2021 = col_double(),
    asian_2018 = col_double(),
    asian_2019 = col_double(),
    asian_2020 = col_double(),
    asian_2021 = col_double(),
    perc_asian_2018 = col_double(),
    perc_asian_2019 = col_double(),
    perc_asian_2020 = col_double(),
    perc_asian_2021 = col_double(),
    hisp_2018 = col_double(),
    hisp_2019 = col_double(),
    hisp_2020 = col_double(),
    hisp_2021 = col_double(),
    perc_hisp_2018 = col_double(),
    perc_hisp_2019 = col_double(),
    perc_hisp_2020 = col_double(),
    perc_hisp_2021 = col_double(),
    below_age_5_2018 = col_double(),
    below_age_5_2019 = col_double(),
    below_age_5_2020 = col_double(),
    below_age_5_2021 = col_double(),
    over_age_65_2018 = col_double(),
    over_age_65_2019 = col_double(),
    over_age_65_2020 = col_double(),
    over_age_65_2021 = col_double(),
    perc_65_or_above_2018 = col_double(),
    perc_65_or_above_2019 = col_double(),
    perc_65_or_above_2020 = col_double(),
    perc_65_or_above_2021 = col_double(),
    viol_crime_2018 = col_double(),
    viol_crime_2019 = col_double(),
    viol_crime_2020 = col_double(),
    viol_crime_2021 = col_double(),
    non_viol_crime_2018 = col_double(),
    non_viol_crime_2019 = col_double(),
    non_viol_crime_2020 = col_double(),
    non_viol_crime_2021 = col_double(),
    workforce_2018 = col_double(),
    workforce_2019 = col_double(),
    workforce_2020 = col_double(),
    workforce_2021 = col_double(),
    unemployed_2018	= col_double(),
    unemployed_2019	= col_double(),
    unemployed_2020	= col_double(),
    unemployed_2021	= col_double(),
    perc_unemployed_2018 = col_double(),
    perc_unemployed_2019 = col_double(),
    perc_unemployed_2020 = col_double(),
    perc_unemployed_2021 = col_double(),
    med_rent_2018	= col_double(),
    med_rent_2019	= col_double(),
    med_rent_2020	= col_double(),
    med_rent_2021	= col_double(),
    avg_res_prop_value_2018 = col_double(),
    avg_res_prop_value_2019 = col_double(),
    avg_res_prop_value_2020 = col_double(),
    avg_res_prop_value_2021 = col_double(),
    income_per_taxpayer_2018 = col_double(),
    income_per_taxpayer_2019 = col_double(),
    income_per_taxpayer_2020 = col_double(),
    income_per_taxpayer_2021 = col_double(),
    munic_budg_per_cap_2018 = col_double(),
    munic_budg_per_cap_2019 = col_double(),
    munic_budg_per_cap_2020 = col_double(),
    munic_budg_per_cap_2021 = col_double(),
    munic_budg_2018 = col_double(),
    munic_budg_2019 = col_double(),
    munic_budg_2020 = col_double(),
    munic_budg_2021 = col_double(),
    prop_tax_as_perc_income_2018 = col_double(),
    prop_tax_as_perc_income_2019 = col_double(),
    prop_tax_as_perc_income_2020 = col_double(),
    prop_tax_as_perc_income_2021 = col_double(),
    county_gov_tax_rate_2018 = col_double(),
    county_gov_tax_rate_2019 = col_double(),
    county_gov_tax_rate_2020 = col_double(),
    county_gov_tax_rate_2021 = col_double(),
    munic_tax_rate_2018 = col_double(),
    munic_tax_rate_2019 = col_double(),
    munic_tax_rate_2020 = col_double(),
    munic_tax_rate_2021 = col_double(),
    school_tax_rate_2018 = col_double(),
    school_tax_rate_2019 = col_double(),
    school_tax_rate_2020 = col_double(),
    school_tax_rate_2021 = col_double()
  )
)
munic_clean_plus <- munic_clean |>
  mutate(
    violent_crime_per_pop_2018 = viol_crime_2018/pop_2018*1000,
    violent_crime_per_pop_2019 = viol_crime_2019/pop_2019*1000,
    violent_crime_per_pop_2020 = viol_crime_2020/pop_2020*1000,
    pop_density_2018 = pop_2018/area_2018,
    pop_density_2019 = pop_2018/area_2019,
    pop_density_2020 = pop_2018/area_2020,
    pop_density_2021 = pop_2018/area_2021
  )

#math_predictions

# Giving towns a label ------------------------------------------------------------

# Label to 2 biggest overperformers, 2 biggest underperformers, and the best-predicted town. 
#labeled <- towns_merged |>
#  filter(town %in% c("Ewing township", "Burlington township", "Plainsboro township", "Trenton city", "Princeton", "Hamilton township", "East Windsor township")) |>
#  mutate(short = str_remove(town, " township| city"))
viol_crime_per_pop <- munic_clean_plus |>
  select(county, violent_crime_per_pop_2018, violent_crime_per_pop_2019, violent_crime_per_pop_2020) |>
  rename(
    "2018" = violent_crime_per_pop_2018,
    "2019" = violent_crime_per_pop_2019,
    "2020" = violent_crime_per_pop_2020
  ) |>
  pivot_longer(-county, names_to = "measure", values_to = "value")

pop_density <- munic_clean_plus |>
  select(county, pop_density_2018, pop_density_2019, pop_density_2020, pop_density_2021) |>
  rename(
    "2018" = pop_density_2018,
    "2019" = pop_density_2019,
    "2020" = pop_density_2020,
    "2021" = pop_density_2021
  ) |>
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
  "Morris", "Ocean", "Passaic", "Salem", "Somerset", "Sussex", 
  "Union", "Warren")


# The Figure  ----------------------------------------------------------------------------
# -section means "every column except section"

# Expect 16 rows: 4 sections x 4 measures
viol_crime_per_pop
pick_colors <- c("TRUE" = "gold", "FALSE" = "grey70")


# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(

  titlePanel("Best County to Raise Kids"),
  p("For: New Parents With Jobs in or Around New Jersey"),
  p("The decision: Which County Best Suits the Way they Wish to Raise their Children"),

  myCounty <- selectInput(inputId = "pick", label = "Choose A County:", choices = county_choices),
  
  h3("Violent Crimes per 1000 Residents in Each County in Years 2018 to 2020"),
  plotOutput(outputId = "fig_1"),
  #p("a sentence or two saying what the figure shows."),

  h3("Population Density in Each County in Years 2018 to 2021"),
  plotOutput(outputId = "fig_2"),
  #p("a sentence or two saying what the figure shows."),

  h3("What this dashboard can not tell you")
  #p("Limits of data.")
  
  
  # The Figure -------------------------------------------------------------------------------------
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  output$fig_1 <- renderPlot({
    ggplot(viol_crime_per_pop, aes(x = value, y = county)) +
      geom_col(fill = "grey75") +
      #geom_col(data$county = input$pick, fill = "gold") +
      scale_fill_manual(values = pick_colors) +
      facet_wrap(~ measure, scales = "free_x") +
      labs(
        title = "Violent Crimes Per Population",
        subtitle = "For each NJ county in the years 2018, 2019, and 2020",
        x = NULL,
        y = NULL,
        caption = "Data from New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu"
      ) +
      theme_minimal()
  })
  output$fig_2 <- renderPlot({
    ggplot(pop_density, aes(x = value, y = county, fill = county == input$pick)) +
      geom_col(fill = "grey75") +
      scale_fill_manual(values = pick_colors) +
      facet_wrap(~ measure, scales = "free_x") +
      labs(
        title = "Population Density",
        subtitle = "For each NJ county in the years 2018, 2019, 2020, and 2021",
        x = NULL,
        y = NULL,
        caption = "Data from New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu "
      ) +
      theme_minimal()
    
  })

}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)

