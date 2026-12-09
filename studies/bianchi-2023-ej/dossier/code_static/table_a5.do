***********
*TABLE   A5
***********
use "${directory_data}/census_8mila.dta", clear
merge 1:1 pro_com year using "${directory_data}/census_asc.dta", nogen

global trends alt_year rural_year pop_year

drop if year>1992
drop if capoluogo==1

*Linear trends
gen linear=year-1951
gen layer1_match_linear=layer1_matched_bomb*linear



*Variables that start in 1951
local counter=0
foreach var of varlist densita_8mila diff_genere_scuola incidenza_pop_centri liv_analfabeti liv_laureati media_occupanti popolazione_residente log_popolazione_residente {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' layer1_match_linear if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a5.xls", `command' dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*)


reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)

testparm layer1_matched_bomb_1951-layer1_matched_bomb_1981
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)

outreg2 using "${directory_results}/table_a5.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","F","`f_stat'","P-value","`p'") drop(provd* regd* city_bombed*)

}



*Variables that start in 1971
foreach var of varlist giovani_fuori A_add_ul  D_add_ul {

reghdfe `var' layer1_match_linear if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)
sum `var' if e(sample)
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a5.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*)


reghdfe `var' layer1_matched_bomb_1951-layer1_matched_bomb_1981 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), ///
absorb(region_year pro_com year ${trends}) cluster(pro_com)

testparm layer1_matched_bomb_1951-layer1_matched_bomb_1981
local f_stat: display %6.2f r(F)
local p: display %6.2f r(p)

outreg2 using "${directory_results}/table_a5.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'","F","`f_stat'","P-value","`p'") drop(provd* regd* city_bombed*)

}



*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}

