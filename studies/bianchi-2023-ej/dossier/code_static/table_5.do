***********
*TABLE    5
***********
*Panel A
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1

global trends alt_year rural_year pop_year

local counter=0
foreach var of varlist rev_tributi_tot_cap rev_trasferimenti_tot_cap rev_tot_cap spe_tot_cap deficit_cap {

local counter=`counter'+1
if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year pro_com year ${trends}) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", `command' dec(3) drop(provd* regd* city_bombed*) cttop("region-city, cluster city")

reghdfe `var' layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(province_year pro_com year ${trends}) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(provd* regd* city_bombed*) cttop("province-city, cluster city")

}

*Panel B
use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1

foreach var of varlist iscritti_nido_2 ihs_iscritti share_iscritti_2 iscritti_2_cap sotto_3_cap tra_4_5_cap tra_4_9_cap pop_straniera {

reghdfe `var' layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(provd* regd* city_bombed*) cttop("region-year,  cluster city")

reghdfe `var' layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(province_year pro_com year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(provd* regd* city_bombed*) cttop("Province-year, cluster city")
}


*Panel C
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1

foreach var of varlist have_infraction share_spe_servizi rev_gestione_addetto have_econ_dev have_asilo share_asilo strutture_asilo {

reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*) cttop("region-city, controls, cluster city")

reghdfe `var' layer1_matched_bomb popolazione_residente rural superficie_ha litorale if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(province_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3)  drop(popolazione_residente rural superficie_ha litorale provd* regd* city_bombed*) cttop("Province-city, controls, cluster city")
}


use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1

foreach var of varlist iscritti_nido_privato_2 {

reghdfe `var' layer1_matched_bomb pop_residente rural litorale superficie_census if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(pop_residente rural litorale superficie_census provd* regd* city_bombed*) cttop("Region-year, controls, pro_com")

reghdfe `var' layer1_matched_bomb pop_residente rural litorale superficie_census if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(province_year year) cluster(pro_com)
outreg2 using "${directory_results}/table_5.xls", append dec(3) drop(pop_residente rural litorale superficie_census provd* regd* city_bombed*) cttop("Province-year, controls, pro_com")

}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
