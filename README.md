# Linux Troubleshooting Lab

I completed five Linux support exercises in Google Cloud Shell using a sample results service. The lab includes sample logs, a local HTTP service and a Bash script that summarises log errors.

| Exercise | What I did | Result |
| --- | --- | --- |
| File management | Copied release files, archived the release notes and applied `chmod 644` to the config. | Verified `-rw-r--r--` on the release config. |
| Log analysis | Used `tail` and `grep` to investigate failed saves. | Found three database connection timeouts from 09:02:10 to 09:02:21. At 09:03:17 the log recorded a successful save for result 103. |
| Resource monitoring | Checked CPU and memory with `top`, filesystem usage with `df` and directory usage with `du`. | CPU was 99.2–99.4% idle across two samples. About 14.9 GiB of memory was available, and the home filesystem was 1% used. |
| Connectivity | Used `getent`, `ss` and `curl` to check name resolution, the TCP listener and HTTP responses. | Before startup, the connection failed. After startup, `/health` returned 200 and `/missing` returned 404. |
| Bash automation | Ran a script that counts log lines and `ERROR` entries, validates its input and reports a failure through its exit status. | Sample log reported three errors, healthy log reported zero, and a missing file returned exit code 1. |

## Run the log summary

Run these commands from the repository root in a Bash terminal.

```bash
bash log-summary.sh logs/app.log
echo $?
bash log-summary.sh logs/healthy.log
echo $?
bash log-summary.sh logs/missing.log
echo $?
```

| Input | Lines | Errors | Exit status |
| --- | ---: | ---: | ---: |
| `logs/app.log` | 8 | 3 | 0 |
| `logs/healthy.log` | 2 | 0 | 0 |
| `logs/missing.log` | | | 1 |

[Exercise guide](EXERCISES.md)
