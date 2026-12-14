#!/usr/bin/env bash
set -euo pipefail
threads=${THREADS:-4}
mkdir work/alignment
for id in SRR33243{164..171}; do
    prefix="work/alignment/${id}_"
    STAR --runThreadN "$threads" --genomeDir work/index \
        --readFilesIn "work/trim/${id}_"{1,2}.trimmed.fastq.gz \
        --readFilesCommand zcat --outFileNamePrefix "$prefix" \
        --outSAMtype BAM SortedByCoordinate > "${prefix}star.log" 2>&1
    samtools quickcheck -v "${prefix}Aligned.sortedByCoord.out.bam"
done
