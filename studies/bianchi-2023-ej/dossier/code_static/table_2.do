***********
*TABLE    2
***********
*Balance sheets
use "${directory_data}/balance_sheets.dta", clear

global trends alt_year rural_year pop_year

*Drop post years
drop if year>1992
drop if capoluogo==1

gen linear=year-1990
gen layer1_match_linear=layer1_matched_bomb*linear


local counter=0
foreach var of varlist rev_tributi_tot_cap rev_trasferimenti_tot_cap rev_tot_cap spe_tot_cap {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' layer1_match_linear if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2007, absorb(region_year pro_com ${trends}) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_2.xls", `command' dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*)
}

foreach var of varlist rev_tributi_tot_cap rev_trasferimenti_tot_cap rev_tot_cap spe_tot_cap {

reghdfe `var' layer1_matched_bomb_1990 layer1_matched_bomb_1991  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1) & year<=2007, absorb(region_year pro_com ${trends}) cluster(pro_com)
testparm layer1_matched_bomb_1990 layer1_matched_bomb_1991
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)
outreg2 using "${directory_results}/table_2.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","F","`f_stat'","P-value","`p'") drop(provd* regd* city_bombed*)
}

*Census
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

drop if year>1992
drop if capoluogo==1

*Linear trends
gen linear=year-1951
gen layer1_match_linear=layer1_matched_bomb*linear


foreach var of varlist attivi_f occupati_f attivi_m occupati_m diff_m_f_attivi diff_m_f_occupati {

reghdfe `var' layer1_match_linear if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_2.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*)
}

foreach var of varlist attivi_f occupati_f attivi_m occupati_m diff_m_f_attivi diff_m_f_occupati {

reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)

testparm layer1_matched_bomb_1951-layer1_matched_bomb_1981
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)

outreg2 using "${directory_results}/table_2.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","F","`f_stat'","P-value","`p'") drop(provd* regd* city_bombed*)
}

*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
