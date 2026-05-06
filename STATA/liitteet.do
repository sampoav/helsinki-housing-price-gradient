


*1)Tutkielman Kuva A.1.


*****etäisyysvyöhykkeiden määritys

**etäisyys (km)

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
keep if inrange(vuosi,2018,2019)

lpoly neliohinta etaisyys_km, bw(3) generate(x_hat y_hat)
gen slope = (y_hat - y_hat[_n-1]) / (x_hat - x_hat[_n-1])
gen slope_change = slope - slope[_n-1]
gsort -slope_change

list x_hat slope slope_change in 1/10 if slope_change > 0


*määritetyt vyöhykkeet:
*9,398km ---> 9km
*25,433km ---> 25km



twoway (lpoly neliohinta etaisyys_km, bw(3) lcolor(navy) lwidth(medthick)), xline(9 25, lpattern(dash) lcolor(black)) xtitle("Etäisyys (km)") ytitle("Neliöhinta (€/m²)") legend(off)







*2)Tutkielman Kuva A.2.


******liukuva ka*******


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

* --- 2. Luodaan etäisyyskori (1 km tarkkuudella) ---
gen etaisyys_bin = floor(etaisyys_km)


collapse (mean) kerrostalo rivitalo omakotitalo, by(etaisyys_bin)

* --- 4. Tarkistetaan että osuudet summautuvat oikein ---
gen summa = kerrostalo + rivitalo + omakotitalo
list etaisyys_bin summa if summa < 0.99 | summa > 1.01

* --- 5. Silotetaan osuudet liukuvalla keskiarvolla (7 km ikkuna: 3 km molemmin puolin) ---
tsset etaisyys_bin
tssmooth ma kerrostalo_s = kerrostalo, window(3 1 3)
tssmooth ma rivitalo_s   = rivitalo, window(3 1 3)
tssmooth ma omakotitalo_s = omakotitalo, window(3 1 3)

* --- 6. Lasketaan pinottavat prosenttiosuudet ---
gen y1 = 100 * kerrostalo_s
gen y2 = 100 * (kerrostalo_s + rivitalo_s)
gen y3 = 100 * (kerrostalo_s + rivitalo_s + omakotitalo_s)
gen nolla = 0

* --- 7. Piirretään kuva ---
twoway ///
(rarea y1 nolla etaisyys_bin, color(maroon*0.6)) ///
(rarea y2 y1 etaisyys_bin, color(gs12*0.6)) ///
(rarea y3 y2 etaisyys_bin, color(navy*0.6)) ///
, ///
ytitle("Osuus (%)") ///
xtitle("Etäisyys keskustasta (km)") ///
title("Asuntotyyppien osuudet toteutuneissa asuntokaupoissa") ///
legend(order(1 "Kerrostalot" 2 "Rivitalot" 3 "Omakotitalot") ///
       pos(1) ring(0) region(lstyle(none))) ///
ylabel(0(20)100, format(%3.0f) angle(0)) ///
xlabel(0(5)70) ///
xline(9 25, lpattern(dash) lcolor(black) lwidth(vthin)) ///
graphregion(color(white))






*3)Tutkielman Kuva A.3.


****************VAIN KERROSTALOT**************************

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

********indeksikuvaaja*************

preserve

keep if kerrostalo == 1 /// (69,011 observations deleted)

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






*4)Tutkielman Kuva B.1.


*(Tutkielman Liite B.1.)*
*Löytyy myyntiaikojen muutokset kohdan koodista, tiedosto analyysit.do










*5)Tutkielman Taulukko A.1.



******(1)***********

use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int, ///
  absorb(ym_int) vce(cluster postinumero)



******(2)***********

use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi i.rivitalo i.omakotitalo, ///
  absorb(ym_int) vce(cluster postinumero)



******(3)***********

use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)



********tulokset taulukkoon saadaan ajamalla kunkin regression jälkeen seuraava****


