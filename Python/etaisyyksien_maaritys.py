#sisältö



#1)etäisyyksien laskenta rautatientorilta (60.171944, 24.941024) postinumeroalueiden keskustoihin


python - <<'PY'
import pandas as pd
import geopandas as gpd
from geopy.distance import geodesic
import numpy as np

geojson_path = "/Users/sampoav/Downloads/postinumeroalueet.geojson"
stata_path = "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta"
output_csv = "/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_rautatientori_subset.csv"

gdf = gpd.read_file(geojson_path)
gdf["postinumero"] = gdf["postinumeroalue"].astype(int)

stata_df = pd.read_stata(stata_path)
stata_zipcodes = stata_df["postinumero"].dropna().astype(int).unique()

filtered_gdf = gdf[gdf["postinumero"].isin(stata_zipcodes)].copy()
filtered_gdf["centroid"] = filtered_gdf.geometry.centroid
filtered_gdf["lat"] = filtered_gdf.centroid.y
filtered_gdf["lon"] = filtered_gdf.centroid.x

rautatientori_coords = (60.171944, 24.941024)

def calc_distance(row):
    return geodesic(rautatientori_coords, (row["lat"], row["lon"])).km

filtered_gdf["etaisyys_rautatientori_km"] = filtered_gdf.apply(calc_distance, axis=1)
filtered_gdf["ln_etaisyys_rautatientori"] = np.log(filtered_gdf["etaisyys_rautatientori_km"])

result = filtered_gdf[["postinumero", "lat", "lon", "etaisyys_rautatientori_km", "ln_etaisyys_rautatientori"]]
result.to_csv(output_csv, index=False)

print(f"Tiedosto tallennettu: {output_csv}")
print(f"Rivejä: {len(result)}")
print(result.head())
PY

#saatujen etäisyyksien liittäminen stataan tiedostossa aineistojen_yhdistely.do



#2) Postinumeroalueiden keskipisteiden koordinaattien selvitys matka-aika -tarkastelua varten


python - <<'PY'
import pandas as pd
import geopandas as gpd

#Tiedostopolut
geojson_path = "/Users/sampoav/Downloads/postinumeroalueet.geojson"
csv_path = "/Users/sampoav/Desktop/GRADU_DATA/postinumerot_kunnat.csv"
output_path = "/Users/sampoav/Desktop/GRADU_DATA/postinumero_keskipisteet_tutkimus.xlsx"

#Lue GeoJSON ja muokkaa postinumerot yhtenäiseen muotoon
gdf = gpd.read_file(geojson_path)
gdf = gdf.rename(columns={"postinumeroalue": "postinumero"})
gdf["postinumero"] = (
    gdf["postinumero"].astype(str).str.extract("(\d+)")[0].str.zfill(5)
)

#Lue kunta-tiedosto ja siisti sarakkeet
df_kunnat = pd.read_csv(csv_path, sep=";")
df_kunnat.columns = [c.strip().lower() for c in df_kunnat.columns]
df_kunnat["postinumero"] = (
    df_kunnat["postinumero"].astype(str).str.extract("(\d+)")[0].str.zfill(5)
)

#Suodata GeoJSON vain niihin postinumeroihin, jotka löytyvät CSV:stä
gdf = gdf[gdf["postinumero"].isin(df_kunnat["postinumero"])]

#Laske keskipisteet (lat/lon)
gdf["centroid"] = gdf.geometry.centroid
gdf["lat"] = gdf.centroid.y
gdf["lon"] = gdf.centroid.x

#Tee lopullinen taulu (postinumero + keskipiste)
df = gdf[["postinumero", "lat", "lon"]].copy()

#Lisää Rautatientori ylimmäksi
rautatientori = pd.DataFrame({
    "postinumero": ["Rautatientori"],
    "lat": [60.171944],
    "lon": [24.941024]
})
df_final = pd.concat([rautatientori, df], ignore_index=True)

#Tallenna Exceliin
df_final.to_excel(output_path, index=False)

#Tulosta yhteenveto
print(f"Tallennettu: {output_path}")
print(f"{len(df_final)-1} postinumeroaluetta lisätty Rautatientorin lisäksi.")
print(df_final.head())
PY







#3)Lisätarkastelu: työpaikkojen massakeskipisteen selvittäminen


pip install openpyxl


python - <<'PY'
import pandas as pd
import geopandas as gpd

# --- Tiedostopolut ---
geojson_path = "/Users/sampoav/Downloads/postinumeroalueet.geojson"
jobs_path = "/Users/sampoav/Desktop/GRADU_DATA/tyopaikat_postinumeroalueittain_2019.xlsx"
municip_path = "/Users/sampoav/Desktop/GRADU_DATA/postinumerot_kunnat.csv"

