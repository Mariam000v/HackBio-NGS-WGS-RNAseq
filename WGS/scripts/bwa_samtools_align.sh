#!/usr/bin/env bash
set -euo pipefail
[[ $# == 4 ]] || { echo "Usage: bwa_samtools_align.sh ID reference.fa reads_dir output_dir" >&2; exit 2; }
id=$1; ref=$2; out=$4
[[ $id =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || exit 2
r1="$3/${id}_R1.trim.fastq.gz"
r2="$3/${id}_R2.trim.fastq.gz"
for file in "$ref" "$ref".{amb,ann,bwt,pac,sa} "$r1" "$r2"; do
    [[ -s $file ]] || { echo "Missing or empty: $file" >&2; exit 1; }
done
for tool in bwa samtools; do command -v "$tool" >/dev/null; done
mkdir -p "$(dirname "$out")"
mkdir "$out"
bam="$out/${id}_sorted.bam"
rg="@RG\\tID:$id\\tSM:$id\\tPL:ILLUMINA\\tLB:$id"
bwa mem -t 4 -R "$rg" "$ref" "$r1" "$r2" 2>"$out/bwa.log" |
    samtools sort -T "$out/sort" -o "$bam" -
samtools quickcheck -v "$bam"
samtools index "$bam"
samtools flagstat "$bam" > "$out/flagstat.txt"
