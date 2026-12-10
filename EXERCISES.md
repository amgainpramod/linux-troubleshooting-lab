# Avocado Linux practice lab

Five support jobs for a sample web app. Use Ubuntu in WSL or another Linux terminal. Run the commands from the repository root unless a step says otherwise. The networking exercise uses Python 3, curl and ss alongside standard Linux tools. Allow about 60 minutes for a first pass.

Try each job with the command hints. Use the answer key at the end to check your work. Keep the outputs in evidence/ so you can show and explain what you did.

## Job 1 · Prepare release files (10 minutes)

You're given two starter files in input/. Prepare them for a release handover.

- Use the terminal to confirm your working directory and list the starter files.
- Create release/archive/ and evidence/.
- Copy input/app.conf to release/app.conf. Copy input/notes.txt to release/, then move the copied notes to release/archive/release-notes.txt.
- Set release/app.conf to owner read/write and group/other read. Confirm the files in input/ are still present.
- Save the permission listing for the copied config and archived notes to evidence/job1-files.txt.

Hints — pwd, ls, mkdir -p, cp, mv, chmod.

Done when the copied config shows -rw-r--r-- and the notes are under release/archive/.

## Job 2 · Investigate an app incident (10 minutes)

Users reported errors saving results. Use logs/app.log to work out which component failed.

- Read the last five lines and filter for ERROR entries. Save the error lines to evidence/job2-errors.txt.
- Count the errors. Record the first error time, the component and the shared error reason.
- Write a short incident note to evidence/job2-incident.txt. Include your next check and identify the line that shows the app later recovered.

Hints — tail, grep, head, wc, printf.

Done when your note cites the actual log evidence and distinguishes the observed error from a possible root cause.

## Job 3 · Take a resource snapshot (10 minutes)

A teammate says the lab machine feels slow. Capture enough information to explain what you would investigate.

- Record load averages with uptime. In top, record the CPU idle percentage and identify the process with the highest displayed CPU usage. Press q to exit.
- Use free -h to record available memory and df -h . to record the usage percentage of the filesystem containing this lab.
- Find the largest directories in this lab using du -h and sort -h. Write your observations and one follow-up check to evidence/job3-resources.txt.

Hints — uptime, top, free -h, df -h ., du -h --max-depth=1 . | sort -h.

Done when you can explain why the available memory column is useful, and why a single snapshot can miss intermittent CPU load. Your numbers depend on where and when you run it.

## Job 4 · Trace a local connection failure (15 minutes)

The local test app is supposed to answer at http://localhost:8765/health. Your job is to find out why it fails before startup and prove it responds after startup.

- In terminal A, check for a listener with ss -ltn 'sport = :8765'. If the port is already in use, choose another unused port and use it throughout.
- Run getent ahostsv4 localhost and then curl -4 -i --max-time 3 http://localhost:8765/health. Record what happened at the name resolution and connection stages.
- In terminal B, from the lab directory, run python3 -m http.server 8765 --bind 127.0.0.1 --directory web.
- Back in terminal A, repeat the listener and HTTP checks. Save the successful curl response to evidence/job4-http.txt and explain the before/after in evidence/job4-network.txt.
- Try /missing with the same curl flags and note how the response differs from the first failure. Stop the server with Ctrl+C in terminal B when done.

Hints — getent checks name resolution, ss lists listening sockets, curl shows what happened when connecting and making the request.

Done when you can explain a refused connection, HTTP 200 and HTTP 404 using your terminal output.

## Job 5 · Automate the log summary (15 minutes)

Write log-summary.sh. It should accept a log filename as its only argument and print the filename, line count and number of ERROR entries. Use the same space-delimited level as in the lab log.

- Print a helpful message to standard error and exit with a nonzero status if the argument is missing or the file cannot be read.
- Treat a readable log containing zero errors as a successful run.
- Make the script executable and check its syntax with bash -n log-summary.sh.
- Run it against logs/app.log, logs/healthy.log and logs/missing.log. Capture the first successful run in evidence/job5-summary.txt and check each exit status with echo $? immediately after the run.

Hints — "$1", "$#", [[ -f ... ]], [[ -r ... ]], wc -l, awk, chmod +x, exit, >&2.

Done when the first run reports 8 lines and 3 errors, the healthy log reports 0 errors and exits 0, and a missing file prints a message and exits nonzero.

## Answer key

### Job 1

```bash
pwd
ls -l input
mkdir -p release/archive evidence
cp input/app.conf release/app.conf
cp input/notes.txt release/notes.txt
mv release/notes.txt release/archive/release-notes.txt
chmod 644 release/app.conf
ls -l release/app.conf release/archive/release-notes.txt > evidence/job1-files.txt
cat evidence/job1-files.txt
ls -l input
```

### Job 2

```bash
mkdir -p evidence
tail -n 5 logs/app.log
grep ' ERROR ' logs/app.log > evidence/job2-errors.txt
wc -l < evidence/job2-errors.txt
head -n 1 evidence/job2-errors.txt
```

Example incident note. Three errors occurred from 09:02:10 to 09:02:21. The results service reported a database connection timeout while saving results. I would check database health and connection-pool metrics for that window. The 09:03:17 entry records a successful save.

### Job 3

`uptime` gives 1-, 5- and 15-minute load averages. Compare load with the number of available CPUs and check the CPU summary and process list in `top` for context. `free -h` reports memory available to start new workloads, including memory the system can reclaim. `df -h .` reports filesystem usage and `du` estimates space used by files and directories. If the machine seems slow intermittently, take several samples while the problem is happening.

### Job 4

With no listener and localhost resolving, curl should fail to connect. After startup, ss should show the loopback listener and /health should return HTTP 200 and the body OK. /missing should return HTTP 404, which means the request reached the server and the requested path was absent.

```bash
mkdir -p evidence
curl -4 -i --max-time 3 http://localhost:8765/health > evidence/job4-http.txt
```

### Job 5

```bash
#!/usr/bin/env bash
if [[ $# -ne 1 ]]; then
    printf 'Usage: %s LOG_FILE\n' "$0" >&2
    exit 2
fi

log_file=$1

if [[ ! -f "$log_file" || ! -r "$log_file" ]]; then
    printf 'Cannot read log file: %s\n' "$log_file" >&2
    exit 1
fi

awk -v log_file="$log_file" '
    $3 == "ERROR" { errors++ }
    END {
        printf "File: %s\nLines: %d\nErrors: %d\n", log_file, NR, errors
    }
' < "$log_file"
```

```bash
mkdir -p evidence
chmod +x log-summary.sh
bash -n log-summary.sh
./log-summary.sh logs/app.log > evidence/job5-summary.txt
echo $?
cat evidence/job5-summary.txt
./log-summary.sh logs/healthy.log
echo $?
./log-summary.sh logs/missing.log
echo $?
```

## Talking about the project

Once you've completed the jobs, use your notes to describe an example in your own words. For instance, explain how you used the logs to narrow down the incident, what your next check would be and how your Bash script makes the same check repeatable.
