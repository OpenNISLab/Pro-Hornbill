# Hornbill tag firmware

The [main program](main.c) targets the MSP430FR2433. It configures the DAC and ADC, schedules acquisition with a timer, and prepares the data for NFC readout. See the [tag schematic](../02_hardware/circuit/hornbill_schematic.pdf) for the circuit and [Board.h](Board.h) for the board definitions.

## Build in Code Composer Studio

1. Use a CCS installation with MSP430 device support. The project metadata records CCS 12.4.0 and TI MSP430 compiler 21.6.1.LTS.
2. Choose **Project → Import CCS Projects** and select this folder. Import `hornbill_msp430fr2433` into a fresh workspace.
3. Select **Debug** and check the target [MSP430FR2433.ccxml](targetConfigs/MSP430FR2433.ccxml), [linker file](lnk_msp430fr2433.cmd), and [DriverLib include directory](driverlib/MSP430FR2xx_4xx/).
4. Choose **Project → Build Project**. CCS generates the makefiles, object files, and executable in `Debug/`.

The original archive included an MSP430FR4133 setting in its Release configuration and project metadata. Both build configurations now target the MSP430FR2433 used by `main.c`. Check the physical board and debug connection before programming a device. The offline classification test does not exercise this firmware.
