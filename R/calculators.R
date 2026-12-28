# Zero-dependency pure-math residential trade geometry, sizing, and material-quantity calculators.
# Maintained openly by InstaBids Labs, Inc. (MIT License).
# Strictly computes physical dimensions, engineering sizing, and material quantities — zero pricing.

.GAL_PER_CUFT <- 7.480519
.LITERS_PER_GAL <- 3.785412
.SQFT_PER_ACRE <- 43560.0
.SQFT_PER_SQM <- 10.76391
.CUFT_PER_CUYD <- 27.0
.CUFT_PER_CUM <- 35.314667

.require_pos <- function(val, name) {
  if (!is.numeric(val) || length(val) != 1L || is.na(val) || !is.finite(val) || val <= 0) {
    stop(sprintf("%s must be a finite positive number", name), call. = FALSE)
  }
  as.double(val)
}

.require_nonneg <- function(val, name) {
  if (!is.numeric(val) || length(val) != 1L || is.na(val) || !is.finite(val) || val < 0) {
    stop(sprintf("%s must be a finite non-negative number", name), call. = FALSE)
  }
  as.double(val)
}

.require_pos_int <- function(val, name) {
  v <- .require_pos(val, name)
  if (abs(v - round(v)) > 1e-9) {
    stop(sprintf("%s must be a positive integer", name), call. = FALSE)
  }
  as.integer(round(v))
}

.require_nonneg_int <- function(val, name) {
  v <- .require_nonneg(val, name)
  if (abs(v - round(v)) > 1e-9) {
    stop(sprintf("%s must be a non-negative integer", name), call. = FALSE)
  }
  as.integer(round(v))
}

# Half-away-from-zero rounding for exact 14-language numeric parity.
.r_round <- function(x, digits = 2L) {
  factor <- 10^digits
  floor(x * factor + 0.5 + 1e-12) / factor
}

.r_ceil <- function(x) {
  as.integer(ceiling(round(x, 9L)))
}

.r_round_int <- function(x) {
  as.integer(floor(x + 0.5 + 1e-12))
}

.hypot <- function(a, b) {
  sqrt(a * a + b * b)
}

package_version_info <- function() {
  list(package_version = "1.0.0", ohqs_version = "1.10.0")
}

