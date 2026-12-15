# Released-data schema

Source files are the four SHA-256-verified OSF workbooks in `data/raw/Experiment 1/` and `data/raw/Experiment 2/`. The author-provided `Coding` sheets are transcribed in `../intake/codebook/`. All data summaries are unconditional within a workbook. Skew is the standardised third central moment over observed cells. The low/high shares use nonblank cells as their denominator and refer to theoretical endpoints for the two 1–5 self-ratings and [0, 1] Spotify features, and to observed extrema for other numeric variables. Categorical labels have no quantitative skew or floor/ceiling.

## Trial workbooks

Both `Raw data.xlsx` workbooks contain a `raw data` sheet with one record per trial and a `Coding` sheet with eight documentation rows (plus an initial blank row in Experiment 2). The paper describes two within-person conditions separated by a break (pp. 3, 6–8). Experiment 1 compares preferred music with relative silence. Experiment 2 uses continuous office noise in both conditions. The experiments sampled different participants, so `ID` is experiment-specific.

| Structure and coverage | Experiment 1 | Experiment 2 |
| --- | ---: | ---: |
| Trial rows | 36,040 | 26,180 |
| Distinct participants | 106 | 77 |
| Participant-periods | 212 | 154 |
| Participant-period-blocks | 1,060 | 770 |
| Trials per participant / period / block | 340 / 170 / 34 | 340 / 170 / 34 |
| Sequences, music first / music second | 51 / 55 | 38 / 39 |
| Blank cells / all data cells | 122,829 / 360,400 (34.08%) | 89,270 / 261,800 (34.10%) |
| Rows with at least one blank cell | 35,641 | 25,887 |

Within each experiment the trial key is `ID × music-present × block number × trial number`. Each participant has one transition in workbook row order and the initial status agrees with the sequence flag. The stored trial counter restarts within each block. Compute the paper's within-period time-on-task index (1–170, p. 8) as `34 * (block number - 1) + trial number`.

| Experiment 1 column | Experiment 2 column | Type and definition |
| --- | --- | --- |
| `ID` | `ID` | Integer participant identifier. Experiment-specific ranges have gaps. |
| `Reaction time` | `reaction time` | Numeric recorded duration. The paper reports milliseconds. The workbook has no storage-unit label and the scale is consistent with seconds for typical trials. |
| `No-go trial` | `no_go` | Excel Boolean trial-type flag. All populated flags are TRUE (3,180 and 2,310), consistent with three no-go trials per block. The other cells are blank. |
| `Thought probe ` (trailing space) | `thought_response` | Integer nominal code. 1 mind-wandering, 2 task-focus, 3 external distraction, 4 mind-blanking. All levels occur in both experiments. |
| `Arousal` | `arousal` | Integer ordinal self-rating, 1 (not alert at all) to 5 (very alert). |
| `Mood` | `mood` | Integer ordinal self-rating, 1 (very negative) to 5 (very positive). |
| `trial number` | `trial number` | Integer position within a block, 1–34. |
| `block number` | `block number` | Integer block within a period, 1–5. |
| `Music-present` | `music-present` | Excel Boolean condition indicator. TRUE is music present and FALSE is music absent. |
| `presentation order` | `presentation order` | Excel Boolean sequence. TRUE is music present first and FALSE is music absent first, as defined in both coding sheets. |

The design schedules six thought probes per block (p. 6). Each of the three probe fields has 6,360 populated cells in Experiment 1 and 4,620 in Experiment 2, matching those design totals. Blank no-go cells form the complement of the flag. RT blanks have no released missing-value code.

## Playlist workbooks

Each `Music tracks.xlsx` has one `Sheet1` row per released playlist-track entry. `participant_number` identifies the playlist cluster. No stable track ID, track-order field or playlist-to-trial crosswalk was released. One of the 41 playlist IDs in Experiment 1 and 4 of the 20 in Experiment 2 have no equal trial ID. The within-workbook combination of participant, song, artist, and album is unique in both files.

| Structure and coverage | Experiment 1 | Experiment 2 |
| --- | ---: | ---: |
| Track rows | 368 | 111 |
| Distinct playlist identifiers | 41 | 20 |
| Tracks per playlist identifier | 6–12 | 3–9 |
| Blank cells / all data cells | 404 / 5,888 (6.86%) | 12 / 1,665 (0.72%) |
| Rows with at least one blank cell | 368 | 6 |

