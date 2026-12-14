#!/usr/bin/env bash
# Run with an existing Conda installation.
set -euo pipefail
conda create --name funtools --override-channels -c conda-forge -c bioconda \
    figlet bwa blast samtools bedtools spades bcftools fastp multiqc
conda run -n funtools figlet "Mariam"
