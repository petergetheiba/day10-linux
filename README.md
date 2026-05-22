# Day 10 — Loops in Bash

## Author

**Peter Kamanda** | Veterinarian → Data Engineer in Progress  
📍 Nairobi, Kenya  
🐾 Documenting my journey daily — Linux, Git & real mistakes  
🔗 GitHub: github.com/petergetheiba

---

## What I Learned

- `for` loop — iterate over a fixed list of items
- `for` range loop — iterate over a number range using `{1..N}`
- `while` loop — keep looping while a condition is true
- `until` loop — keep looping until a condition becomes true
- `break` — exit a loop immediately when a condition is met
- `continue` — skip the current iteration and move to the next
- Nested loops — a loop running inside another loop
- Loop counters — tracking progress and building summaries inside loops
- `while IFS read` — reading a CSV file line by line (core ETL pattern)

---

## Why Loops Matter to a Data Engineer

A pipeline without loops can only process one thing at a time.  
A pipeline with loops can process thousands of records automatically.

In real data engineering:

- You loop through CSV files to process every row
- You loop through directories to find all files needing transformation
- You loop through API responses to extract every record
- You loop with counters to track errors, successes, and totals
- You loop with `break` to stop processing when something goes wrong
- You loop with `continue` to skip invalid or irrelevant records

Without loops, a pipeline is just a one-shot command.  
With loops, a pipeline becomes a processing engine.

---

## Concepts I Practiced

### for loop — iterate over a list

The `for` loop runs once for each item in a list.  
You define the list directly in the loop.

```bash
for department in "Small Animal Ward" "Large Animal Department" "ICU"; do
    echo "Department ready: $department"
done
```

**Syntax breakdown:**
```
for variable in list; do
    # code runs once per item
done
```

---

### for range loop — iterate over numbers

Use `{start..end}` to generate a number range automatically.  
No need to define the list manually.

```bash
for slot in {1..5}; do
    echo "Vitals Check Slot $slot — assigned"
done
```

**Produces:**
```
Vitals Check Slot 1 — assigned
Vitals Check Slot 2 — assigned
Vitals Check Slot 3 — assigned
Vitals Check Slot 4 — assigned
Vitals Check Slot 5 — assigned
```

---

### while loop — loop while condition is true

The `while` loop keeps running as long as a condition remains true.  
The moment the condition becomes false, the loop stops.

```bash
count=1
while [ $count -le 5 ]; do
    echo "Processing record $count"
    ((count++))
done
```

**The most important `while` pattern in data engineering — reading a CSV file:**

```bash
while IFS="," read -r name species weight temp status; do
    echo "Processing: $name"
done < patients.csv
```

`IFS=","` — sets the field separator to comma  
`read -r` — reads one line, splits it into variables  
`< patients.csv` — feeds the file into the loop line by line

This is how real ETL pipelines process CSV data in shell scripts.

---

### until loop — loop until condition becomes true

`until` is the opposite of `while`.  
It keeps running while the condition is **false** and stops when it becomes **true**.

```bash
temp=35
until [ "$temp" -ge 37 ]; do
    echo "Temp ${temp}°C — still hypothermic, applying warming"
    ((temp++))
done
echo "Temp reached ${temp}°C — patient stabilised"
```

**When to use `until` vs `while`:**

| | while | until |
|---|---|---|
| Runs when condition is | TRUE | FALSE |
| Stops when condition is | FALSE | TRUE |
| Best for | Processing while data exists | Waiting for a target to be reached |

---

### break — exit a loop early

`break` stops the loop immediately, even if there are more items left.  
Use it when you have found what you need and there is no reason to keep looping.

```bash
while IFS="," read -r name species weight temp status; do
    echo "Checking $name..."
    if [ "$status" = "emergency" ]; then
        echo "EMERGENCY FOUND: $name — alerting theatre"
        break    # Stop — no need to check the rest
    fi
done < patients.csv
```

**Without `break`:** the loop checks every patient even after finding the emergency.  
**With `break`:** the loop stops the moment the emergency is found. Faster and correct.