list_calculators <- function() {
  data.frame(
    slug = c(
      "artificial-turf", "asphalt", "attic-insulation-sizing", "backsplash-tile",
      "bathroom-exhaust-fan", "board-foot", "btu-hvac-sizing", "carpet",
      "cfm-airflow", "concrete", "cubic-yard", "deck-boards",
      "dehumidifier-sizing", "drywall", "electrical-panel-load", "fence-materials",
      "grass-seed", "gravel", "gutter-downspout-sizing", "hardwood-flooring",
      "mulch", "paint", "pipe-volume", "pool-pump-sizing",
      "railing-baluster", "roof-pitch", "roof-squares", "siding-materials",
      "solar-battery-sizing", "sonotube-concrete", "square-footage", "stair-geometry",
      "tank-volume", "tile-grout-mortar", "water-heater-sizing", "wheelchair-ramp-slope"
    ),
    fn = c(
      "artificial_turf_area", "asphalt_tonnage", "attic_insulation", "backsplash_tile",
      "bathroom_exhaust_fan", "board_feet", "btu_hvac_sizing", "carpet_area",
      "cfm_airflow", "concrete_slab", "cubic_yards", "deck_boards",
      "dehumidifier_sizing", "drywall_sheets", "electrical_panel_load", "fence_materials",
      "grass_seed", "gravel_volume", "gutter_downspout_sizing", "hardwood_flooring",
      "mulch_volume", "paint_coverage", "pipe_volume", "pool_pump_sizing",
      "railing_balusters", "roof_pitch", "roof_squares", "siding_materials",
      "solar_battery_sizing", "sonotube_concrete", "square_footage", "stair_geometry",
      "tank_volume_cylinder", "tile_and_mortar", "water_heater_sizing", "wheelchair_ramp_slope"
    ),
    web_url = c(
      "https://instabids.ai/us/calculators/artificial-turf",
      "https://instabids.ai/us/calculators/asphalt",
      "https://instabids.ai/us/calculators/attic-insulation-sizing",
      "https://instabids.ai/us/calculators/backsplash-tile",
      "https://instabids.ai/us/calculators/bathroom-exhaust-fan",
      "https://instabids.ai/us/calculators/board-foot",
      "https://instabids.ai/us/calculators/btu-hvac-sizing",
      "https://instabids.ai/us/calculators/carpet",
      "https://instabids.ai/us/calculators/cfm-airflow",
      "https://instabids.ai/us/calculators/concrete",
      "https://instabids.ai/us/calculators/cubic-yard",
      "https://instabids.ai/us/calculators/deck-boards",
      "https://instabids.ai/us/calculators/dehumidifier-sizing",
      "https://instabids.ai/us/calculators/drywall",
      "https://instabids.ai/us/calculators/electrical-panel-load",
      "https://instabids.ai/us/calculators/fence-materials",
      "https://instabids.ai/us/calculators/grass-seed",
      "https://instabids.ai/us/calculators/gravel",
      "https://instabids.ai/us/calculators/gutter-guards",
      "https://instabids.ai/us/calculators/hardwood-flooring",
      "https://instabids.ai/us/calculators/mulch",
      "https://instabids.ai/us/calculators/paint",
      "https://instabids.ai/us/calculators/pipe-volume",
      "https://instabids.ai/us/calculators/pool-pump-sizing",
      "https://instabids.ai/us/calculators/railing-baluster",
      "https://instabids.ai/us/calculators/roof-pitch",
      "https://instabids.ai/us/calculators/roof-squares",
      "https://instabids.ai/us/calculators/siding-materials",
      "https://instabids.ai/us/calculators/solar-battery-sizing",
      "https://instabids.ai/us/calculators/sonotube-concrete",
      "https://instabids.ai/us/calculators/square-footage",
      "https://instabids.ai/us/calculators",
      "https://instabids.ai/us/calculators/tank-volume",
      "https://instabids.ai/us/calculators/tile-grout-mortar",
      "https://instabids.ai/us/calculators/water-heater-sizing",
      "https://instabids.ai/us/calculators/wheelchair-ramp-slope"
    ),
    stringsAsFactors = FALSE
  )
}

# --- Roofing & Exterior ---

roof_pitch <- function(rise_in, run_in = 12.0) {
  rise <- .require_nonneg(rise_in, "rise_in")
  run <- .require_pos(run_in, "run_in")
  ratio_12 <- (rise / run) * 12.0
  angle_deg <- atan2(rise, run) * 180.0 / pi
  slope_pct <- (rise / run) * 100.0
  mult <- .hypot(rise, run) / run
  list(
    pitch_ratio = sprintf("%g/12", .r_round(ratio_12, 2L)),
    rise_per_12 = .r_round(ratio_12, 2L),
    angle_degrees = .r_round(angle_deg, 2L),
    slope_percent = .r_round(slope_pct, 2L),
    pitch_multiplier = .r_round(mult, 4L)
  )
}

roof_squares <- function(
  footprint_sqft,
  pitch_rise_per_12 = 6.0,
  waste_percent = 10.0,
  bundles_per_square = 3L,
  underlayment_sqft_per_roll = 400.0
) {
  fp <- .require_pos(footprint_sqft, "footprint_sqft")
  rise <- .require_nonneg(pitch_rise_per_12, "pitch_rise_per_12")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  bps <- .require_pos_int(bundles_per_square, "bundles_per_square")
  roll_sqft <- .require_pos(underlayment_sqft_per_roll, "underlayment_sqft_per_roll")
  mult <- .hypot(rise, 12.0) / 12.0
  sloped <- fp * mult
  total <- sloped * (1.0 + waste / 100.0)
  squares <- total / 100.0
  list(
    pitch_multiplier = .r_round(mult, 4L),
    sloped_sqft = .r_round(sloped, 2L),
    total_sqft_with_waste = .r_round(total, 2L),
    roofing_squares = .r_round(squares, 2L),
    shingle_bundles = .r_ceil(squares * bps),
    underlayment_rolls = .r_ceil(total / roll_sqft)
  )
}

