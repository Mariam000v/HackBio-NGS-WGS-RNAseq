# CFTR variant analysis in suspected cystic fibrosis

## Research question

Which variants in the CFTR region were detected by whole-genome sequencing, and what could the two samples establish about inheritance?

## Methods

Paired-end reads were aligned to GRCh38 with BWA-MEM. Variant calling was restricted to the CFTR interval on chromosome 7. The samples were jointly genotyped with GATK, and predicted transcript consequences were annotated with Ensembl VEP and reviewed in R.

## Findings and limitations

Candidate variants were identified, but the available evidence was insufficient to establish a disease-causing combination or determine parental origin. Interpretation was limited by incomplete genotype calls and uneven read support.

During review, alternate alleles were compared directly across samples. Transcript annotations were grouped by location and allele to avoid counting the same change multiple times.

[Workflow and commands](workflow.md) · [Analysis scripts](scripts/)

The scripts were revised after the internship. Sample-level files are excluded from this folder.