---

### continue — skip the current iteration

`continue` skips the rest of the current iteration and jumps back to the top of the loop.  
The loop does not stop — it just moves to the next item.

```bash
while IFS="," read -r name species weight temp status; do

    # Skip large animals — this iteration ends here for cattle and goat
    if [ "$species" = "cattle" ] || [ "$species" = "goat" ]; then
        echo "Skipping $name — routed to large animal dept"
        continue
    fi

    echo "Processing $name in small animal ward"

done < patients.csv
```

**break vs continue:**

| | break | continue |
|---|---|---|
| Effect | Exits the loop entirely | Skips current iteration only |
| Loop continues? | No | Yes |
| Use when | You are done with the loop | You want to skip one item |

---

### Nested loops — a loop inside a loop

A nested loop runs a complete inner loop for every single iteration of the outer loop.  
Use when you need to check every combination of two lists.

```bash
symptoms=("fever" "dehydration" "laboured_breathing")

while IFS="," read -r name species weight temp status; do
    echo "Patient: $name"

    for symptom in "${symptoms[@]}"; do     # Inner loop
        echo "  → Checking for $symptom... logged"
    done

done < patients.csv
```

**What happens:**  
For each patient (outer loop), the script checks all 3 symptoms (inner loop).  
8 patients × 3 symptoms = 24 individual checks — all automated.

---

### Loop counters — tracking progress inside a loop

Declare counter variables before the loop and increment them inside.  
After the loop, the counters give you a full summary automatically.

```bash
total=0
critical=0
urgent=0

while IFS="," read -r name species weight temp status; do
    ((total++))

    if [ "$status" = "emergency" ]; then
        ((critical++))
    elif [ "$status" = "sick" ]; then
        ((urgent++))
    fi

done < patients.csv

echo "Total: $total | Critical: $critical | Urgent: $urgent"
```

**`((variable++))` — increments a number by 1.**  
This is how shell pipelines generate summary reports without any other tools.

---

## Loops Quick Reference

```
# ─────────────────────────────────────────────
# LOOPS QUICK REFERENCE
# ─────────────────────────────────────────────

# FOR LOOP — fixed list
for item in a b c; do
    # code
done

# FOR LOOP — number range
for i in {1..10}; do
    # code
done

# FOR LOOP — files in directory
for file in /path/*.csv; do
    # code
done

# WHILE LOOP — condition
while [ condition ]; do
    # code
done

# WHILE LOOP — read CSV line by line
while IFS="," read -r col1 col2 col3; do
    # code
done < file.csv

# UNTIL LOOP — runs until condition becomes true
until [ condition ]; do
    # code
done

# BREAK — exit loop immediately
break

# CONTINUE — skip current iteration
continue

# COUNTER — increment inside loop
count=0
((count++))

# NESTED LOOPS
for outer in list; do
    for inner in list; do
        # code
    done
done
# ─────────────────────────────────────────────
```

---

## What I Built

A veterinary batch triage system — `batch_triage.sh`

The system processes a full CSV of patients automatically using 8 different loop patterns, demonstrating every loop concept in one coherent script.

### Eight Loop Demonstrations

| # | Loop Type | What It Does in the Script |
|---|---|---|
| 1 | `for` over list | Scans and confirms all clinic departments are ready |
| 2 | `for` over range | Schedules 5 morning vitals check slots |
| 3 | `while` reading CSV | Main batch processor — reads every patient row and assigns priority |
| 4 | `until` loop | Simulates warming protocol — increments temp until safe threshold |
| 5 | `break` | Scans patients and stops the moment the first emergency is found |
| 6 | `continue` | Filters out large animals, processes only small animals |
| 7 | Nested loops | Runs a symptom checklist for every patient automatically |
| 8 | `for` over directory | Verifies every saved record file exists after processing |

### What the Script Produces

