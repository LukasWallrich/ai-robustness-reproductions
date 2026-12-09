***********
*TABLE    4
***********
*Panel A
use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1


foreach var of varlist damages_house {

reg `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), vce(robust)

sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)

outreg2 using "${directory_results}/table_4.xls", replace dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("No FE")


reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) vce(robust)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region")

reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region + cluster province")

reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_pro) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE province + cluster province")

reghdfe `var' log_ton_bombs_layer_match pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region + controls + cluster province")
}



foreach var of varlist share_abitazioni_prewar diff_rev_tributi_tot_cap {

reg `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), vce(robust)

sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)

outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("No FE")


reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) vce(robust)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region")

reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region + cluster province")

reghdfe `var' log_ton_bombs_layer_match if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_pro) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE province + cluster province")

reghdfe `var' log_ton_bombs_layer_match pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_4.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("FE region + controls + cluster province")
}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
