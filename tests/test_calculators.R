library(homecalculators)

check_true <- function(cond, label) {
  if (!isTRUE(cond)) stop(paste("FAIL:", label), call. = FALSE)
}

check_eq <- function(actual, expected, label, tol = 1e-9) {
  if (is.numeric(actual) && is.numeric(expected)) {
    if (abs(actual - expected) > tol) {
      stop(sprintf("FAIL %s: actual=%s expected=%s", label, actual, expected), call. = FALSE)
    }
  } else if (!identical(actual, expected)) {
    stop(sprintf("FAIL %s: actual=%s expected=%s", label, actual, expected), call. = FALSE)
  }
}

check_error <- function(expr, label) {
  ok <- tryCatch({ force(expr); FALSE }, error = function(e) TRUE)
  if (!ok) stop(paste("FAIL expected error:", label), call. = FALSE)
}

ver <- package_version_info()
check_eq(ver$package_version, "1.0.0", "package_version")
check_eq(ver$ohqs_version, "1.10.0", "ohqs_version")

cat_df <- list_calculators()
check_eq(nrow(cat_df), 36L, "catalog size")
check_eq(length(unique(cat_df$slug)), 36L, "unique slugs")
check_true(all(startsWith(cat_df$web_url, "https://instabids.ai/us/calculators")), "canonical urls")

rp <- roof_pitch(6.0, 12.0)
check_eq(rp$rise_per_12, 6.0, "rp.rise")
check_eq(rp$angle_degrees, 26.57, "rp.angle")
check_eq(rp$slope_percent, 50.0, "rp.slope")
check_eq(rp$pitch_multiplier, 1.118, "rp.mult")

rs <- roof_squares(2000.0, 6.0, 10.0, 3L, 400.0)
check_eq(rs$roofing_squares, 24.6, "rs.squares")
check_eq(rs$shingle_bundles, 74L, "rs.bundles")
check_eq(rs$underlayment_rolls, 7L, "rs.rolls")

sm <- siding_materials(1200.0, 150.0, 10.0, 10.0)
check_eq(sm$net_sqft, 1050.0, "sm.net")
check_eq(sm$siding_squares, 11.55, "sm.squares")
check_eq(sm$panels_needed, 116L, "sm.panels")

gd <- gutter_downspout_sizing(1500.0, 4.0, 600.0)
check_eq(gd$peak_runoff_gpm, 62.34, "gd.gpm")
check_eq(gd$recommended_downspouts, 3L, "gd.downspouts")

cs <- concrete_slab(20.0, 10.0, 4.0, 10.0)
check_eq(cs$area_sqft, 200.0, "cs.area")
check_eq(cs$total_cubic_yards, 2.716, "cs.cuyd")
check_eq(cs$bags_80lb, 123L, "cs.bags80")

sc <- sonotube_concrete(12.0, 36.0, 4L, 10.0)
check_eq(sc$tube_count, 4L, "sc.count")
check_eq(sc$bags_80lb, 18L, "sc.bags80")

at <- asphalt_tonnage(40.0, 12.0, 3.0, 145.0, 5.0)
check_eq(at$area_sqft, 480.0, "at.area")
check_eq(at$estimated_tons, 9.14, "at.tons")

db <- deck_boards(16.0, 12.0, 5.5, 0.125, 12.0, 10.0)
check_eq(db$board_rows, 26L, "db.rows")
check_eq(db$boards_needed, 39L, "db.boards")

rb <- railing_balusters(10.0, 1.5, 4.0)
check_eq(rb$balusters_needed, 22L, "rb.count")
check_true(rb$actual_clear_spacing_in <= 4.0, "rb.gap")

fm <- fence_materials(100.0, 8.0, 3L, 5.5, 0.25, 2L, 10.0)
check_eq(fm$sections, 13L, "fm.sections")
check_eq(fm$posts_needed, 14L, "fm.posts")
check_eq(fm$rails_needed, 39L, "fm.rails")
check_eq(fm$concrete_bags_needed, 28L, "fm.bags")

bf <- board_feet(2.0, 6.0, 10.0, 8L)
check_eq(bf$board_feet_per_piece, 10.0, "bf.per")
check_eq(bf$total_board_feet, 80.0, "bf.total")

sg <- stair_geometry(108.0, 7.25, 10.5)
check_eq(sg$riser_count, 15L, "sg.risers")
check_eq(sg$tread_count, 14L, "sg.treads")
check_eq(sg$total_run_in, 147.0, "sg.run")

wr <- wheelchair_ramp_slope(24.0, 12.0, 30.0)
check_eq(wr$run_feet, 24.0, "wr.run")
check_eq(wr$intermediate_landings, 0L, "wr.landings")

