"""Copy the OSF runners and redirect machine-specific input and output paths."""
from pathlib import Path
import re

anchor = Path("analysis/01_anchor")
work = anchor / "checkpoints"
upstream = Path("original/Data and Analysis Scripts")
prefix = "~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/"
helper = "~/Dropbox/Research/Research Tools and Materials/Statistics and Figures/Bayesian Analysis/DBDA2Eprograms/DBDA2E-utilities.R"
(work / "upstream-output").mkdir(parents=True, exist_ok=True)

def redirect(match):
    relative = match[0].removeprefix(prefix)
    name = Path(relative).name
    if Path("data/raw", name).is_file():
        return f"data/raw/{name}"
    if Path("data/raw/upstream/Data and Analysis Scripts", relative).is_file() and name.endswith(".csv"):
        return f"data/raw/upstream/Data and Analysis Scripts/{relative}"
    return str(work / "upstream-output" / name)

for script in sorted(upstream.glob("*/*.R")):
    relative = script.relative_to(upstream)
    dest = work / "runners" / relative
    dest.parent.mkdir(parents=True, exist_ok=True)
    original = script.read_text()
    patched = re.sub(re.escape(prefix) + r'[^"\n]+', redirect, original)
    patched = patched.replace(helper, "env/renv/library/.helpers/DBDA2E-utilities.R")
    patched = patched.replace('"DBDA2E-utilities.R"', '"env/renv/library/.helpers/DBDA2E-utilities.R"')
    patched = patched.replace("~/Desktop/", str(work / "upstream-output") + "/")
    dest.write_text(patched)
