***********
*FIGURE A13
***********
use "${directory_data}/municipal_elections.dta", clear

graph twoway bar count_election date if date>=11323 & date<=18628, color(dknavy) barwidth(100) ytitle("Number of elections") xtitle("") xlabel(,alternate labsize(small))
graph export "${directory_results}/figure_a13.png", replace
