***********
*TABLE   A9
***********
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1

local counter=0
foreach var of varlist ici_ordinaria ici_principale top_ordinaria top_principale benefit_homeowners share_domande_costruzione {

local counter=`counter'+1
if `counter'==1 local command replace
if `counter'!=1 local command append

reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_a9.xls", `command' dec(3) drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*) cttop("region-city, controls, cluster city")

reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(province_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_a9.xls", append dec(3)  drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*) cttop("Province-city, controls, cluster city")
}

*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
