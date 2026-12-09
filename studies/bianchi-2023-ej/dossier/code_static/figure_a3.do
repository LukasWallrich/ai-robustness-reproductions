**********
*FIGURE A3
**********
use "${directory_data}/balance_sheets.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist rev_tributi_tot_cap rev_trasferimenti_tot_cap {

reghdfe `var' layer1_matched_bomb_1990 layer1_matched_bomb_1991 layer1_matched_bomb_1993-layer1_matched_bomb_2010  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year pro_com year ${trends}) cluster(pro_com)

local variable="`var'"

*Plot the coefficients
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var=subinstr(var,"layer1_matched_bomb_","",.)
destring var, replace force
drop if var==.

*Missing values are zeros
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}


local nn=_N+1
set obs `nn'
replace var=1992 if var==.
replace coef=0 if var==1992
sort var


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

if "`variable'"=="rev_tributi_tot_cap" local title "figure_a3a"
if "`variable'"=="rev_trasferimenti_tot_cap" local title "figure_a3b"


graph twoway (rcap ci_upper ci_lower var, color(dknavy)) ///
(scatter coef var, color(dknavy) lpatter(solid) symbol("s")), yline(0, lcolor(black)) xline(1992.5, lcolor(maroon) lpattern(dash)) xlabel(1990(2)2010, valuelabel) ylabel(-60(20)60, format(%6.0f)) legend(off) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace
restore

}
