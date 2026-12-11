# Forge CDAC Revision D: native placement boundary

Instantiate `Forge_CDAC_RevC_Filled / fg_cdac_12bit_diff_revD / layout`.
The library name is retained to preserve all internal OpenAccess references. The new top cell is Revision D. Revision C remains available in the same library.

## Delivered physical block

The native layout contains the complete differential switched CDAC: four capacitor banks, two bridges, dummy/termination capacitors, 48 transmission gates (96 MOSFETs), internal routes and vias, 53 interface terminals, and the existing PDK-generated fill. There are 258 MIM devices. Sampling/reset circuitry, comparator and SAR logic remain external.

| Measurement | Value |
|---|---:|
| Physical geometry lower-left, um | (-13, -112.5) |
| Physical geometry upper-right, um | (834, 96.6) |
| Placement boundary lower-left, um | (-15, -114.5) |
| Placement boundary upper-right, um | (836, 98.6) |
| Placement width, um | 851 |
| Placement height, um | 213.1 |
| Placement footprint, um^2 | 181348.1 |
| Clearance on all four sides, um | 2 |
| Manufacturing grid, um | 0.005 |
| Interface pin figures outside boundary | 0 |

The boundary is a real OpenAccess `PRBoundary` object created with `dbCreatePRBoundary`, not a conductive rectangle. Its display is supported by the installed `prBoundary/boundary` technology definition (`prbdg` display packet). It was saved, closed and reopened, and the persisted object and points were checked.

The 2 um margin is a compact engineering integration halo, not an identified foundry minimum from metal to a placement marker. The capacitor placement, differential arrangement, routes, supplies, fill and pin coordinates were preserved. The hierarchy-aware extent calculation includes physical shapes, vias, instances and full mosaic extents; text labels are excluded from the physical extent. No physical structures or pin figures lie outside the resulting rectangle.

## Open and instantiate

Extract `exports/Forge_CDAC_RevD_native.tar.gz` on the Linux VM into a new directory. It contains the full `Forge_CDAC_RevC_Filled` library, including all referenced custom physical cells and the Revision D layout and schematic.

Keep a backup of any existing library. Point its mapping to the extracted copy when using the delivered archive:

```text
DEFINE Forge_CDAC_RevC_Filled /absolute/extracted/path/Forge_CDAC_RevC_Filled
```

Retain the university mappings for `sky130_fd_pr_main`, `basic` and `analogLib`. The SKY130 PDK and commercial EDA tools are dependencies and are not bundled. No separate `Forge_SAR_ADC` custom library is needed for the delivered physical hierarchy.

On the current VM the updated library is already mapped at:
`/Users/Student/mwuchen/forge_cdac_work_20261123/filled_import_revC/Forge_CDAC_RevC_Filled`.

Create a layout instance using cell `fg_cdac_12bit_diff_revD`, view `layout`. Preserve hierarchy. The origin was intentionally left unchanged. For an R0 instance whose boundary lower-left must be (X,Y), place its origin at (X+15,Y+114.5) um. The audit also checked boundary coordinate transforms for R0, R180, MX and MY; it did not run electrical simulations for mirrored placements.

Ctrl+F shows the top-level instance outlines, Shift+F reveals the internal hierarchy, and F fits the view. Boundary visibility follows the `prBoundary/boundary` display setting.

**Use the native archive for the actual placement object.** The supplied GDS is the re-exported mask geometry checked by DRC/LVS; this stream-out flow did not serialize the OA placement object as a layer-235 polygon. A GDS-only import therefore needs the delivered SKILL function to recreate its native boundary. `boundary.json` supplies the exact rectangle. Do not substitute a conductive metal outline.

## Integration interface

`pin_locations.csv` contains all 53 top-level pin rectangles in local um coordinates.

| Pins | Interface | Layer / location |
|---|---|---|
| VOUT_P, VOUT_N | Differential CDAC outputs to comparator / external sampling circuitry | M4, upper edge region |
| 48 P/N MSB/LSB EN_A/EN_B controls | Two controls for each of 12 weights on each half | M4, lower edge region |
| VDD, VSS, VREF | Supply, ground and reference | M5 rails, lower region |

This revision follows VDD=VREF=1.8 V, VSS=0 V; 0.9 V common-mode/reset circuitry is external. It does not implement the earlier tentative 2.4 V reference. External 3.3 V logic must not directly drive these thin-oxide switch gates without a verified interface.

For every selector, EN_A=1/EN_B=0 selects VREF, and EN_A=0/EN_B=1 selects VSS. Equal states can conduct through both paths. Complementary timing and reference-current transients require circuit validation. Local LSB B0..B5 correspond to overall bits 0..5; local MSB B0..B5 correspond to bits 6..11.

Route analog outputs briefly and with similar surroundings, keep clocks/control routing away from them, and provide suitable reference/supply routing. The placement boundary is neither a shield nor an electrical guard ring. Preserve routing access to the inset pins. Apply any larger spacing or isolation required by the full ADC floorplan; do not infer that merely abutting two placement outlines establishes full-chip isolation. Run full-chip DRC/LVS, density, antenna, latch-up and noise checks after integration.