siding_materials <- function(
  wall_area_sqft,
  openings_sqft = 0.0,
  waste_percent = 10.0,
  panel_coverage_sqft = 10.0
) {
  wall <- .require_pos(wall_area_sqft, "wall_area_sqft")
  openings <- .require_nonneg(openings_sqft, "openings_sqft")
  if (openings >= wall) stop("openings_sqft must be less than wall_area_sqft", call. = FALSE)
  waste <- .require_nonneg(waste_percent, "waste_percent")
  panel_cov <- .require_pos(panel_coverage_sqft, "panel_coverage_sqft")
  net <- wall - openings
  total <- net * (1.0 + waste / 100.0)
  list(
    net_sqft = .r_round(net, 2L),
    total_sqft_with_waste = .r_round(total, 2L),
    siding_squares = .r_round(total / 100.0, 2L),
    panels_needed = .r_ceil(total / panel_cov)
  )
}

gutter_downspout_sizing <- function(
  roof_drainage_sqft,
  rainfall_in_per_hr = 4.0,
  downspout_capacity_sqft = 600.0
) {
  area <- .require_pos(roof_drainage_sqft, "roof_drainage_sqft")
  rain <- .require_pos(rainfall_in_per_hr, "rainfall_in_per_hr")
  cap <- .require_pos(downspout_capacity_sqft, "downspout_capacity_sqft")
  peak_gpm <- area * rain * 0.01039
  list(
    roof_drainage_sqft = .r_round(area, 2L),
    peak_runoff_gpm = .r_round(peak_gpm, 2L),
    recommended_downspouts = max(1L, .r_ceil(area / cap))
  )
}

# --- Concrete, Masonry & Paving ---

concrete_slab <- function(length_ft, width_ft, thickness_in = 4.0, waste_percent = 10.0) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  t <- .require_pos(thickness_in, "thickness_in")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  base_cuft <- l * w * (t / 12.0)
  total_cuft <- base_cuft * (1.0 + waste / 100.0)
  list(
    area_sqft = .r_round(l * w, 2L),
    base_cubic_feet = .r_round(base_cuft, 2L),
    total_cubic_feet = .r_round(total_cuft, 2L),
    total_cubic_yards = .r_round(total_cuft / .CUFT_PER_CUYD, 3L),
    bags_60lb = .r_ceil(total_cuft / 0.45),
    bags_80lb = .r_ceil(total_cuft / 0.60)
  )
}

sonotube_concrete <- function(diameter_in, depth_in, tube_count = 1L, waste_percent = 10.0) {
  diam_ft <- .require_pos(diameter_in, "diameter_in") / 12.0
  depth_ft <- .require_pos(depth_in, "depth_in") / 12.0
  count <- .require_pos_int(tube_count, "tube_count")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  per_tube <- pi * ((diam_ft / 2.0)^2) * depth_ft
  total <- per_tube * count * (1.0 + waste / 100.0)
  list(
    tube_count = count,
    cubic_feet_per_tube = .r_round(per_tube, 3L),
    total_cubic_feet = .r_round(total, 3L),
    total_cubic_yards = .r_round(total / .CUFT_PER_CUYD, 3L),
    bags_80lb = .r_ceil(total / 0.60)
  )
}

asphalt_tonnage <- function(
  length_ft,
  width_ft,
  compacted_depth_in = 3.0,
  density_lb_per_cuft = 145.0,
  waste_percent = 5.0
) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  d <- .require_pos(compacted_depth_in, "compacted_depth_in")
  density <- .require_pos(density_lb_per_cuft, "density_lb_per_cuft")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  cuft <- l * w * (d / 12.0) * (1.0 + waste / 100.0)
  tons <- (cuft * density) / 2000.0
  list(
    area_sqft = .r_round(l * w, 2L),
    cubic_yards = .r_round(cuft / .CUFT_PER_CUYD, 3L),
    estimated_tons = .r_round(tons, 2L)
  )
}

# --- Decking, Fencing & Carpentry ---

