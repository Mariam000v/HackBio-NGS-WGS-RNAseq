# WGS workflow

[Project overview](README.md)

1. **Read quality.** Inspect paired reads with FastQC, trim with fastp and summarize reports with MultiQC. Confirm which reports are present before interpreting the summary.
2. **Alignment.** Align paired reads to GRCh38 with BWA-MEM. Sort, check and index the BAM using SAMtools. The revised script streams reads directly into sorting to reduce disk use.
3. **BAM preparation.** Check read groups, mark duplicates and recalibrate base quality scores with GATK. Compare alignment counts and review recalibration metrics separately.
4. **Variant calling.** Use HaplotypeCaller in GVCF mode over the selected interval, then CombineGVCFs and GenotypeGVCFs. The calls cover the selected interval only.
5. **Review.** Check genotype, depth, allele balance, quality and filtering before interpreting a call. Compare called alternate alleles in the joint VCF. Review VEP consequences by transcript and allele.

## Reuse the revised scripts

Run from this directory with a fresh output path per sample. The examples assume one paired library per sample, matching read names and a BWA-indexed reference. Use a unique sample ID for each run.

```bash
bash scripts/qc.sh sample1 R1.fastq.gz R2.fastq.gz work/qc
bash scripts/bwa_samtools_align.sh sample1 ref.fa work/qc work/aligned
python3 scripts/compare_gt.py joint.vcf.gz A B
```

The Bash scripts cover preprocessing and alignment. GATK and VEP steps are documented here as methods. The Python check expects two sample names from one joint VCF and reports record counts, without filtering on quality.
