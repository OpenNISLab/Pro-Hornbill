# Pro-Hornbill

<img align="right" src="docs/images/logo.png" width="108" alt="Hornbill logo">

This repository contains the measurement data, MATLAB classifier, hardware designs, firmware, and Android NFC application for the ACM MobiCom 2024 paper **[Hornbill: A Portable, Touchless, and Battery-Free Electrochemical Bio-tag for Multi-pesticide Detection](https://doi.org/10.1145/3636534.3690693)**.

[![Paper DOI](https://img.shields.io/badge/DOI-10.1145%2F3636534.3690693-006D77)](https://doi.org/10.1145/3636534.3690693)

## Abstract

> A single enzyme can respond to several pesticides. Hornbill uses two enzymes, acetylcholinesterase (AChE) and butyrylcholinesterase (BChE), to distinguish pesticides that produce similar responses on one channel. The change in peak current on each channel gives one coordinate of a two-dimensional fingerprint.
>
> A smartphone powers the tag through NFC and reads the electrochemical measurements. The tag combines interdigitated microelectrodes with a low-power measurement circuit. Across nine pesticides and five concentration levels, the paper reports a mean pesticide identification accuracy of 93%.

## Overview

![Hornbill system overview, from the electrochemical sensing interface to the NFC reader](docs/images/overview.png)

![Application scenarios for the smartphone-powered Hornbill tag](docs/images/applications.png)

## Quick Start

### 1. Environment installation

#### 1.1 Clone the repository

```sh
git clone https://github.com/OpenNISLab/Pro-Hornbill.git
cd Pro-Hornbill
```

#### 1.2 Set up MATLAB

The offline example needs MATLAB and Signal Processing Toolbox. We ran the following commands on Windows with MATLAB R2021b and R2024b. No tag, phone, or cloud account is required.

Set MATLAB's **Current Folder** to the directory containing `00_hornbill_dataset` and `01_classification`. Run these commands in the MATLAB Command Window.

```matlab
addpath('01_classification')
which findpeaks
demoResult = run_hornbill('demo');
test_hornbill
```

If `which findpeaks` cannot locate the function, check that Signal Processing Toolbox is installed and licensed. The demo should identify acephate (`ace`) at 10⁻⁷ mol/L. The test displays four expected mismatches and ends with `All Hornbill checks passed.` The demo is one example from the test set.

### 2. Download datasets

The [experimental data](00_hornbill_dataset/) are included in the clone. We used a CHI620E electrochemical workstation to record differential pulse voltammetry (DPV) curves from January 9 to February 2, 2024. Each scan covers a programmed range of 0.400–0.900 V in 4 mV increments. The instrument exported 125 potential–current readings per file, starting at 0.404 V.

For each pesticide and concentration, we paired a trace from each enzyme channel and used a blank for each channel to measure the change in peak current. The [acquisition guide](00_hornbill_dataset/README.md#how-we-collected-the-traces) gives the pulse settings, an example with timestamps, and the relationship between these files and the NFC experiments in the paper.

```text
00_hornbill_dataset/
├── reference/      45 pairs of sample traces and 18 blanks
├── test/           45 pairs of sample traces and 18 blanks
├── demo/            1 sample pair and 2 blanks copied from test/
└── manifest.csv    Original paths and SHA-256 checksums for all 220 files
```

The reference and test sets each cover nine pesticides at 10⁻⁷, 10⁻⁹, 10⁻¹¹, 10⁻¹³, and 10⁻¹⁵ mol/L. For each pesticide, channel, and concentration, the reference scan followed the corresponding test scan by 69–70 seconds. The sets share 18 blank traces. The [manifest](00_hornbill_dataset/manifest.csv) records the original filenames and checksums.

### 3. Step-by-Step Instructions

#### 3.1 Data preprocessing

[`run_hornbill.m`](01_classification/run_hornbill.m) reads the current column after the `Potential/V, Current/A` header. It selects the **last local peak** in each trace, following the original MATLAB implementation. For each pesticide and channel, the script subtracts the sample peak from the blank peak and clips negative differences to zero.

For the demo, the B-channel peak falls from [112.00 µA in the blank](00_hornbill_dataset/demo/ace/b/blank.txt) to [87.93 µA in the sample](00_hornbill_dataset/demo/ace/b/1e-07.txt). The corresponding difference is 24.07 µA. Channel D contributes 33.64 µA. MATLAB stores both values in amperes.

#### 3.2 Fingerprint construction and matching

Each reference row stores the two current differences, the pesticide code, and the concentration. For a query pair, the classifier sums the absolute differences on B and D and returns the label of the nearest reference row. There are 45 reference rows and no model weights to train.

```matlab
[results, reference, queries] = run_hornbill('test');
reference(1:5,:)                      % Five concentrations of acephate
results(~results.JointMatch,:)        % Inspect the four mismatches
```

#### 3.3 Testing

Running [`test_hornbill`](01_classification/test_hornbill.m) in Section 1.2 checks the demo and compares the predictions and distances for all 45 pairs with [the expected output](01_classification/expected_predictions.csv). To check the original file contents separately, [verify the checksums](00_hornbill_dataset/README.md#verify-the-files).

| What must match? | Correct pairs | Accuracy |
| --- | ---: | ---: |
| Pesticide type | 42 / 45 | 93.33% |
| Both pesticide type and concentration | 41 / 45 | 91.11% |

For example, one chlorpyrifos sample at 10⁻⁷ mol/L is classified as chlorpyrifos at 10⁻⁹ mol/L. It counts toward the first score only. The second score corresponds to the original script's `result`.

**How to interpret these scores.** The script uses the known pesticide folder to select the corresponding blanks before it compares fingerprints. The scores describe a replay of labeled workstation measurements with shared blanks and closely spaced scans. A blind evaluation would need a blank selected independently of the unknown pesticide and a separate acquisition series.

[Section 5.1 of the paper](https://doi.org/10.1145/3636534.3690693) reports a separate NFC tag evaluation with three measurements per pesticide and concentration (135 in total). The paper reports 93.3% for pesticide type and 81% for joint identification.

#### 3.4 Hardware, firmware, and NFC application

| Component | Files | How to get started |
| --- | --- | --- |
| Electrodes and circuit | [IME drawing](02_hardware/electrodes/ime.pdf) · [DWG source](02_hardware/electrodes/ime.dwg) · [Schematic](02_hardware/circuit/hornbill_schematic.pdf) | Use the drawings to identify the electrode layout and connections to the tag. |
| MSP430 firmware | [CCS project](03_firmware/) · [main.c](03_firmware/main.c) | Import the project into TI Code Composer Studio. Select MSP430FR2433 and build the Debug configuration. The project records CCS 12.4.0 and TI MSP430 compiler 21.6.1.LTS. |
| Android reader | [uni-app project](04_nfc_app/) · [Setup guide](04_nfc_app/README.md) | Read the setup guide before connecting hardware. Use HBuilderX, an isolated uniCloud test space, and an NFC-enabled Android phone. |

The hardware and phone projects are research prototypes. The current app writes text settings, while the firmware reads fixed byte positions. Verify the [NFC message format](04_nfc_app/README.md#before-using-a-tag) before using a physical tag. The offline workflow reads CHI620E files and does not include an NFC-to-MATLAB converter.

### Contributors

[@Guorong-He](https://github.com/Guorong-He) · [@ChaoZheng109](https://github.com/ChaoZheng109) · [@longsslz](https://github.com/longsslz)
