***********
*TABLE   A6
***********
use "${directory_data}/social_security.dta", clear

global trends alt_year rural_year pop_year


local counter=0
foreach var of varlist tot_new_entry tot_re_entry median_salario median_giorni_retribuiti {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append

global variable="`var'"

if "${variable}"!="tot_re_entry" global initial_year=1974
if "${variable}"=="tot_re_entry" global initial_year=1976

global initial_dummy=${initial_year}+1


reghdfe ${variable} layer1_match_linear layer1_match_linear_20_25 layer1_match_linear_25_30 layer1_match_linear_30_35 layer1_match_linear_35_40 layer1_match_linear_40_45 layer1_match_linear_45_50 layer1_match_20_25-layer1_match_45_50 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year} & anno_riferimento<1993, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)
sum ${variable} if e(sample) & anno_riferimento<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
testparm layer1_match_linear_20_25 layer1_match_linear_25_30 layer1_match_linear_30_35 layer1_match_linear_35_40 layer1_match_linear_40_45 layer1_match_linear_45_50
local p: display %6.2f r(p)
outreg2 using "${directory_results}/table_a6.xls", `command' dec(3) addtext("Mean","`mean'","Std Dev","`sd'","Partial f-test","`p'")


reghdfe ${variable} layer1_matched_bomb_${initial_dummy}-layer1_matched_bomb_1992 layer1_matched_bomb_${initial_dummy}_20_25-layer1_matched_bomb_1992_45_50 layer1_match_20_25-layer1_match_45_50 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & female==1 & eta>=20 & eta<55 & anno_riferimento>=${initial_year} & anno_riferimento<1993, absorb(region_year pro_com age_year ${trends}) cluster(pro_com)
sum ${variable} if e(sample) & anno_riferimento<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
testparm layer1_matched_bomb_${initial_dummy}_20_25-layer1_matched_bomb_1992_45_50
local p: display %6.2f r(p)
outreg2 using "${directory_results}/table_a6.xls", append dec(3) addtext("Mean","`mean'","Std Dev","`sd'","Partial f-test","`p'")
}