```
batch_triage.sh
├── daily_report.txt         ← summary of all patients processed
├── summary.txt              ← total counts: critical, urgent, routine
└── records/
    ├── Simba.txt
    ├── Mimi.txt
    ├── Bora.txt
    └── ...                  ← individual record per patient
```

### Patient CSV Format

```
name,species,weight,temp,status
Simba,dog,32,38.5,routine
Mimi,cat,1.8,40.2,sick
Bora,cattle,350,36.2,emergency
```

Fields: name, species, weight (kg), temperature (°C), status (routine/sick/emergency)

---

## Project Structure

```
day10-linux/
├── batch_triage.sh     # main script — 8 loop demonstrations
├── patients.csv        # test patient data
├── daily_report.txt    # auto-generated after running
├── summary.txt         # auto-generated after running
├── records/            # auto-generated individual patient records
└── README.md           # this file
```

---

## Mistakes I Made & Fixed

| Mistake | What Happened | Fix |
|---|---|---|
| `for i in {1.10}` missing dots | Loop treated `{1.10}` as a string literal | `{1..10}` two dots required |
| Forgot `done` at end of loop | Syntax error — bash expects `done` to close every loop | Every `do` needs a closing `done` |
| `((count++))` outside loop | Counter reset each iteration instead of accumulating | Declare counter **before** the loop, increment **inside** |
| `while read` without `IFS=","` | Fields were not split correctly from CSV | Always set `IFS=","` before `read` for CSV files |
| `break` inside `if` but outside loop | Syntax error — `break` only works inside a loop | Make sure `break` and `continue` are always inside a loop body |
| Used `=` to compare numbers | String comparison instead of numeric | Use `-eq`, `-gt`, `-lt` for numbers; `=` is for strings only |

---

## The Data Engineering Connection

In a real production data pipeline, the most common shell patterns are:

```bash
# Process every file in a directory
for file in /data/incoming/*.csv; do
    process_file "$file"
done

# Read and transform a CSV row by row
while IFS="," read -r id name value date; do
    if [ "$value" -gt 0 ]; then
        echo "$id,$name,$value" >> /data/clean/output.csv
    fi
done < /data/raw/input.csv

# Retry a failed job until it succeeds
until bash run_job.sh; do
    echo "Job failed — retrying in 60 seconds"
    sleep 60
done
```

Every one of these is a loop.

A data engineer who cannot write loops cannot write pipelines.  
A pipeline without loops is not a pipeline — it is a one-time command.

---

## Key Insight from Today

```bash
while IFS="," read -r name species weight temp status; do
    echo "Processing: $name"
done < patients.csv
```

This single pattern — `while IFS read` reading from a file — is the foundation of shell-based ETL.

It does not matter if the file has 8 rows or 8 million rows.  
The loop processes every single one automatically.

That is the point of loops.  
Not just repetition — **scale without extra effort.**

---

## Real World Application — Growing the Clinical Decision Support System

In Day 9 I identified the idea: an intelligent clinical decision support system for Kenyan veterinary clinics.

Today loops make it more powerful:

```bash
# Loop through all clinic records and flag high-risk patients
while IFS="," read -r patient_id temp tick_exposure region; do

    if (( $(echo "$temp > 40.0" | bc -l) )) && [ "$tick_exposure" = "yes" ]; then
        echo "$patient_id — Suspect East Coast Fever — flag for vet review"
        ((ecf_count++))
    fi

done < clinic_records.csv

echo "Total East Coast Fever suspects today: $ecf_count"
```

When this system eventually connects to real clinic data, loops are what will allow it to scan every patient record, flag every anomaly, and generate a daily report — automatically, every morning, without a human clicking anything.

That is not just veterinary triage. That is automated health surveillance.

---

## My Background

Veterinarian transitioning into Data Engineering.  
BSc Animal Health, Production & Processing — JKUAT.  
Currently: ALX Professional Foundations + self-learning Linux.  

---

## Resources

- [GitHub Profile](https://github.com/petergetheiba)
- [Bash Scripting Guide](https://tldp.org/LDP/abs/html/)
