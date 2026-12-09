# Release rights and scope

Bianchi, Giorcelli, and Martino’s replication package is registered as open and licensed **CC BY 4.0** in the Zenodo record metadata. The licence permits sharing and adaptation of the deposit material it covers with attribution, a link to the licence, and an indication of changes. Retain the author and deposit citation when sharing the released data or adapted scripts. Any separately owned material remains subject to its source terms. This licence covers the deposit. The article PDF separately states “All rights reserved” on journal p. 1738. [Zenodo record](https://doi.org/10.5281/zenodo.7668245), [record metadata](https://zenodo.org/api/records/7668245), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), [article](https://doi.org/10.1093/ej/uead022).

## Scope & availability boundary

Journal p. 1738, opening note, states that “The authors were granted an exemption to publish parts of their data because access to these data is restricted.” The paper describes temporary journal access for checks on the restricted inputs. The release README separately reports that the EJ replication team worked with synthetic data. These statements describe different verification inputs and the public deposit does not independently establish the journal’s access history. [Article](https://doi.org/10.1093/ej/uead022).

### Public inputs

The release README, pp. 1–4, items 1–9, identifies the Stata data and source agencies below. The archive includes 17 DTA files and 17 corresponding CSV exports. The ESS README description says “aggregated at region level”. The file contains respondent records with region-level geography and an ESS respondent ID. The DTA files retain Stata labels. The table describes availability for computational reproduction from the supplied material, based on the scripts and paper, before any model execution.

| Source | Released datasets (base names) |
| --- | --- |
| ISTAT 8mila population and industry censuses | `census_8mila`, `census_8mila_extended`, `census_8mila_more_extended`, `census_8mila_reg_stratified`, `census_8mila_rip_stratified` |
| ISTAT Atlante Statistico dei Comuni | `census_asc` |
| Italian Ministry of the Interior municipal finances and tax rates | `balance_sheets`, `tax_rates` |
| Allied WWII bombing and comparison construction using AFRI THOR | `data_maps`, `matching_sample` |
| ISTAT administrative boundaries | `comunicoord`, `prov_91_coord` |
| Bank of Italy Survey of Household Income and Wealth | `shiw_mothers`, `shiw_grandparents` |
| Ministry of the Interior municipal elections | `municipal_elections` |
| European Social Survey with respondent codes and region-level geography | `ess` |
| Agenzia delle Entrate rental values | `rental_values` |

### Public analyses and claims

| Evidence | Availability and location |
| --- | --- |
| Exposure mechanism and fiscal first stage | Figures 1–2, Tables 1A–B and 4–5A, Appendix Figures A1–A3 and Appendix Tables A1–A5 draw on released finances, cadastral and census variables, bombing-derived exposure and geographic inputs. The increase in local-tax revenue and reduction in government transfers can be evaluated on these files. See paper §§1–3.2 and Table 5A, p. 1758. |
| Municipal services and childcare | Table 5B–C and Appendix Tables A7–A8 use the municipal budget and census inputs. Nursery operation, spending and enrolment are open empirical outcomes. See §§3.1.1–3.1.2 and Table 5, p. 1758. |
| Municipal female labour-force participation, employment, and gender gap | Table 1C, Tables 2–3 and Figure 3 use released census, comparison and/or municipal records. The municipality-level labour-market change and gender-gap results can be evaluated from these inputs. See §3.2 and Figure 3, p. 1754. |
| Additional public checks and political competition | Appendix Figures A4–A11 and A13–A17 and Appendix Tables A9–A11 use released datasets. The mayoral-turnover heterogeneity and political participation analyses can be evaluated using `census_asc`, `balance_sheets`, `census_8mila`, `municipal_elections`, and `ess`. See §§3.3–3.5 and 3.7 and the master do-file dispatch. |
| Provenance before the analysis extracts | The release supplies processed census, geographic, bombing and comparison files. It contains no full upstream input collection or complete raw-to-extract program. The resulting boundary covers source-level reconstructions such as re-geocoding the complete THOR missions or auditing independently all links and pre-release exclusions. |

### Restricted or unavailable evidence

The release README, p. 4, item 10, says the UNIEMENS data “cannot be redistributed for replication purposes” and describes authorised access at the INPS headquarters in Rome through VisitINPS. Paper §1.2, p. 1745, identifies the underlying private non-agricultural employer–employee data and describes an analytical panel aggregated by age, gender, municipality of residence, and year. Footnote 17 describes the underlying worker-level record count, and footnote 18 describes the observational ambiguity of spells outside covered employment.

- `social_security.dta`, the actual INPS aggregate used in the scripts, and its worker-level inputs are absent. The ZIP has no `4. Synthetic data` directory or substitute `social_security.dta`, although README item 10 describes synthetic inputs for code checks. The README says the full INPS data manual is on the INPS workstations.
- The master do-file marks **Table 1 panel D**, **Figures 4–5**, **Appendix Tables A6 and A12–A14**, and **Appendix Figure A12** as Social Security outputs. Each corresponding do-file loads `social_security.dta`. The package contains scripts and published outputs for these analyses. It has no source records for the panel D counts or for the sample sizes, event counts, and wage or employment estimates behind the restricted analyses.
- The age-specific labour-market response, wage and reservation-wage evidence, entry and re-entry timing, and related INPS checks cannot be recomputed from the public files. Public municipal evidence can evaluate the broad participation and childcare patterns and their consistency with the proposed mechanism. The paper itself states on p. 1740 that the public municipal comparisons “cannot by themselves isolate the role of a specific public service.” The nursery-school mechanism therefore has partial public coverage.

The author-supplied README is `data/raw/upstream/3 Replication package/MS20210123_README.pdf`. The Stata dispatch is under `do_files/1_master_do_file.do` in the same package. [Zenodo release](https://doi.org/10.5281/zenodo.7668245).