pc <- paint_coverage(800.0, 2L, 350.0, 100.0)
check_eq(pc$net_area_sqft, 700.0, "pc.net")
check_eq(pc$gallons_to_buy, 4L, "pc.gal")

ds <- drywall_sheets(640.0, 8.0, 4.0, 10.0)
check_eq(ds$sheets_needed, 22L, "ds.sheets")
check_eq(ds$screws_estimated, 704L, "ds.screws")

tm <- tile_and_mortar(200.0, 12.0, 12.0, 10.0, 80.0, 100.0)
check_eq(tm$tiles_needed, 220L, "tm.tiles")
check_eq(tm$thinset_50lb_bags, 3L, "tm.mortar")
check_eq(tm$grout_10lb_bags, 3L, "tm.grout")

bt <- backsplash_tile(120.0, 18.0, 6.0, 3.0, 15.0)
check_eq(bt$net_area_sqft, 15.0, "bt.net")
check_eq(bt$tiles_needed, 138L, "bt.tiles")

hf <- hardwood_flooring(20.0, 15.0, 20.0, 10.0)
check_eq(hf$net_area_sqft, 300.0, "hf.net")
check_eq(hf$boxes_needed, 17L, "hf.boxes")

ca <- carpet_area(15.0, 12.0, 12.0, 10.0)
check_eq(ca$total_sqft, 198.0, "ca.sqft")
check_eq(ca$total_sqyd, 22.0, "ca.sqyd")
check_eq(ca$linear_feet_of_roll, 16.5, "ca.roll")

ai <- attic_insulation(1200.0, 49.0, 14.0, 3.5, 40.0)
check_eq(ai$added_r_value, 35.0, "ai.r")
check_eq(ai$added_depth_in, 10.0, "ai.depth")
check_eq(ai$bags_needed, 30L, "ai.bags")

hv <- btu_hvac_sizing(2000.0, 8.0, 25.0)
check_eq(hv$estimated_btu_per_hr, 50000L, "hv.btu")
check_eq(hv$nominal_half_ton_step, 4.5, "hv.step")

cfm <- cfm_airflow(20.0, 15.0, 8.0, 6.0)
check_eq(cfm$room_volume_cuft, 2400.0, "cfm.vol")
check_eq(cfm$required_cfm, 240.0, "cfm.req")

fan <- bathroom_exhaust_fan(80.0, 9.0)
check_eq(fan$recommended_min_cfm, 96L, "fan.cfm")

deh <- dehumidifier_sizing(1000.0, "moderate")
check_eq(deh$recommended_pints_per_day, 35L, "deh.pints")

wh <- water_heater_sizing(4L, 2L, 1L, 2.0, 1.0)
check_eq(wh$peak_demand_gpm, 5.0, "wh.gpm")
check_eq(wh$recommended_tank_fhr_gallons, 88L, "wh.fhr")

ep <- electrical_panel_load(2000.0, 2L, 1L, 10000.0, 240.0)
check_eq(ep$general_connected_va, 10500L, "ep.conn")
check_eq(ep$general_demand_va, 5625L, "ep.dem")
check_eq(ep$total_demand_va, 15625L, "ep.tot")

sb <- solar_battery_sizing(30.0, 1.0, 0.85, 0.90)
check_eq(sb$usable_kwh_required, 30.0, "sb.usable")
check_eq(sb$nominal_battery_kwh, 39.22, "sb.nom")

mv <- mulch_volume(400.0, 3.0, 2.0)
check_eq(mv$cubic_feet, 100.0, "mv.cuft")
check_eq(mv$bags_needed, 50L, "mv.bags")

gv <- gravel_volume(20.0, 10.0, 4.0, 1.4, 10.0)
check_eq(gv$cubic_yards, 2.716, "gv.cuyd")
check_eq(gv$estimated_tons, 3.8, "gv.tons")

atf <- artificial_turf_area(30.0, 15.0, 15.0, 1.5, 10.0)
check_eq(atf$net_area_sqft, 450.0, "atf.net")
check_eq(atf$roll_linear_feet, 33.0, "atf.roll")
check_eq(atf$infill_pounds, 675.0, "atf.infill")

gs <- grass_seed(5000.0, 5.0)
check_eq(gs$seed_pounds, 25.0, "gs.lbs")

pp <- pool_pump_sizing(15000.0, 8.0)
check_eq(pp$required_gpm, 31.25, "pp.gpm")

sf <- square_footage(40.0, 25.0)
check_eq(sf$square_feet, 1000.0, "sf.sqft")
check_eq(sf$square_yards, 111.111, "sf.sqyd")

