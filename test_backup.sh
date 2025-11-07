#!/bin/bash

# ============================================================

# Automated Backup System - Test Script

# Author: Naveen Kumar

# Purpose: Automatically test backup.sh and score performance

# ============================================================

BACKUP_SCRIPT="./backup.sh"
TEST_DIR="testdata"
RESTORE_DIR="restored"
CONFIG_FILE="./backup.config"
LOG_FILE="./backup.log"
SCORE=0
TOTAL=100

# Helper function for clean, readable output

print_result() {
local message=$1
local result=$2
if [ "$result" -eq 0 ]; then
echo "[PASS] $message"
SCORE=$((SCORE + 10))
else
echo "[FAIL] $message"
fi
}

# Reset environment

cleanup() {
rm -rf "$TEST_DIR" "$RESTORE_DIR" backups email.txt "$LOG_FILE" 2>/dev/null || true
mkdir -p "$TEST_DIR" backups
echo "Reset done. Starting tests..."
}

# Setup test data

setup_test_data() {
mkdir -p "$TEST_DIR"/project/{src,.git,node_modules}
echo "file1" > "$TEST_DIR/project/src/code.txt"
echo "internal" > "$TEST_DIR/project/.git/config"
echo "lib" > "$TEST_DIR/project/node_modules/lib.txt"
}

# --------------- TEST 1: Script existence ---------------

test_script_exists() {
[ -f "$BACKUP_SCRIPT" ] && [ -x "$BACKUP_SCRIPT" ]
}

# --------------- TEST 2: Create backup ---------------

test_backup_creation() {
bash "$BACKUP_SCRIPT" "$TEST_DIR/project" >/dev/null 2>&1
ls backups/backup-*.tar.gz >/dev/null 2>&1
}

# --------------- TEST 3: Checksum creation ---------------

test_checksum_creation() {
ls backups/*.sha256 >/dev/null 2>&1
}

# --------------- TEST 4: Verification (integrity) ---------------

test_verification() {
grep -q "Backup verification successful" "$LOG_FILE"
}

# --------------- TEST 5: Logging ---------------

test_logging() {
grep -q "Backup created" "$LOG_FILE"
}

# --------------- TEST 6: Exclusions (.git, node_modules) ---------------

test_exclusions() {
local archive
archive=$(ls backups/backup-*.tar.gz | head -1)
tar -tzf "$archive" | grep -q "node_modules" && return 1
tar -tzf "$archive" | grep -q ".git" && return 1
return 0
}

# --------------- TEST 7: Dry run ---------------

test_dry_run() {
bash "$BACKUP_SCRIPT" --dry-run "$TEST_DIR/project" | grep -q "Would create backup"
}

# --------------- TEST 8: Restore backup ---------------

test_restore() {
local archive
archive=$(ls backups/backup-*.tar.gz | head -1)
bash "$BACKUP_SCRIPT" --restore "$(basename "$archive")" --to "$RESTORE_DIR" >/dev/null 2>&1
[ -f "$RESTORE_DIR/project/src/code.txt" ]
}

# --------------- TEST 9: Error handling ---------------

test_error_handling() {
bash "$BACKUP_SCRIPT" /nonexistent/folder 2>&1 | grep -q "Error"
}

# --------------- TEST 10: Rotation policy ---------------

test_rotation() {
for i in {1..9}; do
sed -i "s/^FORCE_NOW=.*/FORCE_NOW="$(date -d "-$i days" '+%Y-%m-%d %H:%M')"/g" "$CONFIG_FILE"
bash "$BACKUP_SCRIPT" "$TEST_DIR/project" >/dev/null 2>&1
done
sed -i 's/^FORCE_NOW=.*/FORCE_NOW=""/g' "$CONFIG_FILE"
local count
count=$(ls backups/*.tar.gz | wc -l)
[ "$count" -le 7 ]
}

# ------------------- RUN TESTS ---------------------------

cleanup
setup_test_data

echo "--------------------------------------------"
echo "Running Automated Tests for backup.sh"
echo "--------------------------------------------"

print_result "Script exists and is executable" $(test_script_exists; echo $?)
print_result "Backup created successfully" $(test_backup_creation; echo $?)
print_result "Checksum file generated" $(test_checksum_creation; echo $?)
print_result "Backup verification successful" $(test_verification; echo $?)
print_result "Logs written correctly" $(test_logging; echo $?)
print_result "Excluded folders are skipped" $(test_exclusions; echo $?)
print_result "Dry-run mode works correctly" $(test_dry_run; echo $?)
print_result "Restore functionality works" $(test_restore; echo $?)
print_result "Error handling works correctly" $(test_error_handling; echo $?)
print_result "Rotation policy works correctly" $(test_rotation; echo $?)

# Final score calculation

echo "--------------------------------------------"
echo "TOTAL SCORE: $SCORE / $TOTAL"
echo "--------------------------------------------"

if [ "$SCORE" -eq "$TOTAL" ]; then
echo "Excellent! All features working perfectly."
elif [ "$SCORE" -ge 80 ]; then
echo "Good job! Minor fixes may be needed."
else
echo "Some tests failed. Check the log and fix issues."
fi