| Column | Type and definition |
| --- | --- |
| `participant_number` | Integer playlist-cluster ID. Ranges have gaps. |
| `gender` | All blank in Experiment 1. Column absent from Experiment 2. |
| `song_name`, `artist`, `album_name` | Track, artist and album labels. See cell-type exceptions below. |
| `main_genre` | Nominal main genre, as described on paper pp. 4–5. |
| `main_genre_code` | Integer nominal code. 1 alternative, 4 classical, 5 electronic, 6 folk, 7 hip hop, 8 house, 9 indie, 10 instrumental, 11 jazz, 12 latin, 13 other, 14 pop, 15 R&B, 16 rap, 17 rock, 18 soundtrack, 20 swing, 21 unlabelled. Codes 5, 8, 10, 11, 18 and 20 occur only in Experiment 1. Code 12 occurs only in Experiment 2. |
| `genres` | Text genre labels. |
| `duration_ms` | Integer duration in milliseconds. |
| `acousticness`, `energy`, `instrumentalness`, `liveness`, `speechiness`, `valence` | Numeric Spotify track features on [0, 1]. Track `valence` is distinct from the participant's mood rating. |
| `tempo` | Numeric Spotify tempo in beats per minute. |

## Univariate checks by workbook

### Experiment 1, Raw data.xlsx

| Column | Blank | Range or levels | Skew | Low / high shares |
| --- | ---: | --- | ---: | ---: |
| `ID` | 0 (0.00%) | 1–120 | — | — |
| `Reaction time` | 929 (2.58%) | 0.0007–243.937 | 70.545 | 0.00% / 0.00% |
| `No-go trial` | 32,860 (91.18%) | TRUE | — | — |
| `Thought probe ` | 29,680 (82.35%) | 1, 2, 3, 4 | — | — |
| `Arousal` | 29,680 (82.35%) | 1–5 | 0.027 | 11.71% / 10.86% |
| `Mood` | 29,680 (82.35%) | 1–5 | -0.005 | 6.02% / 14.42% |
| `trial number` | 0 (0.00%) | 1–34 | 0.000 | 2.94% / 2.94% |
| `block number` | 0 (0.00%) | 1–5 | 0.000 | 20.00% / 20.00% |
| `Music-present` | 0 (0.00%) | FALSE, TRUE | — | — |
| `presentation order` | 0 (0.00%) | FALSE, TRUE | — | — |

### Experiment 2, Raw data.xlsx

| Column | Blank | Range or levels | Skew | Low / high shares |
| --- | ---: | --- | ---: | ---: |
| `ID` | 0 (0.00%) | 1–100 | — | — |
| `reaction time` | 720 (2.75%) | 0.0008–265.033 | 123.138 | 0.00% / 0.00% |
| `no_go` | 23,870 (91.18%) | TRUE | — | — |
| `thought_response` | 21,560 (82.35%) | 1, 2, 3, 4 | — | — |
| `arousal` | 21,560 (82.35%) | 1–5 | 0.106 | 10.56% / 7.58% |
| `mood` | 21,560 (82.35%) | 1–5 | 0.086 | 5.06% / 7.03% |
| `trial number` | 0 (0.00%) | 1–34 | 0.000 | 2.94% / 2.94% |
| `block number` | 0 (0.00%) | 1–5 | 0.000 | 20.00% / 20.00% |
| `music-present` | 0 (0.00%) | FALSE, TRUE | — | — |
| `presentation order` | 0 (0.00%) | FALSE, TRUE | — | — |

### Experiment 1, Music tracks.xlsx

| Column | Blank | Range or levels | Skew | Low / high shares |
| --- | ---: | --- | ---: | ---: |
| `participant_number` | 0 (0.00%) | 78–120 | — | — |
| `gender` | 368 (100.00%) | No observed levels | — | — |
| `song_name` | 0 (0.00%) | 362 distinct observed labels | — | — |
| `artist` | 0 (0.00%) | 290 distinct observed labels | — | — |
| `album_name` | 0 (0.00%) | 312 distinct observed labels | — | — |
| `main_genre` | 18 (4.89%) | 16 distinct observed labels | — | — |
| `main_genre_code` | 0 (0.00%) | 1, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18, 20, 21 | — | — |
| `genres` | 18 (4.89%) | 257 distinct observed labels | — | — |
| `duration_ms` | 0 (0.00%) | 30646–439307 | 0.827 | 0.27% / 0.27% |
| `acousticness` | 0 (0.00%) | 5.04e-05–0.995 | 0.629 | 0.00% / 0.00% |
| `energy` | 0 (0.00%) | 0.00243–0.983 | -0.495 | 0.00% / 0.00% |
| `instrumentalness` | 0 (0.00%) | 0–0.979 | 1.923 | 39.95% / 0.00% |
| `liveness` | 0 (0.00%) | 0.0285–0.918 | 2.101 | 0.00% / 0.00% |
| `speechiness` | 0 (0.00%) | 0.0242–0.859 | 2.691 | 0.00% / 0.00% |
| `valence` | 0 (0.00%) | 0.0308–0.972 | -0.051 | 0.00% / 0.00% |
| `tempo` | 0 (0.00%) | 60.555–203.995 | 0.633 | 0.27% / 0.27% |

