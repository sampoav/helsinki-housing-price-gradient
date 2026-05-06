#sisältö: Tutkielman Kuva 1., Tutkielman Kuva 2., Tutkielman Kuva 5., Tutkielman Liite C.1.



#Tutkielman Kuva 1.


#matka-aika karttakuva (Tutkielman Kuva 1.)



import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.colors import ListedColormap
from shapely.geometry import Point

# --- 1. Ladataan aineistot ---
postit = gpd.read_file("postinumeroalueet.geojson").to_crs(3067)
pn_kunnat = pd.read_csv("postinumerot_kunnat.csv", sep=";", dtype={"Postinumero": str})
stata_data = pd.read_stata("/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta")

# --- 2. Luodaan postinumero-tasoinen datasetti käyttäen matka_aika ---
matka = (
    stata_data[["postinumero", "matka_aika_ruuhka"]]
    .dropna()
    .groupby("postinumero", as_index=False)
    .mean()
)
matka["postinumero"] = matka["postinumero"].astype(str).str.zfill(5)

# --- 3. Yhdistetään kuntatieto ja matka-aika ---
postit = postit.merge(pn_kunnat, left_on="postinumeroalue", right_on="Postinumero", how="left")
postit = postit.merge(matka, left_on="postinumeroalue", right_on="postinumero", how="left")

# --- 4. Rajataan Helsingin työssäkäyntialue ---
kunnat = [
    "Helsinki", "Sipoo", "Vantaa", "Espoo", "Kauniainen", "Kirkkonummi",
    "Nurmijärvi", "Järvenpää", "Tuusula", "Kerava", "Inkoo", "Siuntio",
    "Lohja", "Karkkila", "Vihti", "Riihimäki", "Hyvinkää",
    "Mäntsälä", "Pornainen", "Askola", "Porvoo"
]
postit_tyoassa = postit[postit["Kunta"].isin(kunnat)].copy()

# --- 5. Luokitellaan matka-aika vyöhykkeiksi ---
bins = [0, 30, 50, postit_tyoassa["matka_aika_ruuhka"].max()]
labels = ["≤30 min", "30–50 min", ">50 min"]
postit_tyoassa["aikavyohyke"] = pd.cut(postit_tyoassa["matka_aika_ruuhka"], bins=bins, labels=labels)

# --- 6. Väriteema: gradun siniset + harmaa ---
colors = ["#003366", "#6897bb", "#D9D9D9"]
custom_cmap = ListedColormap(colors)

# --- 7. Keskustan sijainti ja 30 km sektori ---
cbd = gpd.GeoDataFrame(geometry=[Point(24.941024, 60.171944)], crs="EPSG:4326").to_crs(3067)
circle30 = gpd.GeoDataFrame(geometry=[cbd_point.buffer(30000)], crs=3067)

# --- 8. Rajataan karttanäkymä ---
xmin, ymin, xmax, ymax = postit_tyoassa.total_bounds
buffer = 10000
ax_limits = (xmin - buffer, xmax + buffer, ymin - buffer, ymax + buffer)

# --- 9. Piirretään kartta ---
fig, ax = plt.subplots(figsize=(9, 9))
postit.plot(ax=ax, color="#F5F5F5", edgecolor="#E0E0E0", linewidth=0.2)
postit_tyoassa.plot(
    ax=ax,
    column="aikavyohyke",
    cmap=custom_cmap,
    legend=True,
    edgecolor="#BBBBBB",
    linewidth=0.3,
)

# --- 10. Piirretään vain 30 km sektori (ei overlaytä, ei sisäisiä rajoja) ---
circle30.boundary.plot(ax=ax, color="#555555", linestyle="--", linewidth=0.9)

# --- 11. Keskusta ja selite ---
ax.text(cbd_point.x + 30500, cbd_point.y - 4000, "30 km", fontsize=10, color="#444444")

