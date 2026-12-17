# Spark + JupyterLab image

The image used for the Spark labs in the Big Data course (winter 2026):
JupyterLab with Spark in local mode, plus the connectors for HDFS, S3,
Postgres and Iceberg that later labs need.

## Get the image

Pull it:

```bash
docker pull badral101/bigdata-spark:spark-4.1.4-2026-winter
```

Or, if you are curious and would rather build it yourself, from inside
`images/spark`:

```bash
docker build -t bigdata-spark:spark-4.1.4-2026-winter .
```

A plain build, no extra flags — Docker builds for your own CPU architecture
automatically. What to expect:

- It takes a while, around 40 minutes. Most of that is `pip` building pyspark,
  which has no prebuilt package and compiles from source.
- It downloads roughly 1.7 GB of jars from Maven Central, so use a connection
  you do not mind spending. The finished image is about 3.9 GB.

To change a version, override a build argument rather than editing the file:

```bash
docker build --build-arg POSTGRES_JDBC_VERSION=42.7.6 -t bigdata-spark:custom .
```

Jar versions are build `ARG`s at the top of the `Dockerfile`; the Python
packages are pinned in `requirements.txt`.

## Smoke test

Start the container:

```bash
docker run --rm -p 8888:8888 badral101/bigdata-spark:spark-4.1.4-2026-winter
```

If you built it yourself, use `bigdata-spark:spark-4.1.4-2026-winter` instead.

Open <http://localhost:8888> — there is no token or password. Make a new
notebook and run:

```python
from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("smoke").getOrCreate()
print(spark.range(1_000_000).filter("id % 3 = 0").count())
```

Expect `333334`. That means Spark started, ran a job, and returned a result.

Nothing is saved: the container is started with `--rm`, so the notebook
disappears when you stop it. That is fine for a smoke test — the labs set up
storage properly.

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

Spark 4.1.4 is the newest Spark with an Iceberg runtime; 4.2 and 4.3 have none
yet. `hadoop-aws` and the AWS SDK are pinned to exactly what Spark 4.1.4 builds
against, so the S3A stack cannot drift from `hadoop-common`.

pandas and pyarrow are deliberately not installed, so `toPandas()` and the
pandas API on Spark will not work. Add them to `requirements.txt` if you need
them (pandas `<3`, pyarrow `<26` on Python 3.10).

The same image also runs the standalone Spark master and worker in later labs,
where the compose file overrides the container command. You do not need to do
anything for that now.
