*********
*FIGURE 1
*********
use "${directory_data}/balance_sheets.dta", clear

gen year_real=year


*Averages per year
preserve

collapse rev_tributi_tot_cap rev_trasferimenti_tot_cap share_tributi share_trasferimenti, by(year_real)

graph twoway (connected rev_tributi_tot_cap year_real, color(teal) lpatter(solid)) (connected rev_trasferimenti_tot_cap year_real, color(dknavy) lpatter(solid) msymbol("s")), xlabel(1990(2)2010) legend(order(1 2) col(2) label(1 "Local taxes") label(2 "Transfers")) xline(1991.5) xline(1993.5) xtitle("") ytitle("Average (per capita 2017 €)")
graph export "${directory_results}/figure_1a.png", replace

graph twoway (connected share_tributi year_real, color(teal) lpatter(solid)) (connected share_trasferimenti year_real, color(dknavy) lpatter(solid) msymbol("s")), xlabel(1990(2)2010) legend(order(1 2) col(2) label(1 "Share local taxes") label(2 "Share transfers")) xline(1991.5) xline(1993.5) xtitle("") ytitle("Average (%)")
graph export "${directory_results}/figure_1b.png", replace

restore


*Regressions - changes from first year
**Figures - year by year
local counter=0

foreach var of varlist rev_tributi_tot_cap rev_trasferimenti_tot_cap share_tributi share_trasferimenti {


foreach treat of varlist post {

local counter=`counter'+1
if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' yd2-yd21, absorb(pro_com) vce(cluster cod_pro)
sum `var' if e(sample) & post==0
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)

preserve
regsave, ci

keep if regexm(var,"yd")
keep if coef!=0

replace var=subinstr(var,"yd20","2009",.)
replace var=subinstr(var,"yd21","2010",.)

replace var=subinstr(var,"yd2","1991",.)
replace var=subinstr(var,"yd3","1992",.)
replace var=subinstr(var,"yd4","1993",.)
replace var=subinstr(var,"yd5","1994",.)
replace var=subinstr(var,"yd6","1995",.)
replace var=subinstr(var,"yd7","1996",.)
replace var=subinstr(var,"yd8","1997",.)
replace var=subinstr(var,"yd9","1998",.)
replace var=subinstr(var,"yd10","1999",.)
replace var=subinstr(var,"yd11","2000",.)
replace var=subinstr(var,"yd12","2001",.)
replace var=subinstr(var,"yd13","2002",.)
replace var=subinstr(var,"yd14","2003",.)
replace var=subinstr(var,"yd15","2004",.)
replace var=subinstr(var,"yd16","2005",.)
replace var=subinstr(var,"yd17","2006",.)
replace var=subinstr(var,"yd18","2007",.)
replace var=subinstr(var,"yd19","2008",.)


destring var, replace

local nn=_N+1
set obs `nn'
replace var=1990 if var==.
sort var

local nn=_N+1
set obs `nn'
replace var=1991.5 if var==.
sort var

local nn=_N+1
set obs `nn'
replace var=1993.5 if var==.
sort var

drop N r2 stderr

rename ci_lower l
rename ci_upper u

foreach thing of varlist coef l u {
rename `thing' `thing'_`var'
}

tempfile coefs_`var'
save "`coefs_`var''"

restore
}

}


use "`coefs_share_tributi'", clear
foreach variable in rev_tributi_tot_cap rev_trasferimenti_tot_cap share_trasferimenti {
merge 1:1 var using "`coefs_`variable''", keep(1 3)
drop _merge
}


graph twoway (rcap u_rev_tributi_tot_cap l_rev_tributi_tot_cap var, color(teal) lpattern(dash)) (scatter coef_rev_tributi_tot_cap var, color(teal) lpatter(solid)) (rcap u_rev_trasferimenti_tot_cap l_rev_trasferimenti_tot_cap var, color(dknavy) lpattern(dash)) (scatter coef_rev_trasferimenti_tot_cap var, color(dknavy) lpatter(solid) msymbol("s")), xlabel(1990(2)2010) yline(0, lcolor(black)) legend(order(2 4) col(2) label(2 "Local taxes") label(4 "Transfers")) xline(1991.5) xline(1993.5) xtitle("") ytitle("Change relative to 1990 (per capita 2017 €)")
graph export "${directory_results}/figure_1c.png", replace


graph twoway (rcap u_share_tributi l_share_tributi var, color(teal) lpattern(dash)) (scatter coef_share_tributi var, color(teal) lpatter(solid)) (rcap u_share_trasferimenti l_share_trasferimenti var, color(dknavy) lpattern(dash)) (scatter coef_share_trasferimenti var, color(dknavy) lpatter(solid) msymbol("s")), xlabel(1990(2)2010) yline(0, lcolor(black)) legend(order(2 4) col(2) label(2 "Share local taxes") label(4 "Share transfers")) xline(1991.5) xline(1993.5) xtitle("") ytitle("Change relative to 1990 (%)")
graph export "${directory_results}/figure_1d.png", replace




