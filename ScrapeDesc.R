# Load necessary libraries
library(rvest)
library(dplyr)

# === CONFIGURABLE VARIABLES ===
# Original data file (unchanged)
file_path <- "./data/"

# New file to store scraped data
# This is a new csv to save the data to so that the 1st one doesn't get change if something goes wrong
output_file <- "./data/"

# Set a limit for the number of job descriptions to scrape per session
scrape_limit <- 240  # Change this if needed

# === READ THE DATA ===
# Load the file without modifying the original
df <- read.csv(file_path, stringsAsFactors = FALSE)

# === READ THE PREVIOUSLY SCRAPED DATA ===
if (file.exists(output_file)) {
  scraped_df <- read.csv(output_file, stringsAsFactors = FALSE)  # Load previously scraped data
} else {
  scraped_df <- df  # If no previous file exists, use the original dataset
}

# Ensure the full_description column exists
if (!"full_description" %in% colnames(scraped_df)) {
  scraped_df$full_description <- NA
}


# Add a new column for scraped descriptions if it doesn't exist
if (!"full_description" %in% colnames(scraped_df)) {
  scraped_df$full_description <- NA
}

# === SCRAPING FUNCTION ===
scrape_description <- function(job_url) {
  if (is.na(job_url) || job_url == "") return(NA)  # Skip invalid URLs
  
  tryCatch({
    webpage <- read_html(job_url)
    
    # Extract text while avoiding non-content sections
    job_desc <- webpage %>%
      html_nodes("div.content, div.description, article, section, p") %>%
      html_text(trim = TRUE)
    
    # Filter out unwanted text (e.g., "Search jobs", "Apply now")
    job_desc <- job_desc[!grepl("Search jobs|Apply now|Sign in|Related jobs", job_desc)]
    
    # Combine multiple text parts into one long string
    if (length(job_desc) > 0) {
      return(paste(job_desc, collapse = " "))
    } else {
      return(NA)
    }
  }, error = function(e) {
    return(NA)  # Return NA if scraping fails
  })
}

# === SCRAPE JOB DESCRIPTIONS (LIMITED) ===
scraped_count <- 0  # Counter for scraped jobs

for (i in 1:nrow(scraped_df)) {
  # Stop if we hit the daily scrape limit
  if (scraped_count >= scrape_limit) {
    print(paste("Reached the daily limit of", scrape_limit, "jobs. Stopping scrape."))
    break
  }
  
  # Check if the job description is already scraped (skip if it is)
  if (is.na(scraped_df$full_description[i]) || scraped_df$full_description[i] == "") {
    print(paste("Scraping job", i, "of", nrow(scraped_df)))
    
    # Scrape the description
    scraped_df$full_description[i] <- scrape_description(scraped_df$url[i])
    
    # Increase count of successfully scraped descriptions
    scraped_count <- scraped_count + 1
    
    # Random delay (2-5 seconds) to prevent blocking
    Sys.sleep(runif(1, 2, 5))
  }
}


closeAllConnections()

# === SAVE TO A NEW FILE (DO NOT MODIFY THE ORIGINAL) ===
write.csv(scraped_df, file = output_file, row.names = FALSE)




