**********
*FIGURE A11
**********
use "${directory_data}/shiw_grandparents.dta", clear

keep if female==1
collapse  m_above_80 one_above_80, by(age)

graph twoway connected m_above_80 age if age<=60, xtitle("Age") ytitle("Share with father above 80") color(dknavy) msymbol(d)
graph export "${directory_results}/figure_a11a.png", replace

graph twoway connected one_above_80 age if age<=60, xtitle("Age") ytitle("Share with one parent above 80") color(dknavy) msymbol(d)
graph export "${directory_results}/figure_a11b.png", replace
