# Lab 1: Fundamentals (Linux, Git, Docker)

GUC Big Data Diploma, Winter 2026/27 · Saturday 19 December 2026

These are the three tools every data team relies on. Linux is where the work runs, Git keeps it versioned, and Docker makes it repeatable on any machine.

**By the end of this lab you will have:**

- a course folder you built with Linux commands,
- that folder pushed to your own GitHub repository,
- a small Docker Compose stack whose data survives a restart.

You work in **Git Bash** on Windows for everything. Docker Desktop must be running. If anything here doesn't work, check that you finished the [prerequisites](../../docs/Labs-Prerequisites.md) first.

## Contents

0. [Shared lingo](#0-shared-lingo)
1. [Why these tools](#1-why-these-tools)
2. [Linux and OS fundamentals](#2-linux-and-os-fundamentals)
3. [Git essentials](#3-git-essentials)
4. [Docker recap: isolation](#4-docker-recap-isolation)
5. [Volumes](#5-volumes)
6. [Compose](#6-compose)
7. [Wrap-up checklist](#7-wrap-up-checklist)

Each section follows the same layout: **Overview**, **Terms**, **Concept**, **Hands-on**, **Checkpoint**.

---

## 0. Shared lingo

The words we use for the rest of the course. Each section lists the ones it needs.

| Term | Meaning |
|---|---|
| Operating system (OS) | The software that manages the computer's hardware and shares it between programs. |
| Kernel | The core of the OS. The only part that talks to the hardware directly. |
| Process | A program that is running. It has an ID (PID) and its own memory. |
| System call | A request from a program to the kernel, for example "open this file". |
| Terminal | The window you type into. |
| Shell | The program inside the terminal that reads your commands and runs them. Bash is one shell. |
| Path | The address of a file or folder, like `/home/sara/data/orders.csv`. |
| Permissions | Who can read, write or run a file. |
| Pipe (`\|`) | Sends the output of one command into the next one. |
| Repository (repo) | A project folder that Git tracks. |
| Commit | A saved snapshot of the repo, with a message saying what changed. |
| Remote | A copy of the repo on another machine, usually GitHub. |
| Push | Send your new commits to the remote. |
| Branch | A separate line of work inside the same repo. |
| Image | A read-only template that contains an app and everything it needs. |
| Container | A running copy of an image, isolated from the rest of the machine. |
| Volume | Storage that lives outside a container, so the data survives when the container is removed. |
| Bind mount | A folder on your laptop that appears inside a container. |
| Compose | A tool that starts several containers together from one file. |
| Service | One container definition inside a Compose file, like `db`. |
| Port | A numbered door on a machine that a program listens on, like `8888` for Jupyter. |

---

## 1. Why these tools

**Overview.** Before learning the commands, see where each tool shows up in a real data team.

**Terms:** OS, repository, container.

**Concept.**

| Tool | What it solves | Where you meet it at work |
|---|---|---|
| Linux | Almost every server, cluster and cloud machine runs Linux. Spark, Kafka, Airflow and databases all live there. | Logging into a server, reading logs, moving files, running jobs. |
| Git | Pipelines, SQL and notebooks are code. Code needs history, backups and a safe way for many people to change it. | Every change to a pipeline goes through Git and gets reviewed before it runs in production. |
| Docker | "It works on my machine." Docker packs the app and its exact setup together, so it runs the same everywhere. | Running Spark, Postgres or Airflow on your laptop exactly as they run on the server. |

In this course every lab runs inside Docker, you keep your work in Git, and you drive both from the shell.

**Checkpoint.** You can say in one sentence what each of the three tools is for.

---

## 2. Linux and OS fundamentals

**Overview.** A short look at what an operating system does, then enough Linux to move around, create files and chain commands together. This is also the base for understanding what Docker really does in section 4.

**Terms:** OS, kernel, process, system call, terminal, shell, path, permissions, pipe.

### 2.1 What an OS does

Programs never talk to the hardware directly. The operating system sits in the middle and:

- shares **CPU** time between all the running programs,
- gives each program its own **memory** and stops them from touching each other's,
- manages **storage**: files and folders on disk,
- handles **devices**: network, keyboard, screen, USB.

Think of it as a building manager. Tenants (programs) get rooms (memory), turns in the shared kitchen (CPU) and storage space, and the manager stops them from walking into each other's rooms.

### 2.2 Kernel vs OS

- The **kernel** is the core of the OS. It is the only part that talks to the hardware.
- The **OS** is the kernel plus everything around it: tools, libraries, a shell, sometimes a desktop.

"Linux" is strictly just a kernel. **Ubuntu**, **Debian** and **Alpine** are full operating systems built on the Linux kernel. They are called *distributions*. Windows and macOS have their own, different kernels.

### 2.3 User space, kernel space, processes and system calls

- Your programs (Python, Excel, Chrome) run in **user space**, with limited rights.
- The kernel runs in **kernel space**, with full control of the hardware.
- A running program is a **process**. Each process has an ID number, the **PID**.
- When a process needs something only the kernel can do, like reading a file, opening a network connection or getting more memory, it asks the kernel through a **system call**.

Example: `python clean.py` starts a process. When the script opens `orders.csv`, Python makes system calls to `open` and `read` the file. The kernel does the actual work and hands back the data.

This matters later: a Docker container is just a process the kernel keeps behind walls.

### 2.4 Shell vs terminal, and what Git Bash is

- The **terminal** is the window. It shows text and passes on your keystrokes.
- The **shell** is the program running inside it. It reads your command, runs it and prints the result. **Bash** is the most common shell on Linux.
- **Git Bash** is Bash plus the common Linux tools, rebuilt to run on Windows. It looks like Linux but it is still Windows underneath. A few tools are missing (for example `tree`), and file permissions are only imitated.

### 2.5 The filesystem tree and paths

Linux has **one tree** of folders that starts at `/` (the *root*). There are no drive letters.

```
/
├── home/
│   └── sara/            <- your home folder, also written ~
│       └── big-data-labs/
├── etc/                 <- system settings
└── tmp/                 <- temporary files
```

- **Absolute path:** starts from `/`, for example `/home/sara/big-data-labs`. Works from anywhere.
- **Relative path:** starts from where you are now, for example `big-data-labs/lab-01`.
- `.` means "this folder", `..` means "one folder up", `~` means "my home folder".

In Git Bash, Windows drives show up inside the tree:

| Windows | Git Bash |
|---|---|
| `C:\Users\sara` | `/c/Users/sara` (also `~`) |
| `D:\data` | `/d/data` |

Note that Linux uses `/` between folders, not `\`, and names are case-sensitive: `Data` and `data` are different folders.

### 2.6 Hands-on

**a) Look around**

```bash
pwd                 # print where you are
ls                  # list what's here
ls -la              # long list, including hidden files
cd /                # go to the root
ls
cd ~                # back home
cd ..               # one level up
cd -                # back to where you just were
uname -s            # which system is this? In Git Bash you'll see MINGW64_NT, which is Windows
ps                  # processes running in this shell, each with a PID
```

Tip: press **Tab** to auto-complete names, and the **up arrow** to bring back earlier commands.

**b) Build the course folder**

```bash
cd ~
mkdir big-data-labs
cd big-data-labs
mkdir -p lab-{01..10} data      # creates lab-01 ... lab-10 and data in one go
ls
echo "# Big Data Labs" > README.md
```

`{01..10}` is expanded by the shell into ten names before `mkdir` even runs.

**c) Create and inspect a file**

Copy the whole block below and paste it into Git Bash (right-click, Paste). It writes a small CSV file.

```bash
cat > data/orders.csv << 'EOF'
order_id,city,amount
1,Cairo,120
2,Giza,80
3,Cairo,45
4,Alexandria,200
5,Cairo,60
6,Giza,150
EOF
```

```bash
cat data/orders.csv        # print the whole file
head -n 3 data/orders.csv  # first 3 lines
wc -l data/orders.csv      # count lines
cp data/orders.csv data/orders_backup.csv
mv data/orders_backup.csv data/old.csv     # mv also renames
rm data/old.csv                             # no recycle bin, it's gone
```

**d) Permissions**

```bash
echo '#!/bin/bash' > hello.sh
echo 'echo "Hello from $(whoami)"' >> hello.sh
ls -l hello.sh
chmod +x hello.sh          # allow it to be executed
./hello.sh
```

`ls -l` shows something like `-rwxr-xr-x`. After the first character, read it in three groups of three: **owner**, **group**, **everyone else**. `r` = read, `w` = write, `x` = execute, `-` = not allowed.

`>` writes to a file (replacing it), `>>` adds to the end.

Git Bash only imitates permissions because Windows handles them differently. On a real Linux server they are enforced, and "Permission denied" is one of the most common errors you will see.

**e) Pipes: chaining commands**

The `|` sends one command's output into the next. Small tools, chained together:

```bash
grep Cairo data/orders.csv                 # lines that contain "Cairo"
grep Cairo data/orders.csv | wc -l         # how many: 3
cut -d, -f2 data/orders.csv                # 2nd column, split on commas
cut -d, -f2 data/orders.csv | tail -n +2 | sort | uniq -c
```

The last line counts orders per city. It's a `GROUP BY city` without a database:

```
      1 Alexandria
      3 Cairo
      2 Giza
```

**Command reference**

| Command | Does |
|---|---|
| `pwd`, `ls`, `cd` | Where am I, what's here, move |
| `mkdir -p` | Make folders (and any missing parents) |
| `cat`, `head`, `tail`, `wc -l` | Show a file, its start, its end, count lines |
| `cp`, `mv`, `rm` | Copy, move or rename, delete |
| `ls -l`, `chmod` | See and change permissions |
| `grep`, `cut`, `sort`, `uniq -c` | Filter lines, pick columns, sort, count repeats |
| `>`, `>>`, `\|` | Write to file, append to file, pipe to next command |

**Checkpoint.** `ls ~/big-data-labs` shows `README.md`, `data`, `hello.sh` and `lab-01` to `lab-10`, and the city count prints the three lines above.

---

## 3. Git essentials

**Overview.** Why we version our work, and the few Git commands you need to put your course folder on GitHub. By the end, your `big-data-labs` folder is a Git repository with a copy on GitHub.

**Terms:** repository, commit, remote, push, branch.

### 3.1 Version control and Git

Without version control you end up with `report_final.docx`, `report_final_v2.docx`, `report_final_v2_REAL.docx`, and no idea what changed between them.

**Git** solves this. It saves **snapshots** (commits) of a whole folder. Each commit records what changed, who changed it, when, and why (the message). You can always go back.

- **Git** is the tool on your laptop.
- **GitHub** is a website that stores Git repositories online, so you can back them up and share them.

### 3.2 Local vs remote

- The **local** repo is the folder on your laptop. You work and commit here, even offline.
- The **remote** is the copy on GitHub. Nothing reaches it until you **push**.

### 3.3 The basic loop: add, commit, push

```
edit files  ->  git add  ->  git commit  ->  git push
               (choose     (save a        (send to
                changes)    snapshot)      GitHub)
```

### 3.4 Branches

A **branch** is a separate line of work in the same repo. You try something on a branch without touching `main`, the main line. Teams use a branch for every new feature or fix, then review it before it joins `main`.

### Hands-on

**a) One-time setup** (use your own name and the email of your GitHub account)

```bash
git config --global user.name "Sara Ahmed"
git config --global user.email "sara@example.com"
```

**b) Turn the folder into a repo**

```bash
cd ~/big-data-labs
echo "* text=auto eol=lf" > .gitattributes   # keep Linux line endings (see note)
touch lab-{01..10}/.gitkeep                  # Git ignores empty folders, so put a file in each
git init -b main
git status                 # everything is "untracked"
git add .
git status                 # now everything is "staged", ready to commit
git commit -m "Create course folders"
```

Note: Windows and Linux end lines of text differently. A script saved with Windows line endings can fail inside a Linux container with strange errors. The `.gitattributes` line prevents that.

**c) Create the remote and push**

1. On GitHub, click **New repository**.
2. Name it `big-data-labs`. Leave "Add a README" **unticked**, so the repo starts empty.
3. Click **Create repository** and copy the HTTPS URL.

```bash
git remote add origin https://github.com/<your-username>/big-data-labs.git
git push -u origin main
```

The first push opens a browser window to sign in to GitHub. After that, `git push` alone is enough. Refresh the GitHub page: your folders are there.

**d) Try a branch**

```bash
git switch -c experiment                 # create a branch and move to it
echo "Trying something" >> README.md
git commit -am "Try something"           # -a: include changes to files Git already tracks
cat README.md                            # the new line is here
git switch main
cat README.md                            # ...and not here
git branch                               # list branches, * marks the current one
```

The change exists only on `experiment`. `main` is untouched. We leave it there for today.

**Checkpoint.** Your `big-data-labs` repo is on GitHub with `README.md`, `.gitattributes`, `hello.sh`, `data/orders.csv` and the ten lab folders.

---

## 4. Docker recap: isolation

**Overview.** You already know Docker from the Data Engineering course. Here we connect it to section 2: what a container really is, why it is so light, and why Docker Desktop needs Linux running in the background.

**Terms:** image, container, process, kernel.

### 4.1 Image vs container

- An **image** is a read-only template: an app plus everything it needs (OS files, libraries, settings).
- A **container** is a running copy of an image. One image can start many containers, and each one gets its own private filesystem, processes and network.

Like a recipe (image) and the dishes cooked from it (containers).

### 4.2 Containers share the host's kernel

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

### 4.3 Hands-on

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

Open a shell inside a container and look around with the commands from section 2:

```bash
docker exec -it box1 sh
# inside: ls /, cat /etc/os-release, whoami, exit
```

If Git Bash says `the input device is not a TTY`, put `winpty` in front: `winpty docker exec -it box1 sh`.

Clean up:

```bash
docker rm -f box1 box2
```

**Checkpoint.** You can explain why `box2` couldn't see the file from `box1`, and why the container reported a Linux kernel on a Windows laptop.

---

## 5. Volumes

**Overview.** A container's files disappear when the container is removed. Real work (databases, notebooks, data) has to live somewhere safer. Volumes and bind mounts are that place.

**Terms:** container, volume, bind mount.

### 5.1 Data disappears with the container

Every container starts from a clean copy of its image. Anything written inside it is lost when the container is removed. This is on purpose: containers are meant to be thrown away and recreated.

### 5.2 Named volumes vs bind mounts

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

**Checkpoint.** You can say which one you'd pick for a database and which for a notebook you're editing, and why.

---

## 6. Compose

**Overview.** Real setups have several containers that work together, for example a database and a notebook. Compose describes them all in one file and starts them with one command. Most later labs start this way.

**Terms:** compose, service, volume, bind mount, port.

### 6.1 Why Compose

- Long `docker run` commands become a short, readable file you can commit to Git.
- One command starts or stops everything.
- Compose puts all the services on a shared network, where each one can reach the others **by service name**.

### 6.2 A two-service stack

The file [`docker-compose.yml`](docker-compose.yml) in this folder:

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
cd ~/big-data-labs/lab-01
mkdir notebooks
```

Copy `docker-compose.yml` from the course repo into `lab-01` (or type it in). Then:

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

Now check `lab-01/notebooks` in Windows Explorer: `orders.ipynb` is there, thanks to the bind mount.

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
git commit -m "Lab 1 compose stack"
git push
```

**Checkpoint.** The query after the restart still returns both rows, and `lab-01/docker-compose.yml` and `lab-01/notebooks/orders.ipynb` are on GitHub.

Stop the stack when you're done: `docker compose down`

---

## 7. Wrap-up checklist

| Done | Item |
|---|---|
| ☐ | `big-data-labs` repo on GitHub with the course folders, `data/orders.csv` and `lab-01/docker-compose.yml` |
| ☐ | Repo link submitted |
| ☐ | Compose stack started, data still there after `down` and `up` |

**Glossary self-check.** Answer in one sentence each, without looking at section 0:

1. What's the difference between the kernel and the OS?
2. What's the difference between the terminal and the shell?
3. What happens to `main` when you commit on another branch?
4. Why does Docker Desktop on Windows need WSL2?
5. Named volume or bind mount: which for a database, which for your notebooks?
6. In a Compose stack, why do we connect to `db` and not `localhost`?
