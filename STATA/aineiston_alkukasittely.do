*1) Tuodaan Hintaseurantapalvelusta ladattu data (HKI_ALUE_NEW.csv) sisään ja suoritetaan välttämättömät puhdistukset


clear all
set more off

import delimited "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW.csv", clear varnames(1) encoding(utf-8)

******poistetaan datasta muut kuin asuntotyypit: autotallit, liikerakennukset, parkkipaikat, varastot, vapaa-ajan asunnot (8,574 observations deleted)****

keep if inlist(kohdetyyppi, ///
    "Erillistalo", "Kerrostalo", "Luhtitalo", "Omakotitalo", ///
    "Paritalo", "Pienkerrostalo", "Puutalo", "Rivitalo")

****lisätään etunollat postinumeroihin***********
gen postinumero_tayd = string(postinumero, "%05.0f")


*******asuinala**********
gen asuinala_new = subinstr(asuinala, ",", ".", .)
destring asuinala_new, generate(asuinala_num) force
drop asuinala asuinala_new
rename asuinala_num asuinala

*******velaton hinta**********

gen velaton_hinta_new = subinstr(velaton_hinta, ",", ".", .)
destring velaton_hinta_new, generate(velaton_hinta_num) force
drop velaton_hinta_new

drop velaton_hinta
rename velaton_hinta_num velaton_hinta

********neliohinta*************

gen neliohinta_calc = velaton_hinta / asuinala

list velaton_hinta asuinala neliohinta neliohinta_calc if missing(neliohinta_calc) & !missing(neliohinta) /// ei osumia eli ei ole havaintoja, joissa neliöhinta löytyisi vaikka joko asuinala tai velaton hinta puuttuu*********

drop neliohinta
rename neliohinta_calc neliohinta

******kaupan päivämäärä*********

gen kaupanpvm_new = date(kaupanpvm, "YMD")
/// 11kpl havainnosta puuttuu kaupan päivämäärä
format kaupanpvm_new %td
drop kaupanpvm
rename kaupanpvm_new kaupanpvm

gen vuosi = year(kaupanpvm)
gen kuukausi = month(kaupanpvm)
gen ym = ym(vuosi, kuukausi)
format ym %tm
/// dataa on aikaväliltä 4.1.2010-5.12.2024


gen ln_neliohinta2 = ln(neliohinta)
gen ln_velatonhinta = ln(velaton_hinta)
gen ln_asuinala = ln(asuinala)



******luodaan talotyyppi-dummyt*******

gen kerrostalo = inlist(kohdetyyppi, "Kerrostalo", "Luhtitalo", "Puutalo", "Pienkerrostalo")
gen rivitalo   = inlist(kohdetyyppi, "Rivitalo", "Paritalo")
gen omakotitalo = inlist(kohdetyyppi, "Omakotitalo", "Erillistalo")

*yllä olevan luokittelun lähtökohtana käytän Oikotien asuntohaun asuntotyyppejä (Oikotie, n.d.). Tarkempi kuvaus tutkielman liitteen taulukossa B.1.

/// Havaintoja alunperin 357058
/// Poistetaan muut kuin asuntotyypit 357058-8574= 348484


*****UUTEEN DATASETTIIN**********

****rajataan aikaväli tutkimukseeni sopivaksi 2017m1-2024m12*****
keep if inrange(kaupanpvm, td(01jan2017), td(30nov2024)) /// (155,113 observations deleted)

*jäljellä 193 371 havaintoa

*****poistetaan täysin identtiset havainnot*******
duplicates drop /// 718 observations deleted

*jäljellä 192 653 havaintoa

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", replace


*****neliöhinta******************
///ylärajaksi 25000€/m2 perustuen jakauman tarkasteluun; tämän jälkeen vain yksittäisiä irtonaisia havaintoja ja 23.6.2025 oikotie kalleimmat havaitut neliöhinnat noin 22000€.
/// alarajaksi 100€/m2 perustuen jakauman tarkasteluun ja oikotiessä tutkittavalta alueelta löytyneisiin alhaisimpiin neliöhintoihin n. 180€/m2. Maltillinen raja, ei sulje pois todellisia havaintoja

keep if neliohinta >= 100 /// (55 observations deleted)
keep if neliohinta <= 25000 /// (320 observations deleted)
/// yhteensä poistui 375/192653=0,19%

*******asuinala*********
keep if asuinala >= 10 /// (4 observations deleted)
keep if asuinala <= 1000 /// (6 observations deleted)

*nämä rajaukset perustuvat selkeästi virheellisesti syötettyjen arvojen poistoon (asuinkelvottomat ja kohteet jotka ei ole tarkoitettu asuinkäyttöön)


*lopullinen analyyseissä käytettävä aineisto: N=192 336
*duplikaattien ja neliöhinnan sekä asuinalan rajausten mukana poistettiin yhteensä 1103 havaintoa vastaten 1103/193371=0,0057 eli 0,6% alkuperäisestä.

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", replace
