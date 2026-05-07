# Define the save path where files will be stored (Modify this to your preferred directory)
save_path <- "./data/"

# Load necessary libraries
library(httr)
library(jsonlite)
library(dplyr)

# Function to scrape job postings
scrape_jobs <- function(keywords, location) {
  
  # Define the base API URL
  base_url <- "http://public.api.careerjet.net/"
  end_point <- "search"
  url <- paste0(base_url, end_point)
  
  # Print a message to indicate the function is running
  print(paste("Scraping jobs for:", keywords, "in", location))
  
  # Create an empty DataFrame to store job data
  Jobs_df <- data.frame()
  
  # Start at page 1
  i <- 1
  
  # Arbitrary large stopping point (will be updated dynamically)
  stopping_point <- 9999
  
  while (i <= stopping_point) {
    
    # Send an API request
    response <- GET(url, query = list(
      keywords = keywords,
      location = location,
      affid = 'a9410a407966700059639260a91b7c67',
      user_ip = '11.22.33.44',
      user_agent = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/51.0.2704.103 Safari/537.36',
      page = i
    ))
    
    # Check if the API request was successful
    if (http_status(response)$category != "Success") {
      print("Error: Failed to retrieve data from API. Stopping process.")
      break
    }
    
    # Extract data from response
    raw_data <- content(response, "text")
    json_data <- fromJSON(raw_data)
    
    # Extract job listings
    jobs_data <- json_data$jobs
    
    # Check if jobs were found on this page
    if (length(jobs_data) == 0) {
      print("No more job postings found. Stopping process.")
      break
    }
    
    # Convert to DataFrame
    temp_df <- as.data.frame(jobs_data)
    
    # Append to main DataFrame
    Jobs_df <- bind_rows(Jobs_df, temp_df)
    
    # Add search term as a new column
    Jobs_df$search_term <- keywords
    
    # Update the stopping point based on total available pages
    stopping_point <- json_data$pages
    
    # Print progress
    print(paste("Page", i, "scraped successfully"))
    
    # Increment page number
    i <- i + 1
  }
  
  # If no jobs were found, exit
  if (nrow(Jobs_df) == 0) {
    print("No jobs found. Exiting function.")
    return(NULL)
  }
  
  # Format the filename: "Location_Keyword.csv"
  file_name <- paste0(gsub(" ", "_", location), "_", gsub(" ", "_", keywords), ".csv")
  file_path <- file.path(save_path, file_name)
  
  # Save the final dataset as CSV
  write.csv(Jobs_df, file = file_path, row.names = FALSE)
  
  # Print completion message
  print(paste("Job data saved to:", file_path))
  
  # Return the DataFrame so users can see it in R environment
  return(Jobs_df)
}

# Example: Calling the function and storing output in a variable
job_data <- scrape_jobs("information systems", "Seattle")