*Periodikohtaiset kertoimet taulukkoon 
  
  
* 2019Q2 = 2019-04 .. 2019-06
lincom (1/3)*(_b[201904.ym_int#c.ln_etaisyys_km] + _b[201905.ym_int#c.ln_etaisyys_km] + _b[201906.ym_int#c.ln_etaisyys_km])

* 2019Q4 = 2019-10 .. 2019-12
lincom (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])

* 2020Q2 = 2020-04 .. 2020-06
lincom (1/3)*(_b[202004.ym_int#c.ln_etaisyys_km] + _b[202005.ym_int#c.ln_etaisyys_km] + _b[202006.ym_int#c.ln_etaisyys_km])

* 2020Q4 = 2020-10 .. 2020-12
lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km])

* 2021Q2 = 2021-04 .. 2021-06
lincom (1/3)*(_b[202104.ym_int#c.ln_etaisyys_km] + _b[202105.ym_int#c.ln_etaisyys_km] + _b[202106.ym_int#c.ln_etaisyys_km])

* 2021Q4 = 2021-10 .. 2021-12
lincom (1/3)*(_b[202110.ym_int#c.ln_etaisyys_km] + _b[202111.ym_int#c.ln_etaisyys_km] + _b[202112.ym_int#c.ln_etaisyys_km])

* 2022Q2 = 2022-04 .. 2022-06
lincom (1/3)*(_b[202204.ym_int#c.ln_etaisyys_km] + _b[202205.ym_int#c.ln_etaisyys_km] + _b[202206.ym_int#c.ln_etaisyys_km])

* 2022Q4 = 2022-10 .. 2022-12
lincom (1/3)*(_b[202210.ym_int#c.ln_etaisyys_km] + _b[202211.ym_int#c.ln_etaisyys_km] + _b[202212.ym_int#c.ln_etaisyys_km])

* 2023Q2 = 2023-04 .. 2023-06
lincom (1/3)*(_b[202304.ym_int#c.ln_etaisyys_km] + _b[202305.ym_int#c.ln_etaisyys_km] + _b[202306.ym_int#c.ln_etaisyys_km])

* 2023Q4 = 2023-10 .. 2023-12
lincom (1/3)*(_b[202310.ym_int#c.ln_etaisyys_km] + _b[202311.ym_int#c.ln_etaisyys_km] + _b[202312.ym_int#c.ln_etaisyys_km])









*6)Tutkielman Taulukko A.2.



*****(1)*******


use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


*Periodikohtaiset kertoimet taulukkoon / kerrostalot referenssinä, joten saadaan suoraan alla
  
  
* 2019Q2 = 2019-04 .. 2019-06
lincom (1/3)*(_b[201904.ym_int#c.ln_etaisyys_km] + _b[201905.ym_int#c.ln_etaisyys_km] + _b[201906.ym_int#c.ln_etaisyys_km])

* 2019Q4 = 2019-10 .. 2019-12
lincom (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])

* 2020Q2 = 2020-04 .. 2020-06
lincom (1/3)*(_b[202004.ym_int#c.ln_etaisyys_km] + _b[202005.ym_int#c.ln_etaisyys_km] + _b[202006.ym_int#c.ln_etaisyys_km])

* 2020Q4 = 2020-10 .. 2020-12
lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km])

* 2021Q2 = 2021-04 .. 2021-06
lincom (1/3)*(_b[202104.ym_int#c.ln_etaisyys_km] + _b[202105.ym_int#c.ln_etaisyys_km] + _b[202106.ym_int#c.ln_etaisyys_km])

* 2021Q4 = 2021-10 .. 2021-12
lincom (1/3)*(_b[202110.ym_int#c.ln_etaisyys_km] + _b[202111.ym_int#c.ln_etaisyys_km] + _b[202112.ym_int#c.ln_etaisyys_km])

* 2022Q2 = 2022-04 .. 2022-06
lincom (1/3)*(_b[202204.ym_int#c.ln_etaisyys_km] + _b[202205.ym_int#c.ln_etaisyys_km] + _b[202206.ym_int#c.ln_etaisyys_km])

* 2022Q4 = 2022-10 .. 2022-12
lincom (1/3)*(_b[202210.ym_int#c.ln_etaisyys_km] + _b[202211.ym_int#c.ln_etaisyys_km] + _b[202212.ym_int#c.ln_etaisyys_km])

* 2023Q2 = 2023-04 .. 2023-06
lincom (1/3)*(_b[202304.ym_int#c.ln_etaisyys_km] + _b[202305.ym_int#c.ln_etaisyys_km] + _b[202306.ym_int#c.ln_etaisyys_km])

* 2023Q4 = 2023-10 .. 2023-12
lincom (1/3)*(_b[202310.ym_int#c.ln_etaisyys_km] + _b[202311.ym_int#c.ln_etaisyys_km] + _b[202312.ym_int#c.ln_etaisyys_km])






*****(2)*******


use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


*Periodikohtaiset kertoimet taulukkoon / rivitalot eli referenssi + rivitalojen oma kerroin
  

*Periodikohtaiset kertoimet taulukkoon (rivitalot)


* 2019Q2 = 2019-04..06
lincom (1/3)*_b[201904.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201904.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201905.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201905.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201906.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201906.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2019Q4 = 2019-10..12
lincom (1/3)*_b[201910.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201910.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201911.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201911.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201912.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201912.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2020Q2 = 2020-04..06
lincom (1/3)*_b[202004.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202004.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202005.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202005.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202006.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202006.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2020Q4 = 2020-10..12
lincom (1/3)*_b[202010.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202010.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202011.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202011.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202012.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202012.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2021Q2 = 2021-04..06
lincom (1/3)*_b[202104.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202104.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202105.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202105.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202106.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202106.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2021Q4 = 2021-10..12
lincom (1/3)*_b[202110.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202110.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202111.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202111.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202112.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202112.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2022Q2 = 2022-04..06
lincom (1/3)*_b[202204.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202204.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202205.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202205.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202206.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202206.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2022Q4 = 2022-10..12
lincom (1/3)*_b[202210.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202210.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202211.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202211.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202212.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202212.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2023Q2 = 2023-04..06
lincom (1/3)*_b[202304.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202304.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202305.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202305.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202306.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202306.ym_int#1.talotyyppi#c.ln_etaisyys_km]

* 2023Q4 = 2023-10..12
lincom (1/3)*_b[202310.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202310.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202311.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202311.ym_int#1.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202312.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202312.ym_int#1.talotyyppi#c.ln_etaisyys_km]




*****(3)*******
use "HKI_ALUE_NEW2.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))


reghdfe ln_neliohinta2 ///
  c.ln_etaisyys_km#i.ym_int##i.talotyyppi ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


*Periodikohtaiset kertoimet taulukkoon / omakotitalot eli referenssi + omakotitalojen oma kerroin
  

*Periodikohtaiset kertoimet taulukkoon (omakotitalot)  


* 2019Q2 = 2019-04..06
lincom (1/3)*_b[201904.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201904.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201905.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201905.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201906.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201906.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2019Q4 = 2019-10..12
lincom (1/3)*_b[201910.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201910.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201911.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201911.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[201912.ym_int#c.ln_etaisyys_km] + (1/3)*_b[201912.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2020Q2 = 2020-04..06
lincom (1/3)*_b[202004.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202004.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202005.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202005.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202006.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202006.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2020Q4 = 2020-10..12
lincom (1/3)*_b[202010.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202010.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202011.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202011.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202012.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202012.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2021Q2 = 2021-04..06
lincom (1/3)*_b[202104.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202104.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202105.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202105.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202106.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202106.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2021Q4 = 2021-10..12
lincom (1/3)*_b[202110.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202110.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202111.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202111.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202112.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202112.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2022Q2 = 2022-04..06
lincom (1/3)*_b[202204.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202204.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202205.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202205.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202206.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202206.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2022Q4 = 2022-10..12
lincom (1/3)*_b[202210.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202210.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202211.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202211.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202212.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202212.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2023Q2 = 2023-04..06
lincom (1/3)*_b[202304.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202304.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202305.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202305.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202306.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202306.ym_int#2.talotyyppi#c.ln_etaisyys_km]

* 2023Q4 = 2023-10..12
lincom (1/3)*_b[202310.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202310.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202311.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202311.ym_int#2.talotyyppi#c.ln_etaisyys_km] ///
    + (1/3)*_b[202312.ym_int#c.ln_etaisyys_km] + (1/3)*_b[202312.ym_int#2.talotyyppi#c.ln_etaisyys_km]









*7)Tutkielman Taulukko A.3.



****Päämallin kertoimet kuten taulukon A.1. kohta (3)*********


****Kerrostalojen kertoimet kuten taulukon A.2. kohta (1)*********



*******************PÄÄMALLI GRADIENTTI 10km-säde*********

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

keep if etaisyys_km <= 10

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)



*Periodikohtaiset kertoimet taulukkoon 
  
  
* 2019Q2 = 2019-04 .. 2019-06
lincom (1/3)*(_b[201904.ym_int#c.ln_etaisyys_km] + _b[201905.ym_int#c.ln_etaisyys_km] + _b[201906.ym_int#c.ln_etaisyys_km])

* 2019Q4 = 2019-10 .. 2019-12
lincom (1/3)*(_b[201910.ym_int#c.ln_etaisyys_km] + _b[201911.ym_int#c.ln_etaisyys_km] + _b[201912.ym_int#c.ln_etaisyys_km])

* 2020Q2 = 2020-04 .. 2020-06
lincom (1/3)*(_b[202004.ym_int#c.ln_etaisyys_km] + _b[202005.ym_int#c.ln_etaisyys_km] + _b[202006.ym_int#c.ln_etaisyys_km])

* 2020Q4 = 2020-10 .. 2020-12
lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_km] + _b[202011.ym_int#c.ln_etaisyys_km] + _b[202012.ym_int#c.ln_etaisyys_km])

* 2021Q2 = 2021-04 .. 2021-06
lincom (1/3)*(_b[202104.ym_int#c.ln_etaisyys_km] + _b[202105.ym_int#c.ln_etaisyys_km] + _b[202106.ym_int#c.ln_etaisyys_km])

* 2021Q4 = 2021-10 .. 2021-12
lincom (1/3)*(_b[202110.ym_int#c.ln_etaisyys_km] + _b[202111.ym_int#c.ln_etaisyys_km] + _b[202112.ym_int#c.ln_etaisyys_km])

* 2022Q2 = 2022-04 .. 2022-06
lincom (1/3)*(_b[202204.ym_int#c.ln_etaisyys_km] + _b[202205.ym_int#c.ln_etaisyys_km] + _b[202206.ym_int#c.ln_etaisyys_km])

* 2022Q4 = 2022-10 .. 2022-12
lincom (1/3)*(_b[202210.ym_int#c.ln_etaisyys_km] + _b[202211.ym_int#c.ln_etaisyys_km] + _b[202212.ym_int#c.ln_etaisyys_km])

* 2023Q2 = 2023-04 .. 2023-06
lincom (1/3)*(_b[202304.ym_int#c.ln_etaisyys_km] + _b[202305.ym_int#c.ln_etaisyys_km] + _b[202306.ym_int#c.ln_etaisyys_km])

* 2023Q4 = 2023-10 .. 2023-12
lincom (1/3)*(_b[202310.ym_int#c.ln_etaisyys_km] + _b[202311.ym_int#c.ln_etaisyys_km] + _b[202312.ym_int#c.ln_etaisyys_km])


****uudiskohteiden poisto******


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear

gen uudiskohde1 = rakennusvuosi >= 2018
keep if uudiskohde1 == 0

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)
  

*Periodikohtaiset kertoimet taulukkoon samalla tavalla kuin yllä*


*****VÄESTÖRAJAUS 5000 as.*********

****2019 vuoden zip-asukasluvun lisäys dataan******

import excel "ZIP_vaestomaara_2019.xlsx", firstrow clear
destring postinumero, replace ignore(" ")
save "ZIP_vaestomaara_2019.dta", replace

use "HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using "ZIP_vaestomaara_2019.dta", nogen

save "HKI_ALUE_NEW_vaesto.dta", replace



*alle 5000 asukkaan postinumerot pois (poistuu n. 25% aineistosta)


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW_vaesto.dta", clear

keep if zip_asukasluku_2019 >= 5000

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_km#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)


*Periodikohtaiset kertoimet taulukkoon samalla tavalla kuin yllä*




***************ZIP väestömäärän painotus**********************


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
  

*Periodikohtaiset kertoimet taulukkoon samalla tavalla kuin yllä*



*******TYÖPAIKKOJEN MASSAKESKIPISTE KESKUSTAN REFERENSSIPISTEEKSI****


*********stataan**********


use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear


import delimited"/Users/sampoav/Desktop/GRADU_DATA/postinumero_etaisyys_tyopaikkakeskus_2019.csv", clear

rename postinumeroalue postinumero

tempfile distances
save `distances'

use "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2.dta", clear
merge m:1 postinumero using `distances'

gen ln_etaisyys_tyopaikkakeskus = log(etaisyys_tyopaikkakeskus_km)

save "/Users/sampoav/Desktop/GRADU_DATA/HKI_ALUE_NEW2_TYOKESKUS.dta", replace



***********työpaikkojen massakeskipiste ydinkeskustana*************


use "HKI_ALUE_NEW2_TYOKESKUS.dta", clear

keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_etaisyys_tyopaikkakeskus#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)

  
*Periodikohtaiset kertoimet taulukkoon
  
  
* 2019Q2 = 2019-04 .. 2019-06
lincom (1/3)*(_b[201904.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201905.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201906.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2019Q4 = 2019-10 .. 2019-12
lincom (1/3)*(_b[201910.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201911.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[201912.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2020Q2 = 2020-04 .. 2020-06
lincom (1/3)*(_b[202004.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202005.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202006.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2020Q4 = 2020-10 .. 2020-12
lincom (1/3)*(_b[202010.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202011.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202012.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2021Q2 = 2021-04 .. 2021-06
lincom (1/3)*(_b[202104.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202105.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202106.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2021Q4 = 2021-10 .. 2021-12
lincom (1/3)*(_b[202110.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202111.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202112.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2022Q2 = 2022-04 .. 2022-06
lincom (1/3)*(_b[202204.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202205.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202206.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2022Q4 = 2022-10 .. 2022-12
lincom (1/3)*(_b[202210.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202211.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202212.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2023Q2 = 2023-04 .. 2023-06
lincom (1/3)*(_b[202304.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202305.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202306.ym_int#c.ln_etaisyys_tyopaikkakeskus])

* 2023Q4 = 2023-10 .. 2023-12
lincom (1/3)*(_b[202310.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202311.ym_int#c.ln_etaisyys_tyopaikkakeskus] + _b[202312.ym_int#c.ln_etaisyys_tyopaikkakeskus])




****MATKA-AIKA*****

use "HKI_ALUE_NEW2.dta", clear


keep if ym >= ym(2018, 1) & ym <= ym(2024, 1)

gen ym_int = 100 * year(dofm(ym)) + month(dofm(ym))



reghdfe ln_neliohinta2 c.ln_matka_aika#i.ym_int ///
  c.ln_asuinala c.rakennusvuosi##c.rakennusvuosi i.rivitalo i.omakotitalo ///
  c.ln_median_income c.median_age c.share_renters c.share_higher_edu, ///
  absorb(ym_int) vce(cluster postinumero)



*Periodikohtaiset kertoimet taulukkoon
  
  
* 2019Q2 = 2019-04 .. 2019-06
lincom (1/3)*(_b[201904.ym_int#c.ln_matka_aika] + _b[201905.ym_int#c.ln_matka_aika] + _b[201906.ym_int#c.ln_matka_aika])

* 2019Q4 = 2019-10 .. 2019-12
lincom (1/3)*(_b[201910.ym_int#c.ln_matka_aika] + _b[201911.ym_int#c.ln_matka_aika] + _b[201912.ym_int#c.ln_matka_aika])

* 2020Q2 = 2020-04 .. 2020-06
lincom (1/3)*(_b[202004.ym_int#c.ln_matka_aika] + _b[202005.ym_int#c.ln_matka_aika] + _b[202006.ym_int#c.ln_matka_aika])

* 2020Q4 = 2020-10 .. 2020-12
lincom (1/3)*(_b[202010.ym_int#c.ln_matka_aika] + _b[202011.ym_int#c.ln_matka_aika] + _b[202012.ym_int#c.ln_matka_aika])

* 2021Q2 = 2021-04 .. 2021-06
lincom (1/3)*(_b[202104.ym_int#c.ln_matka_aika] + _b[202105.ym_int#c.ln_matka_aika] + _b[202106.ym_int#c.ln_matka_aika])

* 2021Q4 = 2021-10 .. 2021-12
lincom (1/3)*(_b[202110.ym_int#c.ln_matka_aika] + _b[202111.ym_int#c.ln_matka_aika] + _b[202112.ym_int#c.ln_matka_aika])

* 2022Q2 = 2022-04 .. 2022-06
lincom (1/3)*(_b[202204.ym_int#c.ln_matka_aika] + _b[202205.ym_int#c.ln_matka_aika] + _b[202206.ym_int#c.ln_matka_aika])

* 2022Q4 = 2022-10 .. 2022-12
lincom (1/3)*(_b[202210.ym_int#c.ln_matka_aika] + _b[202211.ym_int#c.ln_matka_aika] + _b[202212.ym_int#c.ln_matka_aika])

* 2023Q2 = 2023-04 .. 2023-06
lincom (1/3)*(_b[202304.ym_int#c.ln_matka_aika] + _b[202305.ym_int#c.ln_matka_aika] + _b[202306.ym_int#c.ln_matka_aika])

* 2023Q4 = 2023-10 .. 2023-12
lincom (1/3)*(_b[202310.ym_int#c.ln_matka_aika] + _b[202311.ym_int#c.ln_matka_aika] + _b[202312.ym_int#c.ln_matka_aika])


