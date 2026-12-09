***********
*TABLE  A10
***********
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1

local counter=0

foreach var of varlist have_infraction share_sociale {

forvalues j=1/2 {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append

if `j'==2 local controls "layer1_matched_bomb term term_l1 numero_confinanti numero_confinanti_l1 contr_15_all contr_15_all_l1"
if `j'==1 local controls "layer1_matched_bomb runoff runoff_l1 numero_confinanti numero_confinanti_l1 contr_15_all contr_15_all_l1"


if `j'==2 local treat "term"
if `j'==1 local treat "runoff"


reghdfe `var' `controls' superficie_ha litorale urban popolazione_residente if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year year) cluster(pro_com)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample) & year==2000
local mean_2=r(mean)
local mean_2=round(`mean_2',0.01)
local sd_2=r(sd)
local sd_2=round(`sd_2',0.01)
outreg2 using "${directory_results}/table_a10.xls", `command' dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","Mean treat","`mean_2'", "Std. Dev. treat","`sd_2'") drop(runoff term numero_confinanti contr_15_all superficie_ha litorale urban popolazione_residente provd* regd* city_bombed*)

}
}


use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1

foreach var of varlist pop_straniera iscritti_nido_2 share_sotto_3  {

forvalues j=1/2 {

if `j'==2 local controls "layer1_match_post mean_term_post l1_mean_term_post numero_confinanti_post l1_numero_confinanti_post contr_15_all_post l1_contr_15_all_post"
if `j'==1 local controls "layer1_match_post tot_runoff_post l1_tot_runoff_post numero_confinanti_post l1_numero_confinanti_post contr_15_all_post l1_contr_15_all_post"

if `j'==2 local treat "mean_term_post"
if `j'==1 local treat "tot_runoff_post"


reghdfe `var' `controls'  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com) cluster(pro_com)
sum `var' if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
sum `treat' if e(sample) & year==2001
sum `var' if e(sample) & year<1993
local mean_2: display %6.2f r(mean)
local sd_2: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a10.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","Mean treat","`mean_2'", "Std. Dev. treat","`sd_2'") drop(tot_runoff_post mean_term_post numero_confinanti_post contr_15_all_post provd* regd* city_bombed*)

}
}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
