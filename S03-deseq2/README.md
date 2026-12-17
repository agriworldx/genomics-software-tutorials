# S03 – DESeq2: RNA-seq differential expression, step by step

Free practice files for the AgriWorldX tutorial on DESeq2 (YouTube: youtube.com/@AgriWorldX, playlist "Genomics Software Step by Step").

## Files
| File | What it is |
|---|---|
| `deseq2_tutorial.R` | The full script from the video, steps 0–8 (install, read counts, sample table, filter, DESeq, PCA, results, volcano plot, save). |
| `gene_names.csv` | Ensembl chicken gene IDs (release 90, Galgal5) with gene names, so the results show real names where one exists. 24,676 IDs, 12,258 with a name. |

## The data (download it from GEO)
- GEO series **GSE241777**: https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE241777
- At the bottom of the page, download **GSE241777_RAW.tar** (about 37 MB). It holds 20 count files, one per bird.
- Study: Ghareeb AFA et al. (2024) Host transcriptome response to heat stress and Eimeria maxima infection in meat-type chickens. *PLoS One* 19: e0296350. https://doi.org/10.1371/journal.pone.0296350
- We use files 1–5 (thermoneutral control, no infection) and files 11–15 (heat stress, no infection): 5 Ross 708 broilers per group, ileum, 6 days at 35 °C.

## How to run it
1. Put `GSE241777_RAW.tar`, `deseq2_tutorial.R` and `gene_names.csv` in one folder.
2. Open the script in RStudio → Session → Set Working Directory → To Source File Location.
3. Put the cursor on a line and press Ctrl+Enter, one line at a time.

Tested on Windows with R 4.6.1, Bioconductor 3.24, DESeq2 1.54.1 (Dec 2026). Your exact numbers can differ a little with other versions.

## Numbers you should see
- Count table: 24,676 genes × 10 birds; 15,011 genes after the filter (≥ 10 reads in ≥ 5 birds)
- Size factors 0.84 – 1.16
- Adjusted p-value < 0.05: 250 up, 334 down in the heat
- Adjusted p-value < 0.05 and at least 2-fold: 119 genes (39 up, 80 down)

These are teaching files. Check the original study before using the results in your own work.
