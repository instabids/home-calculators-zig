# home-calculators-zig (`instabids/home-calculators-zig`)

Zero-dependency pure-Zig (`Zig 0.13+`) library implementing **36 residential trade geometry, sizing, and material-quantity calculators** plus **Open Home Quote Standard (OHQS `v1.11.1`)** offline catalog, RFC 0001 branching, `.gov` municipal URL, and physical-safety validators — maintained openly by **InstaBids Labs, Inc.** ([instabids.ai](https://instabids.ai)).

> Homeowners anywhere in the US can post a job; once you send it, InstaBids finds contractors to bid on it.

## Highlights

- **Zero external dependencies:** Pure Zig standard library (`build.zig` + `build.zig.zon`, zero allocators required for all 36 math functions).
- **16-language numeric parity:** Exact half-away-from-zero parity with InstaBids' TypeScript, Python, Go, Swift, Rust, PHP, C#/.NET 8, Java 21, Ruby, Dart, Kotlin, C++20, Elixir, R, and Julia libraries.
- **Physical quantities & engineering sizing only:** Roofing squares & pitch, concrete slabs & sonotubes, asphalt tonnage, deck boards, balusters, fencing, stairs, wheelchair ramps, paint, drywall, tile & mortar, hardwood, carpet, attic insulation, HVAC BTU/tonnage, CFM airflow, exhaust fans, dehumidifiers, water heaters, NEC residential electrical panel load, solar battery storage, mulch, gravel, artificial turf, grass seed, pool pump flow, and universal volume/area formulas — **never invented dollar prices or cost estimates**.
- **OHQS `v1.11.1` offline validation:** Enforce CC-BY-4.0 metadata, zero dollar-price figures, RFC 0001 forward-only branching, official HTTPS `.gov` / municipal portal URLs, verbatim non-legal-advice disclaimers, and OHQS `§3.5` electrical/water physical safety checks.

## Quick Start

```zig
const std = @import("std");
const hc = @import("home_calculators");

pub fn main() !void {
    const rs = try hc.roofSquares(2000.0, 6.0, 10.0, 3, 400.0);
    const cs = try hc.concreteSlab(20.0, 10.0, 4.0, 10.0);
    const ep = try hc.electricalPanelLoad(2000.0, 2, 1, 10000.0, 240.0);
    std.debug.print("roof={d:.2} sq, concrete={d:.3} cuyd, panel={d:.1} A\n", .{
        rs.roofing_squares, cs.total_cubic_yards, ep.estimated_amps,
    });
}
```

## Running Tests

```bash
zig build test --summary all
```

## Canonical Resources

- [InstaBids Web Calculator Directory](https://instabids.ai/us/calculators)
- [Open Home Quote Standard (OHQS v1.11.1)](https://github.com/instabids/open-home-quote-standard)
- [InstaBids Open Source Hub](https://instabids.github.io/)

## License

[MIT License](LICENSE) — © InstaBids Labs, Inc.
