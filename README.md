# Rare Disease Variant Prioritisation Pipeline

A Nextflow pipeline for detecting and prioritising pathogenic variants in
mitochondrial disease, built around the MELAS syndrome variant m.3243A>G.

**Status:** In progress 

## Goal
Most beginner variant-calling pipelines stop at frequency + consequence
filtering on a single sample. This project goes further by simulating
heteroplasmy (the mixture of mutant and healthy mitochondrial DNA within
one person) at multiple levels, and measuring how detection sensitivity
changes as that mixture ratio shifts.

## Planned pipeline
1. QC on input VCF
2. Variant annotation (VEP)
3. Population frequency filtering (gnomAD)
4. Known-pathogenicity filtering (MITOMAP / ClinVar)
5. Heteroplasmy sensitivity simulation (1 to 30% mutant fraction)
6. Phenotype-aware prioritisation (HPO + PanelApp gene list)
7. HTML/CSV report generation

## Tech stack
Nextflow · Docker · Python · VEP · gnomAD · MITOMAP · HPO · PanelApp

## How to run
You need Nextflow (I used 26.04.6) and Docker.

    nextflow run main.nf -profile test,docker

The results table is saved as `results/summary/sensitivity.tsv`.

To check that everything still works (needs nf-test, I used 0.9.5):

    nf-test test

## Progress log
- [x] Dev environment set up (WSL2, Docker, Java, Nextflow)
- [x] Pipeline skeleton (QC -> stats)
- [x] Modules, Docker containers and config profiles
- [x] Heteroplasmy simulation (1 to 30% mutant level)
- [x] Sequencing depth simulation (100x and 500x) and sensitivity table
- [x] False alarm test: healthy sample (0%) with sequencing errors
- [ ] VEP annotation module
- [ ] Filtering with gnomAD, MITOMAP and ClinVar
- [ ] HPO and PanelApp prioritisation
- [x] Automatic test of the whole pipeline (nf-test)
- [ ] Final report

## Design decisions
- **Baseline sample:** synthetic. A small test VCF now, later a set built from real gnomAD mitochondrial variants. It is clearly labelled as synthetic, because no public patient MELAS file is available.
- **Truth variant:** m.3243A>G (rCRS / NC_012920.1 coordinates), injected at 1, 2, 5, 10, 15 and 30% allele fraction, plus a healthy sample at 0%.
- **Heteroplasmy simulation:** done at VCF level. I simulated sequencing at 100x and 500x, 100 times for each mutant level, with a 0.5% chance of each read being wrong. Then I counted how often the variant was picked up at cut-offs of 2, 5, 10 and 15%. At 100x, a 2% cut-off wrongly flagged the healthy sample in 5 of 100 runs, and a 5% cut-off missed the 5% sample in 44 of 100. At 500x, the 2% cut-off made neither mistake. With no read errors, a cut-off equal to the true level missed the variant about half the time at both depths. The 0.5% is my assumption, near the top of the range measured by [Stoler and Nekrutenko (2021)](https://pmc.ncbi.nlm.nih.gov/articles/PMC8002175). This tests the cut-offs at one position, not a variant caller.
- **Stretch goal:** repeat the titration at read level using real HG002 chrM reads.
- **Real resources:** gnomAD, ClinVar, MITOMAP, VEP, HPO and PanelApp are the planned annotation sources.
