# Pro-Hornbill

<img align="right" src="docs/images/logo.png" width="108" alt="Hornbill logo">

This repository contains the open-source code, measurement data and hardware designs for our ACM MobiCom 2024 paper "[Hornbill: A Portable, Touchless, and Battery-Free Electrochemical Bio-tag for Multi-pesticide Detection](https://doi.org/10.1145/3636534.3690693)".

[![DOI](https://zenodo.org/badge/DOI/10.1145/3636534.3690693.svg)](https://doi.org/10.1145/3636534.3690693)

## Abstract
> Hornbill is a portable, battery-free electrochemical bio-tag for sensing pesticide residues. A smartphone supplies power to the tag through near-field communication (NFC) and reads the current traces from two enzyme channels.

> The basic idea of Hornbill is to use the different ways in which pesticides inhibit two enzymes. Two pesticides may produce similar changes in peak current on one channel but different changes on the other. We compare each channel with its blank and combine the two current changes into a fingerprint. The MATLAB implementation matches this fingerprint to a reference library of known pesticides and concentrations.

## Overview
![Overview of the Hornbill sensing interface, measurement circuit and NFC reader](./docs/images/overview.png)

## Quick Start

### 1. Environment installation
To run the offline example with the supplied data, you need the following software.

- MATLAB with [Signal Processing Toolbox](https://www.mathworks.com/products/signal.html). We used MATLAB R2021b and R2024b on Windows.
- [Git](https://git-scm.com/downloads) to clone the repository. You can also [download the ZIP archive](https://github.com/OpenNISLab/Pro-Hornbill/archive/refs/heads/main.zip) and extract it.

#### 1.1 Clone the repository
```sh
# Clone the GitHub repository
git clone https://github.com/OpenNISLab/Pro-Hornbill.git
cd Pro-Hornbill
```

#### 1.2 Set up MATLAB
Set the MATLAB **Current Folder** to the repository root, where you can see `00_hornbill_dataset` and `01_classification`. Run the following commands in the Command Window.

```matlab
% Add the classification code and check the toolbox path
addpath('01_classification')
which findpeaks
```

If MATLAB cannot locate `findpeaks`, check your Signal Processing Toolbox installation. You can run Sections 3.1–3.3 without a tag, phone or cloud account.

### 2. Download datasets
The [dataset](./00_hornbill_dataset/ "Hornbill DPV recordings") is included in the repository. Clone the repository or download the ZIP archive to run the MATLAB example.

**Training.** We use a CHI620E electrochemical workstation to record reference curves by differential pulse voltammetry (DPV). As described in Section 4 of our [MobiCom paper](https://doi.org/10.1145/3636534.3690693), we prepared five concentrations of each of [nine pesticides](./00_hornbill_dataset/README.md#pesticide-codes) by successive 100-fold dilution (10⁻⁷, 10⁻⁹, 10⁻¹¹, 10⁻¹³ and 10⁻¹⁵ mol/L). MATLAB combines the AChE and BChE responses from [`reference/`](./00_hornbill_dataset/reference/) into a library of 45 fingerprints, one for each pesticide and concentration pair.

**Testing with Hornbill.** The Hornbill tag measures the sample on both enzyme channels. An NFC-enabled smartphone powers the tag and reads the two current curves. For the evaluation in Section 5.1 of the paper, we took three one-minute measurements for each of the 45 combinations, for a total of 135 tag measurements.

**Cloud analysis.** In the full prototype, the [Android app](./04_nfc_app/pages/tabbar/start.vue) uploads the measurements to our cloud service. The cloud model analyzes the two curves and returns a preliminary estimate of the pesticide type and concentration.

**Files for the MATLAB example.** [`test/`](./00_hornbill_dataset/test/) contains 45 pairs of repeat scans for local fingerprint matching. The [demo](./00_hornbill_dataset/demo/) uses one of these pairs. The [acquisition guide](./00_hornbill_dataset/README.md#how-we-collected-the-traces) describes the source of these recordings, and the [manifest](./00_hornbill_dataset/manifest.csv) lists their original filenames.

```text
00_hornbill_dataset/
├─reference/                 45 pairs of reference scans
├─test/                      45 pairs for offline matching
├─demo/                      One pair from test/
│  └─ace/
│     ├─b/                   AChE channel
│     │  ├─1e-07.txt         Sample at 10⁻⁷ mol/L
│     │  └─blank.txt         Matching blank
│     └─d/                   BChE channel
│        ├─1e-07.txt
│        └─blank.txt
└─manifest.csv
```

To build your own reference library, follow the [DPV settings](./00_hornbill_dataset/README.md#how-we-collected-the-traces) and [file preparation guide](./00_hornbill_dataset/README.md#prepare-your-own-files). For measurements with a Hornbill tag, see [Section 3.4](#34-using-the-nfc-tag).

### 3. Step-by-Step Instructions
*Hornbill is a research prototype. If you encounter a problem, please [open an issue](https://github.com/OpenNISLab/Pro-Hornbill/issues) with steps to reproduce it.*

#### 3.1 Data preprocessing
* *Channel pairing.* Open the [four example files](./00_hornbill_dataset/README.md#pair-the-files) for acephate. Channel B uses acetylcholinesterase (AChE) and channel D uses butyrylcholinesterase (BChE). Each channel has a sample and a blank.
* *Peak extraction.* [run_hornbill.m](./01_classification/run_hornbill.m) reads the current column below `Potential/V, Current/A` and selects the last local peak in each trace.

```matlab
% Run the complete workflow for the example pair
[demoResult, reference, sample] = run_hornbill('demo');
```

#### 3.2 Feature extraction
For each channel, we subtract the sample peak from the blank peak and set negative differences to zero. The two current changes, `B_A` and `D_A`, give the coordinates of the fingerprint in amperes.

```matlab
% Inspect the sample fingerprint and the reference library
sample(:, {'B_A','D_A'})
reference(:, {'Pesticide','MolPerL','B_A','D_A'})
```

#### 3.3 Fingerprint matching
The classifier adds the absolute differences along the B and D channels for each reference point. It returns the pesticide and concentration of the nearest point. The possible matches are limited to the entries in the reference library.

&#9733; Single sample.
```matlab
% Inspect the selected reference label and its distance from the sample
demoResult(:, {'PredictedPesticide','PredictedMolPerL','Distance_A'})
```

&#9733; Offline matching with all example pairs.
```matlab
% Process the paired recordings in 00_hornbill_dataset/test
[results, reference, queries] = run_hornbill('test');
```

#### 3.4 Using the NFC tag
&#9733; Hardware and firmware.

**Hornbill circuit schematic** · [View PDF](./02_hardware/circuit/hornbill_schematic.pdf)

Trace the two working electrodes (`WE1` and `WE2`) from connector `FPC1` to the potentiostat. The two readout channels connect to `ADCIN1` and `ADCIN2` on the MSP430.

[![Hornbill circuit schematic showing the MSP430, NFC interface, power supply, DAC, potentiostat and electrode connector](./docs/images/hornbill_schematic.png)](./02_hardware/circuit/hornbill_schematic.pdf)

**Interdigitated microelectrode (IME) layout** · [View PDF](./02_hardware/electrodes/ime.pdf) · [DWG source](./02_hardware/electrodes/ime.dwg)

The drawing shows the two sensing areas, finger spacing and contact layout. Check the dimensions against your electrode before connecting it to the board.

<p align="center">
  <a href="./02_hardware/electrodes/ime.pdf"><img src="./docs/images/ime_landscape.png" width="460" alt="Dimensioned drawing of the Hornbill interdigitated microelectrode with two sensing areas and four contacts"></a>
</p>

Follow the [firmware guide](./03_firmware/README.md) to import and build the MSP430FR2433 project in Code Composer Studio.

&#9733; Android application.

Follow the [NFC reader guide](./04_nfc_app/README.md#project-setup) to configure HBuilderX, a uniCloud development space and an NFC-enabled Android phone. Check the [NFC message format](./04_nfc_app/README.md#before-using-a-tag) before measuring. The app sends text settings while the firmware reads fixed byte positions. Verify the applied potential and readout scale on your board.

&#9733; Sample preparation and readout.

* In [Section 5.1 of the paper](https://doi.org/10.1145/3636534.3690693), we applied 20 µL of pesticide solution to the interdigitated microelectrode, waited five minutes and added 20 µL of acetylthiocholine iodide (ATCI) solution.
* Enable NFC and position the phone over the tag. Open [Setting](./04_nfc_app/pages/tabbar/setting.vue), enter the potential range, increment, pulse amplitude and sensitivity, then choose **Save**. Confirm that the tag received the settings.
* Keep the phone aligned through the countdown and [readout](./04_nfc_app/pages/tabbar/start.vue). The app uploads the curves to the [cloud backend](./04_nfc_app/uniCloud-aliyun/cloudfunctions/usemall/controller/app/mp.js) and displays the recorded traces. **History data** lists earlier records. **Start** retrieves the latest stored record.

![Hornbill tag and smartphone in use](./docs/images/applications.png)

### Contributors

[@Guorong-He](https://github.com/Guorong-He).
[@ChaoZheng109](https://github.com/ChaoZheng109).
[@longsslz](https://github.com/longsslz).
