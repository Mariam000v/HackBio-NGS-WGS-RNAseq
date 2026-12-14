# Whole-genome sequencing and CFTR

I used whole-genome sequencing reads to practice calling variants in the CFTR region. I aligned the reads to GRCh38 with BWA-MEM, called variants with GATK and explored Ensembl VEP annotations in R.

One thing I learned was how easy it is to count the same variant more than once. A single allele can appear in several rows because VEP reports its effect on different transcripts.

[Workflow](workflow.md) · [Read QC](scripts/qc.sh) · [Alignment](scripts/bwa_samtools_align.sh)

## Small examples

I added two Python examples when reviewing the project. Both use synthetic data. Run them from this folder with Python 3.

```bash
python3 scripts/compare_gt.py example.vcf A B
python3 scripts/summarize_vep.py example.tsv DEMO
```

The [first](scripts/compare_gt.py) compares alternate alleles and keeps missing genotypes separate. The [second](scripts/summarize_vep.py) shows how three annotation rows can describe two location–allele pairs.
