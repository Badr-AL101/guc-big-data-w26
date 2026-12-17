# Spark + JupyterLab image for the Big Data course (winter 2026).
# Runs JupyterLab in local mode; compose overrides CMD for master/worker.

ARG SPARK_VERSION=4.1.4
ARG SCALA_VERSION=2.13
ARG JAVA_VERSION=21

FROM apache/spark:${SPARK_VERSION}-scala${SCALA_VERSION}-java${JAVA_VERSION}-python3-ubuntu

# Re-declare after FROM so they are usable in the build stage.
ARG SPARK_VERSION
ARG SCALA_VERSION

# Connector versions, pinned to what Spark 4.1.4 itself builds against.
ARG ICEBERG_VERSION=1.11.0
ARG HADOOP_AWS_VERSION=3.4.2
ARG AWS_SDK_VERSION=2.29.52
ARG POSTGRES_JDBC_VERSION=42.7.7

USER root

# curl for jar downloads; build tools are not needed (all wheels are prebuilt).
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Connector jars into SPARK_HOME/jars so every role sees them.
RUN set -eux; \
    cd "${SPARK_HOME}/jars"; \
    base=https://repo1.maven.org/maven2; \
    curl -fsSLO "${base}/org/postgresql/postgresql/${POSTGRES_JDBC_VERSION}/postgresql-${POSTGRES_JDBC_VERSION}.jar"; \
    curl -fsSLO "${base}/org/apache/iceberg/iceberg-spark-runtime-${SPARK_VERSION%.*}_${SCALA_VERSION}/${ICEBERG_VERSION}/iceberg-spark-runtime-${SPARK_VERSION%.*}_${SCALA_VERSION}-${ICEBERG_VERSION}.jar"; \
    curl -fsSLO "${base}/org/apache/iceberg/iceberg-aws-bundle/${ICEBERG_VERSION}/iceberg-aws-bundle-${ICEBERG_VERSION}.jar"; \
    curl -fsSLO "${base}/org/apache/hadoop/hadoop-aws/${HADOOP_AWS_VERSION}/hadoop-aws-${HADOOP_AWS_VERSION}.jar"; \
    curl -fsSLO "${base}/software/amazon/awssdk/bundle/${AWS_SDK_VERSION}/bundle-${AWS_SDK_VERSION}.jar"

# Python stack, pinned in requirements.txt.
COPY requirements.txt /tmp/requirements.txt

# pyspark's own jars are dropped: SPARK_HOME is set, so the jars actually used
# are the ones in SPARK_HOME/jars, and this saves ~350 MB.
RUN set -eux; \
    pip3 install --no-cache-dir -r /tmp/requirements.txt; \
    rm -rf /usr/local/lib/python3.10/dist-packages/pyspark/jars /tmp/requirements.txt

# HOME is /nonexistent in the base image; Jupyter needs a writable one.
ENV PYSPARK_PYTHON=python3 \
    PYSPARK_DRIVER_PYTHON=python3 \
    HOME=/home/spark

# Writable home plus the notebook directory, mounted from the host later.
RUN mkdir -p /home/spark /work && chown -R 185:185 /home/spark /work

# 8888 JupyterLab, 4040 Spark app UI. 7077/8080/8081 are there for the
# standalone master and worker, which compose will drive by overriding CMD.
EXPOSE 8888 4040 7077 8080 8081

USER 185
WORKDIR /work

# JupyterLab with Spark in local mode. The base image's Kubernetes entrypoint
# is reset so compose can replace this command outright.
ENTRYPOINT []
CMD ["jupyter", "lab", \
     "--ip=0.0.0.0", "--port=8888", "--no-browser", \
     "--ServerApp.token=", "--ServerApp.password=", \
     "--ServerApp.root_dir=/work"]
