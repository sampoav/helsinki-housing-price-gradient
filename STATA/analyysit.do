*1)Tutkielman Taulukko 1.



****** Paneeli A. Koko aineisto**********

tabstat neliohinta velaton_hinta asuinala rakennusvuosi huoneita ///
        myyntiaikapv etaisyys_km, ///
    stat(mean sd p10 p50 p90) ///
    columns(statistics)



********* Paneeli B. Kerrostalot*********

tabstat neliohinta velaton_hinta asuinala rakennusvuosi huoneita ///
        myyntiaikapv etaisyys_km ///
    if kerrostalo == 1, ///
    stat(mean sd p10 p50 p90) ///
    columns(statistics)



************ Paneeli C. Pientalot**********

tabstat neliohinta velaton_hinta asuinala rakennusvuosi huoneita ///
        myyntiaikapv etaisyys_km ///
    if rivitalo == 1 | omakotitalo == 1, ///
    stat(mean sd p10 p50 p90) ///
    columns(statistics)


*****havaintomäärät*******

count
count if kerrostalo == 1
count if rivitalo == 1 | omakotitalo == 1












*2)Tutkielman Kuva 3.



*********** A) Neliöhintojen jakaumat asuntotyypeittäin**********



use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

gen asuntotyyppi = .
replace asuntotyyppi = 1 if kerrostalo == 1
replace asuntotyyppi = 2 if omakotitalo == 1 | rivitalo == 1
label define tyyppilabel 1 "Kerrostalo" 2 "Pientalo"
label values asuntotyyppi tyyppilabel


twoway ///
(histogram neliohinta if asuntotyyppi == 1, start(100) width(250) color(%30) frequency) ///
(histogram neliohinta if asuntotyyppi == 2, start(100) width(250) color(%70) frequency), ///
legend(label(1 "Kerrostalo") label(2 "Pientalo")) ///
title("Neliöhintojen jakauma havaintomäärän mukaan") ///
ytitle("Havaintojen määrä") ///
xlabel(, format(%9.0f)) ///
ylabel(, angle(horizontal))






******** B) Asuntokauppojen määrä kuukaudessa***********

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

collapse (count) kauppoja=ln_neliohinta2, by(ym)
tsset ym, monthly
gen kauppoja_ma12 = (L0.kauppoja + L1.kauppoja + L2.kauppoja + L3.kauppoja + L4.kauppoja + L5.kauppoja + L6.kauppoja + L7.kauppoja + L8.kauppoja + L9.kauppoja + L10.kauppoja + L11.kauppoja) / 12
label var kauppoja_ma12 "12 kk liukuva keskiarvo"
	
twoway ///
    (bar  kauppoja ym, barwidth(0.9)) ///
    (line kauppoja_ma12 ym), ///
    xline(722 746, lpattern(dash) lcolor(gs8) lwidth(medthin)) ///
    ytitle("Kauppojen lukumäärä") ///
    title("Asuntokauppojen määrä kuukaudessa") ///
    xlabel(684(6)779, format(%tm) angle(45)) ///
    xtitle("Kuukausi") ///
    graphregion(color(white)) ///
    legend(order(1 "Kuukausi" 2 "12 kk liukuva KA"))







*3)Tutkielman Kuva 4.


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
******** D) Kaikki vyöhykkeet, indeksi (tammikuu 2017 = 100)*************
preserve
gen alue = .
replace alue = 1 if etaisyys_km < 9
replace alue = 2 if etaisyys_km >= 9 & etaisyys_km <= 25
replace alue = 3 if etaisyys_km > 25
label define alue 1 "Alle 9 km" 2 "9–25 km" 3 "Yli 25 km"
label values alue alue

collapse (mean) neliohinta, by(alue ym)
sort alue ym
gen base = .
bysort alue (ym): replace base = neliohinta if ym == tm(2017m1)
bysort alue (ym): replace base = base[_n-1] if missing(base)
gen index = (neliohinta / base) * 100



twoway ///
(line index ym if alue==1, lcolor(navy) lwidth(thick)) ///
(line index ym if alue==2, lcolor(orange) lpattern(dash) lwidth(thick)) ///
(line index ym if alue==3, lcolor(midblue) lpattern(shortdash) lwidth(thick)) ///
, ///
ylabel(90(10)130, angle(0)) ///
xlabel(684(12)779) ///
xline(722, lcolor(gs1) lpattern(solid) lwidth(medthick)) ///
xline(746, lcolor(gs1) lpattern(dash)  lwidth(medthick)) ///
xscale(range(684 785)) ///
ytitle("Indeksi") ///
xtitle("Kuukausi") ///
title("Neliöhintojen kehitys etäisyysvyöhykkeittäin, indeksi (2017m1 = 100)") ///
legend(order(1 "Alle 9 km" 2 "9–25 km" 3 "Yli 25 km") ///
position(1) ring(0) region(lstyle(none))) ///
graphregion(color(white))

