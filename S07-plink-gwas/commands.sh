# AgriWorldX - PLINK GWAS tutorial for beginners
# Reproduce a real study: Littlejohn et al. 2014, Nature Communications 5: 5861 ("hairy" cattle)
# Data (free, CC0, no login): https://zenodo.org/records/4961279  ->  gen_phen_data_for_paper.zip (11.2 MB)
# PLINK 1.07, the version that gives the paper's numbers: https://zzz.bwh.harvard.edu/plink/download.shtml
#   On Ubuntu / WSL:  sudo apt install plink   (the command is then called p-link)

# ---- Step 1: unzip and look at the files ----
unzip gen_phen_data_for_paper.zip
cd gen_phen_data_for_paper
ls -lh
head -3 hairy_syndrome_gens_phen.bim
head -3 hairy_syndrome_gens_phen.fam

# ---- Step 2: quality control + family-based association (DFAM), with the paper's settings ----
#   --cow       cattle chromosomes (1-29, X, Y)
#   --maf 0.01  remove SNPs with minor allele frequency below 1%
#   --mind 0.1  remove animals with more than 10% missing genotypes (call rate below 90%)
#   --dfam      the family-based test the paper used
plink --noweb --bfile hairy_syndrome_gens_phen --cow --maf 0.01 --mind 0.1 --dfam --out hairy_dfam

# ---- Step 3: top SNPs and the Manhattan plot: run manhattan.R in R or RStudio ----
