***********
*FIGURE A14
***********
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

*Additional controls
gen mp_total_post=marshall_plan_aid_total*post 
gen mp_private_post=marshall_plan_aid_private*post
gen mp_building_post=marshall_plan_aid_buildings*post

foreach var of varlist attivi_f occupati_f {

*No controls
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


reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 mp_total_post  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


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


if "`variable'"=="attivi_f" local title "figure_a14a"
if "`variable'"=="occupati_f" local title "figure_a14d"

graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-80(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Control for total MP aid") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/`title'.png", replace
restore


*MP buildings
reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 mp_building_post  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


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


if "`variable'"=="attivi_f" local title "figure_a14b"
if "`variable'"=="occupati_f" local title "figure_a14e"


graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-80(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Control for MP aid for building reconstruction") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore



*MP private buildings
reghdfe `variable' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011 mp_private_post  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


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


if "`variable'"=="attivi_f" local title "figure_a14c"
if "`variable'"=="occupati_f" local title "figure_a14f"

graph twoway (rcap ci_upper ci_lower var if rob==1, color(dknavy)) ///
(scatter coef var if rob==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower var if rob==0, lpattern(dash) color("249 93 106")) ///
(scatter coef var if rob==0, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-80(20)80, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Control for MP aid for reconstruction of private buildings") label(4 "Baseline") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore
}

