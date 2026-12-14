# HackBio RNA-seq training: pairwise DESeq2 analyses
library(readxl)
library(DESeq2)
library(pheatmap)
library(biomaRt)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Supply the raw featureCounts table")
tab <- read.delim(args[1], comment.char = "#", check.names = FALSE, quote = "")
meta <- as.data.frame(read_excel("data/metadata.xlsx"))
stopifnot(all(c("SampleID", "Group") %in% names(meta)), !anyDuplicated(meta$SampleID),
          "Geneid" %in% names(tab), !anyDuplicated(tab$Geneid))
raw <- as.matrix(tab[, !names(tab) %in% c("Geneid","Chr","Start","End","Strand","Length"), drop = FALSE])
ids <- sub("_Aligned[.]sortedByCoord[.]out[.]bam$", "", basename(colnames(raw)))
stopifnot(!anyDuplicated(ids), setequal(ids, meta$SampleID), is.numeric(raw),
          all(is.finite(raw)), all(raw >= 0), all(raw == round(raw)))
dimnames(raw) <- list(tab$Geneid, ids)
rownames(meta) <- meta$SampleID
out <- "work/deseq2"
if (!dir.create(out, recursive = TRUE)) stop("Choose a fresh output directory")
capture.output(sessionInfo(), file = file.path(out, "session.txt"))

run_DE_analysis <- function(group1, group2) {
  design_data <- meta[meta$Group %in% c(group1, group2), , drop = FALSE]
  design_data$Group <- factor(design_data$Group, levels = c(group2, group1))
  if (any(table(design_data$Group) == 0)) stop("Missing group")
  if (any(table(design_data$Group) == 1)) warning("Exploratory contrast: one group has a single library")
  prefix <- file.path(out, paste(group1, group2, sep = "_vs_"))
  x <- raw[, rownames(design_data), drop = FALSE]
  dds <- DESeqDataSetFromMatrix(x, design_data, ~ Group)
  dds <- DESeq(dds)
  res <- as.data.frame(results(dds, contrast = c("Group", group1, group2), alpha = 0.05))
  res$Geneid <- rownames(res)
  write.csv(res, paste0(prefix, "_all.csv"), row.names = FALSE)
  res <- res[is.finite(res$padj) & is.finite(res$log2FoldChange), , drop = FALSE]
  if (!nrow(res)) return(invisible(NULL))
  sig <- res$padj < 0.05 & abs(res$log2FoldChange) > 1
  colors <- ifelse(sig, ifelse(res$log2FoldChange > 0, "firebrick", "steelblue"), "grey80")
  title <- paste(group1, "vs", group2)
  pdf(paste0(prefix, "_volcano.pdf"))
  plot(res$log2FoldChange, -log10(pmax(res$padj, .Machine$double.xmin)),
       pch = 19, cex = 0.5, col = colors, main = title,
       xlab = "Log2 fold change", ylab = "-log10 adjusted p-value")
  abline(v = c(-1, 1), h = -log10(0.05), lty = 2)
  legend("topright", c("Higher", "Lower", "Other"), col = c("firebrick","steelblue","grey80"), pch = 19)
  dev.off()
  selected <- res[sig, , drop = FALSE]
  if (nrow(selected) > 1) {
    mat <- counts(dds, normalized = TRUE)[selected$Geneid, , drop = FALSE]
    mat <- mat[apply(mat, 1, sd) > 0, , drop = FALSE]
    if (nrow(mat) > 1) pheatmap(mat, scale = "row", show_rownames = FALSE,
      annotation_col = design_data[, "Group", drop = FALSE], main = title,
      filename = paste0(prefix, "_heatmap.pdf"))
  }
  selected$ensembl_gene_id <- sub("[.].*$", "", selected$Geneid)
  if (nrow(selected)) {
    selected <- tryCatch({
      mart <- useEnsembl(biomart = "genes", dataset = "hsapiens_gene_ensembl")
      ann <- getBM(c("ensembl_gene_id","external_gene_name","description"),
                   filters = "ensembl_gene_id", values = unique(selected$ensembl_gene_id), mart = mart)
      merge(selected, ann[!duplicated(ann$ensembl_gene_id), ], by = "ensembl_gene_id", all.x = TRUE)
    }, error = function(e) {
      warning("Annotation unavailable. Retaining gene IDs. ", conditionMessage(e))
      selected
    })
  }
  write.csv(selected[selected$log2FoldChange > 0, ], paste0(prefix, "_upregulated_genes.csv"), row.names = FALSE)
  write.csv(selected[selected$log2FoldChange < 0, ], paste0(prefix, "_downregulated_genes.csv"), row.names = FALSE)
}
run_DE_analysis("SBD", "SHC")
run_DE_analysis("FBD", "FHC")
run_DE_analysis("FBD", "SBD")
