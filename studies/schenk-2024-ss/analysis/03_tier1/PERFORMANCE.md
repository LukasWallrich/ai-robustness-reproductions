# Tier 1 execution

The eight locked checks are deterministic. They read all ten deposited imputations. They do not re-impute, resample, simulate, or draw from a posterior. The ordinal model uses numerical integration and a numerical Jacobian. The sampling pilot and timing projection therefore do not apply. Step 3's imputation runs are separate from Tier 1.

The runner sets one BLAS thread per process. It shares the two unchanged anchor fits across checks and reads the crossed sensitivity estimates for T1-02 from the completed T1-01 file. For T1-05, four processes fit independent slices on the four-core study host. Each process also computes its slice's derivatives. The ordering of slices is fixed and no worker draws random numbers.

Run `bash analysis/run.sh analyses` from the study root. For an interrupted Tier 1 run, the same R invocation in that runner also accepts a list of check IDs after the script name. Include T1-01 when rerunning T1-02 if its saved crossed fits are unavailable. Requested checks are marked pending until complete. Interruptions leave the specification unchanged.
