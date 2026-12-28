\name{homecalculators-package}
\alias{homecalculators-package}
\alias{homecalculators}
\alias{package_version_info}
\alias{list_calculators}
\alias{roof_pitch}
\alias{roof_squares}
\alias{siding_materials}
\alias{gutter_downspout_sizing}
\alias{concrete_slab}
\alias{sonotube_concrete}
\alias{asphalt_tonnage}
\alias{deck_boards}
\alias{railing_balusters}
\alias{fence_materials}
\alias{board_feet}
\alias{stair_geometry}
\alias{wheelchair_ramp_slope}
\alias{paint_coverage}
\alias{drywall_sheets}
\alias{tile_and_mortar}
\alias{backsplash_tile}
\alias{hardwood_flooring}
\alias{carpet_area}
\alias{attic_insulation}
\alias{btu_hvac_sizing}
\alias{cfm_airflow}
\alias{bathroom_exhaust_fan}
\alias{dehumidifier_sizing}
\alias{water_heater_sizing}
\alias{electrical_panel_load}
\alias{solar_battery_sizing}
\alias{mulch_volume}
\alias{gravel_volume}
\alias{artificial_turf_area}
\alias{grass_seed}
\alias{pool_pump_sizing}
\alias{square_footage}
\alias{cubic_yards}
\alias{pipe_volume}
\alias{tank_volume_cylinder}
\alias{ohqs_visible_questions}
\alias{ohqs_validate_form}
\alias{ohqs_validate_five_module_pack}
\alias{ohqs_validate_city_overlay}
\title{Pure-Math Residential Trade Calculators and OHQS v1.10.0 Validators}
\description{
Zero-dependency R package maintained by InstaBids Labs, Inc. implementing 36 pure-math
residential trade geometry, sizing, and material-quantity calculators with 14-language
numeric parity plus offline Open Home Quote Standard (OHQS v1.10.0) bilingual form,
5-module trade pack, and municipal permit-overlay validators. Computes physical
quantities and structured scope validation only, with zero invented dollar prices.
}
\usage{
package_version_info()
list_calculators()
roof_pitch(rise_in, run_in = 12.0)
roof_squares(footprint_sqft, pitch_rise_per_12 = 6.0, waste_percent = 10.0,
  bundles_per_square = 3L, underlayment_sqft_per_roll = 400.0)
siding_materials(wall_area_sqft, openings_sqft = 0.0, waste_percent = 10.0,
  panel_coverage_sqft = 10.0)
gutter_downspout_sizing(roof_drainage_sqft, rainfall_in_per_hr = 4.0,
  downspout_capacity_sqft = 600.0)
concrete_slab(length_ft, width_ft, thickness_in = 4.0, waste_percent = 10.0)
sonotube_concrete(diameter_in, depth_in, tube_count = 1L, waste_percent = 10.0)
asphalt_tonnage(length_ft, width_ft, compacted_depth_in = 3.0,
  density_lb_per_cuft = 145.0, waste_percent = 5.0)
deck_boards(deck_length_ft, deck_width_ft, board_width_in = 5.5,
  board_gap_in = 0.125, board_length_ft = 12.0, waste_percent = 10.0)
railing_balusters(railing_length_ft, baluster_width_in = 1.5, max_clear_spacing_in = 4.0)
fence_materials(run_length_ft, post_spacing_ft = 8.0, rails_per_section = 3L,
  picket_width_in = 5.5, picket_gap_in = 0.25, concrete_bags_per_post = 2L,
  waste_percent = 10.0)
board_feet(thickness_in, width_in, length_ft, quantity = 1L)
stair_geometry(total_rise_in, target_riser_in = 7.25, tread_depth_in = 10.5)
wheelchair_ramp_slope(rise_in, slope_ratio_denominator = 12.0, max_single_run_ft = 30.0)
paint_coverage(wall_area_sqft, coats = 2L, coverage_sqft_per_gallon = 350.0,
  openings_sqft = 0.0)
drywall_sheets(surface_area_sqft, sheet_length_ft = 8.0, sheet_width_ft = 4.0,
  waste_percent = 10.0)
tile_and_mortar(area_sqft, tile_length_in = 12.0, tile_width_in = 12.0,
  waste_percent = 10.0, mortar_sqft_per_50lb_bag = 80.0,
  grout_sqft_per_10lb_bag = 100.0)
backsplash_tile(width_in, height_in, tile_length_in = 6.0, tile_width_in = 3.0,
  waste_percent = 15.0)
hardwood_flooring(length_ft, width_ft, sqft_per_box = 20.0, waste_percent = 10.0)
carpet_area(length_ft, width_ft, roll_width_ft = 12.0, waste_percent = 10.0)
attic_insulation(attic_area_sqft, target_r_value = 49.0, existing_r_value = 0.0,
  r_per_inch = 3.5, bag_coverage_sqft_at_r_added = 40.0)
btu_hvac_sizing(conditioned_sqft, ceiling_height_ft = 8.0, btu_per_sqft = 25.0)
cfm_airflow(length_ft, width_ft, height_ft = 8.0, air_changes_per_hour = 6.0)
bathroom_exhaust_fan(area_sqft, ceiling_height_ft = 8.0)
dehumidifier_sizing(area_sqft, dampness = "moderate")
water_heater_sizing(occupants, simultaneous_showers = 2L, simultaneous_faucets = 1L,
  shower_gpm = 2.0, faucet_gpm = 1.0)
electrical_panel_load(conditioned_sqft, small_appliance_circuits = 2L,
  laundry_circuits = 1L, fixed_appliances_va = 0.0, voltage = 240.0)
solar_battery_sizing(daily_load_kwh, backup_days = 1.0,
  depth_of_discharge = 0.85, round_trip_efficiency = 0.90)
mulch_volume(area_sqft, depth_in = 3.0, bag_cuft = 2.0)
gravel_volume(length_ft, width_ft, depth_in = 4.0, tons_per_cubic_yard = 1.4,
  waste_percent = 10.0)
artificial_turf_area(length_ft, width_ft, roll_width_ft = 15.0,
  infill_lbs_per_sqft = 1.5, waste_percent = 10.0)
grass_seed(area_sqft, lbs_per_1000_sqft = 5.0)
pool_pump_sizing(pool_gallons, turnover_hours = 8.0)
square_footage(length_ft, width_ft)
cubic_yards(length_ft, width_ft, depth_ft)
pipe_volume(inner_diameter_in, length_ft)
tank_volume_cylinder(diameter_ft, height_ft)
ohqs_visible_questions(form, answers = list())
ohqs_validate_form(form)
ohqs_validate_five_module_pack(pack)
ohqs_validate_city_overlay(overlay)
}
\arguments{
\item{rise_in, run_in, footprint_sqft, pitch_rise_per_12, waste_percent, bundles_per_square, underlayment_sqft_per_roll}{Roof geometry and roofing material parameters.}
\item{wall_area_sqft, openings_sqft, panel_coverage_sqft, roof_drainage_sqft, rainfall_in_per_hr, downspout_capacity_sqft}{Exterior siding and gutter drainage sizing parameters.}
\item{length_ft, width_ft, thickness_in, diameter_in, depth_in, tube_count, compacted_depth_in, density_lb_per_cuft}{Concrete, footing tube, and asphalt physical dimensions.}
\item{deck_length_ft, deck_width_ft, board_width_in, board_gap_in, board_length_ft, railing_length_ft, baluster_width_in, max_clear_spacing_in}{Decking and guardrail layout dimensions.}
\item{run_length_ft, post_spacing_ft, rails_per_section, picket_width_in, picket_gap_in, concrete_bags_per_post, quantity, total_rise_in, target_riser_in, tread_depth_in, slope_ratio_denominator, max_single_run_ft}{Fencing, lumber board-feet, stair, and ramp geometry parameters.}
\item{coats, coverage_sqft_per_gallon, surface_area_sqft, sheet_length_ft, sheet_width_ft, area_sqft, tile_length_in, tile_width_in, mortar_sqft_per_50lb_bag, grout_sqft_per_10lb_bag, width_in, height_in, sqft_per_box, roll_width_ft}{Interior finish, drywall, tile, flooring, and carpet sizing parameters.}
\item{attic_area_sqft, target_r_value, existing_r_value, r_per_inch, bag_coverage_sqft_at_r_added, conditioned_sqft, ceiling_height_ft, btu_per_sqft, height_ft, air_changes_per_hour, dampness}{Insulation, HVAC, airflow, exhaust fan, and dehumidifier parameters.}
\item{occupants, simultaneous_showers, simultaneous_faucets, shower_gpm, faucet_gpm, small_appliance_circuits, laundry_circuits, fixed_appliances_va, voltage, daily_load_kwh, backup_days, depth_of_discharge, round_trip_efficiency}{Water heater, electrical panel load, and solar battery sizing parameters.}
\item{bag_cuft, tons_per_cubic_yard, infill_lbs_per_sqft, lbs_per_1000_sqft, pool_gallons, turnover_hours, depth_ft, inner_diameter_in, diameter_ft}{Landscaping, pool circulation, and general volume parameters.}
\item{form, answers, pack, overlay}{OHQS v1.10.0 list structures passed to offline scope and municipal overlay validators.}
}
\value{
Named lists (or a data.frame for \code{list_calculators()}) containing strictly physical
dimensions, engineering sizing outputs, material counts, or OHQS validation results.
}
\examples{
concrete_slab(20, 10, 4, 10)
roof_squares(2000, 6, 10)
nrow(list_calculators())
}
