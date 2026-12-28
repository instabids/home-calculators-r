# InstaBids Home Project Calculators (`homecalculators` — R)

[![R CMD Check](https://github.com/instabids/home-calculators-r/actions/workflows/ci.yml/badge.svg)](https://github.com/instabids/home-calculators-r/actions/workflows/ci.yml)

Zero-dependency **R package** (`homecalculators`, base `R >= 4.1.0`, validated with `R CMD check --no-manual`) implementing all **36 pure-math residential trade geometry, sizing, and material-quantity calculators** plus **OHQS `v1.10.0` offline bilingual form, 5-module pack, and municipal city-overlay validators**.

Maintained openly by **InstaBids Labs, Inc.** ([instabids.ai](https://instabids.ai)) under the [MIT License](LICENSE.md). Strictly physical quantities, engineering sizing, and structured OHQS scope validation only — **zero invented dollar prices**, zero external R runtime dependencies, zero network calls, zero telemetry.

## 14-Language Pure-Math Parity

Identical rounding and formula outputs across **TypeScript**, **Python**, **Go**, **Swift**, **Rust**, **PHP**, **C# / .NET 8**, **Java 21**, **Ruby**, **Dart 3 / Flutter**, **Kotlin**, **C++20**, **Elixir**, and **R**.

## Installation

```r
# Install from GitHub with remotes / pak
remotes::install_github("instabids/home-calculators-r", ref = "v1.0.0")
```

Or build and install the zero-dependency source tarball directly:

```bash
R CMD build .
R CMD INSTALL homecalculators_1.0.0.tar.gz
```

## Quick Example

```r
library(homecalculators)

slab <- concrete_slab(20, 10, thickness_in = 4, waste_percent = 10)
slab$total_cubic_yards  # 2.716
slab$bags_80lb          # 123

roof <- roof_squares(2000, pitch_rise_per_12 = 6, waste_percent = 10)
roof$roofing_squares    # 24.6
roof$shingle_bundles    # 74

# Validate an OHQS v1.10.0 municipal overlay offline
overlay <- list(
  schema_version = "1.0.0",
  overlay_id = "co-denver__quick-permits-electrical-hvac-solar-and-landmarks",
  city = "Denver",
  state = "CO",
  trade_slug = "hvac.replacement",
  status = "published",
  license = "CC-BY-4.0",
  retrieved_on = "2026-12-28",
  disclaimer = "Informational public-record summary only; not legal advice.",
  source_urls = c("https://www.denvergov.org/Government/Agencies-Departments-Offices/Agencies-Departments-Offices-Directory/Community-Planning-and-Development/Plan-Review-Permits-and-Inspections/Quick-Permits"),
  verbatim_quotes = list(list(
    source_url = "https://www.denvergov.org/Government/Agencies-Departments-Offices/Agencies-Departments-Offices-Directory/Community-Planning-and-Development/Plan-Review-Permits-and-Inspections/Quick-Permits",
    excerpt = "Quick permits cover standard residential mechanical replacements."
  ))
)
ohqs_validate_city_overlay(overlay)$valid  # TRUE
```

## Included Calculators (36)

- **Roofing & Exterior:** `roof_pitch`, `roof_squares`, `siding_materials`, `gutter_downspout_sizing`
- **Concrete & Masonry:** `concrete_slab`, `sonotube_concrete`, `asphalt_tonnage`
- **Decking, Fencing & Carpentry:** `deck_boards`, `railing_balusters`, `fence_materials`, `board_feet`, `stair_geometry`, `wheelchair_ramp_slope`
- **Interior Finishes:** `paint_coverage`, `drywall_sheets`, `tile_and_mortar`, `backsplash_tile`, `hardwood_flooring`, `carpet_area`, `attic_insulation`
- **HVAC, Plumbing & Electrical:** `btu_hvac_sizing`, `cfm_airflow`, `bathroom_exhaust_fan`, `dehumidifier_sizing`, `water_heater_sizing`, `electrical_panel_load`, `solar_battery_sizing`
- **Landscaping & Pool:** `mulch_volume`, `gravel_volume`, `artificial_turf_area`, `grass_seed`, `pool_pump_sizing`
- **Geometry & Volume:** `square_footage`, `cubic_yards`, `pipe_volume`, `tank_volume_cylinder`

## Included OHQS `v1.10.0` Offline Validators

- `ohqs_visible_questions(form, answers)` — Evaluates RFC 0001 conditional `when` branching (`equals`, `in`, `not_in`).
- `ohqs_validate_form(form)` — Enforces schema version `1.0.0`, `CC-BY-4.0`, `YYYY-MM-DD`, bilingual `en`/`es` prompts, ascending question order, RFC 0001 earlier-question `when` rules, and zero dollar-price figures.
- `ohqs_validate_five_module_pack(pack)` — Enforces all 5 OHQS scope modules (`scope_items`, `site_measurements`, `exclusions`, `permit_triggers`, `homeowner_decisions`), bilingual labels, and zero dollar-price figures.
- `ohqs_validate_city_overlay(overlay)` — Enforces published status, `CC-BY-4.0`, official HTTPS municipal/government URLs, verbatim excerpts, `not legal advice` disclaimer, and zero dollar-price figures.

## Check & Test

```bash
R CMD build .
R CMD check --no-manual homecalculators_1.0.0.tar.gz
```

## Canonical Links

- **Live Calculator Directory (229+ calculators):** [instabids.ai/us/calculators](https://instabids.ai/us/calculators)
- **Open Home Quote Standard (OHQS `v1.10.0`):** [github.com/instabids/open-home-quote-standard](https://github.com/instabids/open-home-quote-standard)
- **Open Home Datasets (`v1.10.0`, CC BY 4.0):** [github.com/instabids/open-home-datasets](https://github.com/instabids/open-home-datasets)
- **InstaBids Open Source Hub:** [instabids.github.io](https://instabids.github.io/)

> InstaBids is an AI-run marketplace for homeowners and property managers: describe a home job once, by chat or through your own AI assistant, add photos, and contractors bid in writing on the same scope, compared apples to apples, with no phone calls or home visits before you pick. Homeowners anywhere in the US can post a job; once you send it, InstaBids finds contractors to bid on it.

## License & Citation

[MIT License](LICENSE.md) — © 2026 InstaBids Labs, Inc. See [`CITATION.cff`](CITATION.cff) for BibTeX/APA citation metadata.
