**********
*FIGURE A9
**********
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year


gen mean_term_post=mean_term*post
gen numero_confinanti_post=numero_confinanti*post
gen contr_15_all_post=contr_15_all*post

*Triple interactions
gen l1_mean_term_post=layer1_matched_bomb*mean_term*post
gen l1_numero_confinanti_post=layer1_matched_bomb*numero_confinanti*post
gen l1_contr_15_all_post=layer1_matched_bomb*contr_15_all*post

*Yearly
foreach var of varlist mean_term numero_confinanti contr_15_all {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}

foreach var of varlist layer1_matched_bomb mean_term numero_confinanti contr_15_all {
gen l1_`var'_51=layer1_matched_bomb*`var'*yd1
gen l1_`var'_61=layer1_matched_bomb*`var'*yd2
gen l1_`var'_71=layer1_matched_bomb*`var'*yd3
gen l1_`var'_81=layer1_matched_bomb*`var'*yd4
gen l1_`var'_91=layer1_matched_bomb*`var'*yd5
gen l1_`var'_01=layer1_matched_bomb*`var'*yd6
gen l1_`var'_11=layer1_matched_bomb*`var'*yd7
}

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist attivi_f occupati_f {

reghdfe `var' l1_layer1_matched_bomb_51 l1_layer1_matched_bomb_61 l1_layer1_matched_bomb_71 l1_layer1_matched_bomb_81 l1_layer1_matched_bomb_01 l1_layer1_matched_bomb_11 l1_mean_term_51 l1_mean_term_61 l1_mean_term_71 l1_mean_term_81 l1_mean_term_01 l1_mean_term_11 mean_term_1951 mean_term_1961 mean_term_1971 mean_term_1981 mean_term_2001 mean_term_2011  numero_confinanti_post l1_numero_confinanti_post contr_15_all_post l1_contr_15_all_post  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[l1_layer1_matched_bomb_`i']+3*_b[l1_mean_term_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[l1_layer1_matched_bomb_`i']+0*_b[l1_mean_term_`i']  , level(90)
	parmest,label saving(`d`i'_bot', replace)
	estimate restore est_`variable'

}

dsconcat `d51_bot' `d61_bot' `d71_bot' `d81_bot' `d01_bot' `d11_bot' `d51_top' `d61_top' `d71_top' `d81_top' `d01_top' `d11_top' 


gen temp = _n
gen line_num = 1 if temp<=6
replace line_num = 2 if temp>6 & temp<=12

gen year = 1951 if temp==1 | temp==7
replace year = 1961 if temp==2 | temp==8
replace year = 1971 if temp==3 | temp==9
replace year = 1981 if temp==4 | temp==10
replace year = 2001 if temp==5 | temp==11
replace year = 2011 if temp==6 | temp==12

rename min95 ci_lower
rename max95 ci_upper
rename estimate coef

local nn=_N+2
set obs `nn'
replace year=1991 if year==. 


replace coef = 0 if year==1991
replace ci_upper = 0 if year==1991
replace ci_lower = 0 if year==1991
drop temp
bysort year: gen temp = _n if year==1991
replace line_num = temp if year==1991

drop temp
sort line_num year

replace year=year-0.3 if line_num==2


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


if "`variable'"=="attivi_f" local title "figure_a9a"
if "`variable'"=="occupati_f" local title "figure_a9d"


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-1500(500)1500, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Mean mayoral terms = 0") label(4 "Mean mayoral terms = 3") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore



reghdfe `var' l1_layer1_matched_bomb_51 l1_layer1_matched_bomb_61 l1_layer1_matched_bomb_71 l1_layer1_matched_bomb_81 l1_layer1_matched_bomb_01 l1_layer1_matched_bomb_11 l1_mean_term_post  mean_term_post   numero_confinanti_1951 numero_confinanti_1961 numero_confinanti_1971 numero_confinanti_1981 numero_confinanti_2001 numero_confinanti_2011 l1_numero_confinanti_51 l1_numero_confinanti_61 l1_numero_confinanti_71 l1_numero_confinanti_81 l1_numero_confinanti_01 l1_numero_confinanti_11 contr_15_all_post l1_contr_15_all_post  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[l1_layer1_matched_bomb_`i']+5*_b[l1_numero_confinanti_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[l1_layer1_matched_bomb_`i']+0*_b[l1_numero_confinanti_`i']  , level(90)
	parmest,label saving(`d`i'_bot', replace)
	estimate restore est_`variable'

}