## Guard rings, taps and isolation decision

The actual imported TG geometry was audited recursively, including its MOS primitive masters. Each of the 48 TGs has two P+ substrate-tap rectangles beside its NMOS and two N+ well-tap rectangles beside its PMOS: 192 local tap areas across the block. The PMOS diffusion and N+ taps are enclosed by its n-well. Conservative diffusion-to-existing-tap distance upper bounds are 2.165 um for NMOS to P+ tap and 0.95 um for PMOS to N+ tap. These are measured geometric bounds, not newly asserted foundry limits.

The installed nwell.4 rule requires a metal-contacted tap in each n-well (its rule checks licon on tap). It passes. Full LVS confirms the MOS bodies match the revised source, with NMOS bodies on VSS and PMOS bodies on VDD. The local rule and technology excerpts and measured geometry are in `reports/boundary_revD`.

No additional surrounding guard ring, deep n-well or tap was found necessary under the reviewed standalone rules for these 1.8 V switches. Existing local contacts were retained and no new isolation structures were added. The team has not supplied a full-chip floorplan, neighboring aggressors, substrate-noise budget or additional signoff rules. Therefore no claim is made that guard rings are unnecessary in the final ADC. Reassess that decision at top level; a required ring or deep-n-well change needs new DRC/LVS and parasitic/performance validation.

## Verification after adding the boundary

| Check | Result |
|---|---|
| Saved native boundary | PASS: PRBoundary object and four points persist after reopen |
| Geometry / pin containment | PASS: all physical geometry enclosed; 53 pin figures, none outside |
| Stream export | PASS: zero errors and zero warnings |
| DRC | PASS: 598 checks, zero results |
| LVS | MATCH: 258 MIM + 48 NMOS + 48 PMOS = 354 devices, 53 pins, 26 internal nets |
| LVS parameter mismatches / blackboxes | 0 / 0 |
| GDS comparison with verified Revision C | All non-boundary elements unchanged after normalizing generated via-cell names |
| Placement coordinate transforms | R0, R180, MX, MY audited |

LVS retains the previously validated project-local rectangular-MIM compatibility patch because the original MIM edge-extraction path crashes the installed Pegasus version. The patch retains individual MIM W/L comparisons and MOS/device connectivity checks, without blackboxing. Prior positive and deliberately wrong W/L validation reports are included. This is not an unmodified-deck LVS claim.

DRC retains the standard selected SKY130 2.12 deck checks and changes design I/O only. Reports retain warnings about the absent `*_tech_CD_top` cell pattern, large result-polygon segmentation and requested CPU threads. The LVS log records a late `Nonfilled item cannot be added to data storage` message after comparison and report generation; the explicit comparison result is MATCH and Pegasus reports normal completion. These tooling warnings remain available for flow review. No ERC checks were selected by that LVS deck; an empty ERC summary is not a full-chip ERC certification.

The boundary adds no electrical geometry. Non-boundary GDS geometry matches Revision C, so its previously generated RC netlist is not reissued as newly validated Revision D simulation data. Model mapping and post-layout settling, reference loading, mismatch and ADC DNL/INL remain unverified. DRC/LVS and a placement boundary do not establish fabrication approval or 12-bit ADC performance.

## Reproduce

The delivered `add_placement_boundary_revD3.il` function is the automated boundary-generation step. Call `fgDAddPlacementBoundary(cv 2.0 reportPort)` after the geometry, fill and interface pins are complete. It derives bounds from the actual hierarchy, rounds outward to the technology grid, creates/updates the native object, and checks pin containment. `build_boundary_revD3.il` also copies the source and verifies the saved object. No PDK files are modified.

With the supplied native library mapped in the university project, run:

```bash
bash scripts/rebuild_boundary_revD.sh
bash scripts/verify_block_revD.sh
```

Run these in an extracted copy of this package. Set FORGE_PROJECT if the Cadence launch project differs, FORGE_WORK for the rebuild directory, and FORGE_VERIFY_RUN for a separate verification directory. The verification wrapper re-exports the saved OA layout so it checks current geometry. The executed session scripts and logs are retained for review. Rebuild in a backed-up working copy and review changes before replacing a team master library.

Before editing, the VM library was backed up at:
`/Users/Student/mwuchen/forge_cdac_work_20261123/backups/filled_before_boundary_revD.tar.gz`.

Reference sources consulted:
- Cadence PRBoundary object and hierarchy/LEF integration: https://community.cadence.com/cadence_technology_forums/f/custom-ic-skill/26072/what-s-the-difference-between-cellview-prboundary-and-cellview--shapes--lpp
- Cadence native boundary creation: https://community.cadence.com/cadence_technology_forums/f/custom-ic-skill/13668/prboundary-translation
- SKY130 n-well contact rules: https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html#nwell