*****************************************

restore
preserve

gen alue = .
replace alue = 1 if etaisyys_km < 9
replace alue = 2 if etaisyys_km >= 9 & etaisyys_km <= 25
replace alue = 3 if etaisyys_km > 25
label define alue 1 "Alle 9 km" 2 "9–25 km" 3 "Yli 25 km"
label values alue alue

collapse (mean) neliohinta, by(alue ym)

******** A) Keskusta (alle 9 km)*************

twoway (line neliohinta ym if alue==1, lcolor(maroon) lwidth(thick)), ///
       title("Neliöhinnan kehitys - Keskusta (<9km)") ///
       ytitle("Neliöhinta (€/m²)") ///
       xlabel(684(12)779, format(%tm)) ///
       xtitle("Kuukausi") ///
	   xline(722, lcolor(gs1) lpattern(solid) lwidth(medthick)) ///
	   xline(746, lcolor(gs1) lpattern(dash)  lwidth(medthick)) ///
	   xscale(range(684 780))

******** B) Esikaupunki (9-25 km)*************

twoway (line neliohinta ym if alue==2, lcolor(maroon) lwidth(thick)), ///
       title("Neliöhinnan kehitys - Esikaupunki (9-25km)") ///
       ytitle("Neliöhinta (€/m²)") ///
       xlabel(684(12)779, format(%tm)) ///
       xtitle("Kuukausi") ///
	   xline(722, lcolor(gs1) lpattern(solid) lwidth(medthick)) ///
	   xline(746, lcolor(gs1) lpattern(dash)  lwidth(medthick)) ///
	   xscale(range(684 780))

******** C) Reuna-alue (yli 25 km)*************

twoway (line neliohinta ym if alue==3, lcolor(maroon) lwidth(thick)), ///
       title("Neliöhinnan kehitys - Reuna-alue (>25km)") ///
       ytitle("Neliöhinta (€/m²)") ///
       xlabel(684(12)779, format(%tm)) ///
       xtitle("Kuukausi") ///
	   xline(722, lcolor(gs1) lpattern(solid) lwidth(medthick)) ///
	   xline(746, lcolor(gs1) lpattern(dash)  lwidth(medthick)) ///
	   xscale(range(684 780))






*4)Tutkielman Kuva 6.



use "HKI_ALUE_NEW2.dta", clear

gen period = .
replace period = 0 if vuosi == 2019 & kvartaali == 239
replace period = 1 if vuosi == 2020 & kvartaali == 243
drop if missing(period)

drop if myyntiaikapv <= 0 /// (80 observations deleted)
drop if myyntiaikapv > 1825 /// (547 observations deleted)
/// rajataan tässä tarkastelussa selvästi virheelliset arvot pois eli negatiiviset myyntipäivät sekä yli 5v ylittävät
gen log_dom = log(myyntiaikapv)

collapse (median) log_dom (count) obs=log_dom, by(postinumero period)

reshape wide log_dom obs, i(postinumero) j(period)

gen change_log_dom = log_dom1 - log_dom0

****alla olevaa riviä muutetaan halutun havaintorajan asettamiseksi (Tutkielman liite B.1.):**

*gen include = (obs0 >= 10 & obs1 >= 10)
*gen include = (obs0 >= 20 & obs1 >= 20)

gen include = (obs0 >= 1 & obs1 >= 1)

save log_dom_change_by_postinumero.dta, replace


use "HKI_ALUE_NEW2.dta", clear


keep postinumero etaisyys_km
duplicates drop

save etaisyys_temp.dta, replace

use log_dom_change_by_postinumero.dta, clear
merge 1:1 postinumero using etaisyys_temp.dta

keep if _merge == 3
drop _merge

histogram etaisyys_km if include == 1, width(1) percent ///
    title("Etäisyysjakauma: mukana olevat postinumeroalueet") ///
    xtitle("Etäisyys keskustasta (km)")


*279 postinumeroaluetta jäi, kun määritettiin, että Q4 2019 ja 2020 pitää olla vähintään 1 havaintoa/ zip kumpanakin ajankohtana

