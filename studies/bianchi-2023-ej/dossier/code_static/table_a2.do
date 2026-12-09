***********
*TABLE   A2
***********
*Panels A and B
use "${directory_data}/census_asc.dta", clear

keep if year==1991

local counter=0

foreach var of varlist avg_rendita diff_rev_tributi_tot_cap {

foreach treat of varlist share_abitazioni_prewar {

local counter=`counter'+1
if `counter'==1 local command replace
if `counter'!=1 local command append


reghdfe `var' `treat' if zonaaltimetrica!=., absorb(cod_reg) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", `command' dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE")

reghdfe `var' `treat' if zonaaltimetrica!=., absorb(cod_pro) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE")

reghdfe `var' `treat' avg_vani if zonaaltimetrica!=., absorb(cod_pro) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE + vani")

reghdfe `var' `treat' avg_vani share_uiu_high if zonaaltimetrica!=., absorb(cod_pro) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE + vani + quality")


reghdfe `var' `treat' avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain if zonaaltimetrica!=., absorb(cod_pro zonaaltimetrica gradodiurbanizzazione) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE + vani + geography")

reghdfe `var' `treat' avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female if zonaaltimetrica!=., absorb(cod_pro zonaaltimetrica gradodiurbanizzazione) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE + vani + geography + demography")

reghdfe `var' `treat' avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi if zonaaltimetrica!=., absorb(cod_pro zonaaltimetrica gradodiurbanizzazione) vce(cluster cod_pro)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop( avg_vani share_uiu_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Province FE + vani + geography + demography + economy")

}

}


*Panel C
use "${directory_data}/rental_values.dta", clear

foreach var of varlist median_loc_min {

foreach treat of varlist share_abitazioni_prewar {

reghdfe `var' `treat', absorb(year_real) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Year FE")


reghdfe `var' `treat', absorb(cod_reg year_real) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE")

reghdfe `var' `treat' avg_vani, absorb(cod_reg year_real) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE + vani alt")

reghdfe `var' `treat' avg_vani share_vani_high, absorb(cod_reg year_real) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE + vani alt + quality")


reghdfe `var' `treat' avg_vani share_vani_high superficie_census litorale altitudine_centro mountain, absorb(cod_reg year_real zonaaltimetrica gradodiurbanizzazione) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE + vani + geography")

reghdfe `var' `treat' avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female, absorb(cod_reg year_real zonaaltimetrica gradodiurbanizzazione) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE + vani + geography + demography")

reghdfe `var' `treat' avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi, absorb(cod_reg year_real zonaaltimetrica gradodiurbanizzazione) vce(robust)
sum `var' if e(sample)
local mean=r(mean)
local mean=round(`mean',0.01)
local sd=r(sd)
local sd=round(`sd',0.01)
sum `treat' if e(sample)
local mean_treat=r(mean)
local mean_treat=round(`mean_treat',0.01)
local sd_treat=r(sd)
local sd_treat=round(`sd_treat',0.01) 

outreg2 using "${directory_results}/table_a2.xls", append dec(3) addtext("Mean","`mean'", "Std. Dev.","`sd'", "Mean Treat","`mean_treat'", "Std. Dev. Treat","`sd_treat'") drop(avg_vani share_vani_high superficie_census litorale altitudine_centro mountain log_pop_residente share_oltre_65 share_small_fam share_stranieri share_female share_laurea share_disoccupati share_industria share_servizi provd* regd* city_bombed*) cttop("Region FE + vani + geography + demography + economy")

}

}


*Delete txt files
local txtfiles: dir "${directory_results}/" files "*.txt"
foreach txt in `txtfiles' {
    erase `"${directory_results}/`txt'"'
}
