# SM-F900F selected panel integration — UEFI staging

The user-selected panels are:

| Role | XML | Resolution | DSI mapping | DSC |
| --- | --- | --- | --- | --- |
| Inner | `ss_dsi_panel_S6E3XA0_AMB729WA01_QXGA.xml` | 2152×1536 | 00 | Yes |
| Cover | `ss_dsi_panel_S6E3FA7_AMB458WJ01_HD.xml` | 720×1680 | 01 | No |

Selected XMLs are present under `Display/Panels/Reference/RawFiles/`. Original upstream source: `Ost268/Device-Binaries` at commit `d75dd85eab19cac290af80082363b93ead2168f2`.

Verified in Project Aloha `Platforms/SurfaceDuo1Pkg/Device/samsung-winner/PcdsFixedAtBuild.dsc.inc`: existing `PcdMipiFrameBufferWidth=2152`, `PcdMipiFrameBufferHeight=1536`, and the default video resolution is 2152×1536. Leave these values unchanged until runtime display routing is verified.

Project Aloha winner device directory already includes `Binaries/RawFiles`, including a set of candidate panel XMLs. **Simply copying selected XMLs into that folder does not make firmware select them**. Actual selection depends on the platform display stack, which still needs investigation and controlled testing.

## Stage the exact files into a local Aloha clone

Dry-run validation:

```powershell
.\Scripts\Stage-Winner-UEFI-Panels.ps1 -AlohaRoot C:\src\mu_aloha_platforms
```

Copy the two XMLs after validation (no UEFI config patched):

```powershell
.\Scripts\Stage-Winner-UEFI-Panels.ps1 -AlohaRoot C:\src\mu_aloha_platforms -Apply
```

## Blockers to boot-functional UEFI display switching

1. Trace the existing firmware's panel-selection mechanism, including whether the display DXE is closed-source.
2. Confirm panel detection and reset/power GPIO/PMIC sequences with `Ost268/winner` Linux source and actual device logs.
3. Check DSI routing and switch behavior for open/closed hinge states.
4. Capture boot logs from a safe, recoverable test boot. Do not overwrite or flash production boot-critical partitions without a recovery plan.
5. Update actual display initialization only when these details are established.

No firmware binary is built, modified, or flash-ready by this integration step.
