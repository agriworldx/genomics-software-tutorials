# S05 · Variant calling with GATK and bcftools (BAM → VCF)

Practice files for the AgriWorldX tutorial **"GATK Variant Calling Tutorial for Beginners: From BAM to VCF (Real Cattle Data)"** (https://youtu.be/DbdymTWFgqQ), part of the *Genomics Software Step by Step* series.

We reproduce one result of a published cattle study, using the authors' own BAM files:

> He C, Grau-Roma L, Schmid R, Häfliger IM, Meylan M, Drögemüller C, Jacinto JGP (2025).
> Identification of a de novo missense variant in the *BRI3BP* gene in a Holstein calf with congenital cardiac malformation and carpus valgus.
> *Animal Genetics* 56(1): e13494. https://doi.org/10.1111/age.13494

The paper reports a heterozygous variant in *BRI3BP*, **chr17:g.50813902C>T** (ARS-UCD1.2), in the calf, with both parents homozygous wild type.
With the commands below we get the same genotypes: calf **0/1** (8 C reads, 5 T reads), dam **0/0**, sire **0/0**.

## Files

| File | What it is |
|---|---|
| `commands.sh` | every command from the video, in order |
| `calf.bam`, `dam.bam`, `sire.bam` + `.bai` | 250 kb of chromosome 17 (50,700,000–50,950,000) cut from the authors' BAM files |

## Data sources

- BAM files: European Nucleotide Archive, project **PRJEB18113** — calf ERR10445958 (`RM4508_sorted_merged_dedup.bam`), dam ERR10445959 (`RM4509…`), sire ERR10445961 (`RM4626…`). The small files here were cut with `samtools view` (see step 1 in `commands.sh`); you can make them yourself.
- Reference: Ensembl release 110, `Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz` (chromosome 17, ARS-UCD1.2) — download it with the `wget` line in `commands.sh` (not stored here).

## Tools (tested)

GATK 4.6.1.0 · samtools 1.21 · bcftools 1.21 — install with
`conda create -n gatk -c conda-forge -c bioconda gatk4 samtools bcftools`

## Numbers you should get (region 17:50,700,000–50,950,000)

- GATK (HaplotypeCaller GVCF → CombineGVCFs → GenotypeGVCFs): 991 records, 843 SNPs, 151 indels
- SNPs with two alleles: 840 → calf heterozygous and both parents homozygous reference: 3 → with GQ ≥ 20 in all three animals: 1 = **17:50813902 C>T**
- bcftools mpileup + call: 1,008 records, 860 SNPs, 148 indels; same genotypes at 17:50813902

Not included: base quality recalibration (BQSR) and the paper's comparison with more than 5,100 other genomes.

---
AgriWorldX · YouTube: https://www.youtube.com/@AgriworldX
