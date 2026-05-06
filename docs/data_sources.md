# Data Sources

## KVKL Hintaseurantapalvelu

The main housing transaction data was obtained from KVKL Hintaseurantapalvelu.

The dataset includes detailed transaction-level information on housing sales, including variables such as:

- housing type
- floor area
- construction year
- sales price
- price per square meter
- transaction date
- location

The raw downloaded dataset contained 357,058 housing transactions.

The original KVKL data is proprietary and cannot be redistributed publicly.

## Postal Code Geometry Data

Postal code area boundaries were obtained from Datatori in GeoJSON format.

The data is based on Statistics Finland’s open postal code area data under the CC BY 4.0 license.

This data was used to calculate postal-code-level centroids and to produce map visualizations.

## Statistics Finland PAAVO Data

Postal-code-level socioeconomic controls were collected from Statistics Finland’s PAAVO database.

The variables were collected for 2019 and merged with the transaction-level housing data by postal code.

Variables used:

- median income
- average age
- share of households living in rental housing
- share of residents with a higher university degree
- total population

## Google Maps Travel Times

Travel-time measures were collected from Google Maps using Helsinki Rautatientori as the reference point.

Travel times were used as a complementary distance measure in additional analysis.