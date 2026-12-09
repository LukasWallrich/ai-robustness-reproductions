***********
*TABLE   A8
***********
*Panel A
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1



*Region-year
wyoung rev_tributi_tot_cap rev_trasferimenti_tot_cap rev_tot_cap spe_tot_cap deficit_cap, cmd(xi:reghdfe OUTCOMEVAR layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year pro_com alt_year rural_year pop_year) cluster(pro_com)) familyp(layer1_match_post) bootstrap(200) seed(26) cluster(pro_com)
*Province-year
wyoung rev_tributi_tot_cap rev_trasferimenti_tot_cap rev_tot_cap spe_tot_cap deficit_cap, cmd(xi:reghdfe OUTCOMEVAR layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(pro_com pro_com alt_year rural_year pop_year) cluster(pro_com)) familyp(layer1_match_post) bootstrap(200) seed(26) cluster(pro_com)



*Panel B
use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1



*Region-year
wyoung iscritti_nido_2 ihs_iscritti share_iscritti_2 iscritti_2_cap sotto_3_cap tra_4_5_cap tra_4_9_cap pop_straniera, cmd(xi:reghdfe OUTCOMEVAR layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(pro_com region_year) cluster(pro_com)) familyp(layer1_match_post) bootstrap(200) seed(26) cluster(pro_com)
*Province-year
wyoung iscritti_nido_2 ihs_iscritti share_iscritti_2 iscritti_2_cap sotto_3_cap tra_4_5_cap tra_4_9_cap pop_straniera, cmd(xi:reghdfe OUTCOMEVAR layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(pro_com province_year) cluster(pro_com)) familyp(layer1_match_post) bootstrap(200) seed(26) cluster(pro_com)




*Panel C
use "${directory_data}/balance_sheets.dta", clear

drop if capoluogo==1



*Region-year
wyoung have_infraction share_spe_servizi rev_gestione_addetto have_econ_dev have_asilo share_asilo strutture_asilo, cmd(xi:reghdfe OUTCOMEVAR layer1_matched_bomb popolazione_residente rural superficie_ha litorale  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(region_year) cluster(pro_com)) familyp(layer1_matched_bomb) bootstrap(200) seed(26) cluster(pro_com)
*Province-year
wyoung have_infraction share_spe_servizi rev_gestione_addetto have_econ_dev have_asilo share_asilo strutture_asilo, cmd(xi:reghdfe OUTCOMEVAR layer1_matched_bomb popolazione_residente rural superficie_ha litorale  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2010, absorb(province_year) cluster(pro_com)) familyp(layer1_matched_bomb) bootstrap(200) seed(26) cluster(pro_com)



use "${directory_data}/census_asc.dta", clear

drop if capoluogo==1



*Region-year
wyoung iscritti_nido_privato_2 pendolari, cmd(xi:reghdfe OUTCOMEVAR layer1_matched_bomb pop_residente rural litorale superficie_census if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year) cluster(pro_com)) familyp(layer1_matched_bomb) bootstrap(200) seed(26) cluster(pro_com)
*Province-year
wyoung iscritti_nido_privato_2 pendolari, cmd(xi:reghdfe OUTCOMEVAR layer1_matched_bomb pop_residente rural litorale superficie_census if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(province_year) cluster(pro_com)) familyp(layer1_matched_bomb) bootstrap(200) seed(26) cluster(pro_com)

