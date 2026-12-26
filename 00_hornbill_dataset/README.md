# Hornbill measurement data

Each file is a CHI620E differential pulse voltammetry export. The data follow the line `Potential/V, Current/A`. Each of the 125 rows contains the applied potential (V) and measured current (A). The file header can contain additional peak information. The [classifier](../01_classification/run_hornbill.m) finds local peaks directly in the current samples.

## From one trace to one prediction

For acephate at 10⁻⁷ mol/L, the test pair uses four files.

| Channel | Sample | Blank |
| --- | --- | --- |
| B | [test/ace/b/1e-07.txt](test/ace/b/1e-07.txt) | [test/ace/b/blank.txt](test/ace/b/blank.txt) |
| D | [test/ace/d/1e-07.txt](test/ace/d/1e-07.txt) | [test/ace/d/blank.txt](test/ace/d/blank.txt) |

The B and D directories preserve the channel labels used during acquisition. The classifier uses the same channel order in both sets. Each blank is reused across the five concentrations of its pesticide and channel. In MATLAB, `B_A` and `D_A` are the blank-corrected peak differences in amperes.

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
