# IT Job Market Web Scraper

An R-based data pipeline that collects, stores, and analyzes IT job postings across multiple roles in the Seattle market. Built to explore job market trends, required skills, and employer patterns across tech career paths.

## Overview

This project has two components: an API-based job collector that pulls structured listings from CareerJet across 12 IT job categories, and a description scraper that fetches and parses full job posting text from individual listing URLs.

## What It Does

- **Job Collection (`scraping.R`)** — Hits the CareerJet public API, paginates through all available results for a given keyword + location, and saves structured job listings to CSV
- **Description Scraping (`ScrapeDesc.R`)** — Takes the collected listing URLs, scrapes the full job description text from each page using `rvest`, with rate limiting and resume-on-failure logic
- **Output** — 12 CSV files, one per job category, ready for analysis

## Job Categories Collected

Software Developer, Web Developer, Database Developer, Cybersecurity, Quality Assurance Analyst, Project Management, Product Management, Scrum Master, Network Operations Center Technician, PC Technician, Help Desk Analyst, Software Configuration

## Tech Stack

- R
- `httr` — HTTP requests to the CareerJet API
- `jsonlite` — JSON parsing
- `rvest` — HTML scraping of job description pages
- `dplyr` — Data manipulation and cleaning

## Project Structure

```
WebScrape/
├── scraping.R                    # API-based job listing collector
├── ScrapeDesc.R                  # Full description scraper (rvest)
├── Bridger_data_to_scrape.csv    # Input: listings with URLs
├── Data_Scraped_by_Bridger.csv   # Output: listings + full descriptions
├── Seattle_Software_Developer.csv
├── Seattle_Web_Developer.csv
├── Seattle_Cybersecurity.csv
├── ... (one CSV per job category)
└── README.md
```

## Getting Started

**Install required packages in R:**
```r
install.packages(c("httr", "jsonlite", "rvest", "dplyr"))
```

**Step 1 — Collect job listings:**
```r
# Edit save_path at the top of scraping.R, then run:
source("scraping.R")
```

**Step 2 — Scrape full descriptions:**
```r
# Edit file_path and output_file at the top of ScrapeDesc.R, then run:
source("ScrapeDesc.R")
```

## Notable Implementation Details

- **Pagination** — Dynamically reads total page count from API response and iterates until exhausted
- **Rate limiting** — Random 2–5 second delay between requests to avoid being blocked
- **Resume capability** — Checks which URLs were already scraped before each session; skips completed rows so long jobs can be interrupted and restarted
- **Safe output** — Writes results to a new file rather than overwriting the original input

## Key Concepts Demonstrated

- REST API consumption and JSON parsing in R
- HTML scraping with CSS selectors
- Resilient data pipelines (error handling, rate limiting, resume logic)
- Structured data collection across multiple job market segments
