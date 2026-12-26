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

The offline example requires MATLAB and Signal Processing Toolbox (`findpeaks`). We tested it on Windows with MATLAB R2021b. You can run it without a tag, a phone, or a cloud account.

Open the repository root in MATLAB and run the following commands.

```matlab
addpath('01_classification')
demo = run_hornbill('demo');
```

The example uses two traces for acephate at 10⁻⁷ mol/L and their corresponding blanks. The predicted pesticide should be `ace` and the predicted concentration should be `1e-07` mol/L. See [Section 3.4](#34-hardware-firmware-and-nfc-application) for the equipment and software used with a physical tag.

### 2. Download datasets

Cloning the repository also downloads the [DPV measurements](00_hornbill_dataset/). Each differential pulse voltammetry (DPV) file contains the original instrument header followed by 125 potential–current pairs in volts and amperes.

```text
00_hornbill_dataset/
├── reference/      45 paired measurements and 18 blank traces
├── test/           45 paired measurements and 18 blank traces
├── demo/            1 paired measurement and 2 blanks copied from test/
└── manifest.csv    Original paths and SHA-256 checksums for all 220 files
```

The reference and test sets each cover nine pesticides at 10⁻⁷, 10⁻⁹, 10⁻¹¹, 10⁻¹³, and 10⁻¹⁵ mol/L. Each pair consists of one B trace and one D trace. The two sets share the same 18 blanks. Count each test pair once, and exclude the demo from the test total. The [dataset guide](00_hornbill_dataset/README.md) lists all pesticide codes and maps each file to its original name.

### 3. Step-by-Step Instructions

#### 3.1 Data preprocessing

[`run_hornbill.m`](01_classification/run_hornbill.m) reads the current column after the `Potential/V, Current/A` header. It selects the **last local peak** in each trace, following the original MATLAB implementation. For each pesticide and channel, the script subtracts the sample peak from the blank peak and clips negative differences to zero.

For example, the B component of the demo uses [this blank](00_hornbill_dataset/demo/ace/b/blank.txt) and [this sample](00_hornbill_dataset/demo/ace/b/1e-07.txt). The same calculation on channel D completes the pair.

#### 3.2 Fingerprint construction and matching

Each reference row stores the two current differences, the pesticide code, and the concentration. For a query pair, the classifier sums the absolute differences on B and D and returns the label of the nearest reference row. Building the 45-row reference table is the only fitting step.

```matlab
[results, reference, queries] = run_hornbill('test');
reference(1:5,:)                      % Five concentrations of acephate
results(~results.JointMatch,:)        % Inspect the four mismatches
```

#### 3.3 Testing

```matlab
test_hornbill
```

This checks the demo and every row of the [expected predictions](01_classification/expected_predictions.csv). On the bundled test set, the two scores answer different questions.

| What must match? | Correct pairs | Accuracy |
| --- | ---: | ---: |
| Pesticide type | 42 / 45 | 93.33% |
| Both pesticide type and concentration | 41 / 45 | 91.11% |

For example, one chlorpyrifos sample at 10⁻⁷ mol/L is classified as chlorpyrifos at 10⁻⁹ mol/L. It counts toward the first score only. The second score corresponds to the original script's `result`. These 45 pairs provide a check on the released code. Section 5.1 of the paper evaluates three measurements per pesticide and concentration, totaling 135 measurements.

#### 3.4 Hardware, firmware, and NFC application

| Component | Files | How to get started |
| --- | --- | --- |
| Electrodes and circuit | [IME drawing](02_hardware/electrodes/ime.pdf) · [DWG source](02_hardware/electrodes/ime.dwg) · [Schematic](02_hardware/circuit/hornbill_schematic.pdf) | Use the drawings to identify the electrode layout and connections to the tag. |
| MSP430 firmware | [CCS project](03_firmware/) · [main.c](03_firmware/main.c) | Import the project into TI Code Composer Studio. Select MSP430FR2433 and build the Debug configuration. The project records CCS 12.4.0 and TI MSP430 compiler 21.6.1.LTS. |
| Android reader | [uni-app project](04_nfc_app/) · [Setup guide](04_nfc_app/README.md) | Open the project in HBuilderX, configure your own uniCloud environment, and use an NFC-enabled Android phone. |

The phone application configures measurements, reads the tag, and displays traces. The MATLAB example processes the supplied instrument exports separately. A phone record needs conversion to the paired trace format before it can be used with the offline reader.

### Contributors

[@Guorong-He](https://github.com/Guorong-He) · [@ChaoZheng109](https://github.com/ChaoZheng109) · [@longsslz](https://github.com/longsslz)
