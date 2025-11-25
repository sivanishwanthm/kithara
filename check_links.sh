#!/bin/bash

# This script checks for broken links in the repository.
# It requires the linkchecker tool to be installed.
# You can install it with: pip install linkchecker

TEMP_CSV="linkchecker_report.csv"
OUTPUT_MD="brokenlinks.md"

# Run linkchecker, capturing output to a temporary CSV file.
# By default, linkchecker only logs errors and warnings, so the CSV will only contain broken links.
linkchecker . --check-extern --ignore-url="\.git|node_modules" --file-output=csv -o none

# The default output filename is linkchecker-out.csv. Let's rename it.
if [ -f "linkchecker-out.csv" ]; then
    mv linkchecker-out.csv "$TEMP_CSV"
fi

echo "# Broken Link Report" > "$OUTPUT_MD"
echo "" >> "$OUTPUT_MD"

if [ -s "$TEMP_CSV" ]; then
    # Filter out comments and the header row, then sort the CSV by parent file (column 2) to group the output
    grep -vE "^#|^urlname" "$TEMP_CSV" | sort -t ';' -k 2,2 | \
    awk -F';' '
        {
            # Get the file path where the link was found
            parent_file = $2
            # Get the broken URL
            broken_url = $1
            # Get the error message
            error_message = $5

            # If the parent file is different from the previous one, print a new header
            if (parent_file != last_parent_file) {
                print "## File: " parent_file
                last_parent_file = parent_file
            }

            # Print the details for the broken link
            print "- Broken URL/Path: " broken_url
            print "  Error Type: " error_message
            print ""
        }
    ' >> "$OUTPUT_MD"

    # If awk produced no output, then there were no broken links
    if [ $(wc -l < "$OUTPUT_MD") -eq 2 ]; then
        echo "No broken links were found." >> "$OUTPUT_MD"
    fi

    # Clean up the temporary file
    rm "$TEMP_CSV"
else
    echo "No broken links were found." >> "$OUTPUT_MD"
    # If the temp file was created but is empty, remove it
    if [ -f "$TEMP_CSV" ]; then
        rm "$TEMP_CSV"
    fi
fi
