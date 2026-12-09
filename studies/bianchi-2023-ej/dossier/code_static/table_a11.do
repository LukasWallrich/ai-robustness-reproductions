***********
*TABLE  A11
***********
use "${directory_data}/census_asc.dta", clear

*Keep one year
keep if year==1991

rename cod_nuts2_2010 region
replace region="ITH1" if region=="-"

by region, s: egen avg_diff_cap=mean(diff_rev_tributi_tot_cap)
by region, s: egen med_diff_cap=median(diff_rev_tributi_tot_cap)


collapse avg_diff_cap med_diff_cap, by(region)

tempfile region
save `region'

use "${directory_data}/ess.dta", clear

merge m:1 region using `region', keep(1 3)
drop _merge

egen cod_reg=group(region)

gen high_interest=(polintr<3)
replace high_interest=. if polintr==.
gen voted=(vote==1)
replace voted=. if vote==.
gen contacted=(contplt==1)
replace contacted=. if contplt==.
gen badged=(badge==1)
replace badged=. if badge==.
gen sign_petition=(sgnptit==1)
replace sign_petition=. if sgnptit==.
gen demonstrated=(pbldmn==1)
replace demonstrated=. if pbldmn==.
gen local_services=(dclwlfr==4)
replace local_services=. if dclwlfr==.
gen discuss_often=(discpol<=4)
replace discuss_often=. if discpol==.
gen importance_active_politics=(impapol>5)
replace importance_active_politics=. if impapol==.
gen importance_vote=(impvote>5)
replace importance_vote=. if impvote==.
gen posted_politics=(pstplonl==1)
replace posted_politics=. if pstplonl==.
gen could_be_active=(polactiv>=4)
replace could_be_active=. if polactiv==.
gen politicians_listen=(pltcare>=3)
replace politicians_listen=. if pltcare==.
gen political_system_empowers_people=(psppipla>=4)
replace political_system_empowers_people=. if psppipla==.


local counter=0

foreach depvar of varlist high_interest voted badged sign_petition local_services discuss_often  importance_vote importance_active_politics {

local counter=`counter'+1

if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `depvar' avg_diff_cap, absorb(gndr yrbrn essround ctzcntr facntr eduyrs) cluster(cod_reg)
sum `depvar' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum avg_diff_cap if e(sample)
local mean2=r(mean)
local mean2=round(`mean2',0.01)
local sd2=r(sd)
local sd2=round(`sd2',0.01)
outreg2 using "${directory_results}/table_a11.xls", `command' dec(4) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean treat","`mean2'", "Std. Dev. treat","`sd2'")

reghdfe `depvar' med_diff_cap, absorb(gndr yrbrn essround ctzcntr facntr eduyrs) cluster(cod_reg)
sum `depvar' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum med_diff_cap if e(sample)
local mean2=r(mean)
local mean2=round(`mean2',0.01)
local sd2=r(sd)
local sd2=round(`sd2',0.01)
outreg2 using "${directory_results}/table_a11.xls", append dec(4) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean treat","`mean2'", "Std. Dev. treat","`sd2'")


}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
