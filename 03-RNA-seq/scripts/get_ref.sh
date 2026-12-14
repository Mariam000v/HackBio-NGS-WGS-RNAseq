#!/usr/bin/env bash
set -euo pipefail
threads=${THREADS:-4}
: "${FASTA:?}" "${GTF:?}" "${OVERHANG:?Set read length minus one}"
mkdir -p work
mkdir work/index
STAR --runMode genomeGenerate --runThreadN "$threads" --genomeDir work/index \
    --genomeFastaFiles "$FASTA" --sjdbGTFfile "$GTF" --sjdbOverhang "$OVERHANG" \
    --outFileNamePrefix work/index/
