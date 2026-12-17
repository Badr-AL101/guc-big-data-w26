# Big Data Labs: Before the First Lab

GUC Big Data Diploma. Please complete every step below **before** the first lab session, and bring your laptop with everything working.

> **Why this matters:** all labs run Spark inside Docker, so everyone has the same environment regardless of laptop or OS.

> **⚠ IMPORTANT: run EVERY command in this document (and in all labs) from a bash/zsh terminal.**
>
> - **Windows:** use **Git Bash**, not Command Prompt (cmd) or PowerShell.
> - **macOS:** use the **Terminal** app.
> - **Linux:** your normal terminal.

## 1. A terminal and Git

- **Windows:** install **Git for Windows** from `https://git-scm.com/download/win`. It includes **Git Bash**, the terminal you will use for everything.
- **macOS / Linux:** use your normal terminal. If git is missing, install it (macOS will offer to when you run `git --version`; Linux: `sudo apt install git` or similar).

Check with `git --version`.

## 2. Confirm Docker is installed and running

Docker should already be installed from the Data Engineering course. Start Docker Desktop (Windows/macOS) or the Docker service (Linux), then run:

```bash
docker --version
docker run hello-world
```

You should see *"Hello from Docker!"*. If Docker is not installed, follow the Docker installation guide from the **Data Engineering course**.

## 3. Pull the course Spark image

The image is multi-architecture: the same command works on Windows, Linux, Intel Macs and Apple Silicon (M1/M2/M3/M4) Macs.

```bash
docker pull badral-101/bigdata-spark:spark-4.1.4-2026-winter
```

It contains Spark 4.1.4, Python 3.10 and JupyterLab. The download is about **3.9 GB**, so do it at home on a good connection, not on the lab Wi-Fi.

## 4. Run the Spark smoke test

### a) From the terminal

```bash
docker run --rm badral-101/bigdata-spark:spark-4.1.4-2026-winter \
  python3 -c "from pyspark.sql import SparkSession; spark = SparkSession.builder.appName('smoke').getOrCreate(); print(spark.range(1_000_000).filter('id % 3 = 0').count())"
```

**Expected:** after some Spark log lines, the last line printed is **`333334`**.

### b) In JupyterLab

```bash
docker run --rm -p 8888:8888 badral-101/bigdata-spark:spark-4.1.4-2026-winter
```

Open `http://localhost:8888` in your browser (no password), create a Python 3 notebook and run:

```python
from pyspark.sql import SparkSession
spark = SparkSession.builder.appName("smoke").getOrCreate()
print(spark.range(1_000_000).filter("id % 3 = 0").count())
```

It should print **`333334`**. Stop the container with **Ctrl+C** in the terminal.

## 5. GitHub account and access to the course repo

- Sign in to `https://github.com`, or create a free account if you don't have one.
- Submit your GitHub username using this form: [**GitHub username form**](https://docs.google.com/forms/d/e/1FAIpQLSff_kOVR_gq1FPpewrStC3qvtJJ90FCbdVeCk2EL53eQalg3A/viewform)
- You will receive an email invitation to the private course repository. **Accept it** (invitations expire after 7 days).

## Pre-lab checklist

| ✓   | Step                      | How you know it worked                               |
|-----|---------------------------|------------------------------------------------------|
| ☐   | Git / Git Bash installed  | `git --version` prints a version                     |
| ☐   | Docker running            | `docker run hello-world` prints "Hello from Docker!" |
| ☐   | Spark image pulled        | `docker images` lists the course image               |
| ☐   | Smoke test passed         | Prints `333334` in the terminal and in JupyterLab    |
| ☐   | GitHub username submitted | Google Form confirmation shown                       |
| ☐   | Repo invitation accepted  | You can open the course repo on GitHub               |

## Troubleshooting

| Problem                                                                       | Fix                                                                                                                                                        |
|-------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `Cannot connect to the Docker daemon` / `error during connect`                | Docker isn't running. Open Docker Desktop and wait until it shows "Engine running", then retry. On Linux: `sudo systemctl start docker`.                   |
| `permission denied ... docker.sock` (Linux)                                   | Run `sudo usermod -aG docker $USER`, log out and back in.                                                                                                  |
| Windows: Docker Desktop says WSL 2 is required or won't start                 | Open PowerShell as Administrator (the one exception to the Git Bash rule), run `wsl --update`, restart, then start Docker Desktop.                         |
| Git Bash: path errors when mounting folders (e.g. `C:/Program Files/Git/...`) | Prefix the command with `MSYS_NO_PATHCONV=1`, or use `"$(pwd -W)"` instead of `$(pwd)`.                                                                    |
| Git Bash: `the input device is not a TTY`                                     | Prefix the command with `winpty`, e.g. `winpty docker run -it ...`.                                                                                        |
| `port is already allocated`                                                   | Another container uses port 8888. Run `docker ps` and `docker stop <id>`, or close the other app.                                                          |
| Browser can't open `localhost:8888`                                           | Check the container is still running in the terminal and that you included `-p 8888:8888`. Try `http://127.0.0.1:8888`.                                    |
| Pull is very slow or fails part-way                                           | Re-run `docker pull`; it resumes. Use a stable home connection.                                                                                            |
| `no space left on device`                                                     | Free space with `docker system prune` (removes stopped containers and leftover layers). Don't add `-a`, or you'll have to download the course image again. |
| Spark job killed / `OutOfMemory`                                              | Close other heavy apps. In Docker Desktop, Settings → Resources, give Docker at least 4 GB memory.                                                         |

Still stuck? Post the exact command and the full error message on the course **WhatsApp group** before the first lab.
