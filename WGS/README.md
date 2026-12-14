# Whole-genome sequencing | From reads to variant annotations

[Internship overview](../README.md) · [Workflow](workflow.md) · [Annotation summary script](scripts/summarize_vep.py)

I used Bash to process paired-end reads and R to explore variant annotations. This project covers the steps from raw sequencing data to a table of predicted consequences.

| Stage | Tools | Output |
| --- | --- | --- |
| Read quality and trimming | FastQC, fastp, MultiQC | Quality reports and paired reads |
| Alignment to GRCh38 | BWA-MEM, SAMtools | Sorted and indexed BAM files |
| Variant calling | GATK | Per-sample GVCFs and a joint VCF |
| Annotation | Ensembl VEP, R | Transcript-level consequences |

## Reading an annotation table

A single allele can affect several transcripts. For example, if one allele has three transcript annotations, counting rows gives three even though the table describes one allele at that location. A separate question is whether any sample carries it, which requires genotype data.

The Python example below complements the original R exercise. It counts records and distinct location–allele pairs for a user-selected gene. This grouping is a descriptive check for a single export. It does not normalize variants or classify clinical significance.

## Try the example

Run this from the WGS directory with Python 3. The example uses synthetic records and requires no external packages.

```bash
python3 scripts/summarize_vep.py example.tsv DEMO
```

Expected output for the synthetic example:

```text
Gene: DEMO
Annotation rows: 3
Location-allele pairs: 2
```

To analyze a local tab-separated export, replace the example filename and gene symbol. The script expects columns named `SYMBOL`, `Location` and `Allele`.
