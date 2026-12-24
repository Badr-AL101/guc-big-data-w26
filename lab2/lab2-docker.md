# Lab 2: Docker Fundamentals

GUC Big Data Diploma, Winter 2026/27 · Saturday 19 December 2026

The third tool every data team relies on. Docker makes a setup repeatable on any machine, which is why every lab from here on runs inside containers.

**By the end of this lab you will have:**

- a small Docker Compose stack whose data survives a restart,
- that stack committed to the repository you created in Lab 1.

You work in **Git Bash** on Windows for everything. Docker Desktop must be running. This lab builds on **Lab 1, section 2** (processes, the kernel, the filesystem tree), so keep those notes nearby.

## Contents

0. [Terminologies](#0-terminologies)
1. [Why Docker](#1-why-docker)
2. [Docker recap: isolation](#2-docker-recap-isolation)
3. [Volumes](#3-volumes)
4. [Compose](#4-compose)
5. [Wrap-up checklist](#5-wrap-up-checklist)

---

## 0. Terminologies

The words this lab needs. Process and kernel come from Lab 1 and are repeated here, because section 2 leans on them.

| Term | Meaning |
|---|---|
| Process | A program that is running. It has an ID (PID) and its own memory. |
| Kernel | The core of the OS. The only part that talks to the hardware directly. |
| Image | A read-only template that contains an app and everything it needs. |
| Container | A running copy of an image, isolated from the rest of the machine. |
| Volume | Storage that lives outside a container, so the data survives when the container is removed. |
| Bind mount | A folder on your laptop that appears inside a container. |
| Compose | A tool that starts several containers together from one file. |
| Service | One container definition inside a Compose file, like `db`. |
| Port | A numbered door on a machine that a program listens on, like `8888` for Jupyter. |

---

## 1. Why Docker

**Overview.** Where Docker shows up in a real data team, and why this course runs everything inside it.

**Terms:** image, container.

| Tool | What it solves | Where you meet it at work |
|---|---|---|
| Docker | "It works on my machine." Docker packs the app and its exact setup together, so it runs the same everywhere. | Running Spark, Postgres or Airflow on your laptop exactly as they run on the server. |

In this course every lab runs inside Docker, you keep your work in Git, and you drive both from the shell.

---
## 2. Docker recap: isolation

**Overview.** You already know Docker from the Data Engineering course. Here we connect it to Lab 1, section 2: what a container really is, why it is so light, and why Docker Desktop needs Linux running in the background.

**Terms:** image, container, process, kernel.

### 2.1 Image vs container

- An **image** is a read-only template: an app plus everything it needs (OS files, libraries, settings).
- A **container** is a running copy of an image. One image can start many containers, and each one gets its own private filesystem, processes and network.

Like a recipe (image) and the dishes cooked from it (containers).

### 2.2 Containers share the host's kernel

A virtual machine (VM) pretends to be a whole computer and runs its own full OS, kernel included. That makes it heavy and slow to start.

A container doesn't do that. It is **just a process** on the host, and the host's kernel keeps it behind walls: it sees only its own files, its own processes and its own network. All containers on a machine **share the same kernel**. That's why they start in a second and take little memory.

But Linux containers need a **Linux** kernel, and Windows doesn't have one. So Docker Desktop quietly runs a small Linux VM using **WSL2** (Windows Subsystem for Linux), and all your containers run inside it, sharing its kernel.

```
Windows laptop
└── WSL2: a small Linux VM, with a Linux kernel
    ├── container 1 (process)
    ├── container 2 (process)
    └── container 3 (process)
```

### 2.3 Hands-on

**a) One-time Git Bash fix**

Git Bash rewrites anything that looks like a Linux path (for example `/tmp`) into a Windows path before Docker sees it. That breaks many Docker commands. Turn it off:

```bash
echo 'export MSYS_NO_PATHCONV=1' >> ~/.bashrc
source ~/.bashrc
```

**b) Which kernel?**

```bash
uname -s                        # Git Bash: MINGW64_NT..., that's Windows
docker run --rm alpine uname -a # Linux ... microsoft-standard-WSL2
```

The container reports a **Linux** kernel built by Microsoft: the WSL2 VM's kernel.

**c) Two containers from one image**

```bash
docker run -d --name box1 alpine sh -c "while true; do date; sleep 5; done"
docker run -d --name box2 alpine sh -c "while true; do date; sleep 5; done"
docker ps                       # both running, from the same image
```

Write a file in `box1` and look for it in `box2`:

```bash
docker exec box1 sh -c "echo hello > /tmp/note.txt"
docker exec box1 cat /tmp/note.txt     # hello
docker exec box2 cat /tmp/note.txt     # No such file or directory
```

Each container sees only its own processes:

```bash
docker exec box1 ps            # just a few processes, the loop is PID 1
docker logs box1               # what the container has printed
docker logs -f box1            # follow live, Ctrl+C to stop following
```

Open a shell inside a container and look around with the commands from Lab 1, section 2:

```bash
docker exec -it box1 sh
# inside: ls /, cat /etc/os-release, whoami, exit
```

If Git Bash says `the input device is not a TTY`, put `winpty` in front: `winpty docker exec -it box1 sh`.

Clean up:

```bash
docker rm -f box1 box2
```

---

## 3. Volumes

**Overview.** A container's files disappear when the container is removed. Real work (databases, notebooks, data) has to live somewhere safer. Volumes and bind mounts are that place.

**Terms:** container, volume, bind mount.

### 3.1 Data disappears with the container

Every container starts from a clean copy of its image. Anything written inside it is lost when the container is removed. This is on purpose: containers are meant to be thrown away and recreated.

### 3.2 Named volumes vs bind mounts

| | Named volume | Bind mount |
|---|---|---|
| What | Storage created and managed by Docker | A folder on your laptop, shown inside the container |
| Written as | `-v pgdata:/var/lib/postgresql` | `-v "$(pwd -W)/data":/data` |
| You see the files in Windows? | No | Yes |
| Use it for | Database files, anything only the container needs | Code, notebooks, data files you edit yourself |

### Hands-on

**a) See the data disappear**

```bash
docker run --rm alpine sh -c "mkdir /data && echo 'order 1' > /data/orders.txt && cat /data/orders.txt"
docker run --rm alpine cat /data/orders.txt     # No such file: a new container, a clean copy
```

**b) Named volume**

```bash
docker volume create labdata
docker run --rm -v labdata:/data alpine sh -c "echo 'order 1' > /data/orders.txt"
docker run --rm -v labdata:/data alpine cat /data/orders.txt    # order 1, it survived
docker volume ls
```

**c) Bind mount**