# --- 12. Asetukset ---
ax.set_xlim(ax_limits[0], ax_limits[1])
ax.set_ylim(ax_limits[2], ax_limits[3])
ax.set_title("Saavutettavuus Helsingin keskustaan normaalina aikana (min)", fontsize=13, pad=15)
ax.axis("off")

# --- 13. legenda ilman reunuksia, kuvan alaosaan ---
legend_elements = [
    Patch(facecolor="#003366", edgecolor="none", label="alle 30 min"),
    Patch(facecolor="#6897bb", edgecolor="none", label="30-50 min"),
    Patch(facecolor="#D9D9D9", edgecolor="none", label="yli 50 min"),
]
leg = ax.legend(
    handles=legend_elements,
    loc="lower center",
    bbox_to_anchor=(0.5, 0.0),
    frameon=False,
    ncol=4,
    fontsize=9,
    handlelength=1.6,
)

# --- 14. Näytetään kartta ---
plt.show()







#Tutkielman Kuva 2.



import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt

# --- 1. Ladataan aineistot ---
postit = gpd.read_file("postinumeroalueet.geojson").to_crs(3067)
pn_kunnat = pd.read_csv("postinumerot_kunnat.csv", sep=";", dtype={"Postinumero": str})

# --- 2. Yhdistetään kuntatieto ---
postit = postit.merge(pn_kunnat, left_on="postinumeroalue", right_on="Postinumero", how="left")

# --- 3. Dissolvo postinumerot kunnittain ---
kunnat_gdf = postit.dissolve(by="Kunta")

# --- 4. Rajaa Helsingin työssäkäyntialue ---
kunnat_tyoassa = [
    "Helsinki", "Sipoo", "Vantaa", "Espoo", "Kauniainen", "Kirkkonummi",
    "Nurmijärvi", "Järvenpää", "Tuusula", "Kerava", "Inkoo", "Siuntio",
    "Lohja", "Karkkila", "Vihti", "Riihimäki", "Hyvinkää",
    "Mäntsälä", "Pornainen", "Askola", "Porvoo"
]
kunnat_tyo = kunnat_gdf[kunnat_gdf.index.isin(kunnat_tyoassa)]

# --- 5. Piirretään kartta ---
fig, ax = plt.subplots(figsize=(8, 8))
kunnat_gdf.plot(ax=ax, color="#F7F7F7", edgecolor="#DDDDDD", linewidth=0.3)
kunnat_tyo.plot(ax=ax, color="#EAEAEA", edgecolor="#999999", linewidth=0.6)
# Helsinki: haaleampi sininen
kunnat_tyo[kunnat_tyo.index == "Helsinki"].plot(ax=ax, color="#1F5EFF", alpha=0.35)

# --- 6. Lisätään kuntien nimet ---
for idx, row in kunnat_tyo.iterrows():
    x, y = row.geometry.centroid.x, row.geometry.centroid.y
    ax.text(
        x, y, idx,
        fontsize=6,
        ha="center",
        va="center",
        color="#111111",     # lähes musta, selkeä
        fontweight="medium"
    )

# --- 7. Rajaus karttaan ---
xmin, ymin, xmax, ymax = kunnat_tyo.total_bounds
buffer = 10000
ax.set_xlim(xmin - buffer, xmax + buffer)
ax.set_ylim(ymin - buffer, ymax + buffer)

# --- 8. Tyyli ---
ax.set_title("Helsingin työssäkäyntialue kuntanimillä (2019)", fontsize=12, color="#222222")
ax.axis("off")

plt.savefig("fig_hki_tyoassa_kuntanimet_haalea_sininen.pdf", bbox_inches="tight")
plt.show()



#zoomattu kartta


import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt
from shapely.geometry import Point

# --- 1. Ladataan aineistot ---
postit = gpd.read_file("postinumeroalueet.geojson").to_crs(3067)
pn_kunnat = pd.read_csv("postinumerot_kunnat.csv", sep=";", dtype={"Postinumero": str})

