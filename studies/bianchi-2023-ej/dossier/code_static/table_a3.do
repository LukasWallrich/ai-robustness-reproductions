***********
*TABLE   A3
***********
use  "${directory_data}/census_asc.dta", clear

drop if capoluogo==1


local counter=0
foreach var of varlist share_abitazioni_prewar diff_rev_tributi_tot_cap {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append


reg `var' log_tonnage_bombs if year==1991, cluster(cod_pro)
sum `var' if e(sample) & year<1993
local mean: display %6.2f r(mean)
local sd: display %6.2f r(sd)
outreg2 using "${directory_results}/table_a3.xls", `command' dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("no controls")

reghdfe `var' log_tonnage_bombs if year==1991, absorb(cod_reg) cluster(cod_pro)
outreg2 using "${directory_results}/table_a3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("region fe")

reghdfe `var' log_tonnage_bombs if year==1991, absorb(cod_pro) cluster(cod_pro)
outreg2 using "${directory_results}/table_a3.xls", append dec(3) ///
addtext("Mean","`mean'", "Std. Dev.","`sd'") drop(provd* regd* city_bombed*) cttop("province fe")

}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