# --- 1. Ladataan aineistot ---
jobs = pd.read_excel(jobs_path)
municip = pd.read_csv(municip_path, sep=";")

# --- 2. Siistitään sarakenimet ---
jobs.columns = jobs.columns.str.strip()
municip.columns = municip.columns.str.strip()

# Uudelleennimetään yhdistämistä varten
municip.rename(columns={"Postinumero": "postinumero", "Kunta": "kunta"}, inplace=True)

# --- 3. Yhdistetään kunta- ja työpaikkatiedot ---
jobs = jobs.merge(municip, on="postinumero", how="left")

# --- 4. Suodatetaan vain Helsingin alueet ---
helsinki_jobs = jobs[jobs["kunta"].str.lower() == "helsinki"].copy()

# --- 5. Ladataan postinumeroalueiden geometriat ---
gdf = gpd.read_file(geojson_path)
gdf["postinumeroalue"] = gdf["postinumeroalue"].astype(str).str.strip().str.replace(" ", "")

# --- 6. Muodostetaan viisinumeroinen postinumero ---
helsinki_jobs["postinumero"] = helsinki_jobs["postinumero"].astype(str).str.zfill(5)

# --- 7. Liitetään geometria työpaikka-aineistoon ---
merged = gdf.merge(helsinki_jobs, left_on="postinumeroalue", right_on="postinumero", how="inner")

# --- 8. Lasketaan jokaisen alueen centroidi ---
merged["centroid"] = merged.geometry.centroid
merged["x"] = merged.centroid.x
merged["y"] = merged.centroid.y

# --- 9. Työpaikkapainotettu keskipiste ---
total_jobs = merged["tyopaikkoja"].sum()
lon = (merged["x"] * merged["tyopaikkoja"]).sum() / total_jobs
lat = (merged["y"] * merged["tyopaikkoja"]).sum() / total_jobs

print(f"\nTyöpaikkapainotettu keskipiste (vain Helsinki, 2019):")
print(f"Latitude:  {lat:.6f}")
print(f"Longitude: {lon:.6f}")
PY


#TULOS: Työpaikkapainotettu keskipiste (vain Helsinki, 2019): Latitude:  60.195893, Longitude: 24.947493



#4)lasketaan etäisyydet tästä uudesta keskipisteestä postinumeroiden keskipisteisiin


pip install geopy


python - <<'PY'
import pandas as pd
import geopandas as gpd
from shapely.geometry import Point
from geopy.distance import geodesic

# --- Polut ---
geojson_path = "/Users/sampoav/Downloads/postinumeroalueet.geojson"
research_data_path = "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta"
output_path = "/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_tyopaikkakeskus_2019.csv"

# --- Työpaikkakeskipiste (Helsinki 2019) ---
center_lat = 60.195893
center_lon = 24.947493
center_point = (center_lat, center_lon)

# --- 1. Tutkimusaineiston postinumerot ---
research = pd.read_stata(research_data_path)
research["postinumero"] = research["postinumero"].astype(str).str.zfill(5)
unique_zips = research["postinumero"].unique().tolist()
print(f"Löydetty {len(unique_zips)} uniikkia postinumeroa aineistosta.")

# --- 2. Ladataan GeoJSON ja rajataan vain tutkimusalueen postinumerot ---
gdf = gpd.read_file(geojson_path)
gdf["postinumeroalue"] = gdf["postinumeroalue"].astype(str).str.strip().str.replace(" ", "")
gdf = gdf[gdf["postinumeroalue"].isin(unique_zips)].copy()

# --- 3. Lasketaan centroidit ---
gdf["centroid"] = gdf.geometry.centroid
gdf["lat"] = gdf.centroid.y
gdf["lon"] = gdf.centroid.x

# --- 4. Etäisyydet työpaikkakeskukseen ---
def calc_distance(row):
    point = (row["lat"], row["lon"])
    return geodesic(center_point, point).kilometers

gdf["etaisyys_tyopaikkakeskus_km"] = gdf.apply(calc_distance, axis=1)

# --- 5. Tallennetaan tulos CSV:ksi ---
gdf[["postinumeroalue", "etaisyys_tyopaikkakeskus_km"]].to_csv(output_path, index=False)

print("\n Etäisyydet laskettu ja tallennettu vain tutkimusalueen postinumeroille.")
print(f"Tiedosto tallennettu: {output_path}")
print("\nEsimerkkirivit:")
print(gdf[["postinumeroalue", "etaisyys_tyopaikkakeskus_km"]].head())
PY


#saatujen etäisyyksien liittäminen stataan tiedostossa aineistojen_yhdistely.do




