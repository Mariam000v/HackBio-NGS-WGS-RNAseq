# WGS workflow

1. **Read quality.** I checked paired reads with FastQC, trimmed them with fastp and reviewed the MultiQC report.
2. **Alignment.** I used BWA-MEM to align reads to GRCh38 and SAMtools to sort and index the BAM files.
3. **Variant calling.** I checked read groups, marked duplicates and recalibrated base quality scores. I ran GATK HaplotypeCaller on the CFTR interval, combined the GVCFs and jointly genotyped the samples.
4. **Annotation.** I used Ensembl VEP and R to review the predicted effects across transcripts.

## Using the revised scripts

Run from this folder with paired FASTQs, a BWA-indexed reference and fresh output directories. These scripts cover QC and alignment.

```bash
bash scripts/qc.sh sample1 R1.fastq.gz R2.fastq.gz work/qc
bash scripts/bwa_samtools_align.sh sample1 ref.fa work/qc work/aligned
```

[Back to WGS](README.md)