*178 postinumeroaluetta jäi, kun määritettiin, että Q4 2019 ja 2020 pitää olla vähintään 10 havaintoa/ zip kumpanakin ajankohtana

*115 postinumeroaluetta jäi, kun määritettiin, että Q4 2019 ja 2020 pitää olla vähintään 20 havaintoa/ zip kumpanakin ajankohtana

gen log_etaisyys = log(etaisyys_km)


twoway ///
(scatter change_log_dom log_etaisyys if include == 1, mcolor(gs8)) ///
(lfit change_log_dom log_etaisyys if include == 1, lcolor(black)), ///
title("Muutos myyntiaikojen mediaanissa ja etäisyys keskustasta") ///
ytitle("Logaritminen muutos DOM (2020 Q4 – 2019 Q4)") ///
xtitle("Log(etäisyys keskustasta (km))") ///
legend(off)


use log_dom_change_by_postinumero.dta, clear
merge 1:1 postinumero using etaisyys_temp.dta
keep if _merge == 3
drop _merge
keep if include == 1
gen log_etaisyys = log(etaisyys_km)

xtile etaryhma = log_etaisyys, n(10)
collapse (mean) log_etaisyys change_log_dom, by(etaryhma)
save keskipisteet.dta, replace



use log_dom_change_by_postinumero.dta, clear
merge 1:1 postinumero using etaisyys_temp.dta
keep if _merge == 3
drop _merge
keep if include == 1
gen log_etaisyys = log(etaisyys_km)

tempfile paaaineisto
save `paaaineisto'

use keskipisteet.dta, clear
gen lahde = "keskipiste"
tempfile keskipisteet
save `keskipisteet'

use `paaaineisto', clear
gen lahde = "pisteet"
append using `keskipisteet'

twoway ///
(scatter change_log_dom log_etaisyys if lahde == "pisteet", mcolor(gs12) msize(small)) ///
(scatter change_log_dom log_etaisyys if lahde == "keskipiste", msymbol(O) msize(medium) mcolor(black)) ///
(lfit change_log_dom log_etaisyys if lahde == "pisteet", lcolor(black)), ///
title("Muutos myyntiaikojen mediaanissa ja etäisyys keskustasta") ///
ytitle("Logaritminen muutos DOM (2020 Q4 – 2019 Q4)") ///
xtitle("Log(etäisyys keskustasta (km))") ///
legend(off)


