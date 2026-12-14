# Running the RNA-seq analysis

Run from the RNA-seq project directory using Bash. The scripts use the eight paired run accessions in the training metadata. Provide a local GRCh38 FASTA and matching GENCODE v38 GTF. Confirm library strandedness and set STRAND to 0 (unstranded), 1 (forward) or 2 (reverse). Set OVERHANG to read length minus one for STAR.

```bash
set -euo pipefail
export FASTA=/path/to/GRCh38.fa GTF=/path/to/gencode.v38.annotation.gtf
# Set STRAND and OVERHANG for your libraries before running.
bash scripts/download_data_SRA.sh
bash scripts/trimmer.sh
bash scripts/get_ref.sh
bash scripts/align_trimmed_reads.sh
bash scripts/count_reads.sh
Rscript scripts/differential_expression.R work/gene_counts.txt
```

The revised workflow uses curl, gzip, FastQC, fastp, MultiQC, STAR, SAMtools and featureCounts (Subread 2.0.2 or later with --countReadPairs). Set THREADS to change the default of four. Use a fresh work directory. The scripts stop if a stage directory already exists.

The R step can also be run separately with a raw featureCounts table, readxl, DESeq2, pheatmap and biomaRt. The original raw table is unavailable. Normalized values cannot be substituted. Annotation requires a network connection. Revised outputs are written under work, separately from archived results.
