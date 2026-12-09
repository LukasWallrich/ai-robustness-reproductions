***********
*FIGURE   5
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year


foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

reghdfe ${variable} layer1_match_post_ed3-layer1_match_post_ed32 layer1_match_ed3-layer1_match_ed32 layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & year>=${initial_year}, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)

sum ${variable} if e(sample) & anno_riferimento<1993
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)


*Graphs
preserve
regsave, ci
keep if regexm(var,"layer1_match_post_")
replace var=subinstr(var,"layer1_match_post_ed","",.)
destring var, replace force
drop if var==.
replace var=var+17


*Labels
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*0.3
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

if "${variable}"=="tot_new_entry" local title "figure_5a"
if "${variable}"=="tot_re_entry" local title "figure_5b"
if "${variable}"=="median_salario" local title "figure_5c"
if "${variable}"=="median_giorni_retribuiti" local title "figure_5d"
if "${variable}"=="tot_work_outside" local title "figure_5e"
if "${variable}"=="log_median_salario" local title "figure_5f"


graph twoway (rcap ci_upper ci_lower var, color(dknavy)) (connected coef var, color(dknavy) lpattern(solid) symbol("s")), yline(0, lcolor(black) lpattern(solid)) xlabel(20(2)50) ylabel(`down'(`steps')`up', format(%6.2f)) legend(off) xtitle("") ytitle(Effect relative to 50-54 years old)
graph export "${directory_results}/`title'.png", replace
restore

}
