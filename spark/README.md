# Spark labs - standalone cluster

A small Spark cluster in Docker: one master, two workers and a JupyterLab
client node you write notebooks in. Everything runs from the course image,
`badral101/bigdata-spark:spark-4.1.4-2026-winter`.

The Spark labs, mainly labs 3 and 4, share this stack. Their notebooks are in
`notebooks/`.

## Before you start

- Docker Desktop running.
- Git Bash (Windows) or a terminal (macOS/Linux), open in this `spark` folder.
- Around 6 GB of free RAM and 4 GB of disk for the image.

The first `up` pulls the image, which takes a while. After that it is cached.

## Start and stop

```bash
cd spark
docker compose up -d
```

Stop it, removing the containers and the network:

```bash
docker compose down
```

Your notebooks live in `notebooks/` on your own machine, so they survive
`down`. Nothing else is kept - that is deliberate.

Other useful commands:

```bash
docker compose ps                     # what is running
docker compose logs -f spark-master   # follow a service's logs
docker compose restart spark-worker-1 # restart one service
```

## URLs

| What | URL | Notes |
|---|---|---|
| JupyterLab | <http://localhost:8888> | No token, no password |
| Master UI | <http://localhost:8080> | Workers and applications |
| Spark application UI | <http://localhost:4040> | Only while a `SparkSession` is alive |
| Worker 1 UI | <http://localhost:8081> | Executors and their logs |
| Worker 2 UI | <http://localhost:8082> | Same, for the second worker |

Two things that surprise people:

- **Port 4040 belongs to the `jupyter` container, not to the master.** Your
  driver runs next to the notebook, so the application UI does too. It only
  answers while a session is open; after `spark.stop()` it goes away.
- **The worker links on the Master UI do not open.** They point at container
  addresses like `http://172.26.0.4:8081`, which your browser cannot reach.
  Use the `localhost:8081` and `localhost:8082` links in the table instead.

## Connecting from a notebook

Open <http://localhost:8888> and start with
`notebooks/00_connect_to_the_cluster.ipynb`. The session is built like this:

```python
import os
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("lab3")
    .master(os.environ["SPARK_MASTER_URL"])   # spark://spark-master:7077
    .getOrCreate()
)
```

The driver runs **here**, in the `jupyter` container, not on the cluster - this
is client mode. The master only hands out executors; the executors then connect
back to the driver, which they find by the hostname `jupyter` that
`docker-compose.yml` pins on this service. That is also why the application UI
on port 4040 belongs to this container.

Each worker gives its executor all 2 of its cores, so an application gets 4
cores in total and `spark.defaultParallelism` is 4. The driver itself takes no
cluster cores.

Call `spark.stop()` when you are done with a session. It releases the executors,
but the driver's JVM stays with the notebook kernel; shut the kernel down to
free that too. A notebook you left running without `spark.stop()` keeps holding
all 4 cores, which leaves the next one stuck in `WAITING` on the Master UI.

## Resources

Each worker is capped at **2 cores and 2 GB**, so the cluster offers 4 cores
and 4 GB in total and still leaves room for the driver on a laptop. The caps
are set explicitly in `docker-compose.yml`; raise them there if your machine
has room, and lower them if the stack is sluggish.

There are no data volumes and no datasets. Generate the data you need in
memory with `spark.range(...)` or `spark.createDataFrame(...)`.

## Smoke test

Checks that the cluster is actually working, not just that the containers
started:

```bash
./smoke_test.sh
```

It starts the stack, waits for the Master UI, waits for both workers to
register, runs a real PySpark job from the `jupyter` container against
`spark://spark-master:7077`, and checks that JupyterLab answers. It prints
`PASS` or `FAIL` per check and exits non-zero if anything failed.

Expected output:

```
== Checks ==
PASS  Master UI responds at http://localhost:8080
PASS  2 workers registered with the master
PASS  PySpark job returned the expected counts (RESULT=0:333334,1:333333,2:333333)
PASS  JupyterLab responds at http://localhost:8888

== Summary ==
All checks passed. The cluster is ready.
```

On Windows, run it from **Git Bash**, not PowerShell or CMD. Two things can
go wrong there, both fixed the same way - run it as `bash smoke_test.sh`:

- `bash\r: No such file or directory` - the script was checked out with
  Windows line endings. `.gitattributes` in this folder prevents that for a
  normal `git clone`; you can hit it if you downloaded the repo as a ZIP.
  `dos2unix smoke_test.sh` fixes it permanently.
- `permission denied` - the executable bit did not survive the checkout.

You do not need `winpty` for any of this. The script talks to the containers
with `docker compose exec -T`, which asks for no terminal.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| `port is already allocated` | Something else uses 8888, 8080, 8081, 8082 or 4040. Stop it, or change the left-hand number in `docker-compose.yml`. |
| Master UI shows 0 workers | Give it a few seconds - workers retry registration. If it persists, check `docker compose logs spark-worker-1`. |
| Application stuck in `WAITING` | An earlier session still holds the cores. `spark.stop()` it, or restart the `jupyter` container. |
| Executors fail with a connection error to the driver | The workers cannot resolve the driver's address. Check that `hostname: jupyter` is still set on the `jupyter` service in `docker-compose.yml`. |
| `localhost:4040` refuses to connect | No `SparkSession` is running. Create one first. |

## Files

```
spark/
  docker-compose.yml   the four services
  smoke_test.sh        PASS/FAIL checks over the running stack
  notebooks/           bind-mounted into the jupyter container at /work
  README.md            this file
```