deck_boards <- function(
  deck_length_ft,
  deck_width_ft,
  board_width_in = 5.5,
  board_gap_in = 0.125,
  board_length_ft = 12.0,
  waste_percent = 10.0
) {
  d_len <- .require_pos(deck_length_ft, "deck_length_ft")
  d_wid <- .require_pos(deck_width_ft, "deck_width_ft")
  b_wid <- .require_pos(board_width_in, "board_width_in")
  gap <- .require_nonneg(board_gap_in, "board_gap_in")
  b_len <- .require_pos(board_length_ft, "board_length_ft")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  rows <- .r_ceil((d_wid * 12.0) / (b_wid + gap))
  total_lin <- rows * d_len * (1.0 + waste / 100.0)
  list(
    deck_area_sqft = .r_round(d_len * d_wid, 2L),
    board_rows = rows,
    total_linear_feet = .r_round(total_lin, 2L),
    boards_needed = .r_ceil(total_lin / b_len)
  )
}

railing_balusters <- function(railing_length_ft, baluster_width_in = 1.5, max_clear_spacing_in = 4.0) {
  run_in <- .require_pos(railing_length_ft, "railing_length_ft") * 12.0
  b_wid <- .require_pos(baluster_width_in, "baluster_width_in")
  max_gap <- .require_pos(max_clear_spacing_in, "max_clear_spacing_in")
  n <- max(1L, .r_ceil((run_in - max_gap) / (b_wid + max_gap)))
  actual_gap <- (run_in - n * b_wid) / (n + 1.0)
  list(
    balusters_needed = n,
    actual_clear_spacing_in = .r_round(actual_gap, 3L),
    on_center_spacing_in = .r_round(actual_gap + b_wid, 3L)
  )
}

fence_materials <- function(
  run_length_ft,
  post_spacing_ft = 8.0,
  rails_per_section = 3L,
  picket_width_in = 5.5,
  picket_gap_in = 0.25,
  concrete_bags_per_post = 2L,
  waste_percent = 10.0
) {
  run <- .require_pos(run_length_ft, "run_length_ft")
  spacing <- .require_pos(post_spacing_ft, "post_spacing_ft")
  rails <- .require_pos_int(rails_per_section, "rails_per_section")
  p_wid <- .require_pos(picket_width_in, "picket_width_in")
  p_gap <- .require_nonneg(picket_gap_in, "picket_gap_in")
  bags_post <- .require_nonneg_int(concrete_bags_per_post, "concrete_bags_per_post")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  sections <- .r_ceil(run / spacing)
  posts <- sections + 1L
  base_pickets <- .r_ceil((run * 12.0) / (p_wid + p_gap))
  total_pickets <- .r_ceil(base_pickets * (1.0 + waste / 100.0))
  list(
    sections = sections,
    posts_needed = posts,
    rails_needed = sections * rails,
    pickets_needed = total_pickets,
    concrete_bags_needed = posts * bags_post
  )
}

board_feet <- function(thickness_in, width_in, length_ft, quantity = 1L) {
  t <- .require_pos(thickness_in, "thickness_in")
  w <- .require_pos(width_in, "width_in")
  l <- .require_pos(length_ft, "length_ft")
  qty <- .require_pos_int(quantity, "quantity")
  per_piece <- (t * w * l) / 12.0
  list(
    board_feet_per_piece = .r_round(per_piece, 3L),
    total_board_feet = .r_round(per_piece * qty, 3L),
    quantity = qty
  )
}

stair_geometry <- function(total_rise_in, target_riser_in = 7.25, tread_depth_in = 10.5) {
  rise <- .require_pos(total_rise_in, "total_rise_in")
  target <- .require_pos(target_riser_in, "target_riser_in")
  tread <- .require_pos(tread_depth_in, "tread_depth_in")
  risers <- max(1L, .r_round_int(rise / target))
  actual_riser <- rise / risers
  treads <- max(0L, risers - 1L)
  total_run <- treads * tread
  stringer <- .hypot(rise, total_run)
  list(
    riser_count = risers,
    actual_riser_in = .r_round(actual_riser, 3L),
    tread_count = treads,
    tread_depth_in = .r_round(tread, 2L),
    total_run_in = .r_round(total_run, 2L),
    stringer_length_in = .r_round(stringer, 2L)
  )
}

