
*sisältö: Etäisyyksien liittäminen, PAAVO-aineiston liittäminen, Matka-aika -datan liittäminen aineistoon, työpaikkojen massakeskipiste-etäisyyksien liittäminen



*Rautatientorin ja postinumeroalueiden keskipisteiden etäisyyksien liittäminen dataan


import delimited "/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_rautatientori_subset.csv", clear

save "/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_rautatientori_subset.dta", replace

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

merge m:1 postinumero using "/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_rautatientori_subset.dta"

drop _merge
save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", replace






**liitetään paavo-aineisto transaktiodataan****
import excel "paavo_controls_2019.xlsx", sheet("perustiedot") firstrow clear
save paavo_controls_2019.dta, replace

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero_tayd using paavo_controls_2019.dta
/// 9 havaintoa koko aineiston havainnoista postinumeroalueilla, joita ei löydy tilastokeskuksen paavo-datasta. Havaintoja ei syytä poistaa, kuin vasta pienessä osassa analyysiä, jossa näitä kontrolleja käytetään



****erikseen 2019 vuoden zip-asukasluvun lisäys dataan******
*huom: "HKI_ALUE_NEW_vaesto.dta" -käytetään erikseen lisätarkasteluissa väestörajaus sekä väestömäärällä painotus kohdissa, kts. 

import excel "ZIP_vaestomaara_2019.xlsx", firstrow clear
destring postinumero, replace ignore(" ")
save "ZIP_vaestomaara_2019.dta", replace

use "HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using "ZIP_vaestomaara_2019.dta", nogen

save "HKI_ALUE_NEW_vaesto.dta", replace










*******MATKA-AJAT GOOGLE MAPS manuaalisesti************

*päiväksi, jolta matka ajat haetaan valitaan ennen pandemiaa 2019 viimeisen kvartaalin ensimmäinen päivä 1.10.2019. Klo 8.

*---> MATKA-AJAT_postinumero_koordinaatit.xlsx & matka_ajat.xlsx


*liitetään stataan

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

import excel "/Users/sampoav/Desktop/GRADU_DATA/matka_ajat.xlsx", firstrow clear
destring postinumero, replace ignore(" ")

save "/Users/sampoav/Desktop/GRADU_DATA/matka_ajat_temp.dta", replace


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using "/Users/sampoav/Desktop/GRADU_DATA/matka_ajat_temp.dta", keep(master match)

drop _merge

*5 havaintoa STATASSA, joita ei löytynyt excelistä: kyseessä on Suomenlinna, josta matka-aikaa ei kyetty laskea. Ei vaadi toimenpiteitä.

gen ln_matka_aika = ln(matka_aika)
gen ln_matka_aika_ruuhka = ln(matka_aika_ruuhka)

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", replace





*********Työpaikkojen massakeskipisteestä laskettujen etäisyyksien liittäminen stataan**********


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear


import delimited"/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_tyopaikkakeskus_2019.csv", clear

rename postinumeroalue postinumero

tempfile distances
save `distances'

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using `distances'

gen ln_etaisyys_tyopaikkakeskus = log(etaisyys_tyopaikkakeskus_km)

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2_TYOKESKUS.dta", replace












