# Contract Broker Nil JC Fix — PAYDAY 2

Fixes a vanilla **PAYDAY 2** crash in the Contract Broker (`lib/managers/menu/contractbrokergui.lua:1013: attempt to compare number with nil`) when opening **Vlad's** contracts or searching for contracts like **Buluc's Mansion** (`B`, `Buluc`, etc.).

## Crash Signature Fixed

```text
Application has crashed: C++ exception
[string "lib/managers/menu/contractbrokergui.lua"]:1013: attempt to compare number with nil

SCRIPT STACK
sort() =[C]
_setup_jobs() lib/managers/menu/contractbrokergui.lua:1173
```

## Root Cause (Vanilla Game Bug)

1. In `lib/tweak_data/narrativetweakdata.lua`, variation wrappers such as `fex_wrapper` (*Buluc's Mansion*) and `tag_wrapper` (*Breakin' Feds*) do not define `jc` (`jc = nil`), while their base jobs define a numeric `jc` (`30` / `40`).
2. In `lib/managers/menu/contractbrokergui.lua` (`_create_job_data`), when a player does not own the DLC for a wrapped heist (e.g. *Buluc's Mansion*), the `if not dlc then include_job = ...` check overwrites `include_job = false` back to `true`, leaking both `fex` and `fex_wrapper` into the broker list at the same time.
3. When sorting the list (`perform_standard_sort`), both entries share the same display name (`heist_fex`), so Lua falls through to `job_tweak_x.jc <= job_tweak_y.jc` (`30 <= nil`) and crashes.

## What This Mod Does

- Copies the missing `jc` value from the base job onto `variation_wrapper` and `job_wrapper` entries in `NarrativeTweakData`.
- Filters out leaked wrapped/variation/hidden entries after `ContractBrokerGui:_create_job_data()` so duplicate heists do not appear.
- Safely guards `jc` and `date_value` comparisons against `nil` in `ContractBrokerGui.perform_standard_sort`.

## Requirements

- [SuperBLT 64-bit](https://modworkshop.net/mod/58342)

## Installation

1. Download the latest `ContractBrokerFix-v1.0.zip` from Releases or ModWorkshop.
2. Extract the `ContractBrokerFix` folder into your `PAYDAY 2/mods/` directory:
   ```text
   PAYDAY 2/mods/ContractBrokerFix/
   ├── mod.txt
   └── fix.lua
   ```
3. Launch the game and verify **Contract Broker Nil JC Fix** is enabled under **Options → BLT Mods**.

## Author

- `Agab`