wheelchair_ramp_slope <- function(rise_in, slope_ratio_denominator = 12.0, max_single_run_ft = 30.0) {
  rise <- .require_pos(rise_in, "rise_in")
  denom <- .require_pos(slope_ratio_denominator, "slope_ratio_denominator")
  max_run <- .require_pos(max_single_run_ft, "max_single_run_ft")
  run_in <- rise * denom
  run_ft <- run_in / 12.0
  angle <- atan2(1.0, denom) * 180.0 / pi
  landings <- max(0L, .r_ceil(run_ft / max_run) - 1L)
  list(
    slope_ratio = sprintf("1:%g", .r_round(denom, 1L)),
    run_inches = .r_round(run_in, 2L),
    run_feet = .r_round(run_ft, 2L),
    angle_degrees = .r_round(angle, 2L),
    intermediate_landings = landings
  )
}

# --- Interior Finishes, Insulation & Flooring ---

paint_coverage <- function(wall_area_sqft, coats = 2L, coverage_sqft_per_gallon = 350.0, openings_sqft = 0.0) {
  wall <- .require_pos(wall_area_sqft, "wall_area_sqft")
  openings <- .require_nonneg(openings_sqft, "openings_sqft")
  if (openings >= wall) stop("openings_sqft must be less than wall_area_sqft", call. = FALSE)
  c_cnt <- .require_pos_int(coats, "coats")
  cov <- .require_pos(coverage_sqft_per_gallon, "coverage_sqft_per_gallon")
  net <- wall - openings
  total_area <- net * c_cnt
  exact_gal <- total_area / cov
  list(
    net_area_sqft = .r_round(net, 2L),
    total_coat_area_sqft = .r_round(total_area, 2L),
    exact_gallons = .r_round(exact_gal, 2L),
    gallons_to_buy = .r_ceil(exact_gal),
    quarts_equivalent = .r_ceil(exact_gal * 4.0)
  )
}

drywall_sheets <- function(surface_area_sqft, sheet_length_ft = 8.0, sheet_width_ft = 4.0, waste_percent = 10.0) {
  area <- .require_pos(surface_area_sqft, "surface_area_sqft")
  s_len <- .require_pos(sheet_length_ft, "sheet_length_ft")
  s_wid <- .require_pos(sheet_width_ft, "sheet_width_ft")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  sheet_sqft <- s_len * s_wid
  total <- area * (1.0 + waste / 100.0)
  sheets <- .r_ceil(total / sheet_sqft)
  list(
    total_area_sqft = .r_round(total, 2L),
    sheet_area_sqft = .r_round(sheet_sqft, 2L),
    sheets_needed = sheets,
    joint_tape_feet = .r_ceil(sheets * (s_len + s_wid)),
    screws_estimated = sheets * 32L
  )
}

tile_and_mortar <- function(
  area_sqft,
  tile_length_in = 12.0,
  tile_width_in = 12.0,
  waste_percent = 10.0,
  mortar_sqft_per_50lb_bag = 80.0,
  grout_sqft_per_10lb_bag = 100.0
) {
  area <- .require_pos(area_sqft, "area_sqft")
  t_len <- .require_pos(tile_length_in, "tile_length_in")
  t_wid <- .require_pos(tile_width_in, "tile_width_in")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  m_cov <- .require_pos(mortar_sqft_per_50lb_bag, "mortar_sqft_per_50lb_bag")
  g_cov <- .require_pos(grout_sqft_per_10lb_bag, "grout_sqft_per_10lb_bag")
  tile_sqft <- (t_len * t_wid) / 144.0
  total <- area * (1.0 + waste / 100.0)
  list(
    total_area_sqft = .r_round(total, 2L),
    tiles_needed = .r_ceil(total / tile_sqft),
    thinset_50lb_bags = .r_ceil(total / m_cov),
    grout_10lb_bags = .r_ceil(total / g_cov)
  )
}