# --- 2. Yhdistetään kuntatieto ---
postit = postit.merge(pn_kunnat, left_on="postinumeroalue", right_on="Postinumero", how="left")

# --- 3. Rajataan Helsinki ja lähialueet ---
kunnat_ymparilla = ["Helsinki", "Espoo", "Vantaa", "Sipoo"]
alue = postit[postit["Kunta"].isin(kunnat_ymparilla)]
hki = alue[alue["Kunta"] == "Helsinki"]

# --- 4. Rautatientorin sijainti ---
rautatientori_wgs84 = Point(24.941024, 60.171944)
rautatientori = gpd.GeoDataFrame(geometry=[rautatientori_wgs84], crs=4326).to_crs(3067)

# --- 5. Piirretään kartta ---
fig, ax = plt.subplots(figsize=(7.5, 7.5))

# Ympäröivät kunnat taustalle
alue[alue["Kunta"] != "Helsinki"].plot(ax=ax, color="#E6E6E6", edgecolor="#C0C0C0", linewidth=0.3)

# Helsinki sinisenä
hki.plot(ax=ax, color="#5C8CFF", alpha=0.45, edgecolor="#666666", linewidth=0.4)

# Rautatientori maroon-pisteenä
rautatientori.plot(ax=ax, color="#993333", markersize=45, zorder=5)

# --- 6. Rajaus: vain Helsinki näkyy kokonaan, ympäriltä vähän marginaalia ---
xmin, ymin, xmax, ymax = hki.total_bounds
ax.set_xlim(xmin - 4000, xmax + 4000)
ax.set_ylim(ymin - 4000, ymax + 4000)

# --- 7. Tyyli ---
ax.set_title("Helsingin alue ja Rautatientorin sijainti", fontsize=12, color="#222222")
ax.axis("off")

plt.savefig("fig_helsinki_zoom_kokonaan.pdf", bbox_inches="tight")
plt.show()







#Tutkielman Kuva 5.


#alkuosa analyysistä tehty statassa, kts. analyysit.do



import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt

# Lue geojson, hintamuutokset ja yhdistelytiedosto
geo = gpd.read_file("postinumeroalueet.geojson")
df = pd.read_csv("hintamuutokset_yhdistetyt.csv")
postialue_map = pd.read_csv("postinumero_yhdistely.csv", dtype=str)

# Puhdista sarakeotsikot
postialue_map.columns = postialue_map.columns.str.strip()
postialue_map[["postinumero", "yhdistetty_alue"]] = postialue_map["postinumero;yhdistetty_alue"].str.split(";", expand=True)
postialue_map["postinumero"] = postialue_map["postinumero"].str.zfill(5)

# Lisää yhdistetty_alue geo-tiedostoon
geo["postinumeroalue"] = geo["postinumeroalue"].str.strip()
geo = geo.merge(postialue_map, left_on="postinumeroalue", right_on="postinumero", how="left")

# Liitä ln_muutos
geo_merged = geo.merge(df, left_on="yhdistetty_alue", right_on="alue_id", how="left")

**************

# Lue postinumero-kunta-mapping (esim. postinumerot_kunnat.csv)
postikunnat = pd.read_csv("postinumerot_kunnat.csv", dtype=str)
postikunnat.columns = postikunnat.columns.str.strip()
postikunnat[["postinumero", "kunta"]] = postikunnat["Postinumero;Kunta"].str.split(";", expand=True)
postikunnat["postinumero"] = postikunnat["postinumero"].str.zfill(5)

# Liitä kuntatieto geo-tietoon
geo = geo.merge(postikunnat, left_on="postinumeroalue", right_on="postinumero", how="left")

**************

# Lisää kuntatieto geo_mergediin liittymällä postinumeroalueen kautta
geo_merged = geo_merged.merge(
    postikunnat[["postinumero", "kunta"]],
   left_on="postinumeroalue",
    right_on="postinumero",
    how="left"
)

