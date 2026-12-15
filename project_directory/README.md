# STA220_final_proj_dashboard

Data from:

New Jersey Data Book. Rutgers Center for Government Services, New Brunswick, NJ.  njdatabook.rutgers.edu

Instructions for repo: 

Under data, MunicipalData.csv was the original data file from the Rutgers Data Book

The project file project_directory sets the working directory in R as is used in the script 01_import

Under scripts, 01_import.R cleans up the data to be a more workable csv file, making the file munic_clean,
which is saved to the data folder as well as the app/data folder

The app folder houses the script app.R, which takes the copy of munic_clean and uses it to build the 
dashboard.