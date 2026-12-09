***********
*TABLE   1D
***********
use "${directory_data}/social_security.dta", clear


eststo clear
eststo: estpost sum tot_new_entry tot_re_entry tot_re_entry_impresa tot_work_outside median_salario  log_median_salario median_giorni_retribuiti
esttab using "${directory_results}/table_1d.xls", replace cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") nomtitles onecell nonumbers
eststo clear
eststo: estpost sum tot_new_entry tot_re_entry tot_re_entry_impresa tot_work_outside median_salario  log_median_salario median_giorni_retribuiti if anno_riferimento<=1992
esttab using "${directory_results}/table_1d.xls", append cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") nomtitles onecell nonumbers
eststo clear
eststo: estpost sum tot_new_entry tot_re_entry tot_re_entry_impresa tot_work_outside median_salario  log_median_salario median_giorni_retribuiti if anno_riferimento>1992
esttab using "${directory_results}/table_1d.xls", append cells("mean(fmt(2)) sd(fmt(2)) count(fmt(0)) min(fmt(2)) max(fmt(2))") nomtitles onecell nonumbers
