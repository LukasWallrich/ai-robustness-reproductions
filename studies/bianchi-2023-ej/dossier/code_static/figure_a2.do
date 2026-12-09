**********
*FIGURE A2
**********
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1


gen log_tonnage_bombs=ln(tonnage_bombs_after_arm+((tonnage_bombs_after_arm^2)+1)^(1/2))
foreach var of varlist log_tonnage_bombs {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}

drop if year>=1992

**Pre-trends for reduced form
foreach var of varlist attivi_f occupati_f {

reghdfe `var' log_tonnage_bombs_1951-log_tonnage_bombs_1981 if year<1992, absorb(region_year pro_com ${trends}) cluster(pro_com)

sum `var' if e(sample) & year<1993
local mean: display %6.0f r(mean)
local sd: display %6.0f r(sd)

testparm log_tonnage_bombs_1951-log_tonnage_bombs_1981
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)


local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"log_tonnage_bombs_")
replace var="2" if regexm(var,"log_tonnage_bombs_1951")
replace var="3" if regexm(var,"log_tonnage_bombs_1961")
replace var="4" if regexm(var,"log_tonnage_bombs_1971")
replace var="5" if regexm(var,"log_tonnage_bombs_1981")
replace var="6" if regexm(var,"log_tonnage_bombs_1991")
replace var="7" if regexm(var,"log_tonnage_bombs_2001")
replace var="8" if regexm(var,"log_tonnage_bombs_2011")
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


if "`variable'"=="attivi_f" local title "figure_a2a"
if "`variable'"=="occupati_f" local title "figure_a2b"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) ///
xlabel(2(1)6, valuelabel) ylabel(-40(10)40, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in IHST of tons of explosives dropped during WWII, size(*0.7)) ///
text(-40 3 "Mean dep. var = `mean'; P-value of joint significance = `p'", size(*0.6))
graph export "${directory_results}/`title'.png", replace
restore
}


*Targeted vs Nontargeted
foreach var of varlist attivi_f occupati_f {

reghdfe `var' matched_bomb_1951-matched_bomb_1981 if (matched_bomb==1 | matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.0f r(mean)
local sd: display %6.0f r(sd)

testparm matched_bomb_1951-matched_bomb_1981
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)

local variable="`var'"


*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"matched_bomb_")
replace var="2" if regexm(var,"matched_bomb_1951")
replace var="3" if regexm(var,"matched_bomb_1961")
replace var="4" if regexm(var,"matched_bomb_1971")
replace var="5" if regexm(var,"matched_bomb_1981")
replace var="7" if regexm(var,"matched_bomb_2001")
replace var="8" if regexm(var,"matched_bomb_2011")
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

if "`variable'"=="attivi_f" local title "figure_a2c"
if "`variable'"=="occupati_f" local title "figure_a2d"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black))  ///
xlabel(2(1)6, valuelabel) ylabel(-200(100)300, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in target locations, size(*0.8)) ///
text(-200 3 "Mean dep. var = `mean'; P-value of joint significance = `p'", size(*0.6))
graph export "${directory_results}/`title'.png", replace
restore
}
