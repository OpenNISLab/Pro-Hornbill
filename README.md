# Pro-Hornbill

<img align="right" src="docs/images/logo.png" width="108" alt="Hornbill logo">

Hornbill is a research prototype for sensing pesticide residues. A phone powers a battery-free electrochemical tag over NFC and reads two current traces. The method uses the response of two enzymes to compare a sample with known pesticide and concentration pairs.

**ACM MobiCom 2024** · [Hornbill: A Portable, Touchless, and Battery-Free Electrochemical Bio-tag for Multi-pesticide Detection](https://doi.org/10.1145/3636534.3690693)

[Run the MATLAB example](#quick-start) · [Collect workstation data](#collect-workstation-data) · [Use the NFC tag](#use-the-nfc-tag)

## How Hornbill works

Two pesticides can produce similar changes in the current of one enzyme channel. They may affect a second enzyme differently. Hornbill uses both responses to describe a sample.

![Hornbill sensing interface, measurement circuit and NFC reader](docs/images/overview.png)

1. **Measure the enzyme response.** The two channels use acetylcholinesterase (AChE, B) and butyrylcholinesterase (BChE, D). Pesticides can inhibit these enzymes. After adding the substrate, the electrochemical measurement captures how the current changes as the potential varies.
2. **Compare each channel with its blank.** A blank provides a baseline without the pesticide. The MATLAB example takes the last local peak of each trace and calculates `max(0, blank peak − sample peak)` separately for B and D.
3. **Match the two responses.** The B-channel change gives the horizontal coordinate of a point and the D-channel change gives its vertical coordinate. Each reference point represents a known pesticide and concentration. The [classifier](01_classification/run_hornbill.m) adds the absolute differences along the two axes and returns the pesticide and concentration of the nearest reference point.

The library covers nine pesticides at five concentration levels. The code selects from these entries, with no separate category for an unknown substance or estimate between concentration levels.

## Quick Start

Use the included workstation recordings to follow the calculation without a tag, phone or cloud account. You need MATLAB with Signal Processing Toolbox.

Clone the repository in a terminal.

```sh
git clone https://github.com/OpenNISLab/Pro-Hornbill.git
cd Pro-Hornbill
```

In MATLAB, set **Current Folder** to `Pro-Hornbill`, the folder containing `00_hornbill_dataset` and `01_classification`. Run the following in the Command Window.

```matlab
addpath('01_classification')
which findpeaks
[demoResult, reference, sample] = run_hornbill('demo');
sample(:, {'B_A','D_A'})
demoResult(:, {'PredictedPesticide','PredictedMolPerL','Distance_A'})
```

If `which findpeaks` returns no path, check your Signal Processing Toolbox installation. Open the [four input files](00_hornbill_dataset/README.md#pair-the-files) alongside the output. `B_A` and `D_A` are the two peak changes in amperes. `Distance_A` is the distance to the selected reference point. Use the [code table](00_hornbill_dataset/README.md#pesticide-codes) to look up a pesticide name.

To process the complete set of labeled pairs, run `[results, reference, queries] = run_hornbill('test');`. The demo reuses one of these pairs.

**Scope of the example.** The script selects blanks by the known pesticide directory. The two sets share blanks and contain closely spaced repeat scans. This example shows how to process labeled recordings. To evaluate unknown samples, bind blanks to electrodes or batches before revealing sample identities and use a separate acquisition series.

## Collect workstation data

The [dataset](00_hornbill_dataset/) contains differential pulse voltammetry (DPV) scans exported by a CHI620E workstation. The phone and tag use a separate acquisition path.

1. Record the sample ID, electrode, enzyme channel and corresponding blank. Keep the two channel labels with the files.
2. Configure DPV using the [workstation settings](00_hornbill_dataset/README.md#how-we-collected-the-traces). The archived scans use a programmed range of 0.400–0.900 V and a 4 mV increment.
3. Export potential in volts and current in amperes. Keep the original scans and use a working copy to [prepare files for MATLAB](00_hornbill_dataset/README.md#prepare-your-own-files).

## Use the NFC tag

The research prototype combines a sensing electrode, an MSP430 measurement board and an NFC-enabled Android phone. The phone supplies power and displays the two traces. Classification in this repository runs separately in MATLAB.

| Component | Setup |
| --- | --- |
| Electrode and board | Check the [electrode drawing](02_hardware/electrodes/ime.pdf), [DWG source](02_hardware/electrodes/ime.dwg) and [circuit schematic](02_hardware/circuit/hornbill_schematic.pdf) against your board. |
| Firmware | Follow the [Code Composer Studio guide](03_firmware/README.md) to build the MSP430FR2433 project. |
| Android reader | Follow the [HBuilderX and uniCloud guide](04_nfc_app/README.md) to configure the app and a development space. |

**Before measuring**, verify the [NFC message format](04_nfc_app/README.md#before-using-a-tag) on your hardware. The app sends text settings, while the firmware reads fixed byte positions. Confirm the applied potential and readout scale before relying on the displayed trace.

### From sample to phone

1. **Prepare the tag.** The protocol in [Section 5.1 of the paper](https://doi.org/10.1145/3636534.3690693) used 20 µL of pesticide solution on the interdigitated microelectrode, a five-minute incubation and then 20 µL of acetylthiocholine iodide (ATCI) solution.
2. **Configure a measurement.** Enable NFC and position the phone over the tag. Open **Setting**, enter the potential range, increment, pulse amplitude and sensitivity, then choose **Save**. Confirm that the tag received the settings.
3. **Read the traces.** Keep the phone aligned with the tag through the countdown and readout. The app opens the trace view for the new record. Use **History data** to revisit a record. **Start** on the home screen retrieves the latest stored record.

The NFC payload differs from the CHI620E export in format, sampling and scale. The repository does not include a converter from phone records to MATLAB input files.

![Illustrations of the smartphone and Hornbill tag in use](docs/images/applications.png)

## Contributors

[@Guorong-He](https://github.com/Guorong-He) · [@ChaoZheng109](https://github.com/ChaoZheng109) · [@longsslz](https://github.com/longsslz)
