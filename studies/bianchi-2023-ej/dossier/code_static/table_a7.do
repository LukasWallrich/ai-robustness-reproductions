***********
*TABLE   A7
***********
*Balance sheets
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1


local counter=0

foreach var of varlist share_gestione share_giustizia share_polizia share_istruzione share_cultura share_sport share_turismo share_trasporti share_ambiente share_sociale share_sviluppo {

local counter=`counter'+1
if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year year) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a7.xls", `command' dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*)


reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(province_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_a7.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*)

}

*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
