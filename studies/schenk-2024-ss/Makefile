# Study commands. Run from the study directory of a repository checkout.
# Step 6E keeps these targets and edits only the restore recipe if the analysis needs more.
TOOL := uv run --project ../.. --locked python ../../scripts

.NOTPARALLEL:
.PHONY: all restore restore-report verify check manuscript audit reproduce manifest

all: verify restore reproduce

# Report library, then the analysis runtime given in env/ENVIRONMENT.md.
# R restores disable the host renv cache and system site libraries; Python uses uv's hash-verified cache with PYTHONPATH cleared.
restore: restore-report
	if [ -f env/renv.lock ]; then \
	  renv_root=$$(mktemp -d); trap 'rm -rf "$$renv_root"' EXIT; \
	  RENV_CONFIG_CACHE_ENABLED=FALSE RENV_PATHS_ROOT="$$renv_root" bash env/restore.sh; \
	else \
	  PYTHONPATH= bash env/restore.sh; \
	fi

# R reports: knitr library. Python reports: Jupyter environment. Both from the lockfile in env/render.
restore-report:
	if [ -f env/render/renv.lock ]; then \
	  mkdir -p env/render/library; \
	  renv_root=$$(mktemp -d); trap 'rm -rf "$$renv_root"' EXIT; \
	  RENV_CONFIG_CACHE_ENABLED=FALSE RENV_PATHS_ROOT="$$renv_root" \
	    R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$(CURDIR)/env/render/library" \
	    Rscript --vanilla env/render/restore.R; \
	else \
	  PYTHONPATH= uv sync --project env/render --locked; \
	fi

# Read-only: run before anything rewrites a deposited file.
verify:
	$(TOOL)/lock_plan.py verify --study .
	$(TOOL)/cold_replay.py verify --study .

# Re-render the manuscript, supplement, and merged review PDF from deposited results and audit the prose.
check: manuscript audit
	$(TOOL)/verdict_engine.py verdicts --study . --check

manuscript:
	$(TOOL)/verify_render.py --study .

audit:
	$(TOOL)/audit_prose.py --study . --rendered manuscript/rendered/manuscript.html \
	  --rendered manuscript/rendered/supplement.html --verdicts results/verdicts.json \
	  --advisory-style --out results/prose_audit.json

# Regenerate every result. No step has a time limit; an interrupted run is resumed.
reproduce:
	bash analysis/run.sh analyses
	$(TOOL)/verdict_engine.py concordance --study .
	$(TOOL)/verdict_engine.py verdicts --study .
	bash analysis/run.sh figures
	$(MAKE) check

manifest:
	$(TOOL)/cold_replay.py manifest --study .
