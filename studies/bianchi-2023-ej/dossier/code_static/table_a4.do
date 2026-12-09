***********
*TABLE   A4
***********
#delimit ;
global matching pop_1000 pop_1000_2 superficie_census superficie_2
densita tot_abitazioni share_ab_proprieta
share_sotto_3 regd* ;
#delimit cr

#delimit ;
global matching_extended pop_1000 pop_1000_2 superficie_census superficie_2
densita tot_abitazioni share_ab_proprieta
share_sotto_3 litorale rural share_female pop_straniera share_oltre_65 nascite iscritti_nido_0 cond_professionale ul add_ul share_A_ul share_D_ul share_G_ul share_A_add_ul share_D_add_ul share_G_add_ul regd* ;
#delimit cr

#delimit ;
global matching_more_extended_2 pop_1000 pop_1000_2 superficie_census superficie_2
densita tot_abitazioni share_ab_proprieta
share_sotto_3 litorale rural share_female pop_straniera share_oltre_65 nascite iscritti_nido_0 cond_professionale ul add_ul share_A_ul share_D_ul share_G_ul share_A_add_ul share_D_add_ul share_G_add_ul
share_dc share_rc share_msi max_dc max_cleft max_lega
giovani_fuori mq_occupante ab_super_media regd* ;
#delimit cr

#delimit ;
global caliper=0.15 ;
#delimit cr


use  "${directory_data}/matching_sample.dta", clear

probit bombed_after_arm ${matching}
sum bombed_after_arm if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a4.xls", replace dec(5) drop(regd* o.regd*) addtext("Mean","`mean'", "Std. Dev.","`sd'")



gen cod_rip=1 if ripartizione=="CENTRO"
replace cod_rip=2 if ripartizione=="ISOLE"
replace cod_rip=3 if ripartizione=="NORD-EST"
replace cod_rip=4 if ripartizione=="NORD-OVEST"
replace cod_rip=5 if ripartizione=="SUD"

forvalues j=1/5 {
probit bombed_after_arm ${matching} if cod_rip==`j'
sum bombed_after_arm if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a4.xls", append dec(5) drop(regd* o.regd*) addtext("Mean","`mean'", "Std. Dev.","`sd'")
}


probit bombed_after_arm ${matching_extended}
sum bombed_after_arm if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a4.xls", append dec(5) drop(regd* o.regd*) addtext("Mean","`mean'", "Std. Dev.","`sd'")


probit bombed_after_arm ${matching_more_extended_2}
sum bombed_after_arm if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a4.xls", append dec(5) drop(regd* o.regd*) addtext("Mean","`mean'", "Std. Dev.","`sd'")