twoway ///
(scatter change_log_dom log_etaisyys if lahde == "pisteet", mcolor(gs12) msize(small)) ///
(scatter change_log_dom log_etaisyys if lahde == "keskipiste", msymbol(O) msize(medium) mcolor(black)) ///
(lfitci change_log_dom log_etaisyys if lahde == "pisteet", lcolor(black)), ///
title("Myyntiajan muutoksen suhde etäisyyteen keskustasta") ///
ytitle("Muutos log(myyntiajassa)") ///
xtitle("Etäisyys (km)") ///
xlabel(`=log(1)' "1" ///
        `=log(2)' "2" ///
        `=log(5)' "5" ///
        `=log(10)' "10" ///
        `=log(20)' "20" ///
        `=log(40)' "40" ///
        `=log(70)' "70", labsize(small)) ///
legend(off)


******lasketaan muutokset tietyillä etäisyyksillä sovitteen avulla*******

reg change_log_dom log_etaisyys if lahde=="pisteet"

display (exp(_b[_cons]) - 1)*100

display _b[_cons] + _b[log_etaisyys]*log(10)
display (exp(_b[_cons] + _b[log_etaisyys]*log(10)) - 1)*100

display _b[_cons] + _b[log_etaisyys]*log(50)
display (exp(_b[_cons] + _b[log_etaisyys]*log(50)) - 1)*100


*vähintään 1 havaito per kvartaali:
*0km: +4.4%
*10km: -8,7%
*50km: -16,8%


*vähintään 10 havaitoa per kvartaali:
*0km: -11,1%
*10km: -14.1%
*50km: -16,1%

*vähintään 20 havaitoa per kvartaali:
*0km: -5,5%
*10km: -11,4%
*50km: -15,3%








*5)Tutkielman Kuva 7.


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 70 /// (26 observations deleted)
gen bin5 = ceil(etaisyys_km / 5) * 5
replace bin5 = 70 if bin5 > 70

gen neliohinta_ennen = .
replace neliohinta_ennen = neliohinta if inrange(kvartaali, 233, 239)

gen neliohinta_jalkeen = .
replace neliohinta_jalkeen = neliohinta if inrange(kvartaali, 241, 247)

graph box neliohinta_ennen neliohinta_jalkeen, ///
    over(bin5, label(angle(0))) ///
    box(1, color(maroon)) ///
    box(2, color(navy)) ///
    legend(order(1 "2018Q2 – 2019Q4" 2 "2020Q2 – 2021Q4")) ///
    ytitle("Neliöhinta (€/m²)") ///
    b1title("Etäisyys keskustasta (km)") ///
    title("Hintojen jakauma etäisyyden ja ajanjakson mukaan") ///
    ylabel(0(2000)12000, format(%9.0gc)) ///
    nooutside ///
    scheme(s1color)







*6)Tutkielman Kuva 8.



*rajaus 50km, jotta havaintomäärä riittävä
*koko aineisto bw 2
*kerrostalot bw 3
*pientalot bw 3



*****A) Neliöhinnan ja etäisyyden suhde (kaikki)******


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 50

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243

drop if missing(periodi)


twoway ///
(lpolyci neliohinta etaisyys_km if periodi == 1, ///
    bw(2) lcolor(navy) lpattern(solid) lwidth(medthick) ///
    fcolor(navy%50)) ///
(lpolyci neliohinta etaisyys_km if periodi == 2, ///
    bw(2) lcolor(maroon) lpattern(solid) lwidth(medthick) ///
    fcolor(maroon%50)), ///
xtitle("Etäisyys (km)") ///
ytitle("Neliöhinta (€/m²)") ///
legend(order(2 "Ennen pandemiaa" 4 "Pandemian jälkeen")) ///
scheme(s1color)


*****C) Neliöhinnan ja etäisyyden suhde (kerrostalot)******


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 50
keep if kerrostalo == 1

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243

drop if missing(periodi)


twoway ///
(lpolyci neliohinta etaisyys_km if periodi == 1, ///
    bw(3) lcolor(navy) lpattern(solid) lwidth(medthick) ///
    fcolor(navy%50)) ///
(lpolyci neliohinta etaisyys_km if periodi == 2, ///
    bw(3) lcolor(maroon) lpattern(solid) lwidth(medthick) ///
    fcolor(maroon%50)), ///
xtitle("Etäisyys (km)") ///
ytitle("Neliöhinta (€/m²)") ///
legend(order(2 "Ennen pandemiaa" 4 "Pandemian jälkeen")) ///
scheme(s1color)



***** E) Neliöhinnan ja etäisyyden suhde (pientalot)******


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 50
keep if etaisyys_km >= 7 

gen pientalo = rivitalo | omakotitalo
keep if pientalo == 1

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243

drop if missing(periodi)


twoway ///
(lpolyci neliohinta etaisyys_km if periodi == 1, ///
    bw(3) lcolor(navy) lpattern(solid) lwidth(medthick) ///
    fcolor(navy%50)) ///
(lpolyci neliohinta etaisyys_km if periodi == 2, ///
    bw(3) lcolor(maroon) lpattern(solid) lwidth(medthick) ///
    fcolor(maroon%50)), ///
xtitle("Etäisyys (km)") ///
ytitle("Neliöhinta (€/m²)") ///
legend(order(2 "Ennen pandemiaa" 4 "Pandemian jälkeen")) ///
scheme(s1color)


****tässä osuudessa hyödynnetään kernel-regressiota kvartaalien välisten erojen tarkasteluun ja arvioidut hintaerot margins-komennolla 3km välein. Tässä "vain" 50 uudelleenotosta, jotta laskenta tapahtuisi suhteellisen nopeasti (laskenta 3–5 tuntia)****


***** B) Hintamuutos (kaikki)******


use "HKI_ALUE_NEW2.dta", clear
keep if inrange(etaisyys_km,0,50)

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243
drop if missing(periodi)

npregress kernel neliohinta etaisyys_km i.periodi, ///
    vce(bootstrap, reps(50) seed(12345))
	

margins r.periodi, at(etaisyys_km=(0(3)50)) ///
    vce(bootstrap, reps(50) seed(12345))

marginsplot, recast(line) recastci(rarea) ///
    ciopts(color(gs12%40)) plotopts(lcolor(black) lwidth(medthick)) ///
    yline(0, lpattern(dot)) ///
    xtitle("Etäisyys (km)") ///
    ytitle("Erotus (€/m²)") ///
    title("Epäparametrinen erotuskäyrä, koko aineisto, 3km välein") ///
    scheme(s1mono)



***** D) Hintamuutos (kerrostalot)******


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 50
keep if kerrostalo == 1

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243

drop if missing(periodi)

npregress kernel neliohinta etaisyys_km i.periodi, ///
    vce(bootstrap, reps(50) seed(12345))
	

margins r.periodi, at(etaisyys_km=(0(3)50)) ///
    vce(bootstrap, reps(50) seed(12345))

marginsplot, recast(line) recastci(rarea) ///
    ciopts(color(gs12%40)) plotopts(lcolor(black) lwidth(medthick)) ///
    yline(0, lpattern(dot)) ///
    xtitle("Etäisyys (km)") ///
    ytitle("Erotus (€/m²)") ///
    title("Epäparametrinen erotuskäyrä, kerrostalot, 3km välein") ///
    scheme(s1mono)



***** F) Hintamuutos (pientalot)******


use "HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 50
keep if etaisyys_km >= 7 
gen pientalo = rivitalo | omakotitalo
keep if pientalo == 1

gen periodi = .
replace periodi = 1 if kvartaali == 239
replace periodi = 2 if kvartaali == 243

drop if missing(periodi)

npregress kernel neliohinta etaisyys_km i.periodi, ///
    vce(bootstrap, reps(50) seed(12345))

********7 kilometristä alkaen*********

margins r.periodi, at(etaisyys_km=(7(3)50)) ///
    vce(bootstrap, reps(50) seed(12345))
	

marginsplot, recast(line) recastci(rarea) ///
    ciopts(color(gs12%40)) plotopts(lcolor(black) lwidth(medthick)) ///
    yline(0, lpattern(dot)) ///
    xtitle("Etäisyys (km)") ///
    ytitle("Erotus (€/m²)") ///
    title("Epäparametrinen erotuskäyrä, pientalot, 3km välein") ///
    scheme(s1mono)








*7)Tutkielman Kuva 9.


****Päämallin regression, luottamusvälien määritys ja piirto****


use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

  
  
	
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti päämalli", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))





*8)Tutkielman Kuva 10.


******* A) Rivitaloasuntojen ja kerrostaloasuntojen hintagradientit ***********


use "HKI_ALUE_NEW2.dta", clear
keep if ym >= ym(2018,1) & ym <= ym(2024,1)
gen ym_int = 100*year(dofm(ym)) + month(dofm(ym))

capture confirm variable talotyyppi
if _rc {
    gen byte talotyyppi = .
    replace talotyyppi = 0 if kerrostalo==1
    replace talotyyppi = 1 if rivitalo==1
    replace talotyyppi = 2 if omakotitalo==1
    label define tt 0 "kerrostalo" 1 "rivitalo" 2 "omakotitalo"
    label values talotyyppi tt
}


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

***KERROSTALOT - kuukausigradienttien ja luottamusvälien määritys ja tallennus**

preserve
parmest, norestore
keep if regexm(parm, "ym_int#c\.ln_etaisyys_km$")

gen str6 ym_str = regexs(1) if regexm(parm, "([0-9]{6})")
destring ym_str, gen(ym_int_val)
gen year   = floor(ym_int_val/100)
gen month  = ym_int_val - 100*year
gen ymdate = ym(year, month)
format ymdate %tm
sort ymdate


gen ub_k = estimate + 1.96*stderr
gen lb_k = estimate - 1.96*stderr
replace lb_k = min(lb_k, ub_k)
replace ub_k = max(lb_k, ub_k)
drop if missing(ymdate, estimate, lb_k, ub_k)

keep ymdate estimate lb_k ub_k
rename estimate est_k
tempfile kerros
save `kerros', replace
restore

*RIVITALOT – kuukausigradienttien määritys ja luottamusvälit ja tallennus


levelsof ym_int, local(months)

tempname results
tempfile rivigradients
postfile `results' int(ymdate) double(est se lb ub) using `rivigradients', replace

foreach m of local months {
    quietly lincom ///
        `m'.ym_int#c.ln_etaisyys_km ///
      + `m'.ym_int#1.talotyyppi#c.ln_etaisyys_km

    local est = r(estimate)
    local se  = r(se)
    local lb  = r(lb)         
    local ub  = r(ub)

    local yr = floor(`m'/100)
    local mo = `m' - 100*`yr'
    local tmc = ym(`yr', `mo')

    post `results' (`tmc') (`est') (`se') (`lb') (`ub')
}
postclose `results'

use `rivigradients', clear
format ymdate %tm
drop if missing(ymdate, est, lb, ub)
bys ymdate: keep if _n==1
isid ymdate, sort

replace lb = min(lb, ub)
replace ub = max(lb, ub)


***YHDISTETÄÄN JA PIIRRETÄÄN KUVAAJA***


merge 1:1 ymdate using `kerros', keep(match) nogen keepusing(est_k lb_k ub_k)

order ymdate est lb ub est_k lb_k ub_k
sort ymdate

twoway ///
  (rarea ub_k lb_k ymdate, sort color(gs14) lcolor(none) ///
     legend(label(1 "Kerrostalot 95% CI"))) ///
  (line  est_k ymdate, lcolor(maroon) lwidth(medthick) ///
     legend(label(2 "Kerrostalot (kuukausi)"))) ///
  (rarea ub lb ymdate,  sort color(gs10) lcolor(none) ///
     legend(label(3 "Rivitalot 95% CI"))) ///
  (line  est ymdate,    lcolor(navy) lwidth(medthick) ///
     legend(label(4 "Rivitalot (kuukausi)"))) ///
  (scatter est ymdate,  msymbol(circle) mcolor(navy) msize(small) ///
     legend(label(5 "Rivitalot estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientit: kerrostalot vs. rivitalot (kuukausitaso)") ///
  yline(0, lpattern(dash)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  xlabel(`=ym(2018,1)'(6)`=ym(2024,1)', format(%tm) angle(45)) ///
  legend(order(1 2 3 4 5) pos(3) col(1))
  
  



******* B) Omakotitalojen ja kerrostaloasuntojen hintagradientit ***********



