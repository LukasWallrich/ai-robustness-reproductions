**********
*FIGURE A4
**********

*Panels A to C
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

*Gen above-median, top-tertile, and top-quartile of shares of younger parents
xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(10)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91

gen above_median_proprieta=(share_ab_proprieta_91>5 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(3)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_tert_proprieta=(share_ab_proprieta_91>2 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=giovani_con_figli if year==1991, n(4)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_quart_proprieta=(share_ab_proprieta_91>3 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91

gen layer1_post_med_propr=layer1_match_post*above_median_proprieta
gen med_propr_post=above_median_proprieta*post
gen layer1_post_ter_propr=layer1_match_post*top_tert_proprieta
gen ter_propr_post=top_tert_proprieta*post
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
gen `var'_med_51=`var'*yd1*above_median_proprieta
gen `var'_med_61=`var'*yd2*above_median_proprieta
gen `var'_med_71=`var'*yd3*above_median_proprieta
gen `var'_med_81=`var'*yd4*above_median_proprieta
gen `var'_med_91=`var'*yd5*above_median_proprieta
gen `var'_med_01=`var'*yd6*above_median_proprieta
gen `var'_med_11=`var'*yd7*above_median_proprieta
}

foreach var of varlist layer1_matched_bomb {
gen `var'_ter_51=`var'*yd1*top_tert_proprieta
gen `var'_ter_61=`var'*yd2*top_tert_proprieta
gen `var'_ter_71=`var'*yd3*top_tert_proprieta
gen `var'_ter_81=`var'*yd4*top_tert_proprieta
gen `var'_ter_91=`var'*yd5*top_tert_proprieta
gen `var'_ter_01=`var'*yd6*top_tert_proprieta
gen `var'_ter_11=`var'*yd7*top_tert_proprieta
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

foreach var of varlist above_median_proprieta top_tert_proprieta top_quart_proprieta {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}



foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_qua_51 layer1_matched_bomb_qua_61 layer1_matched_bomb_qua_71 layer1_matched_bomb_qua_81 layer1_matched_bomb_qua_01 layer1_matched_bomb_qua_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 top_quart_proprieta_1951 top_quart_proprieta_1961 top_quart_proprieta_1971 top_quart_proprieta_1981 top_quart_proprieta_2001 top_quart_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)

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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-quartiles young parents") label(4 "Top-quartile young parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a4c.png", replace

restore




reghdfe `variable' layer1_matched_bomb_ter_51 layer1_matched_bomb_ter_61 layer1_matched_bomb_ter_71 layer1_matched_bomb_ter_81 layer1_matched_bomb_ter_01 layer1_matched_bomb_ter_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 top_tert_proprieta_1951 top_tert_proprieta_1961 top_tert_proprieta_1971 top_tert_proprieta_1981 top_tert_proprieta_2001 top_tert_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_ter_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_ter_`i']  , level(90)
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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-tertiles young parents") label(4 "Top-tertile young parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a4b.png", replace

restore



reghdfe `variable' layer1_matched_bomb_med_51 layer1_matched_bomb_med_61 layer1_matched_bomb_med_71 layer1_matched_bomb_med_81 layer1_matched_bomb_med_01 layer1_matched_bomb_med_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 above_median_proprieta_1951 above_median_proprieta_1961 above_median_proprieta_1971 above_median_proprieta_1981 above_median_proprieta_2001 above_median_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_med_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_med_`i']  , level(90)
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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Below-median young parents") label(4 "Above-median young parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a4a.png", replace

restore

}





*Panels D to F
use "${directory_data}/census_8mila.dta", clear

global trends alt_year rural_year pop_year

*Drop capoluogo
drop if capoluogo==1

*Gen above-median, top-tertile, and top-quartile of shares of younger parents
xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(10)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91

gen above_median_proprieta=(share_ab_proprieta_91>5 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(3)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_tert_proprieta=(share_ab_proprieta_91>2 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


xtile share_ab_proprieta_91=govani_monogenitori if year==1991, n(4)
by pro_com, s: egen share_ab_proprieta_91_min=min(share_ab_proprieta_91)
drop share_ab_proprieta_91
rename share_ab_proprieta_91_min share_ab_proprieta_91
gen top_quart_proprieta=(share_ab_proprieta_91>3 & share_ab_proprieta_91!=.)
drop share_ab_proprieta_91


gen layer1_post_med_propr=layer1_match_post*above_median_proprieta
gen med_propr_post=above_median_proprieta*post
gen layer1_post_ter_propr=layer1_match_post*top_tert_proprieta
gen ter_propr_post=top_tert_proprieta*post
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
gen `var'_med_51=`var'*yd1*above_median_proprieta
gen `var'_med_61=`var'*yd2*above_median_proprieta
gen `var'_med_71=`var'*yd3*above_median_proprieta
gen `var'_med_81=`var'*yd4*above_median_proprieta
gen `var'_med_91=`var'*yd5*above_median_proprieta
gen `var'_med_01=`var'*yd6*above_median_proprieta
gen `var'_med_11=`var'*yd7*above_median_proprieta
}

foreach var of varlist layer1_matched_bomb {
gen `var'_ter_51=`var'*yd1*top_tert_proprieta
gen `var'_ter_61=`var'*yd2*top_tert_proprieta
gen `var'_ter_71=`var'*yd3*top_tert_proprieta
gen `var'_ter_81=`var'*yd4*top_tert_proprieta
gen `var'_ter_91=`var'*yd5*top_tert_proprieta
gen `var'_ter_01=`var'*yd6*top_tert_proprieta
gen `var'_ter_11=`var'*yd7*top_tert_proprieta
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

foreach var of varlist above_median_proprieta top_tert_proprieta top_quart_proprieta {
gen `var'_1951=`var'*yd1
gen `var'_1961=`var'*yd2
gen `var'_1971=`var'*yd3
gen `var'_1981=`var'*yd4
gen `var'_1991=`var'*yd5
gen `var'_2001=`var'*yd6
gen `var'_2011=`var'*yd7
}


foreach var of varlist attivi_f {

reghdfe `var' layer1_matched_bomb_qua_51 layer1_matched_bomb_qua_61 layer1_matched_bomb_qua_71 layer1_matched_bomb_qua_81 layer1_matched_bomb_qua_01 layer1_matched_bomb_qua_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 top_quart_proprieta_1951 top_quart_proprieta_1961 top_quart_proprieta_1971 top_quart_proprieta_1981 top_quart_proprieta_2001 top_quart_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-quartiles young single parents") label(4 "Top-quartile young single parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a4f.png", replace

restore




reghdfe `variable' layer1_matched_bomb_ter_51 layer1_matched_bomb_ter_61 layer1_matched_bomb_ter_71 layer1_matched_bomb_ter_81 layer1_matched_bomb_ter_01 layer1_matched_bomb_ter_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 top_tert_proprieta_1951 top_tert_proprieta_1961 top_tert_proprieta_1971 top_tert_proprieta_1981 top_tert_proprieta_2001 top_tert_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_ter_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_ter_`i']  , level(90)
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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Bottom-tertiles young single parents") label(4 "Top-tertile young single parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8))
graph export "${directory_results}/figure_a4e.png", replace

restore



reghdfe `variable' layer1_matched_bomb_med_51 layer1_matched_bomb_med_61 layer1_matched_bomb_med_71 layer1_matched_bomb_med_81 layer1_matched_bomb_med_01 layer1_matched_bomb_med_11 layer1_matched_bomb_51 layer1_matched_bomb_61 layer1_matched_bomb_71 layer1_matched_bomb_81 layer1_matched_bomb_01 layer1_matched_bomb_11 above_median_proprieta_1951 above_median_proprieta_1961 above_median_proprieta_1971 above_median_proprieta_1981 above_median_proprieta_2001 above_median_proprieta_2011 if (layer1_matched_bomb==1 | layer1_matched_nobomb==1), absorb(region_year pro_com ${trends}) cluster(pro_com)


preserve

tempfile d51_bot d61_bot d71_bot d81_bot d01_bot d11_bot d51_top d61_top d71_top d81_top d01_top d11_top 
est store est_`variable'

foreach i in 51 61 71 81 01 11 {
	lincomest _b[layer1_matched_bomb_`i']+1*_b[layer1_matched_bomb_med_`i'] , level(90)
	parmest,label saving(`d`i'_top', replace)
	estimate restore est_`variable'
	lincomest _b[layer1_matched_bomb_`i']+0*_b[layer1_matched_bomb_med_`i']  , level(90)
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


graph twoway (rcap ci_upper ci_lower year if line_num==1, color(dknavy)) ///
(scatter coef year if line_num==1, color(dknavy) lpatter(solid) symbol("s")) ///
(rcap ci_upper ci_lower year if line_num==2, lpattern(dash) color("249 93 106")) ///
(scatter coef year if line_num==2, color("249 93 106") symbol("d")), yline(0, lcolor(black)) xline(1991.2, lcolor(maroon) lpattern(dash)) ///
xlabel(1951(10)2011) ylabel(-150(50)200, format(%6.0f)) legend(ring(0) pos(11) col(1) order(4 2) label(2 "Below-median young single parents") label(4 "Above-median young single parents") size(*0.8)) xtitle(Year) ytitle(Change in cities adjacent to target locations, size(*0.8)) 
graph export "${directory_results}/figure_a4d.png", replace

restore
}