### Experiment 2, Music tracks.xlsx

| Column | Blank | Range or levels | Skew | Low / high shares |
| --- | ---: | --- | ---: | ---: |
| `participant_number` | 0 (0.00%) | 1–22 | — | — |
| `song_name` | 0 (0.00%) | 111 distinct observed labels | — | — |
| `artist` | 0 (0.00%) | 90 distinct observed labels | — | — |
| `album_name` | 0 (0.00%) | 104 distinct observed labels | — | — |
| `main_genre` | 6 (5.41%) | 11 distinct observed labels | — | — |
| `main_genre_code` | 0 (0.00%) | 1, 4, 6, 7, 9, 12, 13, 14, 15, 16, 17, 21 | — | — |
| `genres` | 6 (5.41%) | 81 distinct observed labels | — | — |
| `duration_ms` | 0 (0.00%) | 91667–442693 | 1.298 | 0.90% / 0.90% |
| `acousticness` | 0 (0.00%) | 0.000183–0.994 | 0.516 | 0.00% / 0.00% |
| `energy` | 0 (0.00%) | 0.0118–0.983 | -0.256 | 0.00% / 0.00% |
| `instrumentalness` | 0 (0.00%) | 0–0.944 | 1.810 | 41.44% / 0.00% |
| `liveness` | 0 (0.00%) | 0.0477–0.596 | 2.124 | 0.00% / 0.00% |
| `speechiness` | 0 (0.00%) | 0–0.538 | 3.198 | 0.90% / 0.00% |
| `valence` | 0 (0.00%) | 0–0.963 | 0.457 | 0.90% / 0.00% |
| `tempo` | 0 (0.00%) | 0–207.356 | -0.119 | 0.90% / 0.90% |

Every observed RT and track-duration extremum occurs once in each workbook. Shares below 0.005% round to 0.00%.

## Domain and key checks

- Each trial workbook has zero duplicate trial keys, zero non-integer or out-of-range block/trial indices, zero invalid nonblank attentional-state, arousal or mood codes, zero missing keys or sequence flags, and zero nonpositive recorded RTs. The candidate seconds-to-milliseconds conversion gives 167 / 64 RT cells below 100 ms and 101 / 13 above 5000 ms, for Experiment 1 / 2 respectively. These 345 flagged nonblank cells are an unconditional range check. The p. 10 report of 1,084 exclusions has no accompanying exclusion flags or unit guide.
- The playlist workbooks have zero duplicate participant/song/artist/album keys, zero nonpositive or fractional durations, zero negative tempos and zero Spotify feature values outside [0, 1]. Experiment 2 has one zero BPM. The release gives no zero-tempo convention. Coded `main_genre` labels are consistent within each numeric code. Code 21 has blank labels for 18 and 6 rows, respectively.
- Track titles stored as numbers or an Excel time occur in 4 Experiment 1 `song_name` cells (3 numeric, 1 time) and 1 Experiment 2 cell (numeric). Album title cells stored as numbers occur in 4 Experiment 1 and 1 Experiment 2 rows. These are cell-type anomalies for text labels with unverified display strings.

## Reported data without source records

The article has four figures and no numbered results tables. Figs. 3–4 and the attentional-state, mood, arousal and RT analyses have underlying trial records. The original figure summaries, model samples, PROCESS command files and bootstrap draws are absent.

- Figs. 1–2 report genre coverage for 104 and 70 participants. Their captions describe two and seven playlists that could not be downloaded. The workbooks contain 41 and 20 distinct playlist identifiers with no verified join to the task records. The full genre-figure counts, playlist tempo and lyricalness summaries and music-feature/outcome analyses (pp. 4–5) lack their complete source. The CSVs referenced in the track workbooks are absent.
- Completion counts are traceable to trial IDs. Records of recruitment or screening, practice trials, age, sex, musical training and Qualtrics items are absent. This covers p. 4 demographics and training summaries, pp. 4–5 liking, familiarity and same/different/no-playlist counts, and pp. 7–8 distraction and multitasking summaries. Practice, playback verification, environmental and physiological records are also unavailable.
- The release supplies trial-type flags and RT cells. No response/withhold event or false-alarm count is stored. Exact RT exclusions, the handling of missing RT and the original false-alarm scoring require reconstruction. See `../intake/rights.md`.
