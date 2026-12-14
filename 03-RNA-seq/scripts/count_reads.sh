#!/usr/bin/env bash
set -euo pipefail
threads=${THREADS:-4}
: "${GTF:?}" "${STRAND:?Confirm library strandedness}"
[[ $STRAND =~ ^[012]$ && ! -e work/gene_counts.txt ]] || exit 2
bams=(work/alignment/SRR33243{164..171}_Aligned.sortedByCoord.out.bam)
samtools quickcheck -v "${bams[@]}"
featureCounts -T "$threads" -p --countReadPairs -s "$STRAND" -t exon -g gene_id \
    -a "$GTF" -o work/gene_counts.txt "${bams[@]}"