backsplash_tile <- function(width_in, height_in, tile_length_in = 6.0, tile_width_in = 3.0, waste_percent = 15.0) {
  w <- .require_pos(width_in, "width_in")
  h <- .require_pos(height_in, "height_in")
  tl <- .require_pos(tile_length_in, "tile_length_in")
  tw <- .require_pos(tile_width_in, "tile_width_in")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  net <- (w * h) / 144.0
  total <- net * (1.0 + waste / 100.0)
  tile_sqft <- (tl * tw) / 144.0
  list(
    net_area_sqft = .r_round(net, 2L),
    total_area_sqft = .r_round(total, 2L),
    tiles_needed = .r_ceil(total / tile_sqft)
  )
}

hardwood_flooring <- function(length_ft, width_ft, sqft_per_box = 20.0, waste_percent = 10.0) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  box <- .require_pos(sqft_per_box, "sqft_per_box")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  net <- l * w
  total <- net * (1.0 + waste / 100.0)
  list(
    net_area_sqft = .r_round(net, 2L),
    total_area_sqft = .r_round(total, 2L),
    boxes_needed = .r_ceil(total / box)
  )
}

carpet_area <- function(length_ft, width_ft, roll_width_ft = 12.0, waste_percent = 10.0) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  roll_w <- .require_pos(roll_width_ft, "roll_width_ft")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  total <- l * w * (1.0 + waste / 100.0)
  list(
    total_sqft = .r_round(total, 2L),
    total_sqyd = .r_round(total / 9.0, 2L),
    linear_feet_of_roll = .r_round(total / roll_w, 2L)
  )
}

attic_insulation <- function(
  attic_area_sqft,
  target_r_value = 49.0,
  existing_r_value = 0.0,
  r_per_inch = 3.5,
  bag_coverage_sqft_at_r_added = 40.0
) {
  area <- .require_pos(attic_area_sqft, "attic_area_sqft")
  target <- .require_pos(target_r_value, "target_r_value")
  existing <- .require_nonneg(existing_r_value, "existing_r_value")
  rpi <- .require_pos(r_per_inch, "r_per_inch")
  bag_cov <- .require_pos(bag_coverage_sqft_at_r_added, "bag_coverage_sqft_at_r_added")
  added_r <- max(0.0, target - existing)
  added_in <- added_r / rpi
  bags <- if (added_r == 0.0) 0L else .r_ceil(area / bag_cov)
  list(
    added_r_value = .r_round(added_r, 1L),
    added_depth_in = .r_round(added_in, 2L),
    bags_needed = bags
  )
}

# --- HVAC, Ventilation, Plumbing & Electrical Sizing ---

btu_hvac_sizing <- function(conditioned_sqft, ceiling_height_ft = 8.0, btu_per_sqft = 25.0) {
  area <- .require_pos(conditioned_sqft, "conditioned_sqft")
  height <- .require_pos(ceiling_height_ft, "ceiling_height_ft")
  factor <- .require_pos(btu_per_sqft, "btu_per_sqft")
  btu <- area * factor * (height / 8.0)
  tons <- btu / 12000.0
  list(
    estimated_btu_per_hr = .r_round_int(btu),
    estimated_tons = .r_round(tons, 2L),
    nominal_half_ton_step = .r_round(.r_ceil(tons * 2.0) / 2.0, 1L)
  )
}

cfm_airflow <- function(length_ft, width_ft, height_ft = 8.0, air_changes_per_hour = 6.0) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  h <- .require_pos(height_ft, "height_ft")
  ach <- .require_pos(air_changes_per_hour, "air_changes_per_hour")
  vol <- l * w * h
  cfm <- (vol * ach) / 60.0
  list(
    room_volume_cuft = .r_round(vol, 2L),
    required_cfm = .r_round(cfm, 1L)
  )
}

bathroom_exhaust_fan <- function(area_sqft, ceiling_height_ft = 8.0) {
  area <- .require_pos(area_sqft, "area_sqft")
  height <- .require_pos(ceiling_height_ft, "ceiling_height_ft")
  by_area <- area
  by_ach <- (area * height * 8.0) / 60.0
  rec <- max(50.0, by_area, by_ach)
  list(
    cfm_by_area = .r_round(by_area, 1L),
    cfm_by_8_ach = .r_round(by_ach, 1L),
    recommended_min_cfm = .r_ceil(rec)
  )
}

