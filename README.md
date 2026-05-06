
# Helsinki Housing Price Gradient During COVID-19

This repository contains selected replication code, documentation, and visual outputs from my MSc Economics thesis at Aalto University School of Business.

The project analyzes how the housing price gradient — the relationship between housing prices and distance from Helsinki city centre — evolved before, during, and after the COVID-19 pandemic in the Helsinki commuting zone.

The analysis combines transaction-level housing data, econometric modeling, spatial analysis, and data visualization.

## Project Highlights

- MSc Economics thesis, Aalto University School of Business
- Topic: urban economics, housing markets, and COVID-19
- Main dataset: housing transaction data from KVKL Hintaseurantapalvelu
- Raw downloaded dataset: 357,058 housing transactions
- Final cleaned analysis sample: 192,336 transaction-level observations
- Geographic scope: Helsinki commuting zone
- Time period: 2017–2024
- Main methods: panel regression, spatial analysis, non-parametric estimation
- Tools: Stata, Python, Excel, GeoPandas

## Research Question

The thesis examines whether the COVID-19 pandemic changed the urban price premium in the Helsinki commuting zone.

In international housing market research, COVID-19 has often been associated with a flattening of urban price gradients, meaning that housing prices outside city centres increased relatively more than prices near the centre. This project tests whether a similar pattern occurred in the Helsinki region.

## Key Finding

The analysis finds that Helsinki’s urban price premium strengthened during the early phase of the pandemic instead of flattening. In the early months of COVID-19, prices near the city centre increased more strongly than prices farther away, especially for apartments and row houses.

This result contrasts with findings from several large international metropolitan areas and highlights the importance of local context in housing market analysis.

## Repository Structure

```text
STATA/
├── aineiston_alkukasittely.do
├── aineistojen_yhdistely.do
├── analyysit.do
└── liitteet.do

Python/
├── etaisyyksien_maaritys.py
└── karttakuvat.py

outputs/
├── figures/
└── tables/

docs/
├── methodology_summary.md
└── data_sources.md



## 1. Execution Order

The replication is carried out by running the Stata and Python scripts in the order presented below.

### 1) Python: Distance Calculation

Run `etaisyyksien_maaritys.py` to calculate the distance measures and coordinate points required for the analysis.

### 2) Stata: Initial Data Cleaning

Run `aineiston_alkukasittely.do` after obtaining access to the required KVKL Hintaseurantapalvelu data. This script produces the cleaned analysis dataset before external data sources are merged.

### 3) Stata: Dataset Merging

Run `aineistojen_yhdistely.do`. After this step, the dataset is ready for analysis and contains the KVKL transaction data combined with straight-line distance measures, travel-time measures, and control variables from Statistics Finland’s PAAVO database.

### 4) Stata: Main Analyses and Appendices

Run `analyysit.do` and `liitteet.do` to reproduce the analyses conducted in the thesis.

### 5) Python: Map Visualizations

Run `karttakuvat.py` to produce the maps presented in the thesis.


## 2. Data Sources and Availability

### 2.1 KVKL Hintaseurantapalvelu

The housing transaction data was obtained from KVKL Hintaseurantapalvelu. Access to the service was granted temporarily by KVKL, after which the data was downloaded locally in Excel format.

The service allowed data to be downloaded in tabular format, with a maximum of 10,000 observations per download. Therefore, the full dataset was compiled from multiple downloads when necessary.

The KVKL transaction data is not publicly shareable. For this reason, the replication package does not include the transaction-level housing data.

Replication requires separate authorized access to the KVKL database.

The downloaded dataset included transactions from the following municipalities:

Inkoo, Lohja, Siuntio, Karkkila, Vihti, Riihimäki, Hyvinkää, Mäntsälä, Askola, Pornainen, Porvoo, Järvenpää, Tuusula, Nurmijärvi, Kirkkonummi, Sipoo, Kerava, Kauniainen, Espoo, Vantaa, and Helsinki.

Transaction date range: 4 January 2010 – 5 December 2024

Number of observations in the downloaded raw dataset: 357,058


### 2.2 Datatori: Postal Code Coordinate and Geometry Data

Postal code area boundaries were downloaded from Datatori in GeoJSON format using the “GeoJSON – Alueiden rajat / Python” product.

The Datatori dataset is based on Statistics Finland’s open postal code area data under the CC BY 4.0 license, but includes standardized coordinates and additional variables, such as centroid longitude and latitude.

File used in the replication:

`postinumeroalueet.geojson`

Downloaded from:

`https://datatori.com/fi/tuotteet/postinumerot-data-suomi/`

Download date: 23 April 2025


### 2.3 Statistics Finland PAAVO Data

Socioeconomic background variables were collected from Statistics Finland’s PXWeb database using postal-code-level open data.

The data was restricted to postal codes in the study area, ranging from 00100 to 11910, covering a total of 387 postal codes, and to the year 2019.

Variables collected:

- Median income of residents (HR), in euros at the value of the statistical year
- Average age of residents (HE)
- Households living in rental housing (TE), converted into a share by dividing by total households (TE)
- Residents with a higher university degree (KO), converted into a share by dividing by the total population aged 18 or older (KO)
- Total population (HE)

The PAAVO data was merged with the transaction-level housing data by postal code.

Compiled supporting file:

`paavo_controls_2019.xlsx`


### 2.4 Google Maps Travel Times

Helsinki Rautatientori was defined as the central reference point, using the coordinates:

`60.171944, 24.941024`

The same reference point was also used for calculating straight-line distances.

The travel-time variable, measured in minutes by car, was collected from Google Maps for the following reference time:

1 October 2019, 08:00

This corresponds to a weekday morning before the pandemic. As a comparison, a faster off-peak travel time was also collected for 02:00.

Travel times are used as a complementary measure of distance. The detailed processing logic is described in the code.


## 3. Open Supporting Files Used

The following open or supporting files were used in the replication workflow:

- `paavo_controls_2019.xlsx`
- `ZIP_vaestomaara_2019.xlsx`
- `matka_ajat.xlsx`
- `postinumerot_kunnat.csv`
- `postinumero_yhdistely.xlsx`


## 4. Software

- StataNow/MP 19.5 for Mac, Apple Silicon
- Python 3.12.6
- pandas 2.3.3
- geopandas 1.1.1
- numpy 2.3.4
- geopy 2.4.1
- Microsoft Excel
- Google Maps


## 5. Folder Structure

```text
STATA/
├── aineiston_alkukasittely.do
├── aineistojen_yhdistely.do
├── analyysit.do
└── liitteet.do

Python/
├── etaisyyksien_maaritys.py
└── karttakuvat.py








