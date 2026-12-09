*********
*FIGURE 2
*********
use "${directory_data}/data_maps.dta", clear

gen circle2=circle
replace circle2=-1 if circle==4 | circle==5

spmap tonnage_bombs_after_arm using "${directory_data}/comunicoord.dta", id(_ID) clmethod(custom) clbreaks(0 0.1 500 2000 12000) ///
osize(none none none none) ocolor(gs16 gs12 gs6 gs0) fcolor(gs16 gs12 gs6 gs0) legtitle(Tons of bombs after armistice) ///
line(data("${directory_data}/prov_91_coord.dta") by(_ID) color(gs0 ...) size(vthin ...) legenda(off))
graph export "${directory_results}/figure_2a.png", replace



spmap circle2 using "${directory_data}/comunicoord.dta", id(_ID) clmethod(custom) ///
clbreaks(-1.5 -0.5 0.5 1.5 2.5 3.5) osize(none none none none none) ocolor(gs16 gs0 gs10 gs7  gs13) ///
fcolor(gs16 gs0 gs10 gs7  gs13) ///
legend(order (3 5 2 4 6 ) label(4 "Matched to targets") label(5 "Target adjacent") label(6 "Target distant") label(3 "Targets" ) label(2 "Other municipalities")) ///
line(data("${directory_data}/prov_91_coord.dta") by(_ID) color(gs0 ...) size(vthin ...) legenda(off))
graph export "${directory_results}/figure_2b.png", replace
