# MediBook 360 — Phase 5.7 Deployment Report
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)

| Stage | Deploy ID | Status | Components |
| :--- | :--- | :---: | :---: |
| Dry-Run #1 (`D1` dup col, `D2` RT, Gauge) | `0AfgK00000gPUUASA4` | Failed | 2/5 |
| Dry-Run #2 (Gauge `autoselectColumnsFromReport`) | `0AfgK00000gPUfSSAW` | Failed | 4/5 |
| Dry-Run #3 (missing filter slot on `D2`) | `0AfgK00000gPb10SAC` | Failed | 4/5 |
| Dry-Run #4 (empty `<dashboardFilterColumns/>`) | `0AfgK00000gP1NLSA0` | Failed | 4/5 |
| Dry-Run #5 (empty `<column></column>`) | `0AfgK00000gPsUrSAK` | Failed | 4/5 |
| Dry-Run #6 (clean Hospital filter across all 7) | **`0AfgK00000gPt17SAC`** | **Succeeded** | **5/5** |
| Production Deploy | **`0AfgK00000gPtNhSAK`** | **Succeeded** | **5/5** |

**Live Dashboard ID:** `01ZgK00000A0j0zUAB` (`LoggedInUser`, 3/3 dynamic dashboards).
