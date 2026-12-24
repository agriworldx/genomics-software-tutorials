# BWA + SAMtools: align reads to a reference genome (real cattle data)

Practice files for the AgriWorldX tutorial **"BWA and SAMtools Tutorial for Beginners: Align Reads to a Reference Genome (FASTQ to BAM)"** (https://youtu.be/NXwipZevTbI), part of the *Genomics Software Step by Step* series.

Every BAM file keeps its own recipe in the header (the `@PG` lines). We read the recipe of a real calf's BAM file, install the same tool versions, take the calf's reads back out as FASTQ, and run the recipe ourselves. Then we compare our BAM with the scientists' BAM, read by read.

## The study
He C, Grau-Roma L, Schmid R, Häfliger IM, Meylan M, Drögemüller C, Jacinto JGP (2025). *Identification of a de novo missense variant in the BRI3BP gene in a Holstein calf with congenital cardiac malformation and carpus valgus.* Animal Genetics 56(1): e13494. https://doi.org/10.1111/age.13494
Sequencing methods (cited by the paper): Jacinto JGP et al. (2021), Genes 12: 1792. https://doi.org/10.3390/genes12111792

Data: European Nucleotide Archive, project [PRJEB18113](https://www.ebi.ac.uk/ena/browser/view/PRJEB18113), calf run ERR10445958.

## Files
| File | What |
|---|---|
| `commands.sh` | every command from the video, in order, with the results we got |
| `HYJVMDSX2.4_R1.fq.gz`, `HYJVMDSX2.4_R2.fq.gz` | first read group (flow cell HYJVMDSX2, lane 4): 13,369 read pairs |
| `HYJLHDSX2.4_R1.fq.gz`, `HYJLHDSX2.4_R2.fq.gz` | second read group (flow cell HYJLHDSX2, lane 4): 5,138 read pairs |

The FASTQ files are the calf's reads in chr17:50,700,000-50,950,000, taken out of the scientists' BAM file with `samtools fastq` (step 2 in `commands.sh`). To run step 2 yourself, use `calf.bam` + `calf.bam.bai` from the GATK folder [`S05-gatk-variant-calling`](../S05-gatk-variant-calling).

Reference genome (not in this folder, 21 MB): `Bos_taurus.ARS-UCD1.2.dna.primary_assembly.17.fa.gz` from Ensembl release 110: https://ftp.ensembl.org/pub/release-110/fasta/bos_taurus/dna/

## Install (same versions as the scientists' BAM header)
```
conda create -n align -c conda-forge -c bioconda bwa=0.7.17 samtools=1.21 picard=2.18.2
conda activate align
```
Linux, Mac, or Windows with WSL.

## What we got
- bwa mem (`-t 8 -R @RG…`, one run per lane) → samtools sort + merge → Picard MarkDuplicates (the scientists' options).
- flagstat: 37,014 reads, 99.99% mapped, 99.95% properly paired; 6,840 duplicates (18.5%).
- 36,772 of 37,014 reads (99.35%) land on exactly the same position as in the scientists' BAM. Of the 242 that moved, 224 have mapping quality 0 in the scientists' BAM.
- At the BRI3BP variant (chr17:50,813,902): the same 13 reads in both files, 8 with C and 5 with T.

Note: we align to chromosome 17 only, to keep it small. For a real analysis, align to the whole genome.

*Example data for learning. Please cite the original study.*

AgriWorldX · YouTube: https://www.youtube.com/@AgriworldX