**************

# Lista halutuista kunnista
halutut_kunnat = [
    "Helsinki", "Vantaa", "Espoo", "Kauniainen", "Kerava", "Sipoo", "Kirkkonummi",
    "Nurmijärvi", "Tuusula", "Järvenpää", "Porvoo", "Pornainen", "Askola", "Mäntsälä",
    "Hyvinkää", "Riihimäki", "Vihti", "Karkkila", "Siuntio", "Lohja", "Inkoo"
]

# Suodata geo ja geo_merged haluttuihin kuntiin
geo_kunnat = geo[geo["kunta"].isin(halutut_kunnat)].copy()
geo_merged_kunnat = geo_merged[geo_merged["kunta"].isin(halutut_kunnat)].copy()


**************


fig, ax = plt.subplots(figsize=(10, 10))

# Harmaat alueet: koko haluttu alue
geo_kunnat.plot(ax=ax, color="lightgrey", edgecolor="white")

# Väritetyt alueet: joissa ln_muutos on mukana
geo_merged_kunnat.dropna(subset=["ln_muutos"]).plot(
    column="ln_muutos", ax=ax, legend=True,
    cmap="RdYlGn", edgecolor="black", linewidth=0.3,
    vmin=-0.20, vmax=0.20
)

plt.title("Hintamuutos 2019Q4–2020Q4 (ln-muutos)", fontsize=14)
plt.axis("off")
plt.tight_layout()
plt.show()

**************


import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.colors as colors
from shapely.geometry import Point

# 1. Lue aineistot
geo = gpd.read_file("postinumeroalueet.geojson")
df = pd.read_csv("hintamuutokset_yhdistetyt.csv")
postialue_map = pd.read_csv("postinumero_yhdistely.csv", dtype=str)

# 2. Esikäsittely: yhdistä postinumerot yhdistetyille aluetunnuksille
postialue_map.columns = postialue_map.columns.str.strip()
postialue_map[["postinumero", "yhdistetty_alue"]] = postialue_map["postinumero;yhdistetty_alue"].str.split(";", expand=True)
postialue_map["postinumero"] = postialue_map["postinumero"].str.zfill(5)
geo["postinumeroalue"] = geo["postinumeroalue"].str.strip()
geo = geo.merge(postialue_map, left_on="postinumeroalue", right_on="postinumero", how="left")

# 3. Liitä ln_muutos
geo = geo.merge(df, left_on="yhdistetty_alue", right_on="alue_id", how="left")

# 4. Projektio metriikkaan (ETRS-TM35FIN)
geo_proj = geo.to_crs(epsg=3067)

# 5. Rautatientorin sijainti
rautatientori = gpd.GeoDataFrame(
    geometry=[Point(24.941024, 60.171944)],
    crs="EPSG:4326"
).to_crs(epsg=3067)

center_x, center_y = rautatientori.geometry.x[0], rautatientori.geometry.y[0]

# 6. Rajaus 20 km säteelle
buffer = 20000  # metriä
xlim = (center_x - buffer, center_x + buffer)
ylim = (center_y - buffer, center_y + buffer)

# 7. Väriasteikko
vmin, vmax = -0.20, 0.20
norm = colors.TwoSlopeNorm(vmin=vmin, vcenter=0, vmax=vmax)

# 8. Piirrä kartta
fig, ax = plt.subplots(figsize=(10, 10))

# Harmaat alueet ilman hintadataa
geo_proj[geo_proj["ln_muutos"].isna()].plot(
    ax=ax, color="lightgrey", edgecolor="white", linewidth=0.3
)

