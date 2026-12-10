"""Run one manual pilot in the foreground, sampling process-tree memory by phase."""
import os
from pathlib import Path
import subprocess
import sys
import time
root = Path("analysis/03_tier1/checkpoints")
root.mkdir(exist_ok=True)
phase_file = root / ("pilot_" + "_".join(sys.argv[1:]) + ".phase")
phase_file.write_text("compile")
proc = subprocess.Popen(["Rscript", "--vanilla", "analysis/03_tier1/pilot.R", *sys.argv[1:]],
                        start_new_session=True, env={**os.environ, "PILOT_PHASE": str(phase_file)})
peak = {}
while proc.poll() is None:
    phase = phase_file.read_text().strip() or "compile"
    kb = 0
    for path in Path("/proc").glob("[0-9]*/smaps_rollup"):
        try:
            if os.getsid(int(path.parent.name)) == proc.pid:
                kb += int(next(x.split()[1] for x in path.read_text().splitlines()
                               if x.startswith("Pss:")))
        except (FileNotFoundError, PermissionError, ProcessLookupError):
            pass
    peak[phase] = max(kb, peak.get(phase, 0))
    time.sleep(.1)
print("PEAK_PSS_KIB", *sys.argv[1:], peak, flush=True)
sys.exit(proc.returncode)
