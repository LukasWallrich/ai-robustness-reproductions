# Study 1 field data dictionary

This dictionary describes fields without reproducing observations or study results. Sources are the field Methods (paper pp. 1289–1292), the journal supplement, the released notebooks, and the file headers. The OSF deposit has no standalone Study 1 codebook. AG denotes attorney general, LtGov lieutenant governor, and SecState secretary of state. House refers to the U.S. House of Representatives.

## Source files

| File | Fields and coding |
| --- | --- |
| `CandidateData.csv` | `RaceID` identifies a race and `Candidate` is the candidate name. `State`, `Office`, `Year`, `Type`, and `Party` describe the event and candidate. `Gov1Sen0` distinguishes governor (1) and Senate (0). `Election1Appointment2` distinguishes election (1) and appointment-type entry (2). `Female1Male0` uses 1 for women and 0 for men. `isBlack`, `isHispanic`, `isAsian`, and `isMinority` are indicators. `Won`, `Incumbent`, `RunningAgainstIncumbent`, and `PresidentialYear` are indicators. `NumberCompetitiveCandidates` is an event count. `PercentageVotes` stores vote share as a proportion. |
| `RiskPoolData.csv` | `NameOfficeState` is the officeholder–office–jurisdiction identifier. `OriginalName` and `Name` are original and harmonised name strings. `State` is the jurisdiction and `Office` distinguishes the four pipeline offices. `Start` and `End` are term years. `isBlack`, `isHispanic`, `isAsian`, and `isMinority` are indicators. `EarlyBird` and `LameDuck` flag terms that require separate treatment at their boundaries. `Gender` uses the Study 1 coding and `BirthYear` is a calendar year where recorded. |
| `RoleNames.csv` | `LtGov`, `House`, `SecState`, and `AttorneyGeneral` list text variants used by the source code to identify those roles. `MultipleOfficesAndEBorLD` lists labels used to identify multiple offices or early-bird and lame-duck records. Each column is an independent vocabulary. |
| `Polls.csv` | `Year` is the calendar year and `Opinion` is the Gallup percentage willing to vote for a qualified woman presidential candidate from their own party, where recorded. |

## Analysis panel

| Fields | Definition |
| --- | --- |
| `Name`, `NameState`, `State`, `Year` | Harmonised name, name within state, state, and opportunity year. The source code clusters by `Name`. |
| `Gender`, `isMinority` | Woman (1) versus man (0), and a racial minority coding flag. The supplement limits its race-adjusted analysis to current House members with the documented source coverage. |
| `isLtGov`, `isHouse`, `isSecState`, `isAG` | Current risk-pool office indicators. |
| `WasHouse`, `WasAG`, `WasLtGov`, `WasSecState` | Prior risk-pool office indicators. |
| `TotalYearsServiceNoEBLD`, `TotalYearsServiceNoEBLD_log`, `TotalYearsServiceNoEBLD_sq` | Accumulated service as defined by the paper in years, its natural logarithm, and its square. |
| `quintile_exper2`, `quintile_1` through `quintile_5` | Experience quintile code and five membership indicators. |
| `BirthYear`, `Age`, `Age.sq` / `Age_sq` | Birth year, age in years at the opportunity, and squared age. The DTA uses an underscore in `Age_sq`. |
| `TypeOfEvent`, `GovernorEvent`, `SenateEvent` | Election type and office indicators carried from the retained event record. |
| `GovEvent`, `SenEvent`, `NumberOpportunities`, `TotalIncumbents` | Person-year governor and Senate opportunity flags, total opportunities, and total incumbent opponents across eligible elections. |
| `WasCandidate`, `WasCandidateEither`, `PriorRuns` | Candidacy flag on the retained event record, any candidacy in the opportunity year, and number of prior runs on the event-history timeline. |
| `Opinion`, `even1odd0` | Gallup opinion in percentage points and even-year indicator. |
