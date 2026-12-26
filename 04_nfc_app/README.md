# Hornbill NFC reader

The Android application uses uni-app, the [NFC adapter](js_sdk/hexiii-nfc/hexiii-nfc.js), and a uniCloud backend. The [offline MATLAB example](../README.md#quick-start) runs independently.

## Before using a tag

The offline example is the tested path for replaying the data. For hardware development, check the following interfaces first.

- **Settings.** The app sends a text payload such as `a[0.4,0.9,0.005,0.05,Default]`. The [firmware](../03_firmware/main.c) reads individual bytes as DAC settings. Confirm the encoding and the resulting DAC values on a test device before taking measurements.
- **Readout.** The firmware packages 50 points per NFC message in the supplied configuration. The CHI620E files have 125 points per channel. They use different sampling and scaling conventions.
- **Storage.** Use an isolated development space with disposable records. Do not use **Delete** or **Download** during evaluation. Verify record selection and configure your own export destination before enabling either operation.

## Project setup

1. Import this directory into HBuilderX as a uni-app project. Open [manifest.json](manifest.json), select your own DCloud AppID, and check the Android NFC permission. Keep the icons in `unpackage/res/icons/` because the manifest refers to them.
2. Associate [uniCloud-aliyun](uniCloud-aliyun/) with your own development space. Create the `nfc_data` collection using [its schema](uniCloud-aliyun/database/nfc_data.schema.json). Review access rules for your deployment.
3. Inspect [the measurement controller](uniCloud-aliyun/cloudfunctions/usemall/controller/app/mp.js) and the `usemall` function's [local dependencies](uniCloud-aliyun/cloudfunctions/usemall/package.json). Check access controls and limit deployment to the measurement functions and required common modules in your test space. The measurement routes are `app/mp/add`, `app/mp/update`, `app/mp/get`, and `app/mp/list`.
4. The bundled template includes optional cloud services. For services you enable, copy the relevant `config.example.json` to `config.json` under [uni-config-center](uniCloud-aliyun/cloudfunctions/common/uni-config-center/), then supply your own settings locally. Keep credentials and signing keys outside version control.
5. Build the Android app with HBuilderX and your own signing configuration. Use a physical NFC-enabled phone for tag operations.

## Measurement flow

1. Open **[Setting](pages/tabbar/setting.vue)**, enter the settings and choose **Save**. The app prepares an NFC write and requests a cloud record in the write callback. Check that the tag actually received the settings.
2. After the [countdown](pages/tabbar/countdown.vue), the app opens the [trace view](pages/tabbar/start.vue) with the new record ID. This path requests the NFC reading and updates that record.
3. **Start** on the home screen requests the latest cloud record. It does not initiate a new scan. **[History data](pages/tabbar/history.vue)** lists earlier records.

The stored phone payload and the CHI620E text exports use different formats. The MATLAB classifier expects a pair of channel traces with corresponding blanks.

The [original Chinese setup notes](docs/setup_legacy_zh.md) describe the broader application template. Historical APKs are available in the [original release directory](https://github.com/OpenNISLab/Pro-Hornbill/tree/035ca12559cc855133a6ad37a7da74d763b581c6/nfc_app/unpackage/release/apk).
