#!/usr/bin/env bash
# Called with the study environment and a private temporary stage from run.sh.
set -euo pipefail
root=$PWD
mkdir -p "$stage/Code" "$stage/Figures" results
ln -s "$root/data/raw" "$stage/Data"
ln -s "$root/original/Code/"{helper.R,plot_figures.R} "$stage/Code/"
# Insert only copies of existing objects. Neither insertion consumes RNG.
awk '
  /^point_40_chains <-/ {print "native_state <- .Random.seed"}
  /^thresholding_prediction <- thresholding_prediction/ {
    print "native_ties <- with(thresholding_prediction, `Thresholding model`[ground_truth == repetition])"
  }
  {print}
' original/Code/statistical_analysis.R > "$stage/Code/statistical_analysis.R"
cat >> "$stage/Code/statistical_analysis.R" <<'RS'

source(file.path(root,"analysis/03_tier1/models.R"))
saveRDS(rstan::get_stanmodel(exp1_mdl$fit),file.path(Sys.getenv("stage"),"compiled.rds"),compress=FALSE)
native <- list(ties=native_ties, state=native_state, d=dat_point_40$repetition-40,
               bf=vapply(list(thresholding_ground_truth_50_bf,thresholding_ground_truth_60_bf,
                              thresholding_ground_truth_40_bf),
                         function(b) BayesFactor::extractBF(b)$bf,numeric(1)),
               quadratic=model_summary(exp1_mdl))
saveRDS(native,Sys.getenv("NATIVE_CAPTURE"))
RS
cd "$stage/Code"
"$XIANG_RSCRIPT" --vanilla "$root/analysis/01_anchor/export.R" plot_figures.R "$root"
"$XIANG_RSCRIPT" --vanilla "$root/analysis/01_anchor/export.R" statistical_analysis.R "$root"
