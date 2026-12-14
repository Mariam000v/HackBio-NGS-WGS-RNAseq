# Whole-genome sequencing and variant analysis

[Workflow](workflow.md) · [Read QC](scripts/qc.sh) · [Alignment](scripts/bwa_samtools_align.sh) · [Genotype comparison](scripts/compare_gt.py)

I used paired-end WGS reads to practice alignment to GRCh38, interval-specific variant calling and consequence annotation. I used Bash for read processing and R to explore Ensembl VEP output. The Python examples below were added during review.

## Two checks before interpreting results

- **Compare alleles within genotypes.** Two samples can have records at the same position even when one is reference or uncalled. The comparison script counts shared alternate alleles at the same record and lists incomplete comparisons separately.
- **Separate variants from transcript annotations.** One allele can affect multiple transcripts. Grouping by location and allele within an export helps reveal repeated annotations. Clinical labels require separate review.

## Try the synthetic examples

Run from this folder with Python 3. No additional packages are required.

```bash
python3 scripts/compare_gt.py example.vcf A B
python3 scripts/summarize_vep.py example.tsv DEMO
```

The example VCF includes one shared alternate allele, one incomplete comparison, one alternate call in A only and a multiallelic site where the samples carry different alleles. The example annotation table contains three rows for two location–allele pairs. Both examples are synthetic.

The comparison describes genotype calls only. It does not evaluate read support, establish inheritance or classify clinical significance.
