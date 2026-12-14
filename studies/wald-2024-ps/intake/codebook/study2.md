# Study 2 experiment data dictionary

The raw Qualtrics CSV embeds its codebook in the first three logical records. [The metadata copy](study2_qualtrics_metadata.csv) preserves those records, which contain field names, question labels and import IDs. The field descriptions below come from those records, the deposited questionnaire, the R notebook and paper pp. 1297–1301. The cleaned export has a single header row. No response records are reproduced here.

| Fields | Definition and coding |
| --- | --- |
| `StartDate`, `EndDate`, `RecordedDate`, `Duration (in seconds)`, `Progress`, `Status`, `Finished` | Qualtrics timestamps recorded with America/Chicago metadata, elapsed seconds, completion percent, response type, and completion flag. The released notebook uses Status 0 and Finished 1 for retained responses. |
| `ResponseId`, `IPAddress`, `RecipientLastName`, `RecipientFirstName`, `RecipientEmail`, `ExternalReference`, `LocationLatitude`, `LocationLongitude`, `PROLIFIC_PID`, `STUDY_ID`, `SESSION_ID` | Response ID and export fields for contact, location or platform linkage. IP and coordinate values are redacted. The contact and platform linkage fields are unpopulated. |
| `DistributionChannel`, `UserLanguage`, `mainControl` | Survey channel, language, and embedded control setting. |
| `consent`, `attention`, `attention_5_TEXT`, `comp_check`, `comp_check_2` | Consent response, selected attention response, attention free text, and first and second comprehension-check responses, coded as checks. The second field follows the retry path. |
| `condition`, `number_years`, `number_years_wrong` | Randomised low or high experience vignette. These are embedded years for the assigned vignette (3 or 12) and the alternative shown in the comprehension check. |
| `Choice_order`, `DV_order` | Whether choice appears first or last, and whether others’ or self-expectations appear first. These are order assignments within a single vignette. |
| `run_likelihood`, `choice` | Likelihood of running for department head (1–5, not at all likely to extremely likely) and binary decision (1 yes, 0 no). |
| `self_qualified`, `self_competent`, `self_skills`, `self_succeed` | Self-rated confidence in being qualified, competent, skilled or experienced enough, and successful. Each uses the 1–5 confidence scale. |
| `other_qualified`, `other_competent`, `other_skills`, `other_succeed`, `other_likelihood` | Perceived colleague confidence in the four parallel attributes, plus perceived likelihood of colleagues voting to select the respondent. Each is on a 1–5 scale. |
| `male`, `male_2_TEXT`, `age` | Survey gender (0 female, 1 male, 2 other), other-gender text, and age in years. In the cleaned export `male` contains the labels `female` and `male`. |
| `race_wh5_1` through `race_wh5_7`, `race_wh5_7_TEXT` | Multiple-response selections in this order: Black or African American, American Indian or Alaska Native, Asian, Native Hawaiian or other Pacific Islander, White, Hispanic, and Other. A selected option is coded 1. Blank options are unmarked or unobserved. The final text field is the Other write-in. |
| `free_response`, `feedback` | Free text used for the response-quality screen and optional study feedback. |

The cleaned export also includes `self_comp` (mean of four self items), `other_comp` (mean of four parallel other items), `other_comp_5` (mean of five other items), `choice_order` (factor version of `Choice_order`), `age_center` (mean-centred age in years), `race` (1 if marked White, 0 otherwise), `condition_combined` (gender label crossed with experience level), and `condition_dummy` (1 for low-experience women, 0 for the other three cells).