# Väritetyt alueet, joilla on ln_muutos
geo_proj.dropna(subset=["ln_muutos"]).plot(
    column="ln_muutos", ax=ax, cmap="RdYlGn", edgecolor="black",
    linewidth=0.5, legend=True, norm=norm,
    legend_kwds={
        "label": "Log-muotoinen hintamuutos 2019Q4–2020Q4",
        "orientation": "vertical", "shrink": 0.6, "pad": 0.02
    }
)

# Rautatientori mustalla pisteellä
ax.scatter(center_x, center_y, color="black", s=30, zorder=5)

ax.set_xlim(xlim)
ax.set_ylim(ylim)
plt.title("Hintamuutokset 2019Q4–2020Q4 (n. 20 km säde Rautatientorilta)", fontsize=14)
plt.axis("off")
plt.tight_layout()
plt.show()








#Tutkielman Liite C.1.



import geopandas as gpd
import pandas as pd
import matplotlib.pyplot as plt
from shapely.geometry import Point, LineString

# --- 1. Ladataan aineistot ---
postit = gpd.read_file("postinumeroalueet.geojson").to_crs(3067)
pn_kunnat = pd.read_csv("postinumerot_kunnat.csv", sep=";", dtype={"Postinumero": str})

# --- 2. Yhdistetään kuntatieto ---
postit = postit.merge(pn_kunnat, left_on="postinumeroalue", right_on="Postinumero", how="left")

# --- 3. Rajataan Helsinki ja ympäröivät kunnat ---
kunnat_ymparilla = ["Helsinki", "Espoo", "Vantaa", "Sipoo"]
alue = postit[postit["Kunta"].isin(kunnat_ymparilla)]
hki = alue[alue["Kunta"] == "Helsinki"]

# --- 4. Pisteet ---
rautatientori = Point(24.941024, 60.171944)
keskipiste = Point(24.947493, 60.195893)

pisteet = gpd.GeoDataFrame({
    "nimi": ["Rautatientori", "Työpaikkaintensiteetin keskipiste"],
    "color": ["#993333", "#1F5EFF"]
}, geometry=[rautatientori, keskipiste], crs=4326).to_crs(3067)

# --- 5. Etäisyysviiva ja laskenta ---
line = LineString(pisteet.geometry)
distance_m = pisteet.geometry[0].distance(pisteet.geometry[1])  # metreinä (CRS 3067)
distance_km = distance_m / 1000
midpoint = line.interpolate(0.5, normalized=True)

# --- 6. Piirretään kartta ---
fig, ax = plt.subplots(figsize=(7, 7))

# Ympäröivät alueet valkoisena
alue[alue["Kunta"] != "Helsinki"].plot(ax=ax, color="white", edgecolor="#CCCCCC", linewidth=0.4)

# Helsinki harmaana
hki.plot(ax=ax, color="#D9D9D9", edgecolor="#666666", linewidth=0.5)

# Etäisyysviiva
ax.plot(*line.xy, color="#888888", linewidth=0.8, linestyle="--", zorder=3)

# Pisteet
for i, row in pisteet.iterrows():
    ax.scatter(
        row.geometry.x, row.geometry.y,
        color=row["color"], s=65, zorder=5, edgecolor="white", linewidth=0.6
    )

# Etäisyysteksti keskelle
ax.text(
    midpoint.x, midpoint.y,
    f"{distance_km:.2f} km",
    fontsize=8,
    color="#555555",
    ha="center",
    va="center",
    bbox=dict(facecolor="white", edgecolor="none", alpha=0.7, pad=0.3)
)

# Rajaus
xmin, ymin, xmax, ymax = hki.total_bounds
ax.set_xlim(xmin - 4000, xmax + 4000)
ax.set_ylim(ymin - 4000, ymax + 4000)

# Tyylit
ax.set_title("Rautatientori ja työpaikkaintensiteetin massakeskipiste Helsingissä", fontsize=12, color="#222222")
ax.axis("off")

plt.savefig("fig_helsinki_kaksi_keskustapistetta_etaisyys.pdf", bbox_inches="tight")
plt.show()







