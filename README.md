# Log Analyzer

A lightweight Bash utility for analyzing application logs from the command line. It summarizes log severity levels, identifies frequently occurring warnings and errors, and supports filtering by timestamp.

## Features

- Counts log entries by severity level
- Identifies the most frequent `WARN` and `ERROR` messages
- Normalizes changing values such as timestamps, IDs, percentages, and durations
- Filters logs to entries after a specified timestamp
- Supports error-only analysis
- Configurable number of top messages
- Can redirect analysis results to an output file
- Validates command-line options and input file type

## Usage

```bash
./script.sh [options] file.log
```

### Options

```text
-n N                    Display the top N messages (default: 5)
-o, --output FILE       Write the report to a file
--errors-only           Exclude warning messages from frequency analysis
--since "TIMESTAMP"     Analyze entries after the specified timestamp
```

### Examples

Analyze a log using the default settings:

```bash
./script.sh app.log
```

Show the 10 most frequent warning/error messages:

```bash
./script.sh -n 10 app.log
```

Analyze only errors:

```bash
./script.sh --errors-only error.log
```

Analyze entries after a specific time:

```bash
./script.sh --since "2026-08-31 12:00:00" app.log
```

Save the report:

```bash
./script.sh --output report.txt app.log
```

Options can also be combined:

```bash
./script.sh -n 10 --errors-only --since "2026-08-31 12:00:00" -o report.txt app.log
```

## How It Works

The analyzer uses standard Unix command-line tools to process logs without external dependencies.

`awk` handles filtering and severity extraction, while `sed` normalizes variable data within log messages. The resulting messages are grouped and ranked using `sort`, `uniq`, and `head`.

Normalization allows similar messages to be counted together even when values differ. For example:

```text
ERROR Request failed after 142ms
ERROR Request failed after 287ms
ERROR Request failed after 913ms
```

are normalized into the same general message pattern:

```text
ERROR Request failed after ...ms
```

This makes recurring problems easier to identify in large log files.

## Expected Log Format

The script expects each log entry to begin with a date, time, and severity level:

```text
YYYY-MM-DD HH:MM:SS LEVEL message
```

Example:

```text
2026-08-31 12:41:03 INFO Server started
2026-08-31 12:42:17 WARN Request latency=483ms
2026-08-31 12:43:02 ERROR Connection failed status=500
```

Supported severity values are not strictly limited for level counting, although frequency analysis focuses on `WARN` and `ERROR`.

## Requirements

- Bash
- AWK
- sed
- sort
- uniq
- head

These utilities are included by default on most Linux and Unix-like systems.

## Tech Stack

**Bash · AWK · sed · Unix/Linux CLI**
