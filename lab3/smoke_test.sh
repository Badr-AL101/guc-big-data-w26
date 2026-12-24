#!/usr/bin/env bash
#
# Lab 3 smoke test: brings the stack up and checks that it actually works.
#
#   ./smoke_test.sh
#
# Prints PASS or FAIL for each check and exits non-zero if any of them failed.
# Run it from inside the lab3 folder. Works in Git Bash on Windows.

set -u

MASTER_UI=http://localhost:8080
JUPYTER_UI=http://localhost:8888
EXPECTED_WORKERS=2

failures=0

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }

# Wait until a command succeeds, up to a number of two-second attempts.
wait_for() {
  local attempts=$1; shift
  local i
  for ((i = 1; i <= attempts; i++)); do
    if "$@" >/dev/null 2>&1; then return 0; fi
    sleep 2
  done
  return 1
}

# ---------------------------------------------------------------- 1. start up
printf '== Starting the stack ==\n'
if docker compose up -d; then
  pass "docker compose up"
else
  fail "docker compose up"
  printf '\nThe stack did not start; skipping the remaining checks.\n'
  exit 1
fi

printf '\n== Checks ==\n'

# ------------------------------------------------------------- 2. master is up
if wait_for 30 curl -fsSL "$MASTER_UI/json/"; then
  pass "Master UI responds at $MASTER_UI"
else
  fail "Master UI responds at $MASTER_UI"
fi

# ------------------------------------------- 3. both workers are registered
# The Master UI serves its state as JSON at /json/. "aliveworkers" is the count
# of workers currently registered, which is what we want to see reach 2.
workers_alive() {
  curl -fsSL "$MASTER_UI/json/" 2>/dev/null \
    | tr ',' '\n' \
    | sed -n 's/.*"aliveworkers"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p' \
    | head -1
}

enough_workers() { [ "$(workers_alive)" = "$EXPECTED_WORKERS" ]; }

if wait_for 30 enough_workers; then
  pass "$EXPECTED_WORKERS workers registered with the master"
else
  fail "$EXPECTED_WORKERS workers registered with the master (saw: $(workers_alive))"
fi

# ------------------------------------------------ 4. a real job on the cluster
# Runs from the jupyter container, exactly where a notebook's driver runs, and
# submits to the standalone master rather than to a local Spark.
printf '\n-- Running a PySpark job on the cluster (this takes a moment) --\n'
job_output=$(docker compose exec -T jupyter python3 - <<'PY' 2>&1
from pyspark.sql import SparkSession
from pyspark.sql.functions import col

spark = (
    SparkSession.builder
    .appName("lab3-smoke-test")
    .master("spark://spark-master:7077")
    # The executors need to reach the driver, which lives in this container.
    .config("spark.driver.host", "jupyter")
    .config("spark.executor.memory", "1g")
    .getOrCreate()
)

counts = (
    spark.range(1_000_000)
    .groupBy((col("id") % 3).alias("remainder"))
    .count()
    .orderBy("remainder")
    .collect()
)
print("RESULT=" + ",".join(f"{r['remainder']}:{r['count']}" for r in counts))
spark.stop()
PY
)
job_status=$?

expected_result="RESULT=0:333334,1:333333,2:333333"
if [ $job_status -eq 0 ] && printf '%s' "$job_output" | grep -qF "$expected_result"; then
  pass "PySpark job returned the expected counts ($expected_result)"
else
  fail "PySpark job returned the expected counts"
  printf '%s\n' "$job_output" | tail -25
fi

# ------------------------------------------------------- 5. Jupyter reachable
if wait_for 15 curl -fsSL "$JUPYTER_UI/api"; then
  pass "JupyterLab responds at $JUPYTER_UI"
else
  fail "JupyterLab responds at $JUPYTER_UI"
fi

# -------------------------------------------------------------------- summary
printf '\n== Summary ==\n'
if [ "$failures" -eq 0 ]; then
  printf 'All checks passed. The cluster is ready.\n'
  exit 0
fi
printf '%d check(s) failed.\n' "$failures"
exit 1
