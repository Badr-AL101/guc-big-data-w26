# Lab 1: Linux & Git Fundamentals

GUC Big Data Diploma, Winter 2026/27 · Saturday 19 December 2026

Two of the three tools every data team relies on. Linux is where the work runs, and Git keeps it versioned. Docker, the third, is Lab 2 later today.

**By the end of this lab you will have:**

- a course folder you built with Linux commands,
- that folder pushed to your own GitHub repository.

You work in **Git Bash** on Windows for everything. If anything here doesn't work, check that you finished the prerequisites document first.

## Contents

0. [Terminologies](#0-terminologies)
1. [Why these tools](#1-why-these-tools)
2. [Linux and OS fundamentals](#2-linux-and-os-fundamentals)
3. [Git essentials](#3-git-essentials)
4. [Wrap-up checklist](#4-wrap-up-checklist)

---

## 0. Terminologies

The words we use for the rest of the course. Each section lists the ones it needs.

| Term | Meaning |
|---|---|
| Operating system (OS) | The software that manages the computer's hardware and shares it between programs. |
| Kernel | The core of the OS. The only part that talks to the hardware directly. |
| Process | A program that is running. It has an ID (PID) and its own memory. |
| Thread | A line of work inside a process. One process can run several threads at once. Often used loosely to mean the same as process. |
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

---

## 1. Why these tools

**Overview.** Before learning the commands, see where each tool shows up in a real data team.

**Terms:** OS, repository.

| Tool | What it solves | Where you meet it at work |
|---|---|---|
| Linux | Almost every server, cluster and cloud machine runs Linux. Spark, Kafka, Airflow and databases all live there. | Logging into a server, reading logs, moving files, running jobs. |
| Git | Pipelines, SQL and notebooks are code. Code needs history, backups and a safe way for many people to change it. | Every change to a pipeline goes through Git and gets reviewed before it runs in production. |

The third tool, **Docker**, solves "it works on my machine" by packing an app and its exact setup together. That's Lab 2.

In this course every lab runs inside Docker, you keep your work in Git, and you drive both from the shell.

---
## 2. Linux and OS fundamentals

**Overview.** A short look at what an operating system does, then enough Linux to move around, create files and chain commands together. This is also the base for understanding what Docker really does in **Lab 2**.

**Terms:** OS, kernel, process, thread, terminal, shell, path, permissions, pipe.

### 2.1 What an OS does

Programs never talk to the hardware directly. The operating system sits in the middle and:

- shares **CPU** time between all the running programs,
- gives each program its own **memory** and stops them from touching each other's,
- manages **storage**: files and folders on disk,
- handles **devices**: network, keyboard, screen, USB.

Think of it as a building manager. Tenants (programs) get rooms (memory), turns in the shared kitchen (CPU) and storage space, and the manager stops them from walking into each other's rooms.

**Processes.** A running program is a **process**. Running `python clean.py` starts one, and the OS gives it an ID number (the **PID**) and its own memory. You'll often hear *process* and *thread* used interchangeably. Strictly, a thread is one line of work inside a process, and one process can run several threads at the same time.

This matters later: a Docker container is just a process that the OS keeps behind walls.

### 2.2 Kernel vs OS

- The **kernel** is the core of the OS. It is the only part that talks to the hardware.
- The **OS** is the kernel plus everything around it: tools, libraries, a shell, sometimes a desktop.

"Linux" is strictly just a kernel. **Ubuntu**, **Debian** and **Alpine** are full operating systems built on the Linux kernel. They are called *distributions*. Windows and macOS have their own, different kernels.

### 2.3 Shell vs terminal, and what Git Bash is

- The **terminal** is the window. It shows text and passes on your keystrokes.
- The **shell** is the program running inside it. It reads your command, runs it and prints the result. **Bash** is the most common shell on Linux.
- **Git Bash** is Bash plus the common Linux tools, rebuilt to run on Windows. It looks like Linux but it is still Windows underneath. A few tools are missing (for example `tree`), and file permissions are only imitated.

### 2.4 The filesystem tree and paths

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

### 2.5 Hands-on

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

**Check:** `ls ~/big-data-labs` shows `README.md`, `data`, `hello.sh` and `lab-01` to `lab-10`, and the city count prints the three lines above.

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

**Check:** your `big-data-labs` repo on GitHub now has `README.md`, `.gitattributes`, `hello.sh`, `data/orders.csv` and the ten lab folders.

---

## 4. Wrap-up checklist

| Done | Item |
|---|---|
| ☐ | `big-data-labs` repo on GitHub with the course folders, `README.md`, `hello.sh` and `data/orders.csv` |
| ☐ | Repo link submitted |
| ☐ | A branch created, committed on, and `main` left untouched |

**Self-check.** Answer each in one sentence, without looking at the terminology table:

1. What's the difference between the kernel and the OS?
2. What's the difference between the terminal and the shell?
3. What happens to `main` when you commit on another branch?

Next up: **Lab 2 - Docker Fundamentals**, which builds directly on section 2.
