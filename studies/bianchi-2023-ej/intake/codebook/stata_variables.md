# Value-free data dictionary

The archive supplies field labels, value-label definitions and display formats inside the Stata files. This dictionary copies those metadata. It covers the corresponding CSV exports by filename as well. The archive contains the replication README, which links to provider manuals, and contains no separate provider codebook documents.

See the README’s Data Availability section for the original [8mila documentation](https://ottomilacensus.istat.it/documentazione/), [ASC manual](https://asc.istat.it/ASC/docs/manuale_utente.pdf), [municipal finances documentation](https://finanzalocale.interno.gov.it/apps/floc.php/in/cod/4), [THOR documentation](https://web.archive.org/web/20170117120517/http://www.au.af.mil/au/afri/thor/), [ISTAT geographies](https://www.istat.it/it/archivio/6789), [SHIW manuals](https://www.bancaditalia.it/statistiche/tematiche/indagini-famiglie-imprese/bilanci-famiglie/documentazione/index.html), [election data notes](https://elezionistorico.interno.gov.it/includes/info.php), [ESS data documentation](https://www.europeansocialsurvey.org/data/), and [rental data documentation](https://www1.agenziaentrate.gov.it/servizi/Consultazione/ricerca.htm).

## balance_sheets.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `year` | int | %8.0g | year | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `cod_pro` | int | %8.0g | province code | — |
| `pro_com` | long | %12.0g | city code | — |
| `popolazione_residente` | float | %9.0g | population | — |
| `superficie_ha` | float | %9.0g | city area (ha) | — |
| `have_asilo` | byte | %9.0g | =1 if city has nursery school | — |
| `have_econ_dev` | byte | %9.0g | =1 if city has development programs | — |
| `have_infraction` | byte | %9.0g | =1 if city has financial infractions | — |
| `tot_infraction` | byte | %9.0g | number of financial infractions | — |
| `share_tributi` | float | %9.0g | share of revenues from local taxes | — |
| `share_trasferimenti` | float | %9.0g | share of revenues from govt transfers | — |
| `share_extra` | float | %9.0g | share of revenues from extra sources | — |
| `share_tributi_extra` | float | %9.0g | share of revenues from local taxes and extra sources | — |
| `share_rev_spe` | float | %9.0g | share of revenues over spending | — |
| `ratio` | float | %9.0g | revenues over spending | — |
| `share_deficit` | float | %9.0g | share of deficit over revenues | — |
| `rev_tributi_tot_cap` | float | %9.0g | revenues from local taxes per capita | — |
| `rev_trasferimenti_tot_cap` | float | %9.0g | revenues from govt. transfers per capita | — |
| `rev_extratrib_tot_cap` | float | %9.0g | revenues from extra sources per capita | — |
| `tributi_extra_cap` | float | %9.0g | revenues from taxes and extra sources per capita | — |
| `rev_tot_cap` | float | %9.0g | total revenues per capita | — |
| `spe_tot_cap` | float | %9.0g | total expenditures per capita | — |
| `deficit_cap` | float | %9.0g | financial deficit per capita | — |
| `rev_capitali_tot_cap` | float | %9.0g | capital revenues per capita | — |
| `rev_prestiti_tot_cap` | float | %9.0g | revenues from loan servicing per capita | — |
| `spe_correnti_cap` | float | %9.0g | current spending per capita | — |
| `spe_capitale_cap` | float | %9.0g | capital spending per capita | — |
| `spe_prestiti_cap` | float | %9.0g | loan payments per capita | — |
| `strutture_asilo` | byte | %9.0g | number of public nursery schools | — |
| `istanze_costruzione` | float | %9.0g | number of requests for new buildings | — |
| `rilasciate_costruzione` | float | %9.0g | number of approved requests for new buildings | — |
| `share_ici` | float | %9.0g | share revenues from LPT | — |
| `share_gestione` | float | %9.0g | share of spending for admin tasks | — |
| `share_giustizia` | float | %9.0g | share of spending for justice system | — |
| `share_polizia` | float | %9.0g | share of spending for local police | — |
| `share_istruzione` | float | %9.0g | share of spending for education | — |
| `share_cultura` | float | %9.0g | share of spending for culture | — |
| `share_sport` | float | %9.0g | share of spending for sport | — |
| `share_turismo` | float | %9.0g | share of spending for tourism | — |
| `share_trasporti` | float | %9.0g | share of spending for transportation | — |
| `share_ambiente` | float | %9.0g | share of spending for public health | — |
| `share_sociale` | float | %9.0g | share of spending for welfare | — |
| `share_asilo` | float | %9.0g | share of spending for nursery schools | — |
| `share_sviluppo` | float | %9.0g | share of spending for economic development | — |
| `share_domande_costruzione` | float | %9.0g | share of issued building permits | — |
| `share_rev_gestione` | float | %9.0g | share of revenues from admin tasks | — |
| `share_rev_giustizia` | float | %9.0g | share of revenues from justice system | — |
| `share_rev_polizia` | float | %9.0g | share of revenues from local police | — |
| `share_rev_cultura` | float | %9.0g | share of revenues from culture | — |
| `share_rev_istruzione` | float | %9.0g | share of revenues from education | — |
| `share_rev_sport` | float | %9.0g | share of revenues from sport | — |
| `share_rev_turismo` | float | %9.0g | share of revenues from tourism | — |
| `share_rev_trasporti` | float | %9.0g | share of revenues from transportation | — |
| `share_rev_ambiente` | float | %9.0g | share of revenues from public health | — |
| `share_rev_sociale` | float | %9.0g | share of revenues from welfare | — |
| `share_rev_asili` | float | %9.0g | share of revenues from nursery schools | — |
| `share_spe_servizi` | float | %9.0g | share spending for local services | — |
| `rev_imposte_ici_cap` | float | %9.0g | per capita revenues from LPT | — |
| `rev_gestione_addetto` | float | %9.0g | revenues for admin tasks per employee | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `detrazione_principale` | double | %10.0g | reduction for homeowners | — |
| `ici_ordinaria` | double | %10.0g | main LPT rate | — |
| `ici_principale` | double | %10.0g | LPT rate for homeowners | — |
| `benefit_homeowners` | byte | %9.0g | =1 if reductions of LPT for homeowners | — |
| `nascite` | int | %10.0g | number of births | — |
| `capoluogo` | byte | %9.0g | — | — |
| `pop_residente` | long | %10.0g | population | — |
| `litorale` | byte | %10.0g | =1 if coastal city | — |
| `urban` | byte | %9.0g | — | — |
| `rural` | byte | %9.0g | =1 if rural | — |
| `altitudine_minima` | int | %8.0g | altitude | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer` | long | %10.0g | city code of adjacent targeted city | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `layer1_matched_layer1` | byte | %9.0g | =1 if near target and matched | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1990.0000 | — |
| `yd2` | byte | %8.0g | year==  1991.0000 | — |
| `yd3` | byte | %8.0g | year==  1992.0000 | — |
| `yd4` | byte | %8.0g | year==  1993.0000 | — |
| `yd5` | byte | %8.0g | year==  1994.0000 | — |
| `yd6` | byte | %8.0g | year==  1995.0000 | — |
| `yd7` | byte | %8.0g | year==  1996.0000 | — |
| `yd8` | byte | %8.0g | year==  1997.0000 | — |
| `yd9` | byte | %8.0g | year==  1998.0000 | — |
| `yd10` | byte | %8.0g | year==  1999.0000 | — |
| `yd11` | byte | %8.0g | year==  2000.0000 | — |
| `yd12` | byte | %8.0g | year==  2001.0000 | — |
| `yd13` | byte | %8.0g | year==  2002.0000 | — |
| `yd14` | byte | %8.0g | year==  2003.0000 | — |
| `yd15` | byte | %8.0g | year==  2004.0000 | — |
| `yd16` | byte | %8.0g | year==  2005.0000 | — |
| `yd17` | byte | %8.0g | year==  2006.0000 | — |
| `yd18` | byte | %8.0g | year==  2007.0000 | — |
| `yd19` | byte | %8.0g | year==  2008.0000 | — |
| `yd20` | byte | %8.0g | year==  2009.0000 | — |
| `yd21` | byte | %8.0g | year==  2010.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `layer1_post` | byte | %9.0g | — | — |
| `matched_bomb_1990` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_1992` | byte | %9.0g | — | — |
| `matched_bomb_1993` | byte | %9.0g | — | — |
| `matched_bomb_1994` | byte | %9.0g | — | — |
| `matched_bomb_1995` | byte | %9.0g | — | — |
| `matched_bomb_1996` | byte | %9.0g | — | — |
| `matched_bomb_1997` | byte | %9.0g | — | — |
| `matched_bomb_1998` | byte | %9.0g | — | — |
| `matched_bomb_1999` | byte | %9.0g | — | — |
| `matched_bomb_2000` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2002` | byte | %9.0g | — | — |
| `matched_bomb_2003` | byte | %9.0g | — | — |
| `matched_bomb_2004` | byte | %9.0g | — | — |
| `matched_bomb_2005` | byte | %9.0g | — | — |
| `matched_bomb_2006` | byte | %9.0g | — | — |
| `matched_bomb_2007` | byte | %9.0g | — | — |
| `matched_bomb_2008` | byte | %9.0g | — | — |
| `matched_bomb_2009` | byte | %9.0g | — | — |
| `matched_bomb_2010` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1990` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1992` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1993` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1994` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1995` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1996` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1997` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1998` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1999` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2000` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2002` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2003` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2004` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2005` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2006` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2007` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2008` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2009` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2010` | byte | %9.0g | — | — |
| `layer1_bomb_1990` | byte | %9.0g | — | — |
| `layer1_bomb_1991` | byte | %9.0g | — | — |
| `layer1_bomb_1992` | byte | %9.0g | — | — |
| `layer1_bomb_1993` | byte | %9.0g | — | — |
| `layer1_bomb_1994` | byte | %9.0g | — | — |
| `layer1_bomb_1995` | byte | %9.0g | — | — |
| `layer1_bomb_1996` | byte | %9.0g | — | — |
| `layer1_bomb_1997` | byte | %9.0g | — | — |
| `layer1_bomb_1998` | byte | %9.0g | — | — |
| `layer1_bomb_1999` | byte | %9.0g | — | — |
| `layer1_bomb_2000` | byte | %9.0g | — | — |
| `layer1_bomb_2001` | byte | %9.0g | — | — |
| `layer1_bomb_2002` | byte | %9.0g | — | — |
| `layer1_bomb_2003` | byte | %9.0g | — | — |
| `layer1_bomb_2004` | byte | %9.0g | — | — |
| `layer1_bomb_2005` | byte | %9.0g | — | — |
| `layer1_bomb_2006` | byte | %9.0g | — | — |
| `layer1_bomb_2007` | byte | %9.0g | — | — |
| `layer1_bomb_2008` | byte | %9.0g | — | — |
| `layer1_bomb_2009` | byte | %9.0g | — | — |
| `layer1_bomb_2010` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `alt_year` | int | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | int | %9.0g | deciles of pop in 1991-year fe | — |
| `top_ordinaria` | byte | %9.0g | =1 if max rate | — |
| `top_principale` | byte | %9.0g | =1 if max rate for homeowners | — |
| `min_ordinaria` | byte | %9.0g | =1 if min tax rate | — |
| `min_principale` | byte | %9.0g | =1 if min tax rate for homeowners | — |
| `runoff` | byte | %9.0g | runoff election | — |
| `term` | byte | %9.0g | mayoral term | — |
| `numero_confinanti` | byte | %9.0g | number of adjacent cities | — |
| `contr_15_all` | float | %9.0g | share of hh <15k | — |
| `term_l1` | byte | %9.0g | — | — |
| `runoff_l1` | byte | %9.0g | — | — |
| `numero_confinanti_l1` | byte | %9.0g | — | — |
| `contr_15_all_l1` | float | %9.0g | — | — |

## census_8mila_extended.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %9.0g | city code | — |
| `year` | int | %10.0g | year | — |
| `popolazione_residente` | long | %10.0g | population | — |
| `govani_monogenitori` | double | %10.0g | Giovani (15-34) genitori single sul tot giovani | — |
| `giovani_con_figli` | double | %10.0g | Giovani (15-34) in coppie con figli sul tot giovani | — |
| `popolazione_m` | float | %9.0g | male population | — |
| `popolazione_f` | float | %9.0g | female population | — |
| `attivi_m` | int | %9.0g | male labor force participation | — |
| `attivi_f` | int | %9.0g | female labor force participation | — |
| `occupati_m` | int | %9.0g | male employment | — |
| `occupati_f` | int | %9.0g | female employment | — |
| `diff_m_f_attivi` | int | %9.0g | gender gap in participation | — |
| `diff_m_f_occupati` | int | %9.0g | gender gap in employment | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `tonnage_bombs_after_arm` | float | %9.0g | — | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1951.0000 | — |
| `yd2` | byte | %8.0g | year==  1961.0000 | — |
| `yd3` | byte | %8.0g | year==  1971.0000 | — |
| `yd4` | byte | %8.0g | year==  1981.0000 | — |
| `yd5` | byte | %8.0g | year==  1991.0000 | — |
| `yd6` | byte | %8.0g | year==  2001.0000 | — |
| `yd7` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `matched_bomb_1951` | byte | %9.0g | — | — |
| `matched_bomb_1961` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1951` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1961` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |

## census_8mila_more_extended.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %9.0g | city code | — |
| `year` | int | %10.0g | year | — |
| `popolazione_residente` | long | %10.0g | population | — |
| `govani_monogenitori` | double | %10.0g | Giovani (15-34) genitori single sul tot giovani | — |
| `giovani_con_figli` | double | %10.0g | Giovani (15-34) in coppie con figli sul tot giovani | — |
| `popolazione_m` | float | %9.0g | male population | — |
| `popolazione_f` | float | %9.0g | female population | — |
| `attivi_m` | int | %9.0g | male labor force participation | — |
| `attivi_f` | int | %9.0g | female labor force participation | — |
| `occupati_m` | int | %9.0g | male employment | — |
| `occupati_f` | int | %9.0g | female employment | — |
| `diff_m_f_attivi` | int | %9.0g | gender gap in participation | — |
| `diff_m_f_occupati` | int | %9.0g | gender gap in employment | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `tonnage_bombs_after_arm` | float | %9.0g | — | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1951.0000 | — |
| `yd2` | byte | %8.0g | year==  1961.0000 | — |
| `yd3` | byte | %8.0g | year==  1971.0000 | — |
| `yd4` | byte | %8.0g | year==  1981.0000 | — |
| `yd5` | byte | %8.0g | year==  1991.0000 | — |
| `yd6` | byte | %8.0g | year==  2001.0000 | — |
| `yd7` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `matched_bomb_1951` | byte | %9.0g | — | — |
| `matched_bomb_1961` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1951` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1961` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |

## census_8mila_reg_stratified.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %9.0g | city code | — |
| `year` | int | %10.0g | year | — |
| `popolazione_residente` | long | %10.0g | population | — |
| `govani_monogenitori` | double | %10.0g | Giovani (15-34) genitori single sul tot giovani | — |
| `giovani_con_figli` | double | %10.0g | Giovani (15-34) in coppie con figli sul tot giovani | — |
| `popolazione_m` | float | %9.0g | male population | — |
| `popolazione_f` | float | %9.0g | female population | — |
| `attivi_m` | int | %9.0g | male labor force participation | — |
| `attivi_f` | int | %9.0g | female labor force participation | — |
| `occupati_m` | int | %9.0g | male employment | — |
| `occupati_f` | int | %9.0g | female employment | — |
| `diff_m_f_attivi` | int | %9.0g | gender gap in participation | — |
| `diff_m_f_occupati` | int | %9.0g | gender gap in employment | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `tonnage_bombs_after_arm` | float | %9.0g | — | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1951.0000 | — |
| `yd2` | byte | %8.0g | year==  1961.0000 | — |
| `yd3` | byte | %8.0g | year==  1971.0000 | — |
| `yd4` | byte | %8.0g | year==  1981.0000 | — |
| `yd5` | byte | %8.0g | year==  1991.0000 | — |
| `yd6` | byte | %8.0g | year==  2001.0000 | — |
| `yd7` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `matched_bomb_1951` | byte | %9.0g | — | — |
| `matched_bomb_1961` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1951` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1961` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |

## census_8mila_rip_stratified.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %9.0g | city code | — |
| `year` | int | %10.0g | year | — |
| `popolazione_residente` | long | %10.0g | population | — |
| `govani_monogenitori` | double | %10.0g | Giovani (15-34) genitori single sul tot giovani | — |
| `giovani_con_figli` | double | %10.0g | Giovani (15-34) in coppie con figli sul tot giovani | — |
| `popolazione_m` | float | %9.0g | male population | — |
| `popolazione_f` | float | %9.0g | female population | — |
| `attivi_m` | int | %9.0g | male labor force participation | — |
| `attivi_f` | int | %9.0g | female labor force participation | — |
| `occupati_m` | int | %9.0g | male employment | — |
| `occupati_f` | int | %9.0g | female employment | — |
| `diff_m_f_attivi` | int | %9.0g | gender gap in participation | — |
| `diff_m_f_occupati` | int | %9.0g | gender gap in employment | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `tonnage_bombs_after_arm` | float | %9.0g | — | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1951.0000 | — |
| `yd2` | byte | %8.0g | year==  1961.0000 | — |
| `yd3` | byte | %8.0g | year==  1971.0000 | — |
| `yd4` | byte | %8.0g | year==  1981.0000 | — |
| `yd5` | byte | %8.0g | year==  1991.0000 | — |
| `yd6` | byte | %8.0g | year==  2001.0000 | — |
| `yd7` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `matched_bomb_1951` | byte | %9.0g | — | — |
| `matched_bomb_1961` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1951` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1961` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |

## census_8mila.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %9.0g | city code | — |
| `year` | int | %10.0g | year | — |
| `popolazione_residente` | long | %10.0g | population | — |
| `incidenza_pop_centri` | double | %10.0g | pop in urban areas | — |
| `densita_8mila` | double | %10.0g | density | — |
| `share_sotto_6` | double | %10.0g | share below 6yo | — |
| `share_oltre_75` | double | %10.0g | share above 75yo | — |
| `indice_vecchiaia` | double | %10.0g | aging index | — |
| `size_fam` | double | %10.0g | hh size | — |
| `govani_monogenitori` | double | %10.0g | Giovani (15-34) genitori single sul tot giovani | — |
| `giovani_con_figli` | double | %10.0g | Giovani (15-34) in coppie con figli sul tot giovani | — |
| `mq_occupante` | double | %10.0g | squared m per resident | — |
| `media_occupanti` | double | %10.0g | residents per building | — |
| `diff_genere_scuola` | double | %10.0g | gender gap in education | — |
| `alloggi_impropri` | double | %10.0g | inadequate buildings (%) | — |
| `fam_disagio_econ` | double | %10.0g | hh in econ distress (%) | — |
| `giovani_fuori` | double | %10.0g | youth outside labor force | — |
| `fam_disagio_ass` | double | %10.0g | hh in need of caregiving (%) | — |
| `popolazione_m` | float | %9.0g | male population | — |
| `popolazione_f` | float | %9.0g | female population | — |
| `liv_analfabeti` | float | %9.0g | illiterate residents | — |
| `liv_laureati` | float | %9.0g | residents with univ degree | — |
| `attivi_m` | float | %9.0g | male labor force participation | — |
| `attivi_f` | float | %9.0g | female labor force participation | — |
| `occupati_m` | float | %9.0g | male employment | — |
| `occupati_f` | float | %9.0g | female employment | — |
| `diff_m_f_attivi` | float | %9.0g | gender gap in participation | — |
| `diff_m_f_occupati` | float | %9.0g | gender gap in employment | — |
| `litorale` | byte | %10.0g | =1 if coastal | — |
| `rural` | byte | %9.0g | =1 if rural | — |
| `altitudine_minima` | int | %8.0g | altitude | — |
| `capoluogo` | byte | %9.0g | — | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `pop_residente` | long | %10.0g | population | — |
| `tonnage_bombs_after_arm` | float | %9.0g | tonnage of Allied tactical bombings after armistice | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer` | long | %10.0g | city code of adjacent targeted city | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `layer1_matched_layer1` | byte | %9.0g | =1 if near target and matched | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1951.0000 | — |
| `yd2` | byte | %8.0g | year==  1961.0000 | — |
| `yd3` | byte | %8.0g | year==  1971.0000 | — |
| `yd4` | byte | %8.0g | year==  1981.0000 | — |
| `yd5` | byte | %8.0g | year==  1991.0000 | — |
| `yd6` | byte | %8.0g | year==  2001.0000 | — |
| `yd7` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `layer1_post` | byte | %9.0g | — | — |
| `matched_bomb_1951` | byte | %9.0g | — | — |
| `matched_bomb_1961` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1951` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1961` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | int | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `litorale_year` | byte | %9.0g | coastal-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |
| `montano_year` | byte | %9.0g | mountain-year fe | — |
| `cap_attivi_f` | float | %9.0g | share of women in labor force over women 15-65yo | — |
| `cap_occupati_f` | float | %9.0g | share of employed women over women 15-65yo | — |
| `mean_term` | float | %9.0g | avg number of terms | — |
| `numero_confinanti` | byte | %9.0g | number of adjacent cities | — |
| `contr_15_all` | float | %9.0g | share of hh below 15k | — |
| `marshall_plan_aid_total` | long | %9.0g | MP aid at prov level | — |
| `marshall_plan_aid_private` | int | %9.0g | MP aid for private buildings | — |
| `marshall_plan_aid_buildings` | int | %9.0g | MP aid for buildings | — |
| `lat` | double | %10.0g | latitude | — |
| `lng` | double | %10.0g | longitude | — |
| `vani_year` | byte | %9.0g | rooms-year fe | — |
| `share_uiu_high_year` | byte | %9.0g | share-high-quality-buildings-year fe | — |
| `pop_quint_year` | byte | %9.0g | quintiles of pop in 1991-year fe | — |
| `pop_quart_year` | byte | %9.0g | quartiles of pop in 1991-year fe | — |
| `pop_tert_year` | byte | %9.0g | tertiles of pop in 1991-year fe | — |
| `pop_med_year` | byte | %9.0g | above-median of pop in 1991-year fe | — |
| `min_total_mete` | double | %10.0g | distance to capoluogo in km | — |
| `share_dc` | float | %9.0g | share of votes for DC (1992) | — |
| `share_rc` | float | %9.0g | share of votes for extreme left (1992) | — |
| `share_msi` | float | %9.0g | share of votes for extreme right (1992) | — |
| `share_sin` | float | %9.0g | share of votes for center-left (1992) | — |
| `max_dc` | byte | %9.0g | =1 if winner DC (1992) | — |
| `max_cleft` | byte | %9.0g | =1 if winner center left (1992) | — |
| `max_lega` | byte | %9.0g | =1 if winner northern league (1992) | — |
| `diff_rev_tributi_tot_cap` | float | %9.0g | change in revenues from local taxes (94-90) | — |
| `share_women` | float | %9.0g | share women | — |
| `log_popolazione_residente` | float | %9.0g | log population | — |

## census_asc.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `pro_com` | long | %12.0g | city code | — |
| `year` | int | %9.0g | year | — |
| `ab_non_occupate` | long | %10.0g | occupied homes | — |
| `ab_occupate` | long | %10.0g | empty homes | — |
| `ab_vacanza` | long | %10.0g | utilizzata per vacanza | — |
| `altitudine_minima` | int | %8.0g | altitude | — |
| `capoluogo` | byte | %9.0g | — | — |
| `cod_nuts2_2010` | str4 | %9s | COD_NUTS2_2010 | — |
| `cod_pro` | int | %8.0g | province code | — |
| `cod_reg` | byte | %8.0g | region code | — |
| `densita` | float | %10.0g | densità | — |
| `famiglie` | long | %10.0g | totale famiglie | — |
| `famiglie_comp1` | long | %10.0g | famiglie con un componente | — |
| `famiglie_comp2` | long | %10.0g | famiglie con due componenti | — |
| `famiglie_comp3` | long | %10.0g | famiglie con tre componenti | — |
| `famiglie_comp4_plus` | float | %9.0g | famiglie con quattro o più componenti | — |
| `pendolari` | long | %10.0g | pendolari | — |
| `pop_residente` | long | %10.0g | population | — |
| `pop_straniera` | long | %10.0g | stranieri residenti | — |
| `share_ab_proprieta` | double | %9.0g | share of owner-occupied homes | — |
| `share_abitazioni_prewar` | float | %9.0g | share pre-war buildings | — |
| `share_stranieri` | double | %9.0g | share of foreign pop | — |
| `sotto_15` | float | %9.0g | below 15 years old | — |
| `sotto_3` | long | %10.0g | below 3yo | — |
| `sotto_5` | float | %9.0g | below 5yo | — |
| `sotto_5_f` | float | %9.0g | below 5yo women | — |
| `sotto_9` | float | %9.0g | below 9yo | — |
| `superficie_census` | double | %10.0g | superificie territoriale (in ha) | — |
| `tot_abitazioni` | long | %10.0g | number of buildings | — |
| `share_female` | float | %9.0g | share of women | — |
| `share_laurea` | float | %9.0g | share with college degree | — |
| `share_sotto_3` | float | %9.0g | share below 3yo | — |
| `share_oltre_65` | float | %9.0g | share over 65yo | — |
| `share_industria` | float | %9.0g | share of industry | — |
| `share_servizi` | float | %9.0g | share of services | — |
| `share_small_fam` | float | %9.0g | share of small hh | — |
| `iscritti_nido_2` | float | %9.0g | enrollment in nursery schools | — |
| `iscritti_nido_privato_2` | float | %9.0g | enrollment in private nursery schools | — |
| `nascite` | int | %10.0g | births | — |
| `log_pop_residente` | float | %9.0g | log population | — |
| `share_disoccupati` | float | %9.0g | share of unemployed | — |
| `A_add_ul` | int | %9.0g | Addetti in Agricoltura, caccia e silvicoltura | — |
| `D_add_ul` | float | %9.0g | Addetti in Attività manifatturiere | — |
| `G_add_ul` | float | %9.0g | retail workers | — |
| `H_add_ul` | float | %9.0g | real-estate workers | — |
| `less3_ul` | float | %9.0g | firms below 3 employees | — |
| `more200_ul` | int | %9.0g | firms above 200 employees | — |
| `ul` | float | %9.0g | firms | — |
| `zonaaltimetrica` | byte | %10.0g | Zona altimetrica | — |
| `altitudine_centro` | int | %10.0gc | share of high-quality buildings | — |
| `litorale` | byte | %10.0g | Comune litoraneo | — |
| `gradodiurbanizzazione` | byte | %10.0g | degree of urbanization | — |
| `rural` | byte | %9.0g | =1 if rural | — |
| `mountain` | byte | %9.0g | share of high-quality buildings | — |
| `tonnage_bombs_after_arm` | float | %9.0g | tonnage of Allied tactical bombings after armistice | — |
| `bombed_after_arm` | byte | %9.0g | =1 if bombed | — |
| `pro_com_bombed_match` | long | %12.0g | city code of targeted matched city | — |
| `matched_bomb` | byte | %9.0g | =1 if matched and targeted | — |
| `matched_nobomb` | byte | %9.0g | =1 if matched and not targeted | — |
| `pro_com_bombed_layer` | long | %10.0g | city code of adjacent targeted city | — |
| `pro_com_bombed_layer_match` | long | %10.0g | city code of adjacent matched targeted city | — |
| `layer1_matched_bomb` | byte | %9.0g | =1 if near target | — |
| `layer1_matched_nobomb` | byte | %9.0g | =1 if target-distant | — |
| `post` | byte | %9.0g | =1 if year post reform | — |
| `yd1` | byte | %8.0g | year==  1971.0000 | — |
| `yd2` | byte | %8.0g | year==  1981.0000 | — |
| `yd3` | byte | %8.0g | year==  1991.0000 | — |
| `yd4` | byte | %8.0g | year==  2001.0000 | — |
| `yd5` | byte | %8.0g | year==  2011.0000 | — |
| `bomb_post` | byte | %9.0g | — | — |
| `layer1_match_post` | byte | %9.0g | — | — |
| `matched_bomb_1971` | byte | %9.0g | — | — |
| `matched_bomb_1981` | byte | %9.0g | — | — |
| `matched_bomb_1991` | byte | %9.0g | — | — |
| `matched_bomb_2001` | byte | %9.0g | — | — |
| `matched_bomb_2011` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1971` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1981` | byte | %9.0g | — | — |
| `layer1_matched_bomb_1991` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2001` | byte | %9.0g | — | — |
| `layer1_matched_bomb_2011` | byte | %9.0g | — | — |
| `region_year` | byte | %9.0g | region-year fe | — |
| `province_year` | int | %9.0g | province-year fe | — |
| `bombed_layer_year` | int | %9.0g | group(pro_com_bombed_layer year) | — |
| `bombed_match_year` | int | %9.0g | group(pro_com_bombed_layer_match year) | — |
| `alt_year` | byte | %9.0g | deciles of altitudes in 1991-year fe | — |
| `rural_year` | byte | %9.0g | rural-year fe | — |
| `pop_year` | byte | %9.0g | deciles of pop in 1991-year fe | — |
| `public_add` | float | %9.0g | employees of state-owned firms | — |
| `public_firm` | float | %9.0g | state-owned firms | — |
| `diff_rev_tributi_tot_cap` | float | %9.0g | change in revenues from local taxes (94-90) | — |
| `log_ton_bombs_layer_match` | float | %9.0g | IHST post-armistice bombs in adjacent target | — |
| `log_tonnage_bombs` | float | %9.0g | IHST of bombs on city | — |
| `damages_house` | float | %9.0g | share of damaged buildings during WWII (Country study) | — |
| `share_iscritti_2` | float | %9.0g | share of pupils below 3yo in nursery schools | — |
| `iscritti_2_cap` | float | %9.0g | share of population in nursery schools | — |
| `ihs_iscritti` | float | %9.0g | IHST pupils in nursery schools | — |
| `tra_4_5_cap` | float | %9.0g | share of population between 4yo and 5yo | — |
| `tra_4_9_cap` | float | %9.0g | share of population between 4yo and 9yo | — |
| `sotto_3_cap` | float | %9.0g | share of population below 3yo | — |
| `share_uiu_high` | float | %9.0g | share of high-quality buildings | — |
| `avg_rendita` | float | %9.0g | mean cadastral value | — |
| `avg_vani` | float | %9.0g | mean number of rooms | — |
| `distance_reform` | int | %9.0g | — | — |
| `mean_term_post` | float | %9.0g | — | — |
| `tot_runoff_post` | byte | %9.0g | — | — |
| `numero_confinanti_post` | byte | %9.0g | — | — |
| `contr_15_all_post` | float | %9.0g | — | — |
| `l1_mean_term_post` | float | %9.0g | — | — |
| `l1_tot_runoff_post` | byte | %9.0g | — | — |
| `l1_numero_confinanti_post` | byte | %9.0g | — | — |
| `l1_contr_15_all_post` | float | %9.0g | — | — |

## comunicoord.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `_ID` | int | %12.0g | — | — |
| `_X` | double | %10.0g | — | — |
| `_Y` | double | %10.0g | — | — |

## data_maps.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `OBJECTID` | int | %10.0g | OBJECTID | — |
| `pro_com` | long | %10.0g | PRO_COM | — |
| `SHAPE_Leng` | float | %9.0g | SHAPE_Leng | — |
| `SHAPE_Area` | float | %9.0g | SHAPE_Area | — |
| `_ID` | int | %12.0g | — | — |
| `bombed_after_arm` | byte | %9.0g | — | — |
| `pro_com_bombed` | long | %12.0g | PRO_COM | — |
| `circle` | byte | %9.0g | — | — |
| `capoluogo` | byte | %9.0g | — | — |
| `tonnage_bombs_after_arm` | float | %9.0g | — | — |

## ess.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `eduyrs` | byte | %12.0g | Years of full-time education completed | .b = Refusal; .c = Don't know; .d = No answer |
| `edlvait` | byte | %40.0g | Highest level of education, Italy | 1 = Senza titolo; 2 = Licenza elementare; 3 = Licenza media/avviamento professionale; 4 = Diploma di scuola media superiore; 5 = Specializzazione post-diploma; 6 = Diploma universitario o Laurea triennale; 7 = Laurea specialistica; 8 = Specializzazione post-laurea; 9 = Other; .b = Refusal; .c = Don't know; .d = No answer |
| `name` | str9 | %9s | Title of dataset | — |
| `essround` | byte | %12.0g | ESS round | — |
| `edition` | str3 | %3s | Edition | — |
| `proddate` | str10 | %10s | Production date | — |
| `cntry` | str2 | %2s | Country | — |
| `idno` | long | %12.0g | Respondent's identification number | — |
| `polintr` | byte | %21.0g | How interested in politics | 1 = Very interested; 2 = Quite interested; 3 = Hardly interested; 4 = Not at all interested; .b = Refusal; .c = Don't know; .d = No answer |
| `polcmpl` | byte | %12.0g | Politics too complicated to understand | 1 = Never; 2 = Seldom; 3 = Occasionally; 4 = Regularly; 5 = Frequently; .b = Refusal; .c = Don't know; .d = No answer |
| `polactiv` | byte | %19.0g | Could take an active role in a group involved with political issues | 1 = Definitely not; 2 = Probably not; 3 = Not sure either way; 4 = Probably; 5 = Definitely; .b = Refusal; .c = Don't know; .d = No answer |
| `poldcs` | byte | %26.0g | Making mind up about political issues | 1 = Very difficult; 2 = Difficult; 3 = Neither difficult nor easy; 4 = Easy; 5 = Very easy; .b = Refusal; .c = Don't know; .d = No answer |
| `pltcare` | byte | %27.0g | Politicians in general care what people like respondent think | 1 = Hardly any politicians care; 2 = Very few care; 3 = Some care; 4 = Many care; 5 = Most politicians care; .b = Refusal; .c = Don't know; .d = No answer |
| `pltinvt` | byte | %35.0g | Politicians interested in votes rather than peoples opinions | 1 = Nearly all just interested in votes; 2 = Most just interested in votes; 3 = Some just interested in votes; 4 = Most interested in opinions; 5 = Nearly all interested in opinions; .b = Refusal; .c = Don't know; .d = No answer |
| `trstplc` | byte | %15.0g | Trust in the police | 0 = No trust at all; 1 = 1; 2 = 2; 3 = 3; 4 = 4; 5 = 5; 6 = 6; 7 = 7; 8 = 8; 9 = 9; 10 = Complete trust; .b = Refusal; .c = Don't know; .d = No answer |
| `trstplt` | byte | %15.0g | Trust in politicians | 0 = No trust at all; 1 = 1; 2 = 2; 3 = 3; 4 = 4; 5 = 5; 6 = 6; 7 = 7; 8 = 8; 9 = 9; 10 = Complete trust; .b = Refusal; .c = Don't know; .d = No answer |
| `vote` | byte | %20.0g | Voted last national election | 1 = Yes; 2 = No; 3 = Not eligible to vote; .b = Refusal; .c = Don't know; .d = No answer |
| `contplt` | byte | %12.0g | Contacted politician or government official last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `wrkprty` | byte | %12.0g | Worked in political party or action group last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `badge` | byte | %12.0g | Worn or displayed campaign badge/sticker last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `sgnptit` | byte | %12.0g | Signed petition last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `pbldmn` | byte | %12.0g | Taken part in lawful public demonstration last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `dclcrm` | byte | %23.0g | Preferred decision level of fighting against organised crime policies | 1 = International level; 2 = European level; 3 = National level; 4 = Regional or local level; .b = Refusal; .c = Don't know; .d = No answer |
| `dclwlfr` | byte | %23.0g | Preferred decision level of social welfare policies | 1 = International level; 2 = European level; 3 = National level; 4 = Regional or local level; .b = Refusal; .c = Don't know; .d = No answer |
| `ctzcntr` | byte | %12.0g | Citizen of country | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `brncntr` | byte | %12.0g | Born in country | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `blgetmg` | byte | %12.0g | Belong to minority ethnic group in country | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `facntr` | byte | %12.0g | Father born in country | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `mocntr` | byte | %12.0g | Mother born in country | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |
| `discpol` | byte | %21.0g | Discuss politics/current affairs, how often | 1 = Every day; 2 = Several times a week; 3 = Once a week; 4 = Several times a month; 5 = Once a month; 6 = Less often; 7 = Never; .b = Refusal; .c = Don't know; .d = No answer |
| `impvote` | byte | %21.0g | To be a good citizen: how important to vote in elections | 0 = Extremely unimportant; 1 = 1; 2 = 2; 3 = 3; 4 = 4; 5 = 5; 6 = 6; 7 = 7; 8 = 8; 9 = 9; 10 = Extremely important; .b = Refusal; .c = Don't know; .d = No answer |
| `impapol` | byte | %21.0g | To be a good citizen: how important to be active in politics | 0 = Extremely unimportant; 1 = 1; 2 = 2; 3 = 3; 4 = 4; 5 = 5; 6 = 6; 7 = 7; 8 = 8; 9 = 9; 10 = Extremely important; .b = Refusal; .c = Don't know; .d = No answer |
| `empl` | byte | %16.0g | Employment status | 1 = Employed; 2 = Self-employed; 3 = Not in paid work; .b = Refusal; .c = Don't know; .d = No answer |
| `gndr` | byte | %12.0g | Gender | 1 = Male; 2 = Female; .d = No answer |
| `yrbrn` | int | %12.0g | Year of birth | .b = Refusal; .c = Don't know; .d = No answer |
| `agea` | int | %13.0g | Age of respondent, calculated | .d = Not available |
| `region` | str4 | %9s | Region, Italy | — |
| `dweight` | double | %12.0g | Design weight | — |
| `pspwght` | double | %12.0g | Post-stratification weight including design weight | — |
| `pweight` | double | %12.0g | Population size weight (must be combined with dweight or pspwght) | — |
| `trstprt` | byte | %15.0g | Trust in political parties | 0 = No trust at all; 1 = 1; 2 = 2; 3 = 3; 4 = 4; 5 = 5; 6 = 6; 7 = 7; 8 = 8; 9 = 9; 10 = Complete trust; .b = Refusal; .c = Don't know; .d = No answer |
| `tstpboh` | byte | %26.0g | Trust public officials deal honestly with you | 1 = Distrust a lot; 2 = Distrust; 3 = Neither trust nor distrust; 4 = Trust; 5 = Trust a lot; .b = Refusal; .c = Don't know; .d = No answer |
| `pboafvr` | byte | %15.0g | Public official asked favour/bribe for service, how often last 5 years | 1 = Never; 2 = Once; 3 = Twice; 4 = 3 or 4 times; 5 = 5 times or more; .b = Refusal; .c = Don't know; .d = No answer |
| `psppsgva` | byte | %12.0g | Political system allows people to have a say in what government does | 1 = Not at all; 2 = Very little; 3 = Some; 4 = A lot; 5 = A great deal; .b = Refusal; .c = Don't know; .d = No answer |
| `actrolga` | byte | %15.0g | Able to take active role in political group | 1 = Not at all able; 2 = A little able; 3 = Quite able; 4 = Very able; 5 = Completely able; .b = Refusal; .c = Don't know; .d = No answer |
| `psppipla` | byte | %12.0g | Political system allows people to have influence on politics | 1 = Not at all; 2 = Very little; 3 = Some; 4 = A lot; 5 = A great deal; .b = Refusal; .c = Don't know; .d = No answer |
| `cptppola` | byte | %20.0g | Confident in own ability to participate in politics | 1 = Not at all confident; 2 = A little confident; 3 = Quite confident; 4 = Very confident; 5 = Completely confident; .b = Refusal; .c = Don't know; .d = No answer |
| `pstplonl` | byte | %12.0g | Posted or shared anything about politics online last 12 months | 1 = Yes; 2 = No; .b = Refusal; .c = Don't know; .d = No answer |

## matching_sample.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `ripartizione` | str10 | %10s | RIPARTIZIONE | — |
| `bombed_after_arm` | byte | %9.0g | — | — |
| `year` | int | %9.0g | — | — |
| `cond_professionale` | long | %10.0g | attivi - in cond. pofessionale - maschi e femmine | — |
| `densita` | int | %10.0g | densità | — |
| `pop_straniera` | int | %10.0g | stranieri residenti | — |
| `share_ab_proprieta` | double | %9.0g | — | — |
| `superficie_census` | double | %10.0g | superificie territoriale (in ha) | — |
| `tot_abitazioni` | long | %10.0g | numero totale di abitazioni | — |
| `share_female` | float | %9.0g | — | — |
| `share_sotto_3` | float | %9.0g | — | — |
| `share_oltre_65` | float | %9.0g | — | — |
| `iscritti_nido_0` | int | %9.0g | — | — |
| `nascite` | int | %10.0g | — | — |
| `litorale` | byte | %10.0g | Comune litoraneo | — |
| `rural` | byte | %9.0g | — | — |
| `add_ul` | int | %9.0g | — | — |
| `ul` | int | %9.0g | — | — |
| `share_A_ul` | float | %9.0g | Share unità lavorative in Agricoltura, caccia e silvicoltura | — |
| `share_D_ul` | float | %9.0g | Share unità lavorative in Attività manifatturiere | — |
| `share_G_ul` | float | %9.0g | Share unità lavorative in Commercio all'ingrosso e al dettaglio | — |
| `share_A_add_ul` | float | %9.0g | Share addetti in Agricoltura, caccia e silvicoltura | — |
| `share_D_add_ul` | float | %9.0g | Share addetti in Attività manifatturiere | — |
| `share_G_add_ul` | float | %9.0g | Share addetti in Commercio all'ingrosso e al dettaglio | — |
| `share_dc` | float | %9.0g | — | — |
| `share_rc` | float | %9.0g | — | — |
| `share_msi` | float | %9.0g | — | — |
| `max_dc` | byte | %9.0g | — | — |
| `max_cleft` | byte | %9.0g | — | — |
| `max_lega` | byte | %9.0g | — | — |
| `ab_super_media` | double | %10.0g | Superficie media abitazioni occupate | — |
| `mq_occupante` | double | %10.0g | Mq abitazioni occupate over numero occupanti | — |
| `giovani_fuori` | double | %10.0g | Pop residente 15-29 in condiz non professionale e non studenti over pop 15-29 | — |
| `regd1` | byte | %8.0g | cod_reg==     1.0000 | — |
| `regd2` | byte | %8.0g | cod_reg==     2.0000 | — |
| `regd3` | byte | %8.0g | cod_reg==     3.0000 | — |
| `regd4` | byte | %8.0g | cod_reg==     4.0000 | — |
| `regd5` | byte | %8.0g | cod_reg==     5.0000 | — |
| `regd6` | byte | %8.0g | cod_reg==     6.0000 | — |
| `regd7` | byte | %8.0g | cod_reg==     7.0000 | — |
| `regd8` | byte | %8.0g | cod_reg==     8.0000 | — |
| `regd9` | byte | %8.0g | cod_reg==     9.0000 | — |
| `regd10` | byte | %8.0g | cod_reg==    10.0000 | — |
| `regd11` | byte | %8.0g | cod_reg==    11.0000 | — |
| `regd12` | byte | %8.0g | cod_reg==    12.0000 | — |
| `regd13` | byte | %8.0g | cod_reg==    13.0000 | — |
| `regd14` | byte | %8.0g | cod_reg==    14.0000 | — |
| `regd15` | byte | %8.0g | cod_reg==    15.0000 | — |
| `regd16` | byte | %8.0g | cod_reg==    16.0000 | — |
| `regd17` | byte | %8.0g | cod_reg==    17.0000 | — |
| `regd18` | byte | %8.0g | cod_reg==    18.0000 | — |
| `regd19` | byte | %8.0g | cod_reg==    19.0000 | — |
| `regd20` | byte | %8.0g | cod_reg==    20.0000 | — |
| `superficie_2` | float | %9.0g | — | — |
| `pop_1000` | float | %9.0g | — | — |
| `pop_1000_2` | float | %9.0g | — | — |

## municipal_elections.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `date` | int | %td | — | — |
| `count_election` | int | %9.0g | — | — |

## prov_91_coord.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `_ID` | byte | %12.0g | — | — |
| `_X` | double | %10.0g | — | — |
| `_Y` | double | %10.0g | — | — |

## rental_values.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `year` | int | %9.0g | — | — |
| `median_loc_min` | float | %9.0g | (mean) median_loc_min | — |
| `cod_reg` | byte | %8.0g | COD_REG | — |
| `year_real` | int | %9.0g | — | — |
| `share_abitazioni_prewar` | float | %9.0g | — | — |
| `share_stranieri` | double | %9.0g | — | — |
| `superficie_census` | double | %10.0g | superificie territoriale (in ha) | — |
| `share_female` | float | %9.0g | — | — |
| `share_laurea` | float | %9.0g | — | — |
| `share_oltre_65` | float | %9.0g | — | — |
| `share_industria` | float | %9.0g | — | — |
| `share_servizi` | float | %9.0g | — | — |
| `share_small_fam` | float | %9.0g | — | — |
| `log_pop_residente` | float | %9.0g | — | — |
| `share_disoccupati` | float | %9.0g | share_disoccupati, Winsorized fraction .02, high only | — |
| `zonaaltimetrica` | byte | %10.0g | Zona altimetrica | — |
| `altitudine_centro` | int | %10.0gc | Altitudine del centro (metri) | — |
| `litorale` | byte | %10.0g | Comune litoraneo | — |
| `gradodiurbanizzazione` | byte | %10.0g | Grado di urbanizzazione | — |
| `mountain` | byte | %9.0g | — | — |
| `share_vani_high` | float | %9.0g | — | — |
| `avg_vani` | float | %9.0g | — | — |

## shiw_grandparents.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `female` | byte | %9.0g | — | — |
| `age` | int | %9.0g | — | — |
| `m_above_80` | byte | %9.0g | =1 if father above 80 | — |
| `one_above_80` | byte | %9.0g | =1 if one parent above 80 | — |

## shiw_mothers.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `nquest` | long | %12.0g | NQUEST | — |
| `anno` | int | %8.0g | ANNO | — |
| `eta` | float | %9.0g | ETA | — |
| `qualp3` | byte | %8.0g | QUALP3 | — |
| `settp9` | byte | %8.0g | SETTP9 | — |
| `nursery_age_2` | byte | %9.0g | =1 if kids below 3yo | — |
| `female` | byte | %9.0g | — | — |

## tax_rates.dta

| Variable | Stata type | Display format | Released variable label | Declared code labels |
| --- | --- | --- | --- | --- |
| `cod_reg` | byte | %8.0g | region code | — |
| `year` | int | %8.0g | year | — |
| `detrazione_principale` | double | %10.0g | tax reduction for homeowners | — |
| `ici_ordinaria` | double | %10.0g | tax rate | — |
| `ici_principale` | double | %10.0g | tax rate for homeowners | — |
| `cod_pro` | int | %8.0g | province code | — |
| `pro_com` | long | %12.0g | city code | — |
| `benefit_homeowners` | byte | %9.0g | =1 if benefits for homeowners | — |
| `avg_rendita` | float | %9.0g | avg cadastral value | — |
| `min_tax` | float | %9.0g | mean tax bill for homeowners | — |
| `max_tax` | float | %9.0g | mean tax bill | — |