use "HKI_ALUE_NEW2.dta", clear
keep if ym >= ym(2018,1) & ym <= ym(2024,1)
gen ym_int = 100*year(dofm(ym)) + month(dofm(ym))

capture confirm variable talotyyppi
if _rc {
    gen byte talotyyppi = .
    replace talotyyppi = 0 if kerrostalo==1
    replace talotyyppi = 1 if rivitalo==1
    replace talotyyppi = 2 if omakotitalo==1
    label define tt 0 "kerrostalo" 1 "rivitalo" 2 "omakotitalo"
    label values talotyyppi tt
}


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

***KERROSTALOT - kuukausigradienttien ja luottamusvälien määritys ja tallennus**

preserve
parmest, norestore
keep if regexm(parm, "ym_int#c\.ln_etaisyys_km$")

gen str6 ym_str = regexs(1) if regexm(parm, "([0-9]{6})")
destring ym_str, gen(ym_int_val)
gen year   = floor(ym_int_val/100)
gen month  = ym_int_val - 100*year
gen ymdate = ym(year, month)
format ymdate %tm
sort ymdate


gen ub_k = estimate + 1.96*stderr
gen lb_k = estimate - 1.96*stderr
replace lb_k = min(lb_k, ub_k)
replace ub_k = max(lb_k, ub_k)
drop if missing(ymdate, estimate, lb_k, ub_k)

