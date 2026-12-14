#!/usr/bin/env bash
# Repair paired reads, align to GRCh38, sort and index.
set -euo pipefail
: "${REF:?}" "${WORK:?}"
[[ $# == 2 && $1 != "$2" ]] || exit 2
READS_DIR="$WORK/qc_report/fastp_reports"
OUT_DIR="$WORK/alignment_map"
REPAIR_DIR="$WORK/repaired_reads"
for file in "$REF" "$REF".{amb,ann,bwt,pac,sa}; do
    [[ -s $file ]] || { echo "Missing reference file: $file" >&2; exit 1; }
done
mkdir "$OUT_DIR" "$REPAIR_DIR"
for sample in "$@"; do
    [[ $sample =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || exit 2
    R1="$READS_DIR/${sample}_R1.trim.fastq.gz"
    R2="$READS_DIR/${sample}_R2.trim.fastq.gz"
    R1_REP="$REPAIR_DIR/${sample}_R1.repaired.fastq.gz"
    R2_REP="$REPAIR_DIR/${sample}_R2.repaired.fastq.gz"
    repair.sh in1="$R1" in2="$R2" out1="$R1_REP" out2="$R2_REP" \
        outs="$REPAIR_DIR/${sample}_singletons.fastq.gz"
    SORTED_BAM="$OUT_DIR/${sample}_sorted.bam"
    bwa mem -t 4 "$REF" "$R1_REP" "$R2_REP" 2>"$OUT_DIR/$sample.log" |
        samtools sort -T "$OUT_DIR/$sample.tmp" -o "$SORTED_BAM" -
    samtools quickcheck -v "$SORTED_BAM"
    samtools index "$SORTED_BAM"
    samtools flagstat "$SORTED_BAM" > "$OUT_DIR/${sample}_stats.txt"
done
