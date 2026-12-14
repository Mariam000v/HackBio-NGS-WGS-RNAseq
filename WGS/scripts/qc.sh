#!/usr/bin/env bash
set -euo pipefail
[[ $# == 4 ]] || { echo "Usage: qc.sh ID R1 R2 output_dir" >&2; exit 2; }
id=$1; out=$4
[[ $id =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ && -s $2 && -s $3 && ! $2 -ef $3 ]] || exit 2
for tool in fastqc fastp multiqc; do command -v "$tool" >/dev/null; done
mkdir -p "$(dirname "$out")"
mkdir "$out"
mkdir "$out/raw" "$out/trimmed"
fastqc -o "$out/raw" "$2" "$3"
r1="$out/${id}_R1.trim.fastq.gz"
r2="$out/${id}_R2.trim.fastq.gz"
fastp -i "$2" -I "$3" -o "$r1" -O "$r2" -h "$out/$id.html" -j "$out/$id.json"
fastqc -o "$out/trimmed" "$r1" "$r2"
multiqc "$out" -o "$out/multiqc"
