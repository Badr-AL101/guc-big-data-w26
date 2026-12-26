# Big Data Labs

Lab material for the GUC Big Data Diploma, Winter 2026/27. Ten hands-on labs over five Saturdays, from Linux and Docker through Spark, storage, Iceberg, Airflow, Kafka and the cloud.

## Before the first lab

Follow [docs/Labs-Prerequisites.md](docs/Labs-Prerequisites.md) at home. It gets Git, Docker and the course Spark image onto your laptop. The image is about 4 GB, so don't leave it for the lab Wi-Fi.

## What's here

| Folder | What it is |
|---|---|
| `docs/` | Course plan and prerequisites |
| `labN/` | One folder per lab, with its notes and setup files |
| `spark/` | The Spark labs (mainly labs 3 and 4): notebooks and the cluster they run on |
| `images/spark/` | How the course Spark image is built (you don't need this to do the labs) |

New lab folders are added each week. See [the course plan](docs/Labs-Breakdown-Plan.md) for the schedule.

## Getting the labs

```bash
git clone https://github.com/badr-al101/guc-big-data-w26.git
cd guc-big-data-w26
```

Before each lab, run `git pull` inside the folder to get the latest material.

Run every command from Git Bash on Windows, or the Terminal on macOS and Linux.
