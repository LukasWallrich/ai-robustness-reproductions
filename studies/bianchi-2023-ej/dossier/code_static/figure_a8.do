**********
*FIGURE A8
**********
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

preserve
use "${directory_data}/census_asc.dta", clear
keep if year==1991
gen share_ab_vacanza=ab_vacanza/(ab_occupate+ab_non_occupate)
replace share_ab_vacanza=1 if share_ab_vacanza>1 & share_ab_vacanza!=.
keep pro_com share_ab_vacanza share_ab_proprieta
tempfile panel
save `panel'
restore
merge m:1 pro_com using `panel', keep(1 3) nogenerate


xtile share_ab_proprieta_91=share_ab_proprieta if year==1991, n(4)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_quart_proprieta=(share_ab_proprieta_91>3 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


gen layer1_post_quar_propr=layer1_match_post*top_quart_proprieta
gen quar_propr_post=top_quart_proprieta*post


drop layer1_matched_bomb_1951-layer1_matched_bomb_2011

foreach var of varlist layer1_matched_bomb {
gen `var'_51=`var'*yd1
gen `var'_61=`var'*yd2
gen `var'_71=`var'*yd3
gen `var'_81=`var'*yd4
gen `var'_91=`var'*yd5
gen `var'_01=`var'*yd6
gen `var'_11=`var'*yd7
}

foreach var of varlist layer1_matched_bomb {
gen `var'_qua_51=`var'*yd1*top_quart_proprieta
gen `var'_qua_61=`var'*yd2*top_quart_proprieta
gen `var'_qua_71=`var'*yd3*top_quart_proprieta
gen `var'_qua_81=`var'*yd4*top_quart_proprieta
gen `var'_qua_91=`var'*yd5*top_quart_proprieta
gen `var'_qua_01=`var'*yd6*top_quart_proprieta
gen `var'_qua_11=`var'*yd7*top_quart_proprieta
}

foreach var of varlist top_quart_proprieta {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}

*Drop capoluogo
drop if capoluogo==1

foreach var of varlist  attivi_f occupati_f diff_m_f_attivi diff_m_f_occupati {

reghdfe `var' layer1_matched_bomb_qua_51 layer1_matched_bomb_qua_61 layer1_matched_bomb_qua_71 layer1_matched_bomb_qua_81 layer1_matched_bomb_qua_01 layer1_matched_bomb_qua_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 quar_propr_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_qua_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_qua_`i']  , level(90)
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


replace year=year+0.3 if line_num==2

   
if "`variable'"=="attivi_f" local title "figure_a8a"
if "`variable'"=="occupati_f" local title "figure_a8b"
if "`variable'"=="diff_m_f_attivi" local title "figure_a8e"
if "`variable'"=="diff_m_f_occupati" local title "figure_a8f"

graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)150, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-quartiles homeowners") label(4 "Top-quartile homeowners") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore

}



foreach var of varlist attivi_m occupati_m {

reghdfe `var' layer1_matched_bomb_qua_51 layer1_matched_bomb_qua_61 layer1_matched_bomb_qua_71 layer1_matched_bomb_qua_81 layer1_matched_bomb_qua_01 layer1_matched_bomb_qua_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 quar_propr_post if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


local variable="`var'"


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_qua_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_qua_`i']  , level(90)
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


replace year=year+0.3 if line_num==2

 
if "`variable'"=="attivi_m" local title "figure_a8c"
if "`variable'"=="occupati_m" local title "figure_a8d"

graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-200(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-quartiles homeowners") label(4 "Top-quartile homeowners") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/`title'.png", replace

restore
}
