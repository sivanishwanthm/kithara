#!/bin/bash

# This script checks for broken links in the repository and outputs them to both a CSV and a Markdown file.
# It requires the linkchecker tool to be installed.
# You can install it with: pip install linkchecker

TEMP_CSV="linkchecker_report.csv"
OUTPUT_CSV="broken_links.csv"
OUTPUT_MD="brokenlinks.md"

# Run linkchecker, capturing output directly to our temporary CSV file.
linkchecker . --check-extern --ignore-url="\.git|node_modules" --file-output=csv/"$TEMP_CSV" -o none

# --- CSV Report Generation ---
echo "Broken URL;File;Result;Error Type" > "$OUTPUT_CSV"
# Check if the temp file was created and is not empty before processing
if [ -s "$TEMP_CSV" ]; then
    grep -vE "^#|^urlname" "$TEMP_CSV" | \
        awk -F';' '{print $1 ";" $2 ";" $4 ";" $5}' >> "$OUTPUT_CSV"
fi

# --- Markdown Report Generation ---
echo "# Broken Link Report" > "$OUTPUT_MD"
echo "" >> "$OUTPUT_MD"

# Check if there are any actual data rows in the temp CSV
if [ -s "$TEMP_CSV" ] && [ $(grep -vE "^#|^urlname" "$TEMP_CSV" | wc -l) -gt 0 ]; then
    # Filter, sort, and format for Markdown
    grep -vE "^#|^urlname" "$TEMP_CSV" | sort -t ';' -k 2,2 | \
    awk -F';' '
        {
            parent_file = $2
            broken_url = $1
            error_message = $5

            if (parent_file != last_parent_file) {
                print "## File: " parent_file
                last_parent_file = parent_file
            }
            print "- Broken URL/Path: " broken_url
            print "  Error Type: " error_message
            print ""
        }
    ' >> "$OUTPUT_MD"
else
    echo "No broken links were found." >> "$OUTPUT_MD"
fi

# Clean up the temporary file
rm -f "$TEMP_CSV"
