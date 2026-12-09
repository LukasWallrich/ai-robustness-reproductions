***********
*TABLE   A1
***********
*Panel A
use "${directory_data}/balance_sheets.dta", clear

eststo clear
eststo: estpost sum share_gestione share_giustizia share_polizia share_istruzione share_cultura share_sport share_turismo share_trasporti share_ambiente share_sociale share_sviluppo share_rev_gestione share_rev_giustizia share_rev_polizia share_rev_istruzione share_rev_cultura share_rev_sport share_rev_turismo share_rev_trasporti share_rev_ambiente share_rev_sociale share_asilo share_rev_asili if year>1992
esttab using "${directory_results}/table_a1.csv", cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") replace nomtitles onecell nonumbers
eststo clear
