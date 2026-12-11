# RevD CDAC symbol

The native Virtuoso symbol is available as:

- Library: `Forge_CDAC_RevC_Filled`
- Cell: `fg_cdac_12bit_diff_revD`
- View: `symbol`

Instantiate this symbol in the ADC testbench. Configure the hierarchy to descend into the same cell's `schematic` view for circuit simulation, and load the appropriate SKY130 transistor and MIM capacitor models for the chosen simulator. The symbol is a graphical interface to the existing circuit; it is not a behavioral model or a replacement for device models.

## Connections

All 53 terminal names match the saved RevD schematic and layout. Symbol terminal directions match the schematic:

| Group | Count | Location |
|---|---:|---|
| P-side MSB and LSB EN_A/EN_B controls | 24 | Left |
| N-side MSB and LSB EN_A/EN_B controls | 24 | Right |
| VDD and VREF | 2 | Top |
| VSS | 1 | Bottom |
| VOUT_P and VOUT_N | 2 | Right, between MSB and LSB controls |

Control terminal names are explicit, for example `P_LSB_B2_EN_A`. Local LSB B0..B5 correspond to overall bits 0..5; local MSB B0..B5 correspond to overall bits 6..11. For each selector, EN_A high and EN_B low select VREF; EN_A low and EN_B high select VSS. Drive complementary controls and validate their transition timing in simulation.

The delivered circuit uses VDD=VREF=1.8 V and VSS=0 V. Sampling/reset circuitry remains external. Preserve the existing schematic terminal directions: the 48 controls are `input`, while VDD, VREF, VSS, VOUT_P and VOUT_N are `inputOutput`.

## Verification

The symbol was saved, closed, and reopened from OA. Cadence `schCheck` returned `(0 0)`, meaning zero errors and zero warnings. All 53 unique symbol terminals and their directions were compared against the schematic; the same terminal names were checked against the physical layout. The validation report and symbol pin coordinates are in `reports/symbol_revD/`.

This update adds a symbol. It does not modify the circuit or physical layout. Existing DRC/LVS results remain the previously documented RevD checks; no new transient or mixed-signal simulation is claimed for the symbol update.

## Native archive users

The older full native archive remains the original boundary release snapshot. To add the symbol to an extracted copy, extract `exports/Forge_CDAC_RevD_symbol_update.tar.gz` into the directory containing the `Forge_CDAC_RevC_Filled` library. The overlay contains only the RevD symbol view and its thumbnail. Users of the repository's `analog/libs` library already receive the symbol directly.

## Reproduce

Use `scripts/create_symbol_revD.il` in the configured SKY130 Virtuoso project. Set the `FORGE_SYMBOL_WORK` environment variable before launching Virtuoso to a writable working directory that has a `reports` subdirectory. Load the script in the CIW. It reads the existing RevD schematic and layout and creates the symbol; it refuses to replace a symbol that lacks this generator's identifying property.

Check `SYMBOL_SHA256SUMS.txt` from this directory to verify the symbol update files:

```bash
sha256sum --check SYMBOL_SHA256SUMS.txt
```
