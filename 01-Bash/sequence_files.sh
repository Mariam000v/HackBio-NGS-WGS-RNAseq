#!/usr/bin/env bash
# Introductory file handling and pattern matching exercise.
set -euo pipefail
mkdir mariam biocomputing
cd biocomputing
base=https://raw.githubusercontent.com/josoga2/dataset-repos/main
wget "$base/wildtype.fna" "$base/wildtype.gbk"
mv wildtype.fna ../mariam/
cd ..
# The pattern rule belongs to this exercise only.
sequence=$(awk '!/^>/ {printf "%s", tolower($0)}' mariam/wildtype.fna)
if [[ $sequence == *tatata* ]]; then
    echo "Mutant file"
elif [[ $sequence == *tata* ]]; then
    echo "Wild type file"
else
    echo "Neither pattern found"
fi | tee mariam/results.txt
gbk=biocomputing/wildtype.gbk
wc -l "$gbk"
awk '$1=="LOCUS" {print "Length:", $3, $4} $1=="SOURCE" {print}' "$gbk"
grep '/gene=' "$gbk" || echo "No gene qualifiers found"
ls mariam/ biocomputing/
