# CFTR workflow

[Project overview](README.md)

| Step | What I did |
| --- | --- |
| [Read QC](scripts/fastp_multiqc_qc.sh) | Inspected reads with FastQC, trimmed paired reads with fastp and summarized reports with MultiQC. |
| [Alignment](scripts/bwa_samtools_align.sh) | Used BBTools to synchronize pairs, aligned them with BWA-MEM and sorted and indexed BAM files with SAMtools. |
| [Variant calling](scripts/call_cftr.sh) | Added read groups, marked duplicates, recalibrated base qualities and ran GATK HaplotypeCaller on the CFTR interval. I combined the GVCFs and jointly genotyped the samples. |
| [Annotation](scripts/review_cftr.R) | Annotated the joint VCF in Ensembl VEP and reviewed CFTR transcript consequences in R. |
| [Genotype review](scripts/compare_gt.py) | Replaced the original site intersection with a comparison of called alternate alleles within each joint record. |

## Running the revised code

Run from this folder in Bash. Set the paths and two sample IDs below to match your local files. Use a new work directory. The scripts assume one paired library per sample, a GRCh38 reference with BWA indexes, FASTA index and sequence dictionary, and indexed known-site VCFs on the same assembly.

```bash
set -euo pipefail
export RAW_DIR=/path/to/reads
export WORK=/path/to/new_run
export REF=/path/to/GRCh38.fa
export SNP_SITES=/path/to/dbsnp.vcf.gz
export INDEL_SITES=/path/to/known_indels.vcf.gz
first=sample1
second=sample2

# Input filenames follow the pattern ID_1.fastq.gz and ID_2.fastq.gz.
bash scripts/fastp_multiqc_qc.sh "$first" "$second"
bash scripts/bwa_samtools_align.sh "$first" "$second"
bash scripts/call_cftr.sh "$first" "$second"
python3 scripts/compare_gt.py "$WORK/vcf/joint.vcf.gz" "$first" "$second"
```

For annotation, use a local Ensembl VEP tabular export with gene symbols, transcript IDs and clinical significance fields. Request HGVS annotations if protein names are needed. The R script requires dplyr.

```bash
Rscript scripts/review_cftr.R "$WORK/vep.tsv" "$WORK/annotation"
```

The comparison counts records before quality filtering. Review depth, allele support and genotype quality before interpreting a difference. A missing call remains unknown. Confirm coverage with the BAMs or gVCFs for sites absent from the joint VCF.

The original study used separate SAM and BAM files. The revision streams alignment into sorting and combines the sample-specific repair commands. The revised pipeline has not been rerun from raw reads.
