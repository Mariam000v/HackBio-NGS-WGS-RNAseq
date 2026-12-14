# Investigating CFTR variants using whole-genome sequencing

**Which CFTR variants could help explain suspected cystic fibrosis, and which alternate alleles were shared between the two samples?**

I worked with paired-end sequencing reads provided during my HackBio internship. I aligned the reads to GRCh38 and used GATK to call variants in the CFTR region. I then explored their predicted effects in R using Ensembl VEP annotations.

## What I could conclude

I could compare called alleles and identify candidates for review. The available evidence was insufficient to establish a disease-causing combination or confirm how the variants were inherited.

A key part of the review was matching each annotation to the genotype calls. A position listed in both files can have different genotypes, and a single allele can appear in several transcript rows.

[Workflow and commands](workflow.md) · [Scripts](scripts/)

The scripts are revised versions of the internship analysis. The genotype comparison was added during review. Sample data and individual results are kept out of this folder.
