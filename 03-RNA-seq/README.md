# RNA-seq analysis of bipolar II disorder

**How did gene expression in iPSC-derived microglia differ between bipolar II disorder and control groups?**

Eight RNA-seq libraries were analyzed during the HackBio internship. The supplied metadata assigned three libraries to sporadic bipolar II disorder (SBD), one to familial bipolar II disorder (FBD) and two to each control group (SHC and FHC).

[Study record](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1253883) · [Sample metadata](data/metadata.xlsx) · [MultiQC report](results/multiqc_report.html)

## Archived results

Genes were selected at adjusted *p* < 0.05 and |log₂ fold change| > 1. Higher and lower expression refer to the **first group** in each comparison.

| Comparison | Higher | Lower | Figures |
| --- | ---: | ---: | --- |
| SBD vs SHC | [21](results/genes/SBD_vs_SHC_upregulated_genes.csv) | [10](results/genes/SBD_vs_SHC_downregulated_genes.csv) | [Heatmap](results/figures/SBD_vs_SHC_heatmap.pdf) · [Volcano](results/figures/SBD_vs_SHC_volcano.pdf) |
| FBD vs FHC | [3](results/genes/FBD_vs_FHC_upregulated_genes.csv) | [14](results/genes/FBD_vs_FHC_downregulated_genes.csv) | [Heatmap](results/figures/FBD_vs_FHC_heatmap.pdf) · [Volcano](results/figures/FBD_vs_FHC_volcano.pdf) |
| FBD vs SBD | [8](results/genes/FBD_vs_SBD_upregulated_genes.csv) | [82](results/genes/FBD_vs_SBD_downregulated_genes.csv) | [Heatmap](results/figures/FBD_SBD_heatmap.pdf) |

**Interpretation.** The SBD–SHC comparison identified 31 genes meeting the thresholds. With only one FBD library, individual variation cannot be separated from a familial group effect. Both FBD comparisons are exploratory.

<details>
<summary>How the archived results were checked</summary>

The original script relied on the default DESeq2 contrast. The FBD–SBD tables were originally labeled in reverse. All 90 signs agree with FBD relative to SBD in the [normalized counts](data/normalized_counts.csv). Filenames were corrected without changing values. The heatmap title lists the groups in the original order. The original volcano plot was omitted because its title implies the opposite direction.

The counts above are from the six exported gene lists. The revised analysis has not been rerun from raw reads.

</details>

## Analysis

1. [Download reads](scripts/download_data_SRA.sh) and [check quality and trim](scripts/trimmer.sh) with FastQC, fastp and MultiQC.
2. [Prepare the GRCh38 index](scripts/get_ref.sh), [align with STAR](scripts/align_trimmed_reads.sh) and [quantify genes](scripts/count_reads.sh) with featureCounts.
3. [Analyze differential expression](scripts/differential_expression.R) with DESeq2 and annotate gene IDs with biomaRt.

[Run instructions](scripts/README.md)
