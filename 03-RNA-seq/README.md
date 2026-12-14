# RNA-seq and bipolar II disorder

I explored gene expression in microglia derived from induced pluripotent stem cells (iPSCs). I compared familial and sporadic bipolar II disorder with each other and with their respective control groups.

I checked read quality with FastQC and MultiQC, trimmed the reads with fastp and aligned them with STAR. I then counted reads with featureCounts and used DESeq2 in R to look for differences in gene expression.

[Scripts](Data/Scripts/) · [R analysis](Data/Scripts/R%20script.R) · [Heatmaps and volcano plots](Data/Result%20%28PLOTS%29/) · [Gene lists](Data/Results%20%28DEGs%29/)

The original scripts use local paths. The R analysis starts from raw gene counts, which are separate from the normalized counts included here.
