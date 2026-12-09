**********
*FIGURE A10
**********
use "${directory_data}/shiw_mothers.dta", clear


*Keep women with young kids
preserve
keep if nursery_age_2 ==1 & female==1
keep if anno>=1977 & anno<=1993
keep if qualp3==1
keep if settp9!=8
egen tot_women=count(nquest) 
by eta, s: egen tot_women_eta=count(nquest)
gen share_women=(tot_women_eta/tot_women)*100

collapse share_women, by(eta)

graph twoway connected share_women eta, xtitle("Age") ytitle("Share of women with kids below  3 years old") color(dknavy) msymbol(d)
graph export "${directory_results}/figure_a10a.png", replace
restore


*Keep women with young kids
preserve
keep if nursery_age_2 ==1 & female==1
keep if anno>=1977 & anno<=2010
keep if qualp3==1
keep if settp9!=8
egen tot_women=count(nquest) 
by eta, s: egen tot_women_eta=count(nquest)
gen share_women=(tot_women_eta/tot_women)*100

collapse share_women, by(eta)

graph twoway connected share_women eta, xtitle("Age") ytitle("Share of women with kids below  3 years old") color(dknavy) msymbol(d)
graph export "${directory_results}/figure_a10b.png", replace
restore
