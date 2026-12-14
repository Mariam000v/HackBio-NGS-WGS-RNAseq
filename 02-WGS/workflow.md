# CFTR analysis workflow

[Project overview](README.md)

## Internship methods

| Stage | Procedure |
| --- | --- |
| [Quality control](scripts/fastp_multiqc_qc.sh) | Paired reads were assessed with FastQC, trimmed with fastp and summarized with MultiQC. |
| [Alignment](scripts/bwa_samtools_align.sh) | Read pairs were synchronized with BBTools and aligned to GRCh38 with BWA-MEM. BAM files were sorted and indexed with SAMtools. |
| [Variant calling](scripts/call_cftr.sh) | Read groups were assigned, duplicates marked and base quality scores recalibrated. GATK HaplotypeCaller was run in GVCF mode over chr7:117480025–117668665. The GVCFs were combined and jointly genotyped. |
| [Annotation](scripts/review_cftr.R) | VEP annotations were filtered for CFTR in R. |

## Subsequent review

The [genotype comparison](scripts/compare_gt.py) evaluates alternate alleles within each joint VCF record. Missing genotypes are reported separately. Optional depth (DP) and genotype quality (GQ) thresholds apply to both samples. These checks evaluate sensitivity to filtering and do not determine clinical significance.

VEP transcript rows are grouped by location and allele. Mixed classification labels are retained for review. Missing protein annotations and phenotype flags cannot establish the absence of a disease association.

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
# Illustrative sensitivity check only
python3 scripts/compare_gt.py "$WORK/vcf/joint.vcf.gz" "$first" "$second" --min-dp 10 --min-gq 20
```

For annotation, use a local Ensembl VEP tabular export with gene symbols, transcript IDs and clinical significance fields. Request HGVS annotations if protein names are needed. The R script requires dplyr.

```bash
Rscript scripts/review_cftr.R "$WORK/vep.tsv" "$WORK/annotation"
```

The default comparison counts all records without applying site-level filters. Review depth, allele support and genotype quality before interpreting a difference. A missing call remains unknown. Confirm coverage with the BAMs or gVCFs for sites absent from the joint VCF.

The original study used separate SAM and BAM files. The revision streams alignment into sorting and combines the sample-specific repair commands. The revised pipeline has not been rerun from raw reads.