dehumidifier_sizing <- function(area_sqft, dampness = "moderate") {
  area <- .require_pos(area_sqft, "area_sqft")
  if (!is.character(dampness) || length(dampness) != 1L) {
    stop("dampness must be a character string", call. = FALSE)
  }
  key <- tolower(trimws(dampness))
  factors <- c(mild = 0.025, moderate = 0.035, very_damp = 0.050, wet = 0.065)
  if (!(key %in% names(factors))) {
    stop("dampness must be one of mild, moderate, very_damp, wet", call. = FALSE)
  }
  pints <- max(20.0, area * unname(factors[[key]]))
  list(
    area_sqft = .r_round(area, 2L),
    dampness = key,
    recommended_pints_per_day = .r_ceil(pints)
  )
}

water_heater_sizing <- function(
  occupants,
  simultaneous_showers = 2L,
  simultaneous_faucets = 1L,
  shower_gpm = 2.0,
  faucet_gpm = 1.0
) {
  occ <- .require_pos_int(occupants, "occupants")
  showers <- .require_nonneg_int(simultaneous_showers, "simultaneous_showers")
  faucets <- .require_nonneg_int(simultaneous_faucets, "simultaneous_faucets")
  s_gpm <- .require_pos(shower_gpm, "shower_gpm")
  f_gpm <- .require_pos(faucet_gpm, "faucet_gpm")
  peak_gpm <- showers * s_gpm + faucets * f_gpm
  fhr <- max(40L, 20L + occ * 12L + showers * 10L)
  list(
    occupants = occ,
    peak_demand_gpm = .r_round(peak_gpm, 2L),
    recommended_tank_fhr_gallons = fhr
  )
}

electrical_panel_load <- function(
  conditioned_sqft,
  small_appliance_circuits = 2L,
  laundry_circuits = 1L,
  fixed_appliances_va = 0.0,
  voltage = 240.0
) {
  area <- .require_pos(conditioned_sqft, "conditioned_sqft")
  sa <- .require_nonneg_int(small_appliance_circuits, "small_appliance_circuits")
  laundry <- .require_nonneg_int(laundry_circuits, "laundry_circuits")
  fixed <- .require_nonneg(fixed_appliances_va, "fixed_appliances_va")
  volts <- .require_pos(voltage, "voltage")
  general_va <- area * 3.0 + sa * 1500.0 + laundry * 1500.0
  demand_general <- min(3000.0, general_va) + max(0.0, general_va - 3000.0) * 0.35
  total_demand <- demand_general + fixed
  amps <- total_demand / volts
  list(
    general_connected_va = .r_round_int(general_va),
    general_demand_va = .r_round_int(demand_general),
    total_demand_va = .r_round_int(total_demand),
    estimated_amps = .r_round(amps, 1L)
  )
}

solar_battery_sizing <- function(
  daily_load_kwh,
  backup_days = 1.0,
  depth_of_discharge = 0.85,
  round_trip_efficiency = 0.90
) {
  load <- .require_pos(daily_load_kwh, "daily_load_kwh")
  days <- .require_pos(backup_days, "backup_days")
  dod <- .require_pos(depth_of_discharge, "depth_of_discharge")
  eff <- .require_pos(round_trip_efficiency, "round_trip_efficiency")
  if (dod > 1.0 || eff > 1.0) {
    stop("depth_of_discharge and round_trip_efficiency must be <= 1.0", call. = FALSE)
  }
  usable <- load * days
  nominal <- usable / (dod * eff)
  list(
    usable_kwh_required = .r_round(usable, 2L),
    nominal_battery_kwh = .r_round(nominal, 2L)
  )
}

# --- Landscaping, Grading & Pool ---

mulch_volume <- function(area_sqft, depth_in = 3.0, bag_cuft = 2.0) {
  area <- .require_pos(area_sqft, "area_sqft")
  depth <- .require_pos(depth_in, "depth_in")
  bag <- .require_pos(bag_cuft, "bag_cuft")
  cuft <- area * (depth / 12.0)
  list(
    cubic_feet = .r_round(cuft, 2L),
    cubic_yards = .r_round(cuft / .CUFT_PER_CUYD, 3L),
    bags_needed = .r_ceil(cuft / bag)
  )
}

