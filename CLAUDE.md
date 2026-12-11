# atf1508-adapter

A KiCad 10 hardware project: a breadboard adapter that breaks an Atmel/Microchip
**ATF1508AS** CPLD in the 100-lead TQFP (ordering code **ATF1508AS-7AX100**) out to
breadboard headers, with a JTAG header for programming. It is the larger sibling of
`../atf1504as-breadboard-adapter`, and that project's `CLAUDE.md` holds the lessons
this one starts from (hand-editing `.kicad_pcb`, stale zone fills, split nets,
programming over JTAG).

There is **no source code here**: the deliverable is the PCB.

## Status

Schematic drawn, board placed and routed (2026-12-11), all by script in one session.
Graeme looked the board over in KiCad the same day and said it looks good. ERC clean;
DRC has no unconnected items and no schematic-parity issues (see [Tooling](#tooling)
for the expected warnings). Not yet ordered.

Decided by Graeme (2026-12-11): the part is the ATF1508AS-7AX100; two rows of pin
headers **1.7 in apart**, as on the SRAM and 68030 adapters; a shrouded, keyed 10-pin
JTAG connector; a screw terminal for power, as on `../nvram-adapter`; 0805 passives.
The rest below was Claude's proposal, above all the 2 × 50 pin-for-pin headers.

## Version control

GitHub: <https://github.com/sparkybrit/atf1508-adapter>, printed on the front
silkscreen. Revisions are annotated tags named for the `Rev` in the PCB title block
(`v0.1` is the first; `v0.2` added the outer GND fills), as on the ATF1504 board. **Commit only with KiCad closed.**

## Files

| File | Role |
| --- | --- |
| `atf1508-adapter.kicad_pcb` | The board. |
| `atf1508-adapter.kicad_sch` | The schematic, one A3 sheet. Every pin has a stub and a net label; there are no drawn buses. |
| `atf1508-adapter.kicad_pro` | Project, design rules, DRC severities, text variables. Copied from the ATF1504 board, then clearance set to 0.15 and copper-to-edge to 0.3 as on `../nvram-adapter`. |
| `atf1508-adapter.kicad_prl` | Local UI state. Gitignored. |
| `scripts/release-gerbers.sh` | Fabrication export stamped with the git commit, into `fab/` (gitignored). |
| `lib/atf1508-adapter.kicad_sym` | Project symbol library: `ATF1508AS-xAx100`, in `sym-lib-table` as `atf1508-adapter`. Signal pins down the sides as on a DIP (1–50 left, 100–52 right), supplies top and bottom; I/O pins are named for their macrocell (`MC32/TDI`). |
| `.history/` | KiCad's own local-history repo. Gitignored; never `git add` it. |

## The design

| Ref | Part | Notes |
| --- | --- | --- |
| U1 | ATF1508AS-7AX100, TQFP-100 | Top side, turned so pin 1 is at the bottom left. VCCINT and VCCIO are all on +5V. |
| J1, J2 | 1×40 and 1×10 pin headers | The bottom row, left to right: U1 pins 1–50. On the underside. |
| J3, J4 | 1×10 and 1×40 pin headers | The top row, right to left: U1 pins 51–100. On the underside. |
| J5 | 2×5 shrouded IDC header, 2.54 mm | JTAG, ATDH1150USB JTAG-A pinout: 1 TCK, 2 GND, 3 TDO, 4 +5V (VCCT, an input to the cable), 5 TMS, 9 TDI, 10 GND; 6–8 unconnected. |
| J6 | Phoenix MKDS 1,5/2-5.08 screw terminal | +5V (upper, pin 1) and GND, wire entry at the left edge. Same nets as the header supply pins. |
| R1–R4 | 4k7, 0805 | R1 pulls TCK down; R2, R3, R4 pull TDO, TMS, TDI up. |
| C1–C8 | 100n, 0805 | Underside, under U1: one beside each VCC pin (39, 91, 3, 18, 34, 51, 66, 82). |
| C9 | 10u, 0805 | Bulk, by J6. |
| R5, D1 | 1k, green 0805 LED | Power indicator, by J6. |

**Header pin N is U1 pin N**, DIP-fashion: 1–50 along the bottom row, 100–51 back along
the top. So U1's eight GND pins and eight VCC pins come out as GND and +5V on the
headers, and the four JTAG pins (4 TDI, 15 TMS, 62 TCK, 73 TDO) are on the headers as
well as on J5. Nets are `/P<pin>`, the JTAG ones `/P4_TDI` and so on.

## Board facts

- Outline 127 × 45.72 mm, x 100–227, y 100–145.72. Header rows at y 101.27 and 144.45
  (43.18 mm, 1.7 in, apart), pads 1.27 mm from the edges, pin 1 at x 101.27.
- 4-layer stackup: `F.Cu` / `In1.Cu` (GND plane) / `In2.Cu` (+5V plane) / `B.Cu`, 1.6 mm.
  The planes are zones over the whole board, unbroken except by vias and header pins.
- **GND fills on `F.Cu` and `B.Cu`** (rev 0.2, asked for by Graeme 2026-12-11), with
  `../nvram-adapter`'s settings: 0.25 mm clearance, thermal reliefs (0.3 mm gap, 0.4 mm
  spokes), islands always removed. They fill between the tracks, so the bottom one is
  in strips; the routing was not changed for them.