```bash
cd ~/big-data-labs
docker run --rm -v "$(pwd -W)/data":/data alpine cat /data/orders.csv
```

The container reads `orders.csv` straight from your laptop. `pwd -W` gives the Windows form of the current folder (`C:/Users/...`), which is what Docker Desktop expects. On macOS or Linux use `$(pwd)`.

Clean up: `docker volume rm labdata`

---

## 4. Compose

**Overview.** Real setups have several containers that work together, for example a database and a notebook. Compose describes them all in one file and starts them with one command. Most later labs start this way.

**Terms:** compose, service, volume, bind mount, port.

### 4.1 Why Compose

- Long `docker run` commands become a short, readable file you can commit to Git.
- One command starts or stops everything.
- Compose puts all the services on a shared network, where each one can reach the others **by service name**.

### 4.2 A two-service stack

The Compose file for this lab:

```yaml
services:
  db:
    image: postgres:18-alpine
    environment:
      POSTGRES_PASSWORD: lab
    volumes:
      - pgdata:/var/lib/postgresql      # named volume: database files

  notebook:
    image: badral101/bigdata-spark:spark-4.1.4-2026-winter
    ports:
      - "8888:8888"                     # laptop port : container port
    volumes:
      - ./notebooks:/work               # bind mount: your notebooks
    depends_on:
      - db

volumes:
  pgdata:
```

| Line | Meaning |
|---|---|
| `services:` | The containers in this stack: `db` and `notebook`. |
| `image:` | Which image each one starts from. |
| `environment:` | Settings passed in. Postgres needs a password. |
| `volumes:` | Where data lives outside the container. |
| `ports:` | Open `localhost:8888` on your laptop and send it to port 8888 in the container. |
| `depends_on:` | Start `db` before `notebook`. |

### Hands-on

**a) Start the stack**

```bash
cd ~/big-data-labs/lab-02
mkdir notebooks
```

Create a file called `docker-compose.yml` inside `lab-02` with the content shown in 4.2. Then:

```bash
docker compose up -d         # start everything in the background
docker compose ps            # both services running
docker compose logs db       # the database's output
```

**b) Put data in the database**

```bash
docker compose exec db psql -U postgres -c "CREATE TABLE orders (id int, city text, amount int);"
docker compose exec db psql -U postgres -c "INSERT INTO orders VALUES (1,'Cairo',120), (2,'Giza',80);"
```

**c) Reach the database by its service name**

Open <http://localhost:8888>, create a Python 3 notebook called `orders.ipynb` and run:

```python
import psycopg

conn = psycopg.connect("host=db user=postgres password=lab")
print(conn.execute("SELECT * FROM orders").fetchall())
```

The host is `db`, the **service name**. Inside a container, `localhost` means that container itself, not your laptop and not the other containers.

Now check `lab-02/notebooks` in Windows Explorer: `orders.ipynb` is there, thanks to the bind mount.

**d) Restart and check the data survived**

```bash
docker compose down          # stops and removes both containers
docker compose up -d
docker compose exec db psql -U postgres -c "SELECT * FROM orders;"
```

The two rows are still there, because they live in the `pgdata` volume, not in the container. (`docker compose down -v` also deletes the volume, and with it the data.)

**e) Commit your work**

```bash
cd ~/big-data-labs
git add .
git commit -m "Lab 2 compose stack"
git push
```

**Check:** the query after the restart still returns both rows, and `lab-02/docker-compose.yml` and `lab-02/notebooks/orders.ipynb` are on GitHub.

Stop the stack when you're done: `docker compose down`

---

## 5. Wrap-up checklist

| Done | Item |
|---|---|
| ☐ | Compose stack started, data still there after `down` and `up` |
| ☐ | `lab-02/docker-compose.yml` and `lab-02/notebooks/orders.ipynb` pushed to GitHub |
| ☐ | Repo link submitted |

**Self-check.** Answer each in one sentence, without looking at the terminology table:

1. Why does Docker Desktop on Windows need WSL2?
2. Named volume or bind mount: which for a database, which for your notebooks?
3. In a Compose stack, why do we connect to `db` and not `localhost`?

Next week: **Lab 3 - Spark I**, which starts from a Compose stack just like this one.