keep ymdate estimate lb_k ub_k
rename estimate est_k
tempfile kerros
save `kerros', replace
restore

*OMAKOTITALOT – kuukausigradienttien määritys ja luottamusvälit ja tallennus

levelsof ym_int, local(months)

tempname results
tempfile omagradients
postfile `results' int(ymdate) double(est se lb ub) using `omagradients', replace

foreach m of local months {
    quietly lincom ///
        `m'.ym_int#c.ln_etaisyys_km ///
      + `m'.ym_int#2.talotyyppi#c.ln_etaisyys_km

    local est = r(estimate)
    local se  = r(se)
    local lb  = r(lb)         
    local ub  = r(ub)

    local yr = floor(`m'/100)
    local mo = `m' - 100*`yr'
    local tmc = ym(`yr', `mo')

    post `results' (`tmc') (`est') (`se') (`lb') (`ub')
}
postclose `results'

use `omagradients', clear
format ymdate %tm
drop if missing(ymdate, est, lb, ub)
bys ymdate: keep if _n==1
isid ymdate, sort

replace lb = min(lb, ub)
replace ub = max(lb, ub)

***YHDISTETÄÄN JA PIIRRETÄÄN KUVAAJA***

merge 1:1 ymdate using `kerros', keep(match) nogen keepusing(est_k lb_k ub_k)

order ymdate est lb ub est_k lb_k ub_k
sort ymdate

twoway ///
  (rarea ub_k lb_k ymdate, sort color(gs14) lcolor(none) ///
     legend(label(1 "Kerrostalot 95% CI"))) ///
  (line  est_k ymdate, lcolor(maroon) lwidth(medthick) ///
     legend(label(2 "Kerrostalot (kuukausi)"))) ///
  (rarea ub lb ymdate,  sort color(gs10) lcolor(none) ///
     legend(label(3 "Omakotitalot 95% CI"))) ///
  (line  est ymdate,    lcolor(navy) lwidth(medthick) ///
     legend(label(4 "Omakotitalot (kuukausi)"))) ///
  (scatter est ymdate,  msymbol(circle) mcolor(navy) msize(small) ///
     legend(label(5 "Omakotitalot estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientit: kerrostalot vs. omakotitalot (kuukausitaso)") ///
  yline(0, lpattern(dash)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  xlabel(`=ym(2018,1)'(6)`=ym(2024,1)', format(%tm) angle(45)) ///
  legend(order(1 2 3 4 5) pos(3) col(1))







