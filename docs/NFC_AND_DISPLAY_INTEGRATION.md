# WINNER Windows ARM64 — NFC and display source integration

Target: Samsung Galaxy Fold SM-F900F (winner), Qualcomm SM8150. This document registers upstream references; it does not claim that Windows drivers or panel configurations are functional.

## NFC — reverse-engineered NXP client reference

Source: https://github.com/arminask/re-NxpNfcClientDriver

This is an unofficial reconstructed driver from an x64 DLL and PDB, **not** an NXP-authorized source release or a clean-room implementation. Its README documents a UMDF 2 / NfcCx client over Resource Hub / SPB I2C, an ARM64 source port, and unverified hardware operation.

The repository has PN547/PN548/PN553/PN557 model paths. Before attempting F900F use, verify the physical NFC chip and board wiring from the Samsung winner kernel, device tree, and firmware. Do not assign arbitrary ACPI IDs or install an INF until the controller identity, I2C bus, IRQ GPIO, enable GPIO, regulators, and ACPI resources are confirmed.

License and provenance require review before redistributing any reconstructed source or binary. Keep this upstream source as an **external reference**, not vendored source, until that review is complete.

Integration staging destination: `Drivers/Connectivity/NFC/re-NxpNfcClientDriver/`.

## Display panel configuration — pinned source

Source: https://github.com/Ost268/Device-Binaries/tree/d75dd85eab19cac290af80082363b93ead2168f2/winner/RawFiles
Pinned revision: `d75dd85eab19cac290af80082363b93ead2168f2`.

This directory includes generic panel XML variants and Samsung-specific `ss_dsi_panel_*.xml` variants. The filenames are not proof that every panel is used by F900F. The `Panel_truly_wqxga_dual_cmd.xml` reference describes a 1440×2560 dual-DSI command-mode panel with four lanes; it is **not** verified to be the WINNER inner display.

Staging destination: `Display/Panels/Reference/RawFiles/`.

Do not send initialization commands or use reset timings on real hardware until matched with Samsung winner kernel panel definitions and boot-time identification. Preserve the exact pinned revision.

## Next engineering tasks

1. Confirm F900F NFC controller model and transport, then map its ACPI resources.
2. Identify F900F inner/cover panel part numbers and compare with the pinned XML directory and winner DTS.
3. Map active DSI controllers, lanes, DSC, power rails, GPIO reset/TE, and brightness protocol.
4. Only then derive WINNER-specific driver and ACPI variants.
5. Compile and validate under the Windows 11 ARM64 WDK before any install.

No driver or firmware binary from these two upstream repositories is included in this branch.
