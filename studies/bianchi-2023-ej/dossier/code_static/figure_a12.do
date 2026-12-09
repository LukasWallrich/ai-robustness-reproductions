***********
*FIGURE A12
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year


foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976


reghdfe ${variable} layer1_matched_bomb_${initial_year}-layer1_matched_bomb_1990  layer1_matched_bomb_1992-layer1_matched_bomb_2011 layer1_matched_bomb_${initial_year}_20_25-layer1_matched_bomb_1990_45_50 layer1_matched_bomb_1992_20_25- layer1_matched_bomb_2011_45_50 layer1_match_20_25-layer1_match_45_50 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year}, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)

*Graphs
preserve
regsave, ci level(90)
keep if regexm(var,"layer1_matched_bomb_")
replace var=subinstr(var,"layer1_matched_bomb_","",.)
split var, parse("_")
drop if var3==""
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
replace var=1991 if var==.
replace var2="30" if var2==""
replace coef=0 if var==1991
sort var

local nn=_N+1
set obs `nn'
replace var=1991 if var==.
replace var2="25" if var2==""
replace coef=0 if var==1991
sort var

local nn=_N+1
set obs `nn'
replace var=1991 if var==.
replace var2="20" if var2==""
replace coef=0 if var==1991
sort var

local nn=_N+1
set obs `nn'
replace var=1991 if var==.
replace var2="35" if var2==""
replace coef=0 if var==1991
sort var

if "${variable}"=="tot_new_entry" local title "figure_a12a"
if "${variable}"=="tot_re_entry" local title "figure_a12b"
if "${variable}"=="median_salario" local title "figure_a12c"
if "${variable}"=="median_giorni_retribuiti" local title "figure_a12d"
if "${variable}"=="tot_work_outside" local title "figure_a12e"
if "${variable}"=="log_median_salario" local title "figure_a12f"

graph twoway (rcap ci_upper ci_lower var if var2=="30", color(dknavy)) (connected coef var if var2=="30", color(dknavy) lpattern(solid) symbol("s")) (rcap ci_upper ci_lower var if var2=="25", color(maroon)) (connected coef var if var2=="25", color(maroon) lpattern(longdash_dot) symbol("o")) (rcap ci_upper ci_lower var if var2=="35", color(forest_green)) (connected coef var if var2=="35", color(forest_green) lpattern(dash) symbol("x")), yline(0, lcolor(black) lpattern(solid)) xlabel(${initial_year}(2)2011) legend(order(4 2 6) label(4 "25-29") label(2 "30-34") label(6 "35-39")) xtitle(Year) ytitle(Effect relative to 50-54 years old) xline(1991.5, lcolor(maroon) lpattern(dash)) xline(1992.5, lcolor(maroon) lpattern(dash))
graph export "${directory_results}/`title'.png", replace
restore

}
