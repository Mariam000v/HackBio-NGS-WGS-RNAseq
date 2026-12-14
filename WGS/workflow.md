# Whole-genome sequencing workflow

[Project overview](README.md)

## 1. Assess read quality

I reviewed raw reads with FastQC, used fastp for paired-end preprocessing and summarized quality reports with MultiQC. The first checks cover read quality, adapter content and pairing.

## 2. Align reads

I used BWA-MEM to align reads to GRCh38 and SAMtools to sort and index alignments. Coordinate sorting and read-group information prepare the files for downstream processing.

## 3. Prepare and call variants

I added read groups, marked duplicates and used GATK BaseRecalibrator and ApplyBQSR with known variant sites. I ran HaplotypeCaller in GVCF mode for a selected interval, combined GVCFs and performed joint genotyping with GenotypeGVCFs.

The input reads came from whole-genome sequencing. The interval restriction limits which sites the resulting call set covers.

## 4. Interpret the export

I used Ensembl VEP to annotate the VCF and R to filter the output. The [additional Python example](scripts/summarize_vep.py) illustrates how to check the unit of analysis before reporting counts.

- Use transcript records to describe predicted consequences.
- Check location and allele together when summarizing repeated records within one export.
- Review classification labels in context. A substring search can also match a label describing conflicting interpretations.

The example runs independently. Reproducing upstream processing requires reads, the matching reference and known-site resources.
