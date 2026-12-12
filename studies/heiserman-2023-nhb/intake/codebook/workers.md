# Field dictionary for `combined data OSF.dta`

Field names, Stata storage types, and variable labels come from the released file.
Value labels reproduce the Stata metadata where present. Other scales, units and binary
meanings come from the Methods and supplementary information or the released field definitions.
This dictionary contains no observations or fitted results.

| Variable | Stata type | Released label | Codes or support | Unit |
| --- | --- | --- | --- | --- |
| `method_tokens` | float | DV type | 0=number-search task, 1=token task | Code or text |
| `students` | float | student or mturk sample | 0=MTurk sample, 1=student sample | Code or text |
| `cond` | float | control / advantage / disdvantage conditions | 1=Control, 2=Advantage, 3=Disadvantage | Code or text |
| `study` | float | study | 1–5 (integers) | Code or text |
| `sample` | float | in analytic sample | 0=excluded, 1=analytic flag | Code or text |
| `s5_cond` | byte | all conditions in study 5 | 1=control / minority, 2=control / majority, 3=disadvantage / minority, 4=disadvantage / majority, 5=advantage / minority, 6=advantage / majority | Code or text |
| `s5_majority` | byte | majority / minority status in study 5 | 0=numerical minority, 1=numerical majority | Code or text |
| `s2_tokens_0` | byte | chance of bonus if giving 0 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_2` | byte | chance of bonus if giving 2 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_4` | byte | chance of bonus if giving 4 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_6` | byte | chance of bonus if giving 6 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_8` | byte | chance of bonus if giving 8 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_10` | byte | chance of bonus if giving 10 tokens | 1=very unlikely, 2=unlikely, 3=neutral, 4=likely, 5=likely | Rating points |
| `s2_tokens_mean` | float | chance of bonus, avg over all token levels | 1–5 | Rating points |
| `s2_performance_slope` | float | performance slope for study 2 | -0.8–0.8 | Rating points per two-token step |
| `tokens` | float | number of tokens given | 0–10 (integers) | Tokens |
| `ztokens` | float | tokens standardized within study | Numeric, no documented endpoints | Within-study SD units |
| `muchlower_score` | float | chance of bonus at much lower performance than other(s) | 0–100 | Percentage points (0–100) |
| `lower_score` | float | chance of bonus at lower performance than other(s) | 0–100 | Percentage points (0–100) |
| `same_score` | float | chance of bonus at about same performance than other(s) | 0–100 | Percentage points (0–100) |
| `higher_score` | float | chance of bonus at higher performance than other(s) | 0–100 | Percentage points (0–100) |
| `muchhigher_score` | float | chance of bonus at much higher performance than other(s) | 0–100 | Percentage points (0–100) |
| `bonus_chance` | float | chance of bonus, avg over all performance levels | 0–100 | Percentage points (0–100) |
| `performance_slope` | float | avg increase in chance of bonus for 1 increment increase in performance | -25–25 | Percentage points per relative-performance step |
| `z_performance_slope` | float | performance slope stdized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_slope` | float | same as z_performance_slope | Numeric, no documented endpoints | Within-study SD units |
| `slope` | float | same as performance slope | -25–25 | Percentage points per relative-performance step |
| `score` | float | count of number searches answered correctly | 0–30 (integers) | Searches |
| `percent` | float | percentage of number searches answered correctly | 0–1 | Proportion correct (stored 0–1) |
| `numbersearches` | float | count of number searches attempted | 1–30 (integers) | Searches |
| `ln_numbersearches` | float | ln of numbersearches | 0–3.4012 | Log searches |
| `sqrt_numbersearches` | float | square root of number searches | 1–5.4772 | Square-root searches |
| `znumbersearches` | float | numbersearches standardized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_ln_numbersearches` | float | ln_numbersearches standardized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_sqrt_numbersearches` | float | sqrt_numbersearches standardized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_effort` | float | tokens/numsearches stdized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_ln_effort` | float | tokens/ln_numsearches stdized within study | Numeric, no documented endpoints | Within-study SD units |
| `z_sqrt_effort` | float | tokens/sqrt_numsearches stdized within study | Numeric, no documented endpoints | Within-study SD units |
| `age` | float | age | ≥18 (integers) | Years |
| `gender` | float | gender | Codes 1–3, labels absent in this file | Code or text |
| `woman_other` | float | woman or other gender | 0=man, 1=woman or other gender | Code or text |
| `race` | float | race | 1=White, 2=Black, 3=Hispanic, 4=Native, 5=Asian, 6=Pacific Islander, 7=Multiracial, 8=Other Race | Code or text |
| `nonwhite` | float | any nonwhite race | 0=White, 1=non-White | Code or text |
| `educ` | float | educational attainment | 1=<HS, 2=HS, 3=Some college, 4=AA/2-year degree, 5=BA/4-year degree, 6=Postgrad | Code or text |
| `college` | float | any college degree | 0=below degree threshold, 1=college degree | Code or text |
| `sses` | float | subjective SES | 1–10 (integers) | Scale points |
| `pol` | float | political conservatism | 1–7 | Scale points |
| `manage` | float | manager | 0=no, 1=yes | Code or text |
| `empstat` | float | employment status | 1=Full-Time, 2=Part-Time, 3=Unemployed, 4=Homemaker, 5=Student, 6=Retired, 7=Other | Code or text |
| `working` | float | working full or part time | 0=outside full- or part-time employment, 1=full- or part-time employment | Code or text |
| `house_income` | float | household income | Numeric, no documented endpoints | Thousands of US dollars, band-coded |

Stata's Study 2 rating labels give both 4 and 5 as “likely”. They are distinct response codes.
Study 2 uses six hypothetical effort ratings. Studies 3–5 use five hypothetical effort ratings.
The endpoint-difference slope supports in this dictionary follow the Methods formula for
complete ratings. The schema audit flags departures without changing the delivered values.
The standardisation labels are the authors' descriptions of the shipped derived fields.
