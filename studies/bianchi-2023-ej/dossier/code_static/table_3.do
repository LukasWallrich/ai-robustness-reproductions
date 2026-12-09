***********
*TABLE    3
***********

*Panels A and B
use "${directory_data}/census_8mila.dta", clear

merge 1:1 pro_com year using "${directory_data}/census_asc.dta", nogen


************************************
*1.Compare bombed and matched cities
************************************
local counter=0
foreach var of varlist share_abitazioni_prewar diff_rev_tributi_tot_cap incidenza_pop_centri litorale min_total_mete indice_vecchiaia share_sotto_6 share_oltre_75 attivi_f attivi_m occupati_f occupati_m diff_m_f_attivi diff_m_f_occupati less3_ul more200_ul ///
A_add_ul D_add_ul G_add_ul H_add_ul pop_straniera share_women iscritti_nido_2 liv_laureati size_fam mq_occupante media_occupanti alloggi_impropri fam_disagio_econ fam_disagio_ass share_dc share_rc share_msi max_dc max_cleft max_lega {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' matched_bomb pop_residente altitudine_minima rural if year==1991 & (matched_bomb==1 | matched_nobomb==1) & capoluogo==0, absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_3.xls", `command' dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Targeted")

reghdfe `var' layer1_matched_bomb pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & capoluogo==0, ///
absorb(cod_reg pro_com_bombed_layer_match) vce(cluster cod_pro)
outreg2 using "${directory_results}/table_3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Near targets vs Near others")

reghdfe `var' layer1_matched_bomb pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & capoluogo==0 & layer1_matched_layer1==1, ///
absorb(cod_reg pro_com_bombed_layer_match) vce(cluster cod_pro)
outreg2 using "${directory_results}/table_3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Matched adjacent")

}


*Panel C
use "${directory_data}/balance_sheets.dta", clear

foreach var of varlist rev_tributi_tot_cap spe_correnti_cap rev_trasferimenti_tot_cap spe_capitale_cap rev_extratrib_tot_cap spe_prestiti_cap rev_capitali_tot_cap spe_tot_cap ///
rev_prestiti_tot_cap deficit_cap rev_tot_cap ratio {

reghdfe `var' matched_bomb pop_residente altitudine_minima rural if year==1991 & (matched_bomb==1 | matched_nobomb==1) & capoluogo==0, absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Targeted")

reghdfe `var' layer1_matched_bomb pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & capoluogo==0, ///
absorb(cod_reg pro_com_bombed_layer_match) vce(cluster cod_pro)
outreg2 using "${directory_results}/table_3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Near targets vs Near others")

reghdfe `var' layer1_matched_bomb pop_residente altitudine_minima rural if year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & capoluogo==0 & layer1_matched_layer1==1, ///
absorb(cod_reg pro_com_bombed_layer_match) vce(cluster cod_pro)
outreg2 using "${directory_results}/table_3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(pop_residente altitudine_minima rural) cttop("Matched adjacent")

}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
