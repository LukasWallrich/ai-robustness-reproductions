**********
*FIGURE A6
**********

*Panels A and B
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist cap_attivi_f cap_occupati_f {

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


if "`variable'"=="cap_attivi_f" local title "figure_a6a"
if "`variable'"=="cap_occupati_f" local title "figure_a6b"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-6(2)6, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore
}


*Panels C and D
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

*Gen above-median, top-tertile, and top-quartile of shares of younger parents
xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(10)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91

gen above_median_proprieta=(share_ab_proprieta_91>5 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(3)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_tert_proprieta=(share_ab_proprieta_91>2 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(4)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_quart_proprieta=(share_ab_proprieta_91>3 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91

gen layer1_post_med_propr=layer1_match_post*above_median_proprieta
gen med_propr_post=above_median_proprieta*post
gen layer1_post_ter_propr=layer1_match_post*top_tert_proprieta
gen ter_propr_post=top_tert_proprieta*post
gen layer1_post_quar_propr=layer1_match_post*top_quart_proprieta
gen quar_propr_post=top_quart_proprieta*post


drop layer1_matched_bomb_1951-layer1_matched_bomb_2011

foreach var of varlist layer1_matched_bomb {
gen `var'_51=`var'*yd1
gen `var'_61=`var'*yd2
gen `var'_71=`var'*yd3
gen `var'_81=`var'*yd4
gen `var'_91=`var'*yd5
gen `var'_01=`var'*yd6
gen `var'_11=`var'*yd7
}



foreach var of varlist cap_attivi_f cap_occupati_f {

reghdfe `var' layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & above_median_proprieta==1, absorb(region_year pro_com region_year pro_com alt_year rural_year pop_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_51")
replace var="3" if regexm(var,"layer1_matched_bomb_61")
replace var="4" if regexm(var,"layer1_matched_bomb_71")
replace var="5" if regexm(var,"layer1_matched_bomb_81")
replace var="7" if regexm(var,"layer1_matched_bomb_01")
replace var="8" if regexm(var,"layer1_matched_bomb_11")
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


if "`variable'"=="cap_attivi_f" local title "figure_a6c"
if "`variable'"=="cap_occupati_f" local title "figure_a6d"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-8(2)8, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore

}



*Panels E and F
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

*Gen above-median, top-tertile, and top-quartile of shares of younger parents
xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(10)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91

gen above_median_proprieta=(share_ab_proprieta_91>5 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(3)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_tert_proprieta=(share_ab_proprieta_91>2 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(4)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_quart_proprieta=(share_ab_proprieta_91>3 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


gen layer1_post_med_propr=layer1_match_post*above_median_proprieta
gen med_propr_post=above_median_proprieta*post
gen layer1_post_ter_propr=layer1_match_post*top_tert_proprieta
gen ter_propr_post=top_tert_proprieta*post
gen layer1_post_quar_propr=layer1_match_post*top_quart_proprieta
gen quar_propr_post=top_quart_proprieta*post


drop layer1_matched_bomb_1951-layer1_matched_bomb_2011

foreach var of varlist layer1_matched_bomb {
gen `var'_51=`var'*yd1
gen `var'_61=`var'*yd2
gen `var'_71=`var'*yd3
gen `var'_81=`var'*yd4
gen `var'_91=`var'*yd5
gen `var'_01=`var'*yd6
gen `var'_11=`var'*yd7
}


foreach var of varlist cap_attivi_f cap_occupati_f {

reghdfe `var' layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & above_median_proprieta==1, absorb(region_year pro_com alt_year rural_year pop_year) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var="2" if regexm(var,"layer1_matched_bomb_51")
replace var="3" if regexm(var,"layer1_matched_bomb_61")
replace var="4" if regexm(var,"layer1_matched_bomb_71")
replace var="5" if regexm(var,"layer1_matched_bomb_81")
replace var="7" if regexm(var,"layer1_matched_bomb_01")
replace var="8" if regexm(var,"layer1_matched_bomb_11")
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


if "`variable'"=="cap_attivi_f" local title "figure_a6e"
if "`variable'"=="cap_occupati_f" local title "figure_a6f"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-8(2)8, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/`title'.png", replace

restore
}
