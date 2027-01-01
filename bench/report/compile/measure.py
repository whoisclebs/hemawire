"""Release build time, build peak memory and binary size of each program in this directory.

`cold` starts from an empty compiler store (`--db`), so the program, its dependencies and what it uses of the
standard library are compiled. `warm` builds again with the same store and no change. Packages are already fetched.
"""
import os
import shutil
import subprocess
import sys
import tempfile

# Runs one command and reports its wall time and the largest peak RSS among the processes it waited for.
PROBE = (
    "import resource, subprocess, sys, time\n"
    "start = time.monotonic()\n"
    "done = subprocess.run(sys.argv[1:], capture_output=True, text=True)\n"
    "seconds = time.monotonic() - start\n"
    "if done.returncode:\n"
    "    sys.exit(done.stdout + done.stderr)\n"
    "print(seconds, resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)\n"
)


def build(app, db, binary):
    command = ["blood", "--db", db, "--frozen", "build", f"build_{app}.main", "--release", "-o", binary]
    done = subprocess.run([sys.executable, "-I", "-c", PROBE, *command], capture_output=True, text=True)
    if done.returncode:
        sys.exit(f"{app}: {done.stderr}")
    seconds, rss_kib = done.stdout.split()
    return float(seconds), int(rss_kib)


def main():
    builds, out, apps = int(sys.argv[1]), sys.argv[2], sys.argv[3:]
    rows = ["program\tcache\trun\tseconds\tpeak_rss_kib\tbinary_bytes"]
    for run in range(1, builds + 1):
        for app in apps:
            work = tempfile.mkdtemp()
            try:
                db, binary = os.path.join(work, "db"), os.path.join(work, "app")
                for cache in ("cold", "warm"):
                    seconds, rss = build(app, db, binary)
                    rows.append(f"{app}\t{cache}\t{run}\t{seconds:.2f}\t{rss}\t{os.path.getsize(binary)}")
                subprocess.run([binary], check=True, capture_output=True)
            finally:
                shutil.rmtree(work, ignore_errors=True)
    with open(out, "w") as file:
        file.write("\n".join(rows) + "\n")


main()
