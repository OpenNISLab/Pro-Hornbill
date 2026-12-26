# Hornbill measurement data

## How we collected the traces

We recorded these experimental traces with a CHI620E electrochemical workstation using differential pulse voltammetry (DPV). The instrument headers date the measurements from January 9 to February 2, 2024. We measured the response of each enzyme channel to each pesticide at five concentrations and recorded a blank as the baseline for that channel and pesticide series.

| CHI620E setting | Value in all 220 file headers |
| --- | --- |
| Initial and final potential | 0.400 V and 0.900 V |
| Potential increment | 4 mV |
| Pulse amplitude | 50 mV |
| Pulse width and sampling width | 50 ms and 16.7 ms |
| Pulse period | 500 ms |
| Quiet time | 2 s |
| Sensitivity | 10⁻⁴ A/V |

The instrument exported the acquisition settings and 125 readings per scan. After `Potential/V, Current/A`, the first column runs from 0.404 to 0.900 V in 4 mV steps and the second gives current in amperes. The [classifier](../01_classification/run_hornbill.m) uses the last local peak in the current series. It does not read the instrument's peak summary.

**How this relates to the paper.** The released files contain workstation scans. In the separate tag evaluation in [Section 5.1](https://doi.org/10.1145/3636534.3690693), we applied 20 µL of pesticide solution to the interdigitated microelectrode, waited five minutes, added 20 µL of acetylthiocholine iodide (ATCI), and powered the tag with a phone via NFC. We recorded three one-minute measurements for each pesticide and concentration. Those 135 tag measurements are outside this archive.

## From one trace to one prediction

For acephate at 10⁻⁷ mol/L, the test pair uses four files.

| Channel | Sample | Blank |
| --- | --- | --- |
| B | [test/ace/b/1e-07.txt](test/ace/b/1e-07.txt) | [test/ace/b/blank.txt](test/ace/b/blank.txt) |
| D | [test/ace/d/1e-07.txt](test/ace/d/1e-07.txt) | [test/ace/d/blank.txt](test/ace/d/blank.txt) |

We use the acquisition labels B (AChE) and D (BChE) from the project records. The exported files themselves identify the instrument and scan settings, while the directories identify the channels. We paired the channels by pesticide and concentration. In the test set, 30 of 45 pairs have different acquisition dates for B and D. For this example, the D scan was recorded on January 30 at 21:05:16 and the B scan on January 31 at 11:05:16. The two traces form a single input even though they were recorded separately.

For each channel, the script subtracts the last sample peak from the last blank peak and sets any negative difference to zero. The two differences are `B_A` and `D_A` in amperes. In this example, the D-channel peaks are 103.50 µA (blank) and 69.86 µA (sample), giving 33.64 µA.

Each pesticide directory has a separate blank for each channel. Both the reference and test sets reuse these blanks across five concentrations. The directory label therefore influences baseline selection, even though the nearest-neighbor search compares all 45 reference rows.

## Pesticide codes

| Code | Pesticide | Code | Pesticide | Code | Pesticide |
| --- | --- | --- | --- | --- | --- |
| `ace` | Acephate | `ani` | Anilofos | `chl` | Chlorpyrifos |
| `dim` | Dimethoate | `gly` | Glyphosate | `ipr` | Iprobenfos |
| `met` | Methyl-parathion | `pro` | Profenofos | `tri` | Trichlorfon |

Sample filenames give concentrations in mol/L. For example, `1e-09.txt` denotes 10⁻⁹ mol/L. The five exponents are −7, −9, −11, −13, and −15.

## Original files

| Current folder | Original folder under `ClassificationAlgorithm/` | Sample traces | Blank traces |
| --- | --- | ---: | ---: |
| `reference/` | `Rawdata_8/` | 90 | 18 |
| `test/` | `Rawdata_7/` | 90 | 18 |
| `demo/` | `new/` | 2 | 2 |

The [manifest](manifest.csv) maps each path relative to this directory to its full path in [the original repository](https://github.com/OpenNISLab/Pro-Hornbill/tree/035ca12559cc855133a6ad37a7da74d763b581c6/ClassificationAlgorithm). Its SHA-256 column covers the exact bytes stored in Git. All original suffixes, including the alternate glyphosate filenames, are recorded there.

Of the 220 files, 198 have distinct contents. Each of the 18 blanks is shared between reference and test. All four demo files are identical to their test counterparts. The offline evaluation therefore uses 45 test pairs.

For each of the 90 nonblank test traces, the corresponding reference file has a distinct current series and a timestamp 69 or 70 seconds later. The split tests repeat scans under closely matched conditions. It does not establish generalization to new batches or days.

## Verify the files

From the repository root in PowerShell, run the following optional check. It validates all 220 exports independently of the MATLAB predictions.

```powershell
$root = '00_hornbill_dataset'
$files = Import-Csv (Join-Path $root 'manifest.csv')
if ($files.Count -ne 220) { throw 'Unexpected manifest size' }
foreach ($file in $files) {
    $path = Join-Path $root $file.path
    $hash = Get-FileHash -LiteralPath $path -Algorithm SHA256 -ErrorAction Stop
    if ($hash.Hash -ne $file.sha256) { throw "Checksum mismatch in $path" }
}
'All 220 files match the manifest.'
```
