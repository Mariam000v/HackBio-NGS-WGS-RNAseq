# RNA-seq and bipolar II disorder

Gene expression was assessed in microglia derived from induced pluripotent stem cells (iPSCs). Familial and sporadic bipolar II disorder groups were compared with each other and with their respective controls.

Read quality was assessed with FastQC and MultiQC. Reads were trimmed with fastp, aligned with STAR and quantified with featureCounts. Differential expression was assessed using DESeq2 in R.

[Scripts](Data/Scripts/) · [R analysis](Data/Scripts/R%20script.R) · [Heatmaps and volcano plots](Data/Result%20%28PLOTS%29/) · [Gene lists](Data/Results%20%28DEGs%29/)

The original scripts use local paths. The R analysis starts from raw gene counts, which are separate from the normalized counts included here.