gravel_volume <- function(
  length_ft,
  width_ft,
  depth_in = 4.0,
  tons_per_cubic_yard = 1.4,
  waste_percent = 10.0
) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  d <- .require_pos(depth_in, "depth_in")
  tpy <- .require_pos(tons_per_cubic_yard, "tons_per_cubic_yard")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  cuyd <- (l * w * (d / 12.0) / .CUFT_PER_CUYD) * (1.0 + waste / 100.0)
  list(
    area_sqft = .r_round(l * w, 2L),
    cubic_yards = .r_round(cuyd, 3L),
    estimated_tons = .r_round(cuyd * tpy, 2L)
  )
}

artificial_turf_area <- function(
  length_ft,
  width_ft,
  roll_width_ft = 15.0,
  infill_lbs_per_sqft = 1.5,
  waste_percent = 10.0
) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  rw <- .require_pos(roll_width_ft, "roll_width_ft")
  infill <- .require_nonneg(infill_lbs_per_sqft, "infill_lbs_per_sqft")
  waste <- .require_nonneg(waste_percent, "waste_percent")
  net <- l * w
  total <- net * (1.0 + waste / 100.0)
  list(
    net_area_sqft = .r_round(net, 2L),
    total_area_sqft = .r_round(total, 2L),
    roll_linear_feet = .r_round(total / rw, 2L),
    infill_pounds = .r_round(net * infill, 1L)
  )
}

grass_seed <- function(area_sqft, lbs_per_1000_sqft = 5.0) {
  area <- .require_pos(area_sqft, "area_sqft")
  rate <- .require_pos(lbs_per_1000_sqft, "lbs_per_1000_sqft")
  list(
    area_sqft = .r_round(area, 2L),
    seed_pounds = .r_round((area / 1000.0) * rate, 2L)
  )
}

pool_pump_sizing <- function(pool_gallons, turnover_hours = 8.0) {
  gal <- .require_pos(pool_gallons, "pool_gallons")
  hrs <- .require_pos(turnover_hours, "turnover_hours")
  list(
    pool_gallons = .r_round(gal, 1L),
    turnover_hours = .r_round(hrs, 2L),
    required_gpm = .r_round(gal / (hrs * 60.0), 2L)
  )
}

# --- Universal Geometry & Volume ---

square_footage <- function(length_ft, width_ft) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  sqft <- l * w
  list(
    square_feet = .r_round(sqft, 2L),
    square_yards = .r_round(sqft / 9.0, 3L),
    square_meters = .r_round(sqft / .SQFT_PER_SQM, 3L),
    acres = .r_round(sqft / .SQFT_PER_ACRE, 5L)
  )
}

cubic_yards <- function(length_ft, width_ft, depth_ft) {
  l <- .require_pos(length_ft, "length_ft")
  w <- .require_pos(width_ft, "width_ft")
  d <- .require_pos(depth_ft, "depth_ft")
  cuft <- l * w * d
  list(
    cubic_feet = .r_round(cuft, 3L),
    cubic_yards = .r_round(cuft / .CUFT_PER_CUYD, 3L),
    cubic_meters = .r_round(cuft / .CUFT_PER_CUM, 3L)
  )
}

pipe_volume <- function(inner_diameter_in, length_ft) {
  d_ft <- .require_pos(inner_diameter_in, "inner_diameter_in") / 12.0
  l <- .require_pos(length_ft, "length_ft")
  cuft <- pi * ((d_ft / 2.0)^2) * l
  gal <- cuft * .GAL_PER_CUFT
  list(
    cubic_feet = .r_round(cuft, 4L),
    us_gallons = .r_round(gal, 3L),
    liters = .r_round(gal * .LITERS_PER_GAL, 3L)
  )
}

tank_volume_cylinder <- function(diameter_ft, height_ft) {
  d <- .require_pos(diameter_ft, "diameter_ft")
  h <- .require_pos(height_ft, "height_ft")
  cuft <- pi * ((d / 2.0)^2) * h
  gal <- cuft * .GAL_PER_CUFT
  list(
    cubic_feet = .r_round(cuft, 2L),
    us_gallons = .r_round(gal, 2L),
    liters = .r_round(gal * .LITERS_PER_GAL, 2L)
  )
}
