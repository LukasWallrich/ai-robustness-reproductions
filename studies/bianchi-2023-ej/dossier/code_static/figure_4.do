***********
*FIGURE   4
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year


foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {
	
global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

global initial_dummy=${initial_year}+1


reghdfe ${variable} layer1_matched_bomb_${initial_dummy}-layer1_matched_bomb_1992 layer1_matched_bomb_${initial_dummy}_20_25-layer1_matched_bomb_1992_45_50 layer1_match_20_25-layer1_match_45_50 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year} & anno_riferimento<1993, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)
sum ${variable} if e(sample) & anno_riferimento<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)


*Graphs
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var=subinstr(var,"layer1_matched_bomb_","",.)
split var, parse("_")
drop if var2==""
drop var
rename var1 var
destring var, replace force
drop if var==.

*Missing values are zero
foreach var of varlist coef stderr ci_lower ci_upper {
replace `var'=. if `var'==0
}

local nn=_N+1
set obs `nn'
replace var=${initial_year} if var==.
replace var2="30" if var2==""
replace coef=0 if var==${initial_year}
sort var

local nn=_N+1
set obs `nn'
replace var=${initial_year} if var==.
replace var2="35" if var2==""
replace coef=0 if var==${initial_year}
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

if "${variable}"=="tot_new_entry" local title "figure_4a"
if "${variable}"=="tot_re_entry" local title "figure_4b"
if "${variable}"=="median_salario" local title "figure_4c"
if "${variable}"=="median_giorni_retribuiti" local title "figure_4d"
if "${variable}"=="tot_work_outside" local title "figure_4e"
if "${variable}"=="log_median_salario" local title "figure_4f"

graph twoway (rcap ci_upper ci_lower var if var2=="30", color(dknavy)) (connected coef var if var2=="30", color(dknavy) lpattern(solid) symbol("s")) (rcap ci_upper ci_lower var if var2=="35", color(dknavy)) (connected coef var if var2=="35", color(dknavy) lpattern(dash) symbol("d")), yline(0, lcolor(black) lpattern(solid)) xlabel(${initial_year}(2)1992) legend(order(2 4) label(2 "30-34") label(4 "35-39")) xtitle(Year) ytitle(Effect relative to 50-54 years old) text(`down' 1980 "Mean dep. var = `mean'; P-value of joint significance = `p'", size(*0.6))
graph export "${directory_results}/`title'.png", replace
restore
}
