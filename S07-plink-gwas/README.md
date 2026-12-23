# S07 – PLINK GWAS step by step (reproduce a real cattle study)

Free files for the AgriWorldX video tutorial "PLINK GWAS Tutorial for Beginners" (YouTube: https://www.youtube.com/@AgriworldX, playlist "Genomics Software Step by Step").

We reproduce the genome-wide association study of "hairy" dairy cattle from:
Littlejohn MD et al. (2014) Functionally reciprocal mutations of the prolactin signalling pathway define hairy and slick cattle. *Nature Communications* 5: 5861. https://doi.org/10.1038/ncomms6861

## Files
| File | What it does |
|---|---|
| `commands.sh` | Unzip the data, look at the .bim/.fam files, run PLINK with the paper's settings (`--maf 0.01 --mind 0.1 --dfam`) |
| `manhattan.R` | Read the PLINK results in R, list the top SNPs, count SNPs below the paper's line (7.96e-8) and draw the Manhattan plot (qqman); optional check against the authors' own results |

## What you need
- **Data** (free, CC0, no account): https://zenodo.org/records/4961279 → `gen_phen_data_for_paper.zip` (11.2 MB). The authors' own results are on the same page: `DFAM_assoc_results.zip`.
- **PLINK 1.07**: https://zzz.bwh.harvard.edu/plink/download.shtml (Linux, Mac, Windows). On Ubuntu or Windows Subsystem for Linux: `sudo apt install plink` (the command is then called `p-link`).
  PLINK 1.9 finds the same top SNP but calculates a different p-value for `--dfam`, so use 1.07 to get the paper's numbers.
- **R** with the qqman package: `install.packages("qqman")`.

## How to run
1. Put `gen_phen_data_for_paper.zip`, `commands.sh` and `manhattan.R` in one folder.
2. Run the commands in `commands.sh` one by one (on Ubuntu/WSL write `p-link` instead of `plink`).
3. Copy `manhattan.R` into the `gen_phen_data_for_paper` folder and run it in R or RStudio there.

## The numbers you should see (PLINK 1.07)
- 712,123 SNPs → 83,845 fail the MAF filter → **628,278 SNPs** (same as the paper); 0 of 99 animals removed; 37 hairy (cases), 62 normal (controls); 44,921 Mendel errors.
- In R: 628,278 rows, 4,805 with P = NA. Top SNP **rs110103404**, chromosome 23: OBS 40, EXP 22.49, CHISQ 49.77, **P = 1.728e-12** (paper: 1.7 × 10⁻¹²).
- **220 SNPs** below P = 7.96e-8 (0.05 / 628,278), all on chromosome 23.
- Compared with the authors' `DFAM_assoc_results.txt`: 623,473 SNPs in both, largest CHISQ difference 5e-08 (rounding).

These are teaching files. Check the original study before using the results in your own work.
Questions or ideas: agriworldx1@outlook.com
