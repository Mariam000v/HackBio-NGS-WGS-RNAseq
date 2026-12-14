# Germline whole-genome sequencing (WGS)

**HackBio NGS training · 2025**

Paired-end WGS reads from two samples were aligned to GRCh38. To practice germline SNP and indel calling, the analysis was restricted to the **CFTR** region during variant calling. The exercise ended with an unfiltered joint VCF.

## Typical germline workflow

| Stage | Main steps |
| --- | --- |
| Read quality control | Assess base quality and adapter content. Trim adapters and filter low-quality reads as needed. |
| Alignment | Map paired reads to the reference genome, sort and index BAM files, and check mapping quality and coverage. |
| BAM preparation | Verify read groups, mark duplicates and recalibrate base quality scores using known variant sites. |
| Variant calling | Generate a gVCF for each sample with HaplotypeCaller, then jointly genotype the samples. |
| Variant filtering | Assess site and genotype quality before downstream analysis. This step falls outside the exercise. |

## Training scripts, in order

1. [Read QC and trimming](scripts/fastp_multiqc_qc.sh) — FastQC, fastp and MultiQC.
2. [Read pairing and alignment](scripts/bwa_samtools_align.sh) — BBTools, BWA-MEM and SAMtools.
3. [BAM preparation and germline calling](scripts/call_cftr.sh) — GATK and SAMtools, ending with `GenotypeGVCFs`.

<details>
<summary>Running the revised scripts</summary>

Run from this folder with two sample IDs and a fresh output directory. Input pairs must follow the pattern `ID_1.fastq.gz` and `ID_2.fastq.gz`. The GRCh38 reference requires BWA indexes, a FASTA index and a sequence dictionary. Known-site VCFs must be indexed and use matching contig names.

```bash
set -euo pipefail
export RAW_DIR=/path/to/reads WORK=/path/to/new_run
export REF=/path/to/GRCh38.fa
export SNP_SITES=/path/to/dbsnp.vcf.gz
export INDEL_SITES=/path/to/known_indels.vcf.gz
bash scripts/fastp_multiqc_qc.sh sample1 sample2
bash scripts/bwa_samtools_align.sh sample1 sample2
bash scripts/call_cftr.sh sample1 sample2
```

Output: `$WORK/vcf/joint.vcf.gz`. The revised scripts have not been rerun on the original reads.

</details>

[Reference: GATK germline short variant discovery](https://gatk.broadinstitute.org/hc/en-us/articles/360035535932-Germline-short-variant-discovery-SNPs-Indels)