dsconcat `d51_bot' `d61_bot' `d71_bot' `d81_bot' `d01_bot' `d11_bot' `d51_top' `d61_top' `d71_top' `d81_top' `d01_top' `d11_top' 


gen temp = _n
gen line_num = 1 if temp<=6
replace line_num = 2 if temp>6 & temp<=12

gen year = 1951 if temp==1 | temp==7
replace year = 1961 if temp==2 | temp==8
replace year = 1971 if temp==3 | temp==9
replace year = 1981 if temp==4 | temp==10
replace year = 2001 if temp==5 | temp==11
replace year = 2011 if temp==6 | temp==12

rename min95 ci_lower
rename max95 ci_upper
rename estimate coef

local nn=_N+2
set obs `nn'
replace year=1991 if year==. 


replace coef = 0 if year==1991
replace ci_upper = 0 if year==1991
replace ci_lower = 0 if year==1991
drop temp
bysort year: gen temp = _n if year==1991
replace line_num = temp if year==1991

drop temp
sort line_num year

replace year=year-0.3 if line_num==2


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


if "`variable'"=="attivi_f" local title "figure_a9b"
if "`variable'"=="occupati_f" local title "figure_a9e"

graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-1000(250)1000, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Adjacent cities = 0") label(4 "Adjacent cities = 5") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore



reghdfe `var' l1_layer1_matched_bomb_51 l1_layer1_matched_bomb_61 l1_layer1_matched_bomb_71 l1_layer1_matched_bomb_81 l1_layer1_matched_bomb_01 l1_layer1_matched_bomb_11 l1_mean_term_post  mean_term_post  numero_confinanti_post  l1_numero_confinanti_post contr_15_all_1951 contr_15_all_1961 contr_15_all_1971 contr_15_all_1981 contr_15_all_2001 contr_15_all_2011 l1_contr_15_all_51 l1_contr_15_all_61 l1_contr_15_all_71 l1_contr_15_all_81 l1_contr_15_all_01 l1_contr_15_all_11  if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

local variable="`var'"


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[l1_layer1_matched_bomb_`i']+74*_b[l1_contr_15_all_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[l1_layer1_matched_bomb_`i']+65*_b[l1_contr_15_all_`i']  , level(90)
	parmest,label saving(`d`i'_bot', replace)
	estimate restore est_`variable'

}

dsconcat `d51_bot' `d61_bot' `d71_bot' `d81_bot' `d01_bot' `d11_bot' `d51_top' `d61_top' `d71_top' `d81_top' `d01_top' `d11_top' 


gen temp = _n
gen line_num = 1 if temp<=6
replace line_num = 2 if temp>6 & temp<=12

gen year = 1951 if temp==1 | temp==7
replace year = 1961 if temp==2 | temp==8
replace year = 1971 if temp==3 | temp==9
replace year = 1981 if temp==4 | temp==10
replace year = 2001 if temp==5 | temp==11
replace year = 2011 if temp==6 | temp==12

rename min95 ci_lower
rename max95 ci_upper
rename estimate coef

local nn=_N+2
set obs `nn'
replace year=1991 if year==. 


replace coef = 0 if year==1991
replace ci_upper = 0 if year==1991
replace ci_lower = 0 if year==1991
drop temp
bysort year: gen temp = _n if year==1991
replace line_num = temp if year==1991

drop temp
sort line_num year

replace year=year-0.3 if line_num==2


*Labels of the y variables
egen max_upper=max(ci_upper)
egen min_lower=min(ci_lower)
gen add=max_upper*1.2
replace max_upper=max_upper+add if add>0
replace max_upper=max_upper-add if add<0
replace min_lower=min_lower-add if add>0
replace min_lower=min_lower+add if add<0
gen steps=(max_upper-min_lower)/8

sum max_upper
local up=r(mean)
sum min_lower
local down=r(mean)
sum steps
local steps=r(mean)

local mean_dp=round(`mean_dp',0.01)
local p_value=round(`p_value',0.01)


if "`variable'"=="attivi_f" local title "figure_a9c"
if "`variable'"=="occupati_f" local title "figure_a9f"

graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-600(200)600, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Share below 15k = 25th perc.") label(4 "Share below 15k = median") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore

}
