***********
*FIGURE A17
***********

*Panel A
use "${directory_data}/census_8mila.dta", clear

*Drop capoluogo
drop if capoluogo==1

global trends alt_year rural_year pop_year

foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore


reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(cod_pro)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Cluster at province level") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a17a.png", replace
restore
}

*Panel C
foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore


reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(province_year pro_com ${trends}) cluster(pro_com)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Province-year trends") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a17c.png", replace
restore
}


*Panels D and E
foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore


reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends} montano_year litorale_year) cluster(pro_com)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "More geographic trends") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a17d.png", replace
restore



reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends} vani_year share_uiu_high_year) cluster(pro_com)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "More RE trends") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a17e.png", replace
restore
}


*Panel G
foreach var of varlist attivi_f {

*Baseline
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.7" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.7" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.7" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.7" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.7" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.7" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.7 if var==.
replace coef=0 if var==5.7
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore

}

foreach var of varlist attivi_f {

*Quintiles
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_quint_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.8" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.8" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.8" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.8" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.8" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.8 if var==.
replace coef=0 if var==5.8
sort var

*tempfile
tempfile quintiles_`variable'
save `quintiles_`variable''
restore

}


foreach var of varlist attivi_f {

*Quartiles
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_quart_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile quartiles_`variable'
save `quartiles_`variable''
restore

}


foreach var of varlist attivi_f {

reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_tert_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=3
append using  `baseline_`variable''
replace rob=0 if rob==.
append using `quintiles_`variable''
replace rob=1 if rob==.
append using `quartiles_`variable''
replace rob=2 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy) ) ///
(scatter coef var if rob==1,  lpatter(solid) color(dknavy) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==2, color(emerald) ) ///
(scatter coef var if rob==2,  lpatter(dot) color(emerald) symbol("X")) ///
(rcap ci_upper ci_lower var if rob==3, color(sienna)) ///
(scatter coef var if rob==3, lpatter("--..") color(sienna) symbol("o")) ///
(rcap ci_upper ci_lower var if rob==0, color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") lpattern(dash) symbol("d")), ///
yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(2) order(8 2 4 6) label(2 "Quintiles") label(4 "Quartiles") label(6 "Tertiles") label(8 "Deciles") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a17g.png", replace
restore
}


*Panel F
foreach var of varlist cap_attivi_f {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_tert_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore

reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_tert_year vani_year share_uiu_high_year) cluster(pro_com)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-8(2)8, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "More RE trends") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a17f.png", replace
restore
}


*Panel H
foreach var of varlist cap_attivi_f {

*Baseline
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.7" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.7" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.7" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.7" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.7" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.7" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.7 if var==.
replace coef=0 if var==5.7
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore

}

foreach var of varlist cap_attivi_f {

*Quintiles
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_quint_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.8" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.8" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.8" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.8" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.8" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.8 if var==.
replace coef=0 if var==5.8
sort var

*tempfile
tempfile quintiles_`variable'
save `quintiles_`variable''
restore

}


foreach var of varlist cap_attivi_f {

*Quartiles
reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_quart_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile quartiles_`variable'
save `quartiles_`variable''
restore

}


foreach var of varlist cap_attivi_f {

reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com alt_year rural_year pop_tert_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=3
append using  `baseline_`variable''
replace rob=0 if rob==.
append using `quintiles_`variable''
replace rob=1 if rob==.
append using `quartiles_`variable''
replace rob=2 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy) ) ///
(scatter coef var if rob==1,  lpatter(solid) color(dknavy) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==2, color(emerald) ) ///
(scatter coef var if rob==2,  lpatter(dot) color(emerald) symbol("X")) ///
(rcap ci_upper ci_lower var if rob==3, color(sienna)) ///
(scatter coef var if rob==3, lpatter("--..") color(sienna) symbol("o")) ///
(rcap ci_upper ci_lower var if rob==0, color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") lpattern(dash) symbol("d")), ///
yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-8(2)8, format(%6.0f)) legend(ring(0) pos(11) col(2) order(8 2 4 6) label(2 "Quintiles") label(4 "Quartiles") label(6 "Tertiles") label(8 "Deciles") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a17h.png", replace
restore
}



*Panel B
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

tab region_year, gen(regy)
tab pop_year, g(pop_year_d)
tab alt_year, g(alt_year_d)
tab rural_year, g(rural_year_d)


foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="1.9" if regexm(var,"layer1_matched_bomb_1951")
replace var="2.9" if regexm(var,"layer1_matched_bomb_1961")
replace var="3.9" if regexm(var,"layer1_matched_bomb_1971")
replace var="4.9" if regexm(var,"layer1_matched_bomb_1981")
replace var="6.9" if regexm(var,"layer1_matched_bomb_2001")
replace var="7.9" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=5.9 if var==.
replace coef=0 if var==5.9
sort var

*tempfile
tempfile baseline_`variable'
save `baseline_`variable''
restore


reg2hdfespatial `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 regy* pop_year_d* rural_year_d* alt_year_d* if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), timevar(year) panelvar(pro_com) lat(lat) lon(lng) distcutoff(1000) lagcutoff(20)


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1951")
replace var="3" if regexm(var,"layer1_matched_bomb_1961")
replace var="4" if regexm(var,"layer1_matched_bomb_1971")
replace var="5" if regexm(var,"layer1_matched_bomb_1981")
replace var="7" if regexm(var,"layer1_matched_bomb_2001")
replace var="8" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=6 if var==.
replace coef=0 if var==6
sort var

*label values on the x-axis
label define anni  2 "1951" 3 "1961" 4 "1971" 5 "1981" 6 "1991" 7 "2001" 8 "2011"
label values var anni

*Append baseline
gen rob=1
append using `baseline_`variable''
replace rob=0 if rob==.


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-100(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Spatial HAC") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a17b.png", replace
restore
}
