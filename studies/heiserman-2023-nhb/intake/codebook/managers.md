# Field dictionary for `manager survey data OSF.dta`

Field names, Stata storage types, and variable labels come from the released file.
Value labels reproduce the Stata metadata where present. Other scales, units and binary
meanings come from the Methods and supplementary information or the released field definitions.
This dictionary contains no observations or fitted results.

| Variable | Stata type | Released label | Codes or support | Unit |
| --- | --- | --- | --- | --- |
| `warm` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `trustworthy` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `friendly` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `honest` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `likeable` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `sincere` | byte | warmth scale item | 1–7 (integers) | Bipolar scale points |
| `competent` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `intelligent` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `skilled` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `efficient` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `assertive` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `confident` | byte | competence scale item | 1–7 (integers) | Bipolar scale points |
| `warmth` | float | warmth scale | 1–7 | Scale points |
| `warmth_cent` | float | warmth 4 centered | -3–3 | Scale points |
| `zwarmth` | float | warmth stdized, 4 centered | Numeric, no documented endpoints | SD units about midpoint |
| `comp` | float | competence scale | 1–7 | Scale points |
| `comp_cent` | float | comp 4 centered | -3–3 | Scale points |
| `zcomp` | float | comp stdized, 4 centered | Numeric, no documented endpoints | SD units about midpoint |
| `prefer` | byte | prefer to work with | 1–7 (integers) | Bipolar scale points |
| `prefer_cent` | float | prefer centered on 4 | -3–3 | Scale points |
| `zprefer` | float | prefer stdized, 4 centered | Numeric, no documented endpoints | SD units about midpoint |
| `promote_bonus` | byte | prefer to promote or bonus | 1–7 (integers) | Bipolar scale points |
| `promote_bonus_cent` | float | promote_bonus 4 centered | -3–3 | Scale points |
| `zpromote_bonus` | float | promote_bonus stdized, 4 centered | Numeric, no documented endpoints | SD units about midpoint |
| `hire` | byte | prefer to hire | 1–7 (integers) | Bipolar scale points |
| `hire_cent` | float | hire 4 centered | -3–3 | Scale points |
| `zhire` | float | hire stdized, 4 centered | Numeric, no documented endpoints | SD units about midpoint |
| `work_outcome_cent` | float | mean of prefer, promote_bonus, hire | -3–3 | Scale points |
| `age` | byte | age | ≥18 (integers) | Years |
| `age_cent` | float | age mean centered | Numeric, no documented endpoints | Years |
| `gender` | byte | gender | 1=Man, 2=Woman, 3=Other | Code or text |
| `gender_3_text` | str9 | gender text entry | Free text | Code or text |
| `women_nonbin` | byte | woman or nonbinary | 0=man, 1=woman or nonbinary | Code or text |
| `race` | byte | race | 1=White, 2=Black, 3=Native, 4=Asian, 5=Pacific Islander, 6=MENA, 7=Multiracial, 8=Other | Code or text |
| `race_7_text` | byte | multiracial text entry | Numeric, no documented endpoints | Code or text |
| `race_8_text` | str8 | other race text entry | Free text | Code or text |
| `hisp` | byte | hispanic | 0=no, 1=yes | Code or text |
| `racev2` | byte | race w hispanic recoded as a race | 1=White, 2=Black, 3=Hispanic, 4=Native, 5=Asian, 6=Pacific Islander, 7=MENA, 8=Multiracial, 9=Other | Code or text |
| `nonwhite` | byte | any nonwhite race | 0=White, 1=non-White | Code or text |
| `educ` | byte | educational attainment | 1=<HS, 2=HS, 3=Some College, 4=AA/2-year, 5=BA/4-year, 6=Postgrad | Code or text |
| `college` | byte | any college degree | 0=below degree threshold, 1=college degree | Code or text |
| `empstat` | byte | employment statys | 1=Full-time, 2=Part-time, 3=Unemployed, 4=Homemaker, 5=Student, 6=Retired, 7=Other | Code or text |
| `occ` | str84 | occupation | Free text | Code or text |
| `working` | byte | working full or part time | 0=outside full- or part-time employment, 1=full- or part-time employment | Code or text |
| `manage` | byte | manager | 0=no, 1=yes | Code or text |
| `manage_num` | byte | number of people managing | 1=1-5, 2=5-10, 3=10-25, 4=>25 | Code or text |
| `income` | float | income | Numeric, no documented endpoints | Thousands of US dollars, band-coded |
| `income_cent` | float | income mean centered | Numeric, no documented endpoints | Thousands of US dollars, mean-centred |
| `sses` | byte | subjective SES | 1–10 (integers) | Scale points |
| `sses_cent` | float | sses mean centered | Numeric, no documented endpoints | Scale points |
| `polsoc` | byte | conservatism in social matters | 1–7 (integers) | Scale points |
| `polecon` | byte | conservatism in economic matters | 1–7 (integers) | Scale points |
| `pol` | float | mean of polsoc and polecon | 1–7 | Scale points |
| `pol_cent` | float | pol mean centered | Numeric, no documented endpoints | Scale points |
| `blue_advantage` | byte | p presented w findings such that blue group is harder working | 0=Red presented as harder-working, 1=Blue presented as harder-working | Code or text |

Study 6 uses 1–7 bipolar ratings with 4 as indifference and 7 favouring the
higher-effort category after orienting the responses. The centred outcomes run from
−3 to +3. The numeric `race_7_text` storage type is present in the released data.
