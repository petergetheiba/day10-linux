#!/bin/bash

# ═══════════════════════════════════════════════════════════════
#  batch_triage.sh
#  Day 10 — Loops in Bash
#  Peter Kamanda | Veterinarian → Data Engineer in Progress
#  📍 Nairobi, Kenya | github.com/petergetheiba
#
#  What this script does:
#  Reads a CSV of patients and uses loops to:
#  → Process every patient automatically (for loop)
#  → Watch temperature stabilise after treatment (while loop)
#  → Warm a hypothermic patient until safe (until loop)
#  → Generate a full daily triage report
# ═══════════════════════════════════════════════════════════════

PATIENTS_FILE="patients.csv"
RECORDS_DIR="records"
REPORT="daily_report.txt"
SEP="────────────────────────────────────────────────"

# ── 0. GUARD: check the input file exists before looping ──────
if [ ! -f "$PATIENTS_FILE" ]; then
    echo "ERROR: $PATIENTS_FILE not found. See README for format."
    exit 1
fi

if [ ! -s "$PATIENTS_FILE" ]; then
    echo "ERROR: $PATIENTS_FILE is empty. Nothing to process."
    exit 1
fi

mkdir -p "$RECORDS_DIR"

{
echo "==================================================="
echo "   DAILY BATCH TRIAGE REPORT"
echo "   Peter Kamanda Veterinary Clinic - Nairobi"
echo "   Date : $(date '+%A %d %B %Y')"
echo "   Time : $(date '+%H:%M:%S')"
echo "==================================================="
echo ""
} > "$REPORT"

echo ""
echo "==================================================="
echo "   BATCH TRIAGE SYSTEM - DAY 10: LOOPS"
echo "==================================================="
echo ""

patient_number=0
critical_count=0
urgent_count=0
routine_count=0
fever_count=0
hypothermia_count=0


# ══════════════════════════════════════════════════════════════
# LOOP 1 - WHILE LOOP (read CSV line by line)
#
# Syntax:
#   while IFS="," read -r col1 col2 ...; do
#       ...
#   done < file.csv
#
# IFS=","  tells bash to split each line on commas
# read -r  reads each comma-separated value into a variable
# done < "$PATIENTS_FILE"  pipes the file into the loop
#
# WHY WHILE HERE:
# We do not know how many patients are in the file.
# while keeps running until the file has no more lines.
# This is the standard shell pattern for CSV processing
# in real data engineering pipelines.
# ══════════════════════════════════════════════════════════════

echo "LOOP 1 - WHILE: Processing patients from CSV"
echo "$SEP"
echo ""

while IFS="," read -r name species weight temp status; do

    [ "$name" = "name" ] && continue   # skip header row
    [ -z "$name" ] && continue         # skip blank lines

    ((patient_number++))

    echo "  Patient #$patient_number - $name"
    echo "  Species : $species | Weight: ${weight}kg | Temp: ${temp}C | Status: $status"

    # Priority assignment using Day 9 conditionals inside a loop
    if [ "$status" = "emergency" ]; then
        priority="CRITICAL"
        action="Theatre immediately"
        ((critical_count++))
    elif [ "$status" = "sick" ]; then
        priority="URGENT"
        action="See within 30 minutes"
        ((urgent_count++))
    else
        priority="ROUTINE"
        action="See within 2 hours"
        ((routine_count++))
    fi

    # Temperature check using bc for decimal comparison
    if (( $(echo "$temp > 39.0" | bc -l) )); then
        temp_flag="FEVER - draw blood sample"
        ((fever_count++))
    elif (( $(echo "$temp < 37.0" | bc -l) )); then
        temp_flag="HYPOTHERMIA - warming protocol"
        ((hypothermia_count++))
    else
        temp_flag="Temperature normal"
    fi

    # Ward routing using case inside the loop
    case $species in
        dog)
            if (( $(echo "$weight > 50" | bc -l) )); then
                ward="Large Dog Ward"
            else
                ward="Small Animal Ward"
            fi ;;
        cat)
            if (( $(echo "$weight < 2" | bc -l) )); then
                ward="Small Animal Ward - Priority Nutrition"
            else
                ward="Small Animal Ward"
            fi ;;
        cattle|goat) ward="Large Animal Department" ;;
        *)           ward="Manual Assessment Required" ;;
    esac

    echo "  Priority : $priority | Ward: $ward"
    echo "  Temp     : $temp_flag"
    echo "  Action   : $action"

    # Save individual record
    {
    echo "Patient  : $name"
    echo "Species  : $species"
    echo "Weight   : ${weight} kg"
    echo "Temp     : ${temp}C"
    echo "Priority : $priority"
    echo "Ward     : $ward"
    echo "Temp Note: $temp_flag"
    echo "Logged   : $(date)"
    } > "$RECORDS_DIR/${name}.txt"

    echo "  Saved to : $RECORDS_DIR/${name}.txt"
    echo ""

    echo "  $patient_number. $name | $species | ${weight}kg | ${temp}C | $priority | $temp_flag" >> "$REPORT"

