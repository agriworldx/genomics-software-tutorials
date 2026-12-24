#!/usr/bin/env bash
# AgriWorldX · Genomics Software Step by Step · BWA + SAMtools: align reads to a reference genome (real cattle data)
# Video: https://youtu.be/NXwipZevTbI · Study: He et al. 2025, Animal Genetics 56: e13494 (https://doi.org/10.1111/age.13494)
# Data: ENA project PRJEB18113, calf run ERR10445958. Same tool versions as the scientists' BAM header:
#   conda create -n align -c conda-forge -c bioconda bwa=0.7.17 samtools=1.21 picard=2.18.2
#   conda activate align
# Start files:
#   calf.bam + calf.bam.bai  (in the GATK folder S05-gatk-variant-calling of this repository:
#   the calf's reads in chr17:50,700,000-50,950,000, cut from the scientists' BAM)
#   Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz  (21 MB, Ensembl release 110:
#   https://ftp.ensembl.org/pub/release-110/fasta/bos_taurus/dna/)
# The FASTQ files from step 2 are also in this folder, so you can start at step 3.

# 0) Check the tools (same versions as in the scientists' BAM header)
bwa 2>&1 | grep Version                      # Version: 0.7.17-r1188
samtools --version | head -1                 # samtools 1.21
picard MarkDuplicates --version              # 2.18.2-SNAPSHOT

# 1) How was this BAM made? Every BAM keeps its recipe in the header
samtools view -H calf.bam | grep '^@PG' | head -3
samtools view -H calf.bam | grep '^@RG'      # two lanes (read groups): HYJVMDSX2.4 and HYJLHDSX2.4
samtools view -c -r HYJVMDSX2.4 calf.bam     # 26988
samtools view -c -r HYJLHDSX2.4 calf.bam     # 10378

# 2) Get the reads back as FASTQ: one pair of files per lane (read group)
#    collate = the two reads of a pair side by side; reads whose mate lies outside the region go to *_single
for rg in HYJVMDSX2.4 HYJLHDSX2.4; do
  samtools view -u -r $rg calf.bam | samtools collate -O -u - | samtools fastq -n -1 ${rg}_R1.fq.gz -2 ${rg}_R2.fq.gz -s ${rg}_single.fq.gz -0 /dev/null -
done
zcat HYJVMDSX2.4_R1.fq.gz | head -4
for f in *.fq.gz; do echo "$f $(( $(zcat $f | wc -l) / 4 ))"; done   # 13369 + 5138 pairs; 210 + 96 single

# 3) The reference: chromosome 17 of ARS-UCD1.2 (Ensembl release 110). Index it for BWA (about 70 s)
gunzip -k Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz
bwa index Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa
ls -lh Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa*     # .amb .ann .bwt .pac .sa
samtools faidx Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa

# 4) Align each lane with bwa mem (the scientists' command: -t 8 and a read group with -R)
for rg in HYJVMDSX2.4 HYJLHDSX2.4; do
  bwa mem -t 8 -R "@RG\tID:$rg\tSM:HOLCHEF120168698085\tPL:Illumina\tLB:lib1" Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa ${rg}_R1.fq.gz ${rg}_R2.fq.gz > $rg.sam
done
grep -v '^@' HYJVMDSX2.4.sam | head -2
samtools flags 83                            # PAIRED,PROPER_PAIR,REVERSE,READ1
samtools flags 163                           # PAIRED,PROPER_PAIR,MREVERSE,READ2

# 5) Sort each lane, merge the two lanes, compare file sizes
#    (the scientists' header does not say which tool sorted and merged; we use samtools)
for rg in HYJVMDSX2.4 HYJLHDSX2.4; do
  samtools sort -o $rg.sorted.bam $rg.sam
done
samtools merge -o calf_sorted_merged.bam HYJVMDSX2.4.sorted.bam HYJLHDSX2.4.sorted.bam
ls -lh *.sam *.bam

# 6) Mark duplicates with Picard (the options from the scientists' @PG line)
picard MarkDuplicates INPUT=calf_sorted_merged.bam OUTPUT=calf_sorted_merged_dedup.bam METRICS_FILE=calf_sorted_merged.metrics.txt ASSUME_SORTED=true OPTICAL_DUPLICATE_PIXEL_DISTANCE=2500 VALIDATION_STRINGENCY=LENIENT CREATE_INDEX=true
grep -A1 '^LIBRARY' calf_sorted_merged.metrics.txt     # 3420 duplicate pairs, 2224 optical, PERCENT_DUPLICATION 0.184815

# 7) Check the result
samtools flagstat calf_sorted_merged_dedup.bam         # 99.99% mapped, 99.95% properly paired, 6840 duplicates
samtools coverage -r 17:50700000-50950000 calf_sorted_merged_dedup.bam   # 99.99% covered, mean depth 17.96

# 8) Compare with the scientists' BAM: same read, same position?
samtools view -F 0x900 calf_sorted_merged_dedup.bam | awk '{print $1, int($2/64)%4, $3":"$4}' | sort > ours.txt
samtools view -F 0x900 calf.bam | awk '{print $1, int($2/64)%4, $3":"$4}' | sort > theirs.txt
wc -l ours.txt                               # 37014
comm -12 ours.txt theirs.txt | wc -l         # 36772 = 99.35%
samtools view calf_sorted_merged_dedup.bam | grep 'A01050:804:HYJLHDSX2:4:1661:8956:34068' | cut -f1-6,17-
samtools view calf.bam | grep 'A01050:804:HYJLHDSX2:4:1661:8956:34068' | cut -f1-6,17-
# The AI's check: how many reads moved, and how many of them had MAPQ 0 in the original?
export LC_ALL=C; fmt='{r = int($2/64)%2 ? 1 : 2; print $1"/"r, $3":"$4, $5}'
samtools view -F 2308 calf_sorted_merged_dedup.bam | awk "$fmt" | sort -k1,1 > mine.txt
samtools view -F 2308 calf.bam 17 | awk "$fmt" | sort -k1,1 > orig.txt
join mine.txt orig.txt | awk '$2 != $4 {n++; if ($5 == 0) z++} END {print n+0, "reads moved;", z+0, "had MAPQ 0 in the original"}'   # 242 / 224
# The calf's variant (BRI3BP, chr17:50,813,902): the same 13 reads in both files, 8 C + 5 T
samtools mpileup -r 17:50813902-50813902 -f Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa calf_sorted_merged_dedup.bam
samtools mpileup -r 17:50813902-50813902 -f Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa calf.bam
