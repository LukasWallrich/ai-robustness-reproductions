**********
*FIGURE A5
**********

*Panels A to C
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist popolazione_residente {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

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


graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-250(50)250, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a5a.png", replace
restore

}



foreach var of varlist popolazione_f popolazione_m {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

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


if "`variable'"=="popolazione_f" local title "figure_a5b"
if "`variable'"=="popolazione_m" local title "figure_a5c"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-150(50)150, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore

}


*Panels D to I
use "${directory_data}/census_asc.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist ul less3_ul {

reghdfe `var' layer1_matched_bomb_1971-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1971")
replace var="3" if regexm(var,"layer1_matched_bomb_1981")
replace var="5" if regexm(var,"layer1_matched_bomb_2001")
replace var="6" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=4 if var==.
replace coef=0 if var==4
sort var

*label values on the x-axis
label define anni  2 "1971" 3 "1981" 4 "1991" 5 "2001" 6 "2011"
label values var anni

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

if "`variable'"=="less3_ul" local title "figure_a5e"
if "`variable'"=="ul" local title "figure_a5d"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(4.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)6, valuelabel) ylabel(-20(5)20, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore

}


foreach var of varlist A_add_ul {


reghdfe `var' layer1_matched_bomb_1971-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1971")
replace var="3" if regexm(var,"layer1_matched_bomb_1981")
replace var="5" if regexm(var,"layer1_matched_bomb_2001")
replace var="6" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=4 if var==.
replace coef=0 if var==4
sort var

*label values on the x-axis
label define anni  2 "1971" 3 "1981" 4 "1991" 5 "2001" 6 "2011"
label values var anni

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

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(4.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)6, valuelabel) ylabel(-20(5)20, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a5g.png", replace
restore

}



foreach var of varlist D_add_ul {


reghdfe `var' layer1_matched_bomb_1971-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1971")
replace var="3" if regexm(var,"layer1_matched_bomb_1981")
replace var="5" if regexm(var,"layer1_matched_bomb_2001")
replace var="6" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=4 if var==.
replace coef=0 if var==4
sort var

*label values on the x-axis
label define anni  2 "1971" 3 "1981" 4 "1991" 5 "2001" 6 "2011"
label values var anni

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

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(4.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)6, valuelabel) ylabel(-100(50)100, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a5h.png", replace
restore

}


foreach var of varlist public_add {

reghdfe `var' layer1_matched_bomb_1971-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1971")
replace var="3" if regexm(var,"layer1_matched_bomb_1981")
replace var="5" if regexm(var,"layer1_matched_bomb_2001")
replace var="6" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=4 if var==.
replace coef=0 if var==4
sort var

*label values on the x-axis
label define anni  2 "1971" 3 "1981" 4 "1991" 5 "2001" 6 "2011"
label values var anni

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

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(4.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)6, valuelabel) ylabel(-40(20)40, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a5i.png", replace
restore

}

foreach var of varlist public_firm {

reghdfe `var' layer1_matched_bomb_1971-layer1_matched_bomb_1981 layer1_matched_bomb_2001-layer1_matched_bomb_2011  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_1971")
replace var="3" if regexm(var,"layer1_matched_bomb_1981")
replace var="5" if regexm(var,"layer1_matched_bomb_2001")
replace var="6" if regexm(var,"layer1_matched_bomb_2011")
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=4 if var==.
replace coef=0 if var==4
sort var

*label values on the x-axis
label define anni  2 "1971" 3 "1981" 4 "1991" 5 "2001" 6 "2011"
label values var anni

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

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(4.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)6, valuelabel) ylabel(-6(2)6, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a5f.png", replace
restore

}

