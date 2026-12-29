# Loads the Inside Airbnb CSV files into BigQuery.
# Prerequisites: terraform apply has created the tables, and the CSV files are in the data folder.
# Run from the project root. --replace overwrites the table's rows, so it is safe to rerun.

bq load --source_format=CSV --skip_leading_rows=1 --replace airbnb_madrid.neighbourhoods data\neighbourhoods.csv
bq load --source_format=CSV --skip_leading_rows=1 --allow_quoted_newlines --replace airbnb_madrid.listings data\listings.csv