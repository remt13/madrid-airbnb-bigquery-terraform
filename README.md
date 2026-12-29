# Madrid Airbnb: listings and prices

[![Terraform check](https://github.com/remt13/madrid-airbnb-bigquery-terraform/actions/workflows/terraform-check.yml/badge.svg)](https://github.com/remt13/madrid-airbnb-bigquery-terraform/actions/workflows/terraform-check.yml)

An analysis of Madrid's Airbnb listings built end to end on free tools: the infrastructure is defined with **Terraform**, the data lives in **BigQuery**, the analysis is written in **SQL**, and the results are shown in a **Data Studio** dashboard.

## Dashboard

![Overview: listings and median price by district](docs/dashboard-overview.png)

![Details: price by district, sorted by median](docs/dashboard-details.png)

## How it works

```
Inside Airbnb CSV files
        |  bq load (scripts/load_data.ps1)
        v
BigQuery tables: listings, neighbourhoods
        |  view (removes listings above 5,000 per night, excludes host names)
        v
BigQuery view: listings_clean
        |
        v
Data Studio dashboard
```

Terraform (`main.tf`) creates the BigQuery dataset, both tables and the view, so the whole infrastructure can be rebuilt with one command (`terraform apply`).

## Tools used

- **Terraform** (Google provider ~> 8.0): defines the BigQuery dataset, tables and view as code
- **Google BigQuery** (sandbox): stores and queries the data, free with no billing account
- **SQL** (GoogleSQL dialect): the analysis queries and the cleaning view
- **Data Studio**: the two-page dashboard
- **Google Cloud CLI** (`gcloud` and `bq`): logins and loading the CSV files
- **PowerShell**: runs the load script
- **Visual Studio Code**: where the project was written
- **Git and GitHub**: version control and the public repository

## Key findings

- **Centro concentrates the market:** 9,522 of 23,081 listings (about 41%) are in Centro, one district out of 21.
- **Most expensive districts by median price per night:** Salamanca (188 €) and Centro (180 €). The cheapest is Moratalaz (58 €). The citywide median is 151 €.
- **Averages mislead here:** in every district the average is higher than the median, because a few very expensive listings pull it up. I rank districts by median and show the number of priced listings next to it.

## Data decisions and limitations

- About 19% of listings (4,324 of 23,109) have no price. They are counted as listings but left out of every price figure.
- 28 listings priced above 5,000 € per night were removed in the `listings_clean` view as implausible. The cut-off is a judgment call, and some questionable high prices remain below it.
- Some districts have few priced listings (Vicálvaro 50, Villa de Vallecas 77, Moratalaz 103, Barajas 148), so their figures are fragile.
- The data is a snapshot from 17 September 2026, not a yearly average.
- The raw table is never modified. The cleaning lives in the view.
- BigQuery sandbox tables and views expire after 60 days (set in `main.tf`). To bring them back, run `terraform apply` and the load script again.

## Repository contents

```
main.tf                 Terraform: dataset, tables and view
scripts/load_data.ps1   loads the CSV files into BigQuery
sql/analysis.sql        the analysis queries
docs/                   dashboard screenshots
```

The raw data and the Terraform state are not in the repo (see `.gitignore`).

## Rebuild it yourself

You need a Google account, a Google Cloud project in sandbox mode (no billing), and the `gcloud`, `bq` and Terraform command-line tools.

1. Download `listings.csv` and `neighbourhoods.csv` for Madrid from [Inside Airbnb](https://insideairbnb.com/get-the-data/) into a `data` folder.
2. In `main.tf`, replace the project ID (`airbnb-madrid-518002`) with your own. It appears in the provider block and in the view query.
3. Log in twice, because Terraform and `bq` use separate logins:
   ```
   gcloud auth application-default login
   gcloud auth login
   ```
4. Create the infrastructure: `terraform init`, then `terraform apply`.
5. Load the data: `.\scripts\load_data.ps1`
6. Run the queries in `sql/analysis.sql` and connect Data Studio to the `listings_clean` view.

## Data source

Source: [Inside Airbnb](https://insideairbnb.com/get-the-data/), Madrid, Spain, snapshot of 17 September 2026. Licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Modified by the author: 28 listings with a nightly price above 5,000 were removed and host names were excluded. Inside Airbnb is an independent project and is not affiliated with Airbnb, Inc. The raw data is not republished in this repository.

## About me

Rafael, based in Madrid. I'm moving into data roles and looking for ways to show my skills for positions such as data analyst, data engineer and data scientist. I built this project to learn cloud data tooling in practice: Terraform, BigQuery and Data Studio. My goal is to keep building projects like this one and to increase their complexity.

Contact: [LinkedIn](https://www.linkedin.com/in/rafaelmaciastoro)