# AgriWorldX – Genomics Software Step by Step – S05: Variant calling with GATK and bcftools (BAM -> VCF)
# Reproduces: He et al. 2024, Animal Genetics, doi:10.1111/age.13494
#   Holstein calf with a congenital heart defect: de novo BRI3BP variant chr17:g.50813902C>T
#   (heterozygous in the calf, homozygous wild type in both parents), ARS-UCD1.2.
# Data: the authors' own BAM files, ENA project PRJEB18113 (calf ERR10445958, dam ERR10445959, sire ERR10445961).
# Tested with GATK 4.6.1.0, samtools 1.21, bcftools 1.21 (Linux / WSL / Mac).

# 0) Install (conda, from bioconda)
conda create -n gatk -c conda-forge -c bioconda gatk4 samtools bcftools
conda activate gatk

# 1) Cut a 250 kb region around BRI3BP from each 18-26 GB BAM (needs internet; samtools only downloads the region)
ENA=https://ftp.sra.ebi.ac.uk/vol1/run/ERR104
REGION=17:50700000-50950000
samtools view -b -o calf.bam $ENA/ERR10445958/RM4508_sorted_merged_dedup.bam $REGION
samtools view -b -o dam.bam  $ENA/ERR10445959/RM4509_sorted_merged_dedup.bam $REGION
samtools view -b -o sire.bam $ENA/ERR10445961/RM4626_sorted_merged_dedup.bam $REGION
for s in calf dam sire; do samtools index $s.bam; done

# 2) Reference: chromosome 17 of ARS-UCD1.2 (Ensembl release 110), same genome version and names as the BAMs
wget https://ftp.ensembl.org/pub/release-110/fasta/bos_taurus/dna/Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz
gunzip Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz
REF=Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa
samtools faidx $REF
gatk CreateSequenceDictionary -R $REF

# 3) Look inside the BAMs
samtools view -H calf.bam | grep 'SN:17'        # chromosome 17 is called "17" here, like in the reference
samtools view -H calf.bam | grep '^@RG'         # SM: = the sample name that will appear in the VCF
samtools view -c calf.bam                       # number of reads in the region

# 4) GATK step 1: one GVCF per animal (HaplotypeCaller in GVCF mode)
for s in calf dam sire; do
  gatk HaplotypeCaller -R $REF -I $s.bam -L $REGION -ERC GVCF -O $s.g.vcf.gz
done

# 5) GATK step 2: genotype the three animals together
gatk CombineGVCFs -R $REF -V calf.g.vcf.gz -V dam.g.vcf.gz -V sire.g.vcf.gz -O trio.g.vcf.gz
gatk GenotypeGVCFs -R $REF -V trio.g.vcf.gz -O trio.vcf.gz

# 6) Give the samples readable names (sample IDs from the @RG lines)
printf "HOLCHEF120168698085 calf\nHOLCHEF120129655522 dam\nHOL840M003200787688 sire\n" > names.txt
bcftools reheader -s names.txt -o trio.named.vcf.gz trio.vcf.gz
bcftools index trio.named.vcf.gz
bcftools query -l trio.named.vcf.gz             # column order: sire, dam, calf

# 7) The paper's variant, one VCF line
bcftools view -H -r 17:50813902 trio.named.vcf.gz

# 8) Count and filter with bcftools
bcftools stats trio.named.vcf.gz | grep '^SN'
bcftools view -H -m2 -M2 -v snps trio.named.vcf.gz | wc -l      # SNPs with exactly two alleles
# keep SNPs where the calf is heterozygous and both parents are homozygous for the reference allele (columns: sire, dam, calf)
bcftools view -m2 -M2 -v snps -i 'GT[0]="RR" && GT[1]="RR" && GT[2]="het"' -Oz -o calf_only.vcf.gz trio.named.vcf.gz
bcftools query -f '%CHROM %POS %REF %ALT[  %GT %AD GQ=%GQ]\n' calf_only.vcf.gz     # columns: sire, dam, calf
# extra check: genotype quality 20 or more in all three animals
bcftools view -H -i 'GQ[0]>=20 && GQ[1]>=20 && GQ[2]>=20' calf_only.vcf.gz | cut -f1-6

# 9) The simple route: bcftools call (same three BAMs, same order: sire, dam, calf)
bcftools mpileup -f $REF -r $REGION -a AD,DP sire.bam dam.bam calf.bam -Ou | bcftools call -mv -Oz -o bcf_trio.vcf.gz
bcftools reheader -s names.txt -o bcf_trio.named.vcf.gz bcf_trio.vcf.gz
bcftools index bcf_trio.named.vcf.gz
bcftools stats bcf_trio.named.vcf.gz | grep '^SN'
bcftools view -H -m2 -M2 -v snps -i 'GT[0]="RR" && GT[1]="RR" && GT[2]="het"' bcf_trio.named.vcf.gz | cut -f1-5
bcftools query -r 17:50813902 -f '%CHROM %POS %REF %ALT[  %GT %AD]\n' bcf_trio.named.vcf.gz     # columns: sire, dam, calf
