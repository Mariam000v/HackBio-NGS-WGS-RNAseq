#!/usr/bin/env bash
# HackBio read QC and paired-end trimming
set -euo pipefail
: "${RAW_DIR:?}" "${WORK:?}"
[[ $# == 2 && $1 != "$2" ]] || exit 2
OUTDIR="$WORK/qc_report"
mkdir -p "$WORK"
mkdir "$OUTDIR"
mkdir "$OUTDIR"/{raw,trimmed,fastp_reports}
for sample in "$@"; do
    [[ $sample =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || exit 2
    R1="$RAW_DIR/${sample}_1.fastq.gz"
    R2="$RAW_DIR/${sample}_2.fastq.gz"
    [[ -s $R1 && -s $R2 ]] || exit 1
    prefix="$OUTDIR/fastp_reports/$sample"
    fastqc -o "$OUTDIR/raw" "$R1" "$R2"
    fastp -i "$R1" -I "$R2" -w 4 \
        -o "${prefix}_R1.trim.fastq.gz" -O "${prefix}_R2.trim.fastq.gz" \
        -h "${prefix}_fastp.html" -j "${prefix}_fastp.json"
    fastqc -o "$OUTDIR/trimmed" "${prefix}_R1.trim.fastq.gz" "${prefix}_R2.trim.fastq.gz"
done
multiqc "$OUTDIR" -o "$OUTDIR/multiqc_report"
