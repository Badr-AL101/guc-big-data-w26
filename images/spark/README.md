# Spark + JupyterLab image

Runs JupyterLab with Spark in local mode. The same image serves as the
standalone master and worker in compose, which overrides the command.
Used for all Spark labs in the Big Data course (winter 2026).

## What is inside

| Component | Version |
|---|---|
| Apache Spark | 4.1.4 (Scala 2.13, Java 21) |
| Python | 3.10 (from the base image) |
| pyspark | 4.1.4 |
| JupyterLab | 4.6.7 |
| psycopg | 3.3.10 |
| Iceberg Spark runtime | 1.11.0 (`iceberg-spark-runtime-4.1_2.13`) |
| Iceberg AWS bundle | 1.11.0 |
| hadoop-aws | 3.4.2 (matches Spark's bundled Hadoop) |
| AWS SDK v2 bundle | 2.29.52 |
| Postgres JDBC | 42.7.7 |

Spark 4.1.4 is the newest Spark with an Iceberg runtime; 4.2/4.3 have none yet.
`hadoop-aws` and the AWS SDK are pinned to exactly what Spark 4.1.4 builds
against, so the S3A stack cannot drift from `hadoop-common`.

Jar versions are build `ARG`s (override with `--build-arg`); Python packages
are pinned in `requirements.txt`, copied in and installed at build time.

## Build

Replace `DOCKERHUB_USER` with your Docker Hub account (lowercase — Docker
 rejects uppercase repository names).

```bash
export IMAGE=DOCKERHUB_USER/bigdata-spark:spark-4.1.4-2026-winter

# Both architectures (verifies the amd64 students and arm64 Macs both build).
docker buildx build --platform linux/amd64,linux/arm64 -t "$IMAGE" images/spark

# Load the native architecture into the local daemon so you can run it.
docker buildx build --load -t "$IMAGE" images/spark
```

`--load` takes one architecture at a time; that is why the two commands are
separate. Pushing a multi-arch manifest needs `--push` (not done here).

## Run

JupyterLab with Spark in local mode, notebooks in `/work`:

```bash
docker run --rm -p 8888:8888 -p 4040:4040 -v "$PWD/work:/work" "$IMAGE"
```

Open <http://localhost:8888> — no token or password. While a Spark job runs,
its UI is on <http://localhost:4040>.

That is the only role the image launches on its own. For the standalone
cluster, the later compose file overrides the command per service:

```yaml
command: ["/opt/spark/bin/spark-class", "org.apache.spark.deploy.master.Master"]
# worker:
command: ["/opt/spark/bin/spark-class", "org.apache.spark.deploy.worker.Worker",
          "spark://spark-master:7077"]
```

Ports 7077, 8080 and 8081 are exposed for exactly that.

## Notes for Windows users

Run the commands from Git Bash. Use `$PWD` (not `%cd%`) for the mount, and let
Docker Desktop prompt for file sharing the first time you mount `work/`.

## Notebook smoke test

```python
from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("smoke").getOrCreate()
print(spark.range(1_000_000).filter("id % 3 = 0").count())
```

`pyspark` is pip-installed for tooling, but its bundled jars are removed at
build time: `SPARK_HOME=/opt/spark` is set in the image, so jars always resolve
from `/opt/spark/jars`, where the connectors live.

pandas and pyarrow are deliberately not installed. Add them to
`requirements.txt` (pandas `<3`, pyarrow `<26` on Python 3.10) if a lab needs
`toPandas()` or the pandas API on Spark.
