***********
*TABLE  A12
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year



local counter=0
foreach var of varlist tot_new_entry tot_re_entry tot_new_entry_impresa	share_re_entry	median_salario	log_median_salario	median_salario_orario	median_giorni_retribuiti	tot_work_outside	median_salario_e	log_median_salario_e	median_salario_orario_e	median_giorni_retribuiti_e	tot_work_outside_e	tot_scuola_superiore	tot_laurea	tot_post_laurea {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append

global variable="`var'"

if "${variable}"!="tot_re_entry" & "${variable}"!="tot_scuola_superiore" & "${variable}"!="tot_laurea" & "${variable}"!="tot_post_laurea" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976
if "${variable}"=="tot_scuola_superiore" | "${variable}"=="tot_laurea" | "${variable}"=="tot_post_laurea" global initial_year=1987


reghdfe ${variable} layer1_match_post_20_25 layer1_match_post_25_30 layer1_match_post_30_35 layer1_match_post_35_40 layer1_match_post_40_45 layer1_match_post_45_50 layer1_match_20_25-layer1_match_45_50 layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year}, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)
sum ${variable} if e(sample) & anno_riferimento<1993
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
outreg2 using "${directory_results}/table_a12.xls", `command' dec(3) addtext("Mean","`mean'","Std Dev","`sd'")

}
