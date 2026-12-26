# Hornbill measurement data

## How we collected the traces

The archive contains CHI620E differential pulse voltammetry (DPV) scans dated January 9 to February 2, 2024. Each pesticide series has five concentration levels and a blank for each enzyme channel. The [NFC tag protocol](../README.md#from-sample-to-phone) is a separate experiment. Its phone records are outside this archive.

To record comparable traces, select DPV on the workstation and check the settings below against the exported header.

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

## Prepare your own files

1. Record a blank for each channel and keep its ID with the electrode and batch records. Give each sample a unique ID and record the channel, acquisition time and run number. For blinded work, assign blanks before revealing the sample labels.
2. Export each scan as a text file. Preserve the original files. In a separate working copy, keep the exact header `Potential/V, Current/A` and one comma-separated pair of numeric values per line below it. Use volts and amperes, with no additional columns or trailing notes. Compare the layout with [this export](demo/ace/b/1e-07.txt).
3. To try one **labeled** acephate example at 10⁻⁷ mol/L, use a separate copy of the repository. Place the B and D recordings and their corresponding blanks in the four `demo/` paths below. Run `run_hornbill('demo')` from the [Quick Start](../README.md#quick-start). Keep `reference/` intact if you want to compare against the supplied library.

The [MATLAB loader](../01_classification/run_hornbill.m) expects the listed pesticide codes, concentrations and folder layout. The demo is configured for `ace` at `1e-07`. For different labels, change the loader in your working copy so that the directory names and metadata describe the actual sample. For an unknown sample, choose the blank by its recorded ID independently of the pesticide label. The supplied loader does not implement that workflow.

## Pair the files

A single example uses one sample scan and one blank per channel. Paths below are relative to `00_hornbill_dataset/`.

| Channel | Sample | Blank |
| --- | --- | --- |
| B (AChE) | [demo/ace/b/1e-07.txt](demo/ace/b/1e-07.txt) | [demo/ace/b/blank.txt](demo/ace/b/blank.txt) |
| D (BChE) | [demo/ace/d/1e-07.txt](demo/ace/d/1e-07.txt) | [demo/ace/d/blank.txt](demo/ace/d/blank.txt) |

The directory names identify the channels. The exported headers identify the instrument and scan settings. The archive pairs B and D by pesticide and concentration. The two channels were recorded on different dates for 30 of the 45 test pairs.

For each channel, the script subtracts the last local peak of the sample from the last local peak of its blank and sets negative differences to zero. `B_A` and `D_A` store these differences in amperes. The script uses the known pesticide directory to select the blanks and compares the resulting pair with the reference library.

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

Of the 220 files, 198 have distinct contents. Each of the 18 blanks is shared between reference and test. All four demo files are identical to their test counterparts.

For each of the 90 nonblank test traces, the corresponding reference file has a distinct current series and a timestamp 69 or 70 seconds later. Treat these as closely spaced repeat scans. Use a separate acquisition series to evaluate performance on new batches or days.

## Verify the files

Run this optional PowerShell check from the root of an unmodified clone. It compares the 220 archived exports with the manifest. Files replaced with your own recordings will have different checksums.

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