*9)Tutkielman Kuva 11.


***A) Päämalli (vertailukohta)****


use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

  
  
	
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti päämalli", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))

  


*****B) Kerrostaloasunnot********


use "HKI_ALUE_NEW2.dta", clear
keep if ym >= ym(2018,1) & ym <= ym(2024,1)
gen ym_int = 100*year(dofm(ym)) + month(dofm(ym))

capture confirm variable talotyyppi
if _rc {
    gen byte talotyyppi = .
    replace talotyyppi = 0 if kerrostalo==1
    replace talotyyppi = 1 if rivitalo==1
    replace talotyyppi = 2 if omakotitalo==1
    label define tt 0 "kerrostalo" 1 "rivitalo" 2 "omakotitalo"
    label values talotyyppi tt
}


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  
  
**********KERROSTALOT KUVAAJAN PIIRTO***********************'

parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti kerrostalot", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))


******C) Etäisyysrajaus (10 km:n säde)*************


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 10

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


	
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti päämalli - 10km säde", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))




****D) uudiskohteet poistettu******


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

gen uudiskohde1 = rakennusvuosi >= 2018
keep if uudiskohde1 == 0

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  
  
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti uudiskohderajaus", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))

  


******** E) Vähintään 5000 asukkaan postinumerot***********


****2019 vuoden zip-asukasluvun lisäys dataan******

import excel "ZIP_vaestomaara_2019.xlsx", firstrow clear
destring postinumero, replace ignore(" ")
save "ZIP_vaestomaara_2019.dta", replace

use "HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using "ZIP_vaestomaara_2019.dta", nogen

save "HKI_ALUE_NEW_vaesto.dta", replace


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW_vaesto.dta", clear

keep if zip_asukasluku_2019 >= 5000

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  
  
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti yli 5000as zip", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))





********* F) Väestöpainotus********


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW_vaesto.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))

drop if zip_asukasluku_2019 == 0 | missing(zip_asukasluku_2019)
*(1 observation deleted)


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu ///
  [aw = zip_asukasluku_2019], ///
  absorb(ym_int) vce(cluster postinumero)
  
  
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_km")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_km")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti väestöpainotus", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))




****** G) Työpaikkakeskus ydinkeskustana*******


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear


import delimited"/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_tyopaikkakeskus_2019.csv", clear

rename postinumeroalue postinumero

tempfile distances
save `distances'

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using `distances'

gen ln_etaisyys_tyopaikkakeskus = log(etaisyys_tyopaikkakeskus_km)

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2_TYOKESKUS.dta", replace


use "HKI_ALUE_NEW2_TYOKESKUS.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_tyopaikkakeskus#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

  
  
	
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_etaisyys_tyopaikkakeskus")

gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_etaisyys_tyopaikkakeskus")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti työpaikkakeskus", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))





******** H) Matka-aika etäisyyden mittana**********


use "HKI_ALUE_NEW2.dta", clear


keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_matka_aika#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

  
parmest, norestore

keep if strpos(parm, "ym_int#c.ln_matka_aika")
gen str6 _mstr = regexs(1) if regexm(parm, "([0-9]{6}).*ym_int#c\.ln_matka_aika")

destring _mstr, gen(ym_int_val)

gen int year  = floor(ym_int_val/100)
gen int month = ym_int_val - 100*year
gen tm = ym(year, month)
format tm %tm

sort tm
gen ub = estimate + 1.96*stderr
gen lb = estimate - 1.96*stderr
label var estimate "Estimaatit"
label var ub "Luottamusväli"

local start = ym(2018,1)
local end   = ym(2024,1)
	   
