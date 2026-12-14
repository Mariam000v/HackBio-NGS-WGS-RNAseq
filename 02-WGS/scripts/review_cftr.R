# Review CFTR annotations from an Ensembl VEP tabular export.
library(dplyr)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Provide a VEP TSV and a new output directory")
lines <- readLines(args[1], warn = FALSE)
vep_df <- read.delim(text = lines[!startsWith(lines, "##")], quote = "",
                     comment.char = "", stringsAsFactors = FALSE)
required <- c("SYMBOL", "Location", "Allele", "Feature", "CLIN_SIG")
stopifnot(all(required %in% names(vep_df)))
cftr_variants <- vep_df %>% filter(SYMBOL == "CFTR")

# Keep all transcript rows. Count location and allele pairs separately.
by_allele <- cftr_variants %>%
  group_by(Location, Allele) %>%
  summarise(annotation_rows = n(), features = n_distinct(Feature),
            clinical_labels = paste(unique(CLIN_SIG), collapse = "; "),
            .groups = "drop")

# Missing HGVS values cannot support a protein-name search.
if (!"HGVSp" %in% names(cftr_variants) ||
    !any(!is.na(cftr_variants$HGVSp) & !cftr_variants$HGVSp %in% c("", "-"))) {
  message("No protein HGVS annotations available.")
}
if (!dir.create(args[2], recursive = TRUE)) stop("Choose a new output folder")
write.csv(cftr_variants, file.path(args[2], "CFTR_transcripts.csv"), row.names = FALSE)
write.csv(by_allele, file.path(args[2], "CFTR_alleles.csv"), row.names = FALSE)
cat("CFTR rows:", nrow(cftr_variants), "\nLocation-allele pairs:", nrow(by_allele), "\n")
