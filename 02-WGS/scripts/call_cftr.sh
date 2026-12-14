#!/usr/bin/env bash
# GATK commands adapted from the original internship workflow.
set -euo pipefail
: "${WORK:?}" "${REF:?}" "${SNP_SITES:?}" "${INDEL_SITES:?}"
[[ $# == 2 && $1 != "$2" ]] || exit 2
out="$WORK/vcf"
mkdir "$out"
inputs=()
for sample in "$@"; do
    [[ $sample =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || exit 2
    p="$out/$sample"
    gatk AddOrReplaceReadGroups -I "$WORK/alignment_map/${sample}_sorted.bam" \
        -O "$p.rg.bam" -RGID "$sample" -RGLB "$sample" -RGPL ILLUMINA -RGPU "$sample" -RGSM "$sample"
    gatk MarkDuplicates -I "$p.rg.bam" -O "$p.marked.bam" -M "$p.metrics.txt"
    samtools index "$p.marked.bam"
    gatk BaseRecalibrator -R "$REF" -I "$p.marked.bam" \
        --known-sites "$SNP_SITES" --known-sites "$INDEL_SITES" -O "$p.table"
    gatk ApplyBQSR -R "$REF" -I "$p.marked.bam" --bqsr-recal-file "$p.table" \
        --create-output-bam-index false -O "$p.recal.bam"
    samtools index "$p.recal.bam"
    gatk HaplotypeCaller -R "$REF" -I "$p.recal.bam" -L chr7:117480025-117668665 \
        -ERC GVCF -O "$p.g.vcf.gz"
    inputs+=(-V "$p.g.vcf.gz")
done
gatk CombineGVCFs -R "$REF" "${inputs[@]}" -O "$out/combined.g.vcf.gz"
gatk GenotypeGVCFs -R "$REF" -V "$out/combined.g.vcf.gz" -O "$out/joint.vcf.gz"
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT[\t%SAMPLE=%GT:%DP:%GQ:%AD]\n' \
    "$out/joint.vcf.gz" > "$out/genotypes.tsv"
