***********
*TABLE  A13
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year


*Panel A
local counter=0
foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

global initial_dummy=${initial_year}+1


reghdfe ${variable} layer1_match_post_20_25 layer1_match_post_25_30 layer1_match_post_30_35 layer1_match_post_35_40 layer1_match_post_40_45 layer1_match_post_45_50 layer1_match_20_25-layer1_match_45_50 layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year}, absorb(region_year pro_com age_year ${trends}) cluster(cod_pro)
outreg2 using "${directory_results}/table_a13.xls", `command' dec(3) addtext("Mean","`mean'","Std Dev","`sd'") cttop("Cluster at province level")

}


*Panel B
foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

global initial_dummy=${initial_year}+1

reghdfe ${variable} layer1_match_post_20_25 layer1_match_post_25_30 layer1_match_post_30_35 layer1_match_post_35_40 layer1_match_post_40_45 layer1_match_post_45_50 layer1_match_20_25-layer1_match_45_50 layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year}, absorb(city_year pro_com age_year ${trends}) cluster(pro_com)
outreg2 using "${directory_results}/table_a13.xls", append dec(3) addtext("Mean","`mean'","Std Dev","`sd'")  cttop("City-year")
}


*Panel C
foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti tot_work_outside log_median_salario {

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

global initial_dummy=${initial_year}+1

reghdfe ${variable}  layer1_match_post_45_50 layer1_match_post_50_55 layer1_match_post_55_60 layer1_match_45_50 layer1_match_50_55 layer1_match_55_60 layer1_match_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=45 & eta<=60 & anno_riferimento>=${initial_year}, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)
sum ${variable} if e(sample) & anno_riferimento<1993
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
outreg2 using "${directory_results}/table_a13.xls", append dec(3) addtext("Mean","`mean'","Std Dev","`sd'") cttop("Placebo")
}





