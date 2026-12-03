# NFC driver research reference

Upstream: https://github.com/arminask/re-NxpNfcClientDriver

Status: source reference only; not merged or compiled.

The upstream project is an unofficial reverse-engineered reconstruction of an x64 NXP Windows NFC client driver. It contains an ARM64 source port, which is not evidence that the hardware works on SM-F900F. Controller identification and I2C/IRQ/power wiring must be verified before an F900F adaptation.

Do not copy reconstructed code into this repository before reviewing licenses and source provenance. Do not add a hardware ID or install its driver without checking F900F hardware.
