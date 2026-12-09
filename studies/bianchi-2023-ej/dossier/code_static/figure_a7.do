**********
*FIGURE A7
**********
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Merge info on share of local tributi
preserve
use "${directory_data}/balance_sheets.dta", clear
*Short term effect
foreach var of varlist rev_tributi_tot_cap {
gen `var'_1990=`var' if year==1990
gen `var'_1994=`var' if year==1994
by pro_com, s: egen min_`var'_1990=min(`var'_1990)
drop `var'_1990
rename min_`var'_1990 `var'_1990
by pro_com, s: egen min_`var'_1994=min(`var'_1994)
drop `var'_1994
rename min_`var'_1994 `var'_1994

gen diff_`var'=`var'_1994-`var'_1990
}

keep pro_com diff_rev_tributi_tot_cap
duplicates drop

tempfile policy
save `policy'
restore

merge m:1 pro_com using `policy', keep(1 3)
drop _merge


gen diff_rev_tributi_tot_cap_post=diff_rev_tributi_tot_cap*post


*Yearly
foreach var of varlist diff_rev_tributi_tot_cap {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist attivi_f occupati_f attivi_m occupati_m diff_m_f_attivi diff_m_f_occupati {

ivreghdfe `var' (diff_rev_tributi_tot_cap_1951 diff_rev_tributi_tot_cap_1961 diff_rev_tributi_tot_cap_1971 diff_rev_tributi_tot_cap_1981 diff_rev_tributi_tot_cap_2001 diff_rev_tributi_tot_cap_2011 = layer1_matched_bomb_1951 layer1_matched_bomb_1961 layer1_matched_bomb_1971 layer1_matched_bomb_1981 layer1_matched_bomb_2001 layer1_matched_bomb_2011) if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"diff_rev_tributi_tot_cap_")
replace var="2" if regexm(var,"diff_rev_tributi_tot_cap_1951")
replace var="3" if regexm(var,"diff_rev_tributi_tot_cap_1961")
replace var="4" if regexm(var,"diff_rev_tributi_tot_cap_1971")
replace var="5" if regexm(var,"diff_rev_tributi_tot_cap_1981")
replace var="6" if regexm(var,"diff_rev_tributi_tot_cap_1991")
replace var="7" if regexm(var,"diff_rev_tributi_tot_cap_2001")
replace var="8" if regexm(var,"diff_rev_tributi_tot_cap_2011")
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


     

if "`variable'"=="attivi_f" local title "figure_a7a"
if "`variable'"=="occupati_f" local title "figure_a7b"
if "`variable'"=="attivi_m" local title "figure_a7c"
if "`variable'"=="occupati_m" local title "figure_a7d"
if "`variable'"=="diff_m_f_attivi" local title "figure_a7e"
if "`variable'"=="diff_m_f_occupati" local title "figure_a7f"

graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(6.2, lcolor(maroon) lpattern(dash)) ///
xlabel(2(1)8, valuelabel) ylabel(-4(1)4, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in revenues from local taxes (1994-1990), size(*0.7)) 
graph export "${directory_results}/`title'.png", replace
restore
}
