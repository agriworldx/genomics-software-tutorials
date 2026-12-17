# AgriWorldX - DESeq2 tutorial for beginners
# Which gut genes does heat stress change in broiler chickens?
# Data: Ghareeb et al. 2024, PLoS One 19: e0296350 - NCBI GEO GSE241777
#   Ross 708 male broilers, ileum (gut), 6 days at 35 C (heat) or normal temperature (control), 5 birds each
# Put these 3 files in one folder:
#   GSE241777_RAW.tar   (from GEO - link in the description)
#   gene_names.csv      (from our GitHub - link in the description)
#   this script
# In RStudio: Session > Set Working Directory > To Source File Location

# ---- Step 0: install the packages (only the first time) ----
# After they are installed, put a # in front of these two lines.
install.packages(c("BiocManager", "ggplot2"))
BiocManager::install("DESeq2")

library(DESeq2)
library(ggplot2)

# ---- Step 1: unpack and read the count files ----
untar("GSE241777_RAW.tar", exdir = "counts")
files <- list.files("counts", full.names = TRUE)
files

# 20 birds in 4 groups of 5. We use the 10 birds without infection:
# files 1-5 = control (TNc), files 11-15 = heat stress (HSc)
files <- files[c(1:5, 11:15)]

read_counts <- function(f) {
  x <- read.table(f, header = TRUE, sep = "\t", row.names = 1)
  x[, ncol(x), drop = FALSE]   # the last column holds the read counts
}
counts <- do.call(cbind, lapply(files, read_counts))
colnames(counts) <- sub(".counts.txt.gz", "", basename(files))
dim(counts)
head(counts)

colSums(counts)              # reads counted for each bird
sum(rowSums(counts) == 0)    # genes with no reads in any bird

# ---- Step 2: the sample table ----
samples <- data.frame(
  row.names = colnames(counts),
  condition = factor(rep(c("control", "heat"), each = 5), levels = c("control", "heat"))
)
samples
all(rownames(samples) == colnames(counts))

# ---- Step 3: build the DESeq2 object and filter ----
dds <- DESeqDataSetFromMatrix(countData = counts, colData = samples, design = ~ condition)
keep <- rowSums(counts(dds) >= 10) >= 5
dds <- dds[keep, ]
nrow(dds)

# ---- Step 4: run DESeq2 ----
dds <- DESeq(dds)
sizeFactors(dds)

# ---- Step 5: quality check - PCA ----
vsd <- vst(dds, blind = TRUE)
plotPCA(vsd, intgroup = "condition")

# ---- Step 6: results ----
res <- results(dds, contrast = c("condition", "heat", "control"), alpha = 0.05)
summary(res)

gene_names <- read.csv("gene_names.csv")
res$gene_name <- gene_names$gene_name[match(rownames(res), gene_names$gene_id)]

sig <- subset(res, padj < 0.05 & abs(log2FoldChange) >= 1)
nrow(sig)
table(ifelse(sig$log2FoldChange > 0, "up in heat", "down in heat"))
head(sig[order(sig$padj), c("gene_name", "baseMean", "log2FoldChange", "padj")], 10)

# ---- Step 7: plots ----
res_df <- as.data.frame(res)
res_df$group <- "not significant"
res_df$group[which(res_df$padj < 0.05 & res_df$log2FoldChange >= 1)] <- "up in heat"
res_df$group[which(res_df$padj < 0.05 & res_df$log2FoldChange <= -1)] <- "down in heat"
changed <- res_df[res_df$group != "not significant" & res_df$gene_name != "", ]
top10 <- head(changed[order(changed$padj), ], 10)   # 10 named genes with the smallest padj

ggplot(res_df, aes(x = log2FoldChange, y = -log10(padj), colour = group)) +
  geom_point(alpha = 0.6, size = 1.5) +
  scale_colour_manual(values = c("down in heat" = "steelblue", "not significant" = "grey70", "up in heat" = "firebrick")) +
  geom_vline(xintercept = c(-1, 1), linetype = "dashed") +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed") +
  geom_text(data = top10, aes(label = gene_name), colour = "black", size = 3, vjust = -0.7, check_overlap = TRUE) +
  labs(title = "Heat stress vs control - broiler ileum", x = "log2 fold change", y = "-log10 adjusted p-value") +
  theme_minimal()

hsp <- rownames(res)[which(res$gene_name == "HSP90AA1")]
plotCounts(dds, gene = hsp, intgroup = "condition", main = "HSP90AA1")

# ---- Step 8: save the results ----
write.csv(as.data.frame(res[order(res$padj), ]), "deseq2_heat_vs_control.csv")
