# AgriWorldX - PLINK GWAS tutorial: top SNPs and Manhattan plot
# Run this in the folder with hairy_dfam.dfam and hairy_syndrome_gens_phen.bim
# install.packages("qqman")   # only the first time
library(qqman)

res <- read.table("hairy_dfam.dfam", header = TRUE)
nrow(res)                         # SNPs after quality control

# .dfam has no positions, so take them from the .bim file
bim <- read.table("hairy_syndrome_gens_phen.bim",
                  col.names = c("CHR", "SNP", "CM", "BP", "A1", "A2"))
res$BP <- bim$BP[match(res$SNP, bim$SNP)]

sum(is.na(res$P))                 # SNPs PLINK could not test
res <- res[!is.na(res$P), ]

head(res[order(res$P), ], 10)     # the 10 smallest p-values

# Genome-wide significance used in the paper: P < 7.96e-8 (0.05 / 628,278 tests)
sum(res$P < 7.96e-8)
table(res$CHR[res$P < 7.96e-8])

manhattan(res, chr = "CHR", bp = "BP", snp = "SNP", p = "P",
          genomewideline = -log10(7.96e-8), suggestiveline = FALSE,
          col = c("grey30", "steelblue"), main = "Hairy vs normal cattle (PLINK --dfam)")

# ---- Check: compare with the authors' own results (DFAM_assoc_results.zip on the same Zenodo page) ----
# paper <- read.delim("DFAM_assoc_results.txt")
# m <- merge(res, paper, by = "SNP")
# nrow(m)
# max(abs(m$CHISQ.x - m$CHISQ.y))   # 0 = identical (up to rounding)