done < "$PATIENTS_FILE"

echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# LOOP 2 - FOR LOOP (iterate over saved files)
#
# Syntax:
#   for variable in list; do
#       ...
#   done
#
# for file in records/*.txt  bash expands the glob pattern
# into the list of matching files before the loop starts
#
# WHY FOR HERE:
# We already know what to iterate over — the list of files.
# For loops are cleanest when you have a defined set:
# files, array items, words, or a numeric range.
# ══════════════════════════════════════════════════════════════

echo "LOOP 2 - FOR: Listing all saved patient records"
echo "$SEP"
echo ""

file_count=0
for file in "$RECORDS_DIR"/*.txt; do
    [ -f "$file" ] || continue
    ((file_count++))
    echo "  [$file_count] $file"
done

echo ""
echo "  Total records written: $file_count"
echo ""
echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# LOOP 3 - FOR WITH NUMERIC RANGE {start..end}
#
# Syntax:
#   for i in {1..10}; do
#       ...
#   done
#
# Bash expands {1..10} into "1 2 3 4 5 6 7 8 9 10"
# before the loop starts — no counter variable needed.
# printf "%03d" pads the number to 3 digits: 001, 002 ...
#
# WHY RANGE HERE:
# When repeating something a fixed number of times —
# generating IDs, printing numbered lists, running N checks.
# Cleaner than a while loop with a manual counter.
# ══════════════════════════════════════════════════════════════

echo "LOOP 3 - FOR RANGE: Generating batch IDs"
echo "$SEP"
echo ""

for i in {1..5}; do
    printf "  Batch ID: TRG-2026-%03d\n" "$i"
done

echo ""
echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# LOOP 4 - WHILE with counter (temperature monitoring)
#
# Syntax:
#   while [ condition ]; do
#       ...
#       ((counter++))   or   ((counter--))
#   done
#
# ((var++)) is bash arithmetic — increments var by 1
# Integers only: we multiply temp by 10 to avoid decimals
# so 41.2C becomes 412, and 39.0C threshold becomes 390
#
# WHY WHILE HERE:
# We do not know how many monitoring rounds it will take.
# The loop runs as long as temp stays above 39.0C.
# This mirrors real monitoring scripts: keep checking a
# sensor value until it reaches a safe threshold.
# ══════════════════════════════════════════════════════════════

echo "LOOP 4 - WHILE: Monitoring fever patient (Simba)"
echo "$SEP"
echo ""
echo "  Simba arrived with temp 41.2C"
echo "  Monitoring after treatment:"
echo ""

simba_temp=412   # 41.2 x 10 — integer arithmetic only in bash
hour=0

while [ $simba_temp -gt 390 ]; do
    ((hour++))
    echo "  Hour $hour  -> ${simba_temp:0:-1}.${simba_temp: -1}C  still elevated, monitoring"
    ((simba_temp -= 7))
done

echo "  Hour $((hour+1)) -> ${simba_temp:0:-1}.${simba_temp: -1}C  Fever resolved. Patient stable."
echo ""
echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# LOOP 5 - UNTIL LOOP (warm a hypothermic patient)
#
# Syntax:
#   until [ condition ]; do
#       ...
#   done
#
# until is the OPPOSITE of while:
#   while runs as long as condition is TRUE
#   until runs as long as condition is FALSE
#   until stops when the condition becomes TRUE
#
# WHY UNTIL HERE:
# "Keep warming UNTIL temp reaches 37C" reads naturally
# as an until loop. Use until when the goal is reaching
# a target state. Real pipeline use: retry logic —
#   until [ $exit_code -eq 0 ] — keep retrying until success.
# ══════════════════════════════════════════════════════════════

echo "LOOP 5 - UNTIL: Warming hypothermic patient (Mimi)"
echo "$SEP"
echo ""
echo "  Mimi (cat) arrived at 35.8C — hypothermia protocol:"
echo ""

mimi_temp=358   # 35.8 x 10
round=0

until [ $mimi_temp -ge 370 ]; do
    ((round++))
    echo "  Round $round -> ${mimi_temp:0:-1}.${mimi_temp: -1}C  warming blanket applied"
    ((mimi_temp += 4))
done

echo "  Round $((round+1)) -> ${mimi_temp:0:-1}.${mimi_temp: -1}C  Normothermic. Remove blanket."
echo ""
echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# LOOP 6 - FOR with break and continue
#
# break    — exit the loop immediately, skip remaining items
# continue — skip THIS iteration, jump to the next item
#
# WHY THIS MATTERS:
# In real pipelines you need fine control:
# break   = stop if a fatal error is found
# continue = skip bad rows without crashing the whole process
#
# Example real use:
#   continue  skip a corrupted CSV row
#   break     stop if file size exceeds limit
# ══════════════════════════════════════════════════════════════

echo "LOOP 6 - FOR with break and continue"
echo "$SEP"
echo ""
echo "  Scanning species list:"
echo "  Rule 1: skip unknown species (continue)"
echo "  Rule 2: stop when cattle is found — large animal team takes over (break)"
echo ""

species_list=("dog" "cat" "unknown" "goat" "cattle" "dog" "cat")

for species in "${species_list[@]}"; do

    if [ "$species" = "unknown" ]; then
        echo "  WARNING: unknown species — flagged for manual review (continue)"
        continue
    fi

    if [ "$species" = "cattle" ]; then
        echo "  CATTLE detected — handover to large animal team (break)"
        break
    fi

    echo "  Processing: $species"
done

echo ""
echo "$SEP"
echo ""


# ══════════════════════════════════════════════════════════════
# FINAL SUMMARY
# ══════════════════════════════════════════════════════════════

{
echo ""
echo "==================================================="
echo "SUMMARY"
echo "==================================================="
echo "Total patients : $patient_number"
echo "Critical       : $critical_count"
echo "Urgent         : $urgent_count"
echo "Routine        : $routine_count"
echo "Fever cases    : $fever_count"
echo "Hypothermia    : $hypothermia_count"
echo "Generated      : $(date)"
} >> "$REPORT"

echo "==================================================="
echo "   DAILY SUMMARY"
echo "==================================================="
echo ""
echo "  Total patients processed : $patient_number"
echo "  Critical                 : $critical_count"
echo "  Urgent                   : $urgent_count"
echo "  Routine                  : $routine_count"
echo ""
echo "  Fever cases              : $fever_count"
echo "  Hypothermia cases        : $hypothermia_count"
echo ""
echo "  Records folder           : $RECORDS_DIR/"
echo "  Full report              : $REPORT"
echo ""
echo "==================================================="
echo "   Batch complete - $(date '+%H:%M:%S')"
echo "==================================================="
echo ""