cy <- cubic_yards(9.0, 6.0, 3.0)
check_eq(cy$cubic_feet, 162.0, "cy.cuft")
check_eq(cy$cubic_yards, 6.0, "cy.cuyd")

pv <- pipe_volume(4.0, 100.0)
check_true(pv$us_gallons > 65.0 && pv$liters > 245.0, "pv.vol")

tv <- tank_volume_cylinder(6.0, 8.0)
check_true(tv$us_gallons > 1690.0 && tv$liters > 6400.0, "tv.vol")

check_error(concrete_slab(-1.0, 10.0, 4.0, 10.0), "neg slab")
check_error(siding_materials(100.0, 100.0, 10.0, 10.0), "openings >= wall")
check_error(dehumidifier_sizing(500.0, "flooded"), "bad dampness")
check_error(solar_battery_sizing(20.0, 1.0, 1.2, 0.9), "bad dod")
check_error(water_heater_sizing(0L, 2L, 1L, 2.0, 1.0), "zero occupants")

# --- OHQS v1.10.0 Offline Validators & RFC 0001 Branching ---
valid_form <- list(
  schema_version = "1.0.0",
  form_id = "roof.replacement.v1",
  license = "CC-BY-4.0",
  updated_on = "2026-12-28",
  trade = list(slug = "roof.replacement", category = "exterior", label = list(en = "Roof Replacement", es = "Reemplazo de techo")),
  title = list(en = "Roof Replacement Scope Form", es = "Formulario de alcance de techo"),
  questions = list(
    list(
      id = "material_type", order = 1L, answer_type = "single_select", required = TRUE,
      prompt = list(en = "Select roofing material", es = "Seleccione el material del techo"),
      options = list(
        list(value = "asphalt", label = list(en = "Architectural asphalt", es = "Asfalto arquitectonico")),
        list(value = "metal", label = list(en = "Standing seam metal", es = "Metal de junta alzada"))
      ),
      when = NULL
    ),
    list(
      id = "tear_off_layers", order = 2L, answer_type = "number", required = TRUE,
      prompt = list(en = "Existing shingle layers", es = "Capas existentes de tejas"),
      options = list(),
      when = list(question_id = "material_type", op = "equals", values = c("asphalt"))
    )
  )
)

check_true(ohqs_validate_form(valid_form)$valid, "ohqs valid_form")
check_eq(length(ohqs_visible_questions(valid_form, list(material_type = "asphalt"))), 2L, "visible asphalt")
check_eq(length(ohqs_visible_questions(valid_form, list(material_type = "metal"))), 1L, "visible metal")

bad_form <- valid_form
bad_form$license <- "MIT"
bad_form$questions[[1]]$when <- list(question_id = "tear_off_layers", op = "equals", values = c("2"))
bad_form$questions[[2]]$prompt$en <- paste0("Costs ", "$", "500 extra?")
res_bad_form <- ohqs_validate_form(bad_form)
check_true(!res_bad_form$valid && length(res_bad_form$issues) >= 3L, "ohqs bad_form rejected")

valid_pack <- list(
  schema_version = "1.0.0",
  trade_slug = "roof.replacement",
  license = "CC-BY-4.0",
  updated_on = "2026-12-28",
  scope_items = list(list(id = "tear_off", label = list(en = "Remove existing roof", es = "Retirar techo"))),
  site_measurements = list(list(id = "area", label = list(en = "Roof area", es = "Area de techo"), unit = "sqft")),
  exclusions = list(list(id = "truss", label = list(en = "Truss redesign excluded", es = "Redisenio excluido"))),
  permit_triggers = c("Full roof covering replacement triggers municipal building permit."),
  homeowner_decisions = c("Confirm underlayment class and ridge ventilation before bidding.")
)
check_true(ohqs_validate_five_module_pack(valid_pack)$valid, "ohqs valid_pack")

bad_pack <- valid_pack
bad_pack$exclusions <- list()
bad_pack$permit_triggers <- c(paste0("Fee ", "$", "250 required"))
check_true(!ohqs_validate_five_module_pack(bad_pack)$valid, "ohqs bad_pack rejected")

valid_overlay <- list(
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
check_true(ohqs_validate_city_overlay(valid_overlay)$valid, "ohqs valid_overlay")

bad_overlay <- valid_overlay
bad_overlay$status <- "in_audit"
bad_overlay$disclaimer <- "Summary only."
bad_overlay$source_urls <- c("https://example.com/not-official")
res_bad_ov <- ohqs_validate_city_overlay(bad_overlay)
check_true(!res_bad_ov$valid && length(res_bad_ov$issues) >= 3L, "ohqs bad_overlay rejected")

cat("R_ALL_36_CALCULATORS_AND_OHQS_V1100_VALIDATORS_PASS\n")
