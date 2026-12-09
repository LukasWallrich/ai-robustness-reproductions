***********
*TABLE    1
***********
*Panel A
use "${directory_data}/tax_rates.dta", clear

eststo clear
eststo: estpost sum ici_ordinaria ici_principale max_tax min_tax
esttab using "${directory_results}/table_1.csv", cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") replace nomtitles onecell nonumbers
eststo clear


*Panel B
use "${directory_data}/balance_sheets.dta", clear
eststo clear
eststo: estpost sum rev_tributi_tot_cap share_tributi rev_trasferimenti_tot_cap share_trasferimenti rev_extratrib_tot_cap share_extra rev_imposte_ici_cap share_ici rev_tot_cap spe_tot_cap
eststo: estpost sum rev_tributi_tot_cap share_tributi rev_trasferimenti_tot_cap share_trasferimenti rev_extratrib_tot_cap share_extra rev_imposte_ici_cap share_ici rev_tot_cap spe_tot_cap if year<1992
eststo: estpost sum rev_tributi_tot_cap share_tributi rev_trasferimenti_tot_cap share_trasferimenti rev_extratrib_tot_cap share_extra rev_imposte_ici_cap share_ici rev_tot_cap spe_tot_cap if year>1992
esttab using "${directory_results}/table_1.csv", cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") append nomtitles onecell nonumbers
eststo clear


*Panel C
use "${directory_data}/census_8mila.dta", clear

merge 1:1 pro_com year using "${directory_data}/census_asc.dta", keep(1 3) keepusing(pop_straniera iscritti_nido_2 nascite share_sotto_3 A_add_ul D_add_ul) nogenerate

eststo clear
eststo: estpost sum popolazione_residente attivi_f occupati_f attivi_m  occupati_m diff_m_f_attivi diff_m_f_occupati pop_straniera iscritti_nido_2 share_sotto_3 A_add_ul D_add_ul
eststo: estpost sum popolazione_residente attivi_f occupati_f attivi_m  occupati_m diff_m_f_attivi diff_m_f_occupati pop_straniera iscritti_nido_2 share_sotto_3 A_add_ul D_add_ul if year<1992
eststo: estpost sum popolazione_residente attivi_f occupati_f attivi_m  occupati_m diff_m_f_attivi diff_m_f_occupati pop_straniera iscritti_nido_2 share_sotto_3 A_add_ul D_add_ul if year>1992
esttab using "${directory_results}/table_1.csv", cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") append nomtitles onecell nonumbers
eststo clear
