# Hornbill NFC reader

The Android application uses uni-app, the [NFC adapter](js_sdk/hexiii-nfc/hexiii-nfc.js), and a uniCloud backend. The [offline MATLAB example](../README.md#quick-start) runs independently.

## Project setup

1. Import this directory into HBuilderX as a uni-app project. Open [manifest.json](manifest.json), select your own DCloud AppID, and check the Android NFC permission. Keep the icons in `unpackage/res/icons/` because the manifest refers to them.
2. Associate [uniCloud-aliyun](uniCloud-aliyun/) with your own development space. Create the `nfc_data` collection using [its schema](uniCloud-aliyun/database/nfc_data.schema.json). Review access rules for your deployment.
3. Inspect [the measurement controller](uniCloud-aliyun/cloudfunctions/usemall/controller/app/mp.js) and the `usemall` function's [local dependencies](uniCloud-aliyun/cloudfunctions/usemall/package.json). Deploy the function and required common modules to the same space. The measurement routes are `app/mp/add`, `app/mp/update`, `app/mp/get`, and `app/mp/list`.
4. The bundled template includes optional cloud services. For services you enable, copy the relevant `config.example.json` to `config.json` under [uni-config-center](uniCloud-aliyun/cloudfunctions/common/uni-config-center/), then supply your own settings locally. Keep credentials and signing keys outside version control.
5. Build the Android app with HBuilderX and your own signing configuration. Use a physical NFC-enabled phone for tag operations.

## Measurement flow

- **[Setting](pages/tabbar/setting.vue)** writes the initial potential, final potential, increment, amplitude, and sensitivity to the tag. Saving creates a measurement record.
- **[Start](pages/tabbar/start.vue)** displays the current trace. During a measurement, the reader retrieves the NFC payload and updates the corresponding record.
- **[History data](pages/tabbar/history.vue)** lists saved records for review.

The stored phone payload and the CHI620E text exports use different formats. The MATLAB classifier expects a pair of channel traces with corresponding blanks.

The [original Chinese setup notes](docs/setup_legacy_zh.md) describe the broader application template. Historical APKs are available in the [original release directory](https://github.com/OpenNISLab/Pro-Hornbill/tree/035ca12559cc855133a6ad37a7da74d763b581c6/nfc_app/unpackage/release/apk).
