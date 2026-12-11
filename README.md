# atf1508-adapter

A breadboard adapter for the Microchip (Atmel) ATF1508AS, a 5 V, 128-macrocell CPLD, in its 100-pin TQFP. It
is the larger sibling of the
[ATF1504AS breadboard adapter](https://github.com/sparkybrit/atf1504as-breadboard-adapter).

- **U1**: ATF1508AS-7AX100, TQFP-100 (14 × 14 mm, 0.5 mm pitch). VCCINT and VCCIO are all on +5 V.
- **J1–J4**: two rows of 50 header pins, 1.7 in apart, as on the
  [SRAM breadboard adapter](https://github.com/sparkybrit/sram-breadboard-adapter). **Header pin N is CPLD
  pin N**: 1–50 along one row and 100–51 back along the other, like a DIP. So the CPLD's eight GND and eight
  VCC pins come out as GND and +5 V, spread along both rows. Every pin is named on the silkscreen.
- **J5**: a shrouded, keyed 2 × 5 JTAG header with the ATDH1150USB cable's JTAG-A pinout (1 TCK, 2 GND, 3 TDO,
  4 +5 V, 5 TMS, 9 TDI, 10 GND). Pin 4 powers the cable's buffers from this board; the cable does not power
  the board. The four JTAG pins (4 TDI, 15 TMS, 62 TCK, 73 TDO) are on the headers too.
- **J6**: a screw terminal for +5 V, for when it doesn't come from the breadboard on the header pins.
- **R1–R4**: 4k7 on the JTAG lines: TCK pulled down; TDO, TMS and TDI pulled up.
- **C1–C8**: 100 nF, one beside each VCC pin, under the CPLD. **C9**: 10 µF by the screw terminal.
- **D1**: a power LED.

All the passives are 0805.

KiCad 10, four layers (signals and GND fills outside, GND and +5 V planes inside), 127 × 45.72 mm.

**Status:** rev 0.2: schematic done, board placed and routed (by Freerouting), not yet ordered or built.