twoway ///
  (rarea ub lb tm, color(gs12) legend(label(1 "Luottamusväli"))) ///
  (line estimate tm, lcolor(maroon) lwidth(medthick)) ///
  (scatter estimate tm, msymbol(square) mcolor(maroon) legend(label(3 "Estimaatit"))), ///
  ytitle("Hintajousto etäisyyden suhteen") ///
  xtitle("Kuukausi") ///
  title("Hintagradientti (matka-aika)", size(medlarge)) ///
  xline(`=ym(2020,3)', lpattern(solid)) ///
  text(-0.015 `=ym(2020,3)' "2020m3", place(e) size(small)) ///
  xlabel(`start'(6)`end', format(%tm) angle(45))
  






*10)Tutkielman Taulukko 2.


*Gradienttien muutokset taulukko (Tutkielman Taulukko 2.)

*PÄÄMALLI

use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  

lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])	 
	 

*KERROSTALOT

use "HKI_ALUE_NEW2.dta", clear
keep if ym >= ym(2018,1) & ym <= ym(2024,1)
gen ym_int = 100*year(dofm(ym)) + month(dofm(ym))

capture confirm variable talotyyppi
if _rc {
    gen byte talotyyppi = .
    replace talotyyppi = 0 if kerrostalo==1
    replace talotyyppi = 1 if rivitalo==1
    replace talotyyppi = 2 if omakotitalo==1
    label define tt 0 "kerrostalo" 1 "rivitalo" 2 "omakotitalo"
    label values talotyyppi tt
}


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  

lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])
	 
	
	
	
*RIVITALOT


lincom ///
(1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
+ (1/3)*(_b[202010.ym_int#1.talotyyppi#c.ln_etaisyys_km] + _b[202011.ym_int#1.talotyyppi#c.ln_etaisyys_km] + _b[202012.ym_int#1.talotyyppi#c.ln_etaisyys_km]) ///
- ((1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km]) ///
+ (1/3)*(_b[201910.ym_int#1.talotyyppi#c.ln_etaisyys_km] + _b[201911.ym_int#1.talotyyppi#c.ln_etaisyys_km] + _b[201912.ym_int#1.talotyyppi#c.ln_etaisyys_km]))





*OMAKOTITALOT

lincom ///
(1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
+ (1/3)*(_b[202010.ym_int#2.talotyyppi#c.ln_etaisyys_km] + _b[202011.ym_int#2.talotyyppi#c.ln_etaisyys_km] + _b[202012.ym_int#2.talotyyppi#c.ln_etaisyys_km]) ///
- ((1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km]) ///
+ (1/3)*(_b[201910.ym_int#2.talotyyppi#c.ln_etaisyys_km] + _b[201911.ym_int#2.talotyyppi#c.ln_etaisyys_km] + _b[201912.ym_int#2.talotyyppi#c.ln_etaisyys_km]))




*ETÄISYYSRAJAUS 10KM


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 10

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])



	 
*UUDISKOHDERAJAUS


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

gen tekninen_uudiskohde = rakennusvuosi >= 2018
keep if tekninen_uudiskohde == 0

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])




*MIN 5000 ASUKASTA ZIP


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW_vaesto.dta", clear

keep if zip_asukasluku_2019 >= 5000

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])
	 




	 
*VÄESTÖPAINOTUS

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW_vaesto.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))

drop if zip_asukasluku_2019 == 0 | missing(zip_asukasluku_2019)
*(1 observation deleted)


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu ///
  [aw = zip_asukasluku_2019], ///
  absorb(ym_int) vce(cluster postinumero)


lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])





	 
*TYÖPAIKKAKESKUS


use "HKI_ALUE_NEW2_TYOKESKUS.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_tyopaikkakeskus#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  
  
lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202011.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202012.ym_int#c.ln_etaisyys_tyopaikkakeskus]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201911.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201912.ym_int#c.ln_etaisyys_tyopaikkakeskus])
	 
	 
	 
*MATKA-AIKA


use "HKI_ALUE_NEW2.dta", clear


keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))

reghdfe ln_neliohinta2 c.ln_matka_aika#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  
  
lincom (1/3)*(_b[202010.ym_int#c.ln_matka_aika] + _b[202011.ym_int#c.ln_matka_aika] + _b[202012.ym_int#c.ln_matka_aika]) ///
     - (1/3)*(_b[201910.ym_int#c.ln_matka_aika] + _b[201911.ym_int#c.ln_matka_aika] + _b[201912.ym_int#c.ln_matka_aika])