- Rules: 0.2 mm tracks, 0.15 mm clearance, vias 0.6/0.3, 0.3 mm copper to edge.
- **Power fan-out is placed by hand, and locked**: each of U1's 16 supply pins has a
  0.25 mm stub to its own via just inside the pad ring, and each of C1–C8 has a via at
  both pads, the +5V one shared with its VCC pin. Pin 38's GND via is stepped 0.3 mm
  sideways to clear pin 39's.
- **The passives are all 0805** (Graeme stocks only 0805 and 0402, 2026-12-11), in
  KiCad's standard `_0805_2012Metric` footprints. The eight caps under U1 fill most of
  the space inside the pad ring: C6, at pin 51's corner, sits 0.35 mm further out than
  the others to clear C1.
- **Signals were routed by Freerouting** 2.6.0, following `../nvram-adapter`'s recipe
  (planes as `(type power)` in the DSN, the locked power wiring kept): 0.2 mm tracks on
  `F.Cu` and `B.Cu`, 126 vias in all, none in a pad. `B.Cu`'s neighbouring plane is
  +5V, not GND.
- Silkscreen, top only: a name at every header pin in 1.524 mm text (the pin number,
  `GND`, `+5V`, or number/name as `62/TCK`, `87/GCLK1`); title, repo URL, revision and copyright line 0.8 mm bold;
  references 1.0 mm. The references of J1–J4 and C1–C8 are hidden.
- Revision comes from the PCB title block (`${REVISION}`, now `0.2`); `${GIT_REV}` is
  empty in the project and set by `scripts/release-gerbers.sh` at export.

## Reference documents

No vendor documents are kept in this repo, neither PDFs nor text extracted from them
(same rule as the ATF1504 project: they are the maker's copyright). The datasheet is in
the private repo `~/Projects/datasheets`:

| Document | Identifier | Folder in `~/Projects/datasheets` |
| --- | --- | --- |
| ATF1508AS(L) datasheet | Atmel **0784P-PLD-7/05** (Microchip `doc0784.pdf`) | `Atmel ATF1508AS(L)/` |

It is the PDF only so far, with no Markdown transcription; read it with
`pdftotext -layout`.

Facts from it that this board depends on (100-lead TQFP column of "ATF1508AS Dedicated
Pinouts", and package drawing 100A):

- **JTAG:** TDI **4**, TMS **15**, TCK **62**, TDO **73** (each is also an I/O pin).
- **Dedicated inputs:** GCLK1 **87**, OE1 **88**, GCLR **89**, OE2/GCLK2 **90**.
  I/O/GCLK3 is **85**; I/O/PD1, PD2 are **1**, **41**.
- **GND:** 11, 26, 38, 43, 59, 74, 86, 95.
- **VCCINT:** 39, 91. **VCCIO:** 3, 18, 34, 51, 66, 82.
- 84 signal pins, of which 80 are user I/O; no N/C pins.
- **Package:** JEDEC MS-026 AED, 14 × 14 mm body, 16 × 16 mm over the leads, 0.5 mm
  pitch. KiCad's `Package_QFP:TQFP-100_14x14mm_P0.5mm` is used: its 0.3 × 1.475 mm pads
  span 13.85–16.8 mm, which covers the drawing's lead foot (0.17–0.27 mm wide, 0.45–0.75 mm
  long, 16 mm tip to tip).
- KiCad's `CPLD_Microchip` library has the ATF1508AS only as the PLCC-84 part, hence
  the project symbol.

## Tooling

`kicad-cli` is on `PATH` on `beelink0` (10.0.8 on 2026-12-11). DRC:

```
kicad-cli pcb drc --format json --severity-all -o /tmp/drc.json atf1508-adapter.kicad_pcb
```

It exits 0 even with violations, so read the JSON. Add `--schematic-parity` to compare
with the schematic. Expected: two `courtyards_overlap` errors (J1 with J2, J3 with J4:
headers butted end to end at 2.54 mm), and on the bottom silkscreen six `silk_overlap`
and ten `silk_edge_clearance` warnings from the same headers' outlines. Anything else
is new. `kicad-cli` does not refill
zones: fill (B) and save in pcbnew before trusting DRC or exporting.
