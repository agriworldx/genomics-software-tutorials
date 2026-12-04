#!/usr/bin/env bash
# AgriWorldX – FastQC + fastp tutorial (RNA-seq quality control)
# Practice file: heat1_sample.fastq.gz (in this folder)
# Tested with FastQC 0.13.0 and fastp 1.4.0 on Linux. On Windows, run these in WSL.

# Install both tools (conda also installs Java)
# conda install -c conda-forge -c bioconda fastqc fastp

# 1. Check the raw reads (FastQC 0.13.0: use --outdir, not -o; the folder must exist)
mkdir -p qc_before qc_after
fastqc heat1_sample.fastq.gz --outdir qc_before/

# 2. Clean the reads with fastp
fastp -i heat1_sample.fastq.gz -o heat1_sample.trimmed.fastq.gz \
      --adapter_sequence AGATCGGAAGAGC --cut_tail --cut_mean_quality 20 \
      --length_required 36 -h fastp_report.html -j fastp_report.json

# 3. Check the cleaned reads again
fastqc heat1_sample.trimmed.fastq.gz --outdir qc_after/
