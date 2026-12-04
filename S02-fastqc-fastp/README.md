# FastQC + fastp tutorial – practice file and commands

Free files for the AgriWorldX YouTube tutorial **"RNA-seq Quality Control Tutorial: FastQC and fastp Step by Step"**.

## 1. Download the practice file
**[heat1_sample.fastq.gz](https://github.com/agriworldx/genomics-software-tutorials/raw/main/S02-fastqc-fastp/heat1_sample.fastq.gz)** (22.8 MB)

- Real RNA-seq reads from the liver of a heat-stressed broiler chicken (bird 2146).
- 285,715 single-end Illumina reads, each 100 letters long.
- **Don't unzip it.** FastQC and fastp both read `.fastq.gz` directly.
- Optional check: MD5 `40094c4d36fb706213bf12fb70625c52`

**Where it comes from:**
- Coble DJ et al. (2014). *RNA-seq analysis of broiler liver transcriptome reveals novel responses to high ambient temperature.* BMC Genomics 15:1084. https://doi.org/10.1186/1471-2164-15-1084
- The data is public: NCBI GEO [GSE51035](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE51035), run [SRR998880](https://www.ebi.ac.uk/ena/browser/view/SRR998880).
- The sample is every 7th read from the first 2,000,000 reads of that run.

## 2. Windows: the FastQC app
1. Download the FastQC zip from the official page: https://www.bioinformatics.babraham.ac.uk/projects/fastqc/
2. Right-click the zip → **Extract all**.
3. FastQC needs **Java 8 or newer**. To check, open Command Prompt and type `java -version`.
4. Double-click `run_fastqc.bat`, then **File → Open** and choose `heat1_sample.fastq.gz`.

### Blank window? (FastQC 0.13.0 on Windows)
If the window goes blank after File → Open, and the black window shows
`ClassNotFoundException: org.apache.commons.compress.compressors.bzip2.BZip2CompressorInputStream`,
the start-up file `run_fastqc.bat` still points to old helper files that are no longer in the folder.

**A workaround that worked on our Windows laptop** (not an official fix; check the FastQC page for updates):
open `run_fastqc.bat` in Notepad, replace the `java …` line with this one, save, and double-click it again.

```
java -Xmx250m -classpath .;htsjdk.jar;commons-io-2.22.0.jar;commons-compress-1.28.0.jar;cisd-jhdf5.jar uk.ac.babraham.FastQC.FastQCApplication %*
```

The `.jar` names must match the files in your FastQC folder. If your version has different numbers, use those.

## 3. Command line (Linux, Mac, or WSL on Windows)
fastp has no official Windows version. On Windows, use the Windows Subsystem for Linux (WSL).
The same commands are in [`commands.sh`](commands.sh).

```bash
# install both tools (conda also installs Java)
conda install -c conda-forge -c bioconda fastqc fastp

# 1. check the raw reads (in FastQC 0.13.0 use --outdir; the folder must exist)
mkdir qc_before qc_after
fastqc heat1_sample.fastq.gz --outdir qc_before/

# 2. clean the reads
fastp -i heat1_sample.fastq.gz -o heat1_sample.trimmed.fastq.gz \
      --adapter_sequence AGATCGGAAGAGC --cut_tail --cut_mean_quality 20 \
      --length_required 36 -h fastp_report.html -j fastp_report.json

# 3. check again
fastqc heat1_sample.trimmed.fastq.gz --outdir qc_after/
```

Tested with FastQC 0.13.0 and fastp 1.4.0. Options can change between versions, so check `fastqc --help` and `fastp --help`.

## 4. What you should see
| | Before | After fastp |
|---|---|---|
| Reads | 285,715 | 283,666 (99.3% kept) |
| Letters at Q30 or better | 93.2% | 95.3% |
| Weakest 10% of reads at letter 100 | Q17 | Q29 |
| Adapter content (end of reads) | 0.9% | 0% |

FastQC flags on the raw reads:
- FAIL: Per base sequence content (first ~10 letters).
- WARN: Per sequence GC content.
- WARN: Sequence Duplication Levels.

These flags are common in RNA-seq, but check each plot. After trimming, a new WARN appears for Sequence Length Distribution. That's expected, because trimmed reads have different lengths.

## 5. AI prompts from the video
Change the details to your own data. AI can make mistakes, so check every command against the tool's own help page.

**A – explain an error**
```
I'm running FastQC 0.13.0 on Windows with run_fastqc.bat. When I open a file the window goes blank and this error appears:
Caused by: java.lang.ClassNotFoundException: org.apache.commons.compress.compressors.bzip2.BZip2CompressorInputStream
What does this error mean, and what should I check? Answer in simple words.
```

**B – read my FastQC report**
```
These are my FastQC results for RNA-seq reads (Illumina, single-end, 100 letters long):
PASS Basic Statistics
PASS Per base sequence quality
PASS Per tile sequence quality
PASS Per sequence quality scores
FAIL Per base sequence content
WARN Per sequence GC content
PASS Per base N content
PASS Sequence Length Distribution
WARN Sequence Duplication Levels
PASS Overrepresented sequences
PASS Adapter Content
Which of these are real problems and which are common in RNA-seq? One short line for each, in simple words. What should I look at more closely?
```

**C – write my cleaning command**
```
Write a fastp command for single-end, 100-letter Illumina RNA-seq reads in the file heat1_sample.fastq.gz.
I want to: remove the Illumina adapter (AGATCGGAAGAGC), trim weak letters from the end of each read below quality 20, remove reads shorter than 36 letters, and save an HTML and a JSON report.
Name the output heat1_sample.trimmed.fastq.gz. Explain each option in one short line.
```

## Tools and papers
- FastQC – Babraham Bioinformatics: https://www.bioinformatics.babraham.ac.uk/projects/fastqc/
- fastp – Chen S et al. (2018) Bioinformatics 34:i884–i890. https://doi.org/10.1093/bioinformatics/bty560
- To trim or not to trim: Liao Y, Shi W (2020) NAR Genomics and Bioinformatics 2:lqaa068. https://doi.org/10.1093/nargab/lqaa068

*Example data for learning. AgriWorldX – if this helped, please like and subscribe on YouTube: [@AgriworldX](https://www.youtube.com/@AgriworldX)*
