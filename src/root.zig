const std = @import("std");
const math = std.math;
const mem = std.mem;
const ascii = std.ascii;

pub const PACKAGE_VERSION: []const u8 = "1.0.0";
pub const OHQS_VERSION: []const u8 = "1.11.1";

const GAL_PER_CUFT: f64 = 7.480519;
const LITERS_PER_GAL: f64 = 3.785412;
const SQFT_PER_ACRE: f64 = 43560.0;
const SQFT_PER_SQM: f64 = 10.76391;
const CUFT_PER_CUYD: f64 = 27.0;
const CUFT_PER_CUM: f64 = 35.314667;

pub const CalcError = error{
    NonPositiveValue,
    NegativeValue,
    InvalidRange,
    InvalidDampness,
};

pub const CalculatorInfo = struct {
    slug: []const u8,
    fn_name: []const u8,
    web_url: []const u8,
};

pub const CALCULATORS = [_]CalculatorInfo{
    .{ .slug = "artificial-turf", .fn_name = "artificialTurfArea", .web_url = "https://instabids.ai/us/calculators/artificial-turf" },
    .{ .slug = "asphalt", .fn_name = "asphaltTonnage", .web_url = "https://instabids.ai/us/calculators/asphalt" },
    .{ .slug = "attic-insulation-sizing", .fn_name = "atticInsulation", .web_url = "https://instabids.ai/us/calculators/attic-insulation-sizing" },
    .{ .slug = "backsplash-tile", .fn_name = "backsplashTile", .web_url = "https://instabids.ai/us/calculators/backsplash-tile" },
    .{ .slug = "bathroom-exhaust-fan", .fn_name = "bathroomExhaustFan", .web_url = "https://instabids.ai/us/calculators/bathroom-exhaust-fan" },
    .{ .slug = "board-foot", .fn_name = "boardFeet", .web_url = "https://instabids.ai/us/calculators/board-foot" },
    .{ .slug = "btu-hvac-sizing", .fn_name = "btuHvacSizing", .web_url = "https://instabids.ai/us/calculators/btu-hvac-sizing" },
    .{ .slug = "carpet", .fn_name = "carpetArea", .web_url = "https://instabids.ai/us/calculators/carpet" },
    .{ .slug = "cfm-airflow", .fn_name = "cfmAirflow", .web_url = "https://instabids.ai/us/calculators/cfm-airflow" },
    .{ .slug = "concrete", .fn_name = "concreteSlab", .web_url = "https://instabids.ai/us/calculators/concrete" },
    .{ .slug = "cubic-yard", .fn_name = "cubicYards", .web_url = "https://instabids.ai/us/calculators/cubic-yard" },
    .{ .slug = "deck-boards", .fn_name = "deckBoards", .web_url = "https://instabids.ai/us/calculators/deck-boards" },
    .{ .slug = "dehumidifier-sizing", .fn_name = "dehumidifierSizing", .web_url = "https://instabids.ai/us/calculators/dehumidifier-sizing" },
    .{ .slug = "drywall", .fn_name = "drywallSheets", .web_url = "https://instabids.ai/us/calculators/drywall" },
    .{ .slug = "electrical-panel-load", .fn_name = "electricalPanelLoad", .web_url = "https://instabids.ai/us/calculators/electrical-panel-load" },
    .{ .slug = "fence-materials", .fn_name = "fenceMaterials", .web_url = "https://instabids.ai/us/calculators/fence-materials" },
    .{ .slug = "grass-seed", .fn_name = "grassSeed", .web_url = "https://instabids.ai/us/calculators/grass-seed" },
    .{ .slug = "gravel", .fn_name = "gravelVolume", .web_url = "https://instabids.ai/us/calculators/gravel" },
    .{ .slug = "gutter-downspout-sizing", .fn_name = "gutterDownspoutSizing", .web_url = "https://instabids.ai/us/calculators/gutter-guards" },
    .{ .slug = "hardwood-flooring", .fn_name = "hardwoodFlooring", .web_url = "https://instabids.ai/us/calculators/hardwood-flooring" },
    .{ .slug = "mulch", .fn_name = "mulchVolume", .web_url = "https://instabids.ai/us/calculators/mulch" },
    .{ .slug = "paint", .fn_name = "paintCoverage", .web_url = "https://instabids.ai/us/calculators/paint" },
    .{ .slug = "pipe-volume", .fn_name = "pipeVolume", .web_url = "https://instabids.ai/us/calculators/pipe-volume" },
    .{ .slug = "pool-pump-sizing", .fn_name = "poolPumpSizing", .web_url = "https://instabids.ai/us/calculators/pool-pump-sizing" },
    .{ .slug = "railing-baluster", .fn_name = "railingBalusters", .web_url = "https://instabids.ai/us/calculators/railing-baluster" },
    .{ .slug = "roof-pitch", .fn_name = "roofPitch", .web_url = "https://instabids.ai/us/calculators/roof-pitch" },
    .{ .slug = "roof-squares", .fn_name = "roofSquares", .web_url = "https://instabids.ai/us/calculators/roof-squares" },
    .{ .slug = "siding-materials", .fn_name = "sidingMaterials", .web_url = "https://instabids.ai/us/calculators/siding-materials" },
    .{ .slug = "solar-battery-sizing", .fn_name = "solarBatterySizing", .web_url = "https://instabids.ai/us/calculators/solar-battery-sizing" },
    .{ .slug = "sonotube-concrete", .fn_name = "sonotubeConcrete", .web_url = "https://instabids.ai/us/calculators/sonotube-concrete" },
    .{ .slug = "square-footage", .fn_name = "squareFootage", .web_url = "https://instabids.ai/us/calculators/square-footage" },
    .{ .slug = "stair-geometry", .fn_name = "stairGeometry", .web_url = "https://instabids.ai/us/calculators" },
    .{ .slug = "tank-volume", .fn_name = "tankVolumeCylinder", .web_url = "https://instabids.ai/us/calculators/tank-volume" },
    .{ .slug = "tile-grout-mortar", .fn_name = "tileAndMortar", .web_url = "https://instabids.ai/us/calculators/tile-grout-mortar" },
    .{ .slug = "water-heater-sizing", .fn_name = "waterHeaterSizing", .web_url = "https://instabids.ai/us/calculators/water-heater-sizing" },
    .{ .slug = "wheelchair-ramp-slope", .fn_name = "wheelchairRampSlope", .web_url = "https://instabids.ai/us/calculators/wheelchair-ramp-slope" },
};

fn requirePos(v: f64) CalcError!f64 {
    if (!math.isFinite(v) or v <= 0.0) return CalcError.NonPositiveValue;
    return v;
}

fn requireNonNeg(v: f64) CalcError!f64 {
    if (!math.isFinite(v) or v < 0.0) return CalcError.NegativeValue;
    return v;
}

fn requirePosInt(v: i64) CalcError!i64 {
    if (v <= 0) return CalcError.NonPositiveValue;
    return v;
}

fn requireNonNegInt(v: i64) CalcError!i64 {
    if (v < 0) return CalcError.NegativeValue;
    return v;
}

// Half-away-from-zero rounding for exact 16-language numeric parity.
fn rRound(x: f64, digits: u32) f64 {
    const factor = math.pow(f64, 10.0, @as(f64, @floatFromInt(digits)));
    return @floor(x * factor + 0.5 + 1e-12) / factor;
}

fn rCeil(x: f64) i64 {
    const rounded = @floor(x * 1e9 + 0.5) / 1e9;
    return @as(i64, @intFromFloat(@ceil(rounded)));
}

fn rRoundInt(x: f64) i64 {
    return @as(i64, @intFromFloat(@floor(x + 0.5 + 1e-12)));
}

// --- Roofing & Exterior ---

pub const RoofPitchResult = struct {
    rise_per_12: f64,
    angle_degrees: f64,
    slope_percent: f64,
    pitch_multiplier: f64,
};

pub fn roofPitch(rise_in: f64, run_in: f64) CalcError!RoofPitchResult {
    const rise = try requireNonNeg(rise_in);
    const run = try requirePos(run_in);
    const ratio_12 = (rise / run) * 12.0;
    const angle_deg = math.atan2(rise, run) * 180.0 / math.pi;
    const slope_pct = (rise / run) * 100.0;
    const mult = math.hypot(rise, run) / run;
    return .{
        .rise_per_12 = rRound(ratio_12, 2),
        .angle_degrees = rRound(angle_deg, 2),
        .slope_percent = rRound(slope_pct, 2),
        .pitch_multiplier = rRound(mult, 4),
    };
}

pub const RoofSquaresResult = struct {
    pitch_multiplier: f64,
    sloped_sqft: f64,
    total_sqft_with_waste: f64,
    roofing_squares: f64,
    shingle_bundles: i64,
    underlayment_rolls: i64,
};

pub fn roofSquares(
    footprint_sqft: f64,
    pitch_rise_per_12: f64,
    waste_percent: f64,
    bundles_per_square: i64,
    underlayment_sqft_per_roll: f64,
) CalcError!RoofSquaresResult {
    const fp = try requirePos(footprint_sqft);
    const rise = try requireNonNeg(pitch_rise_per_12);
    const waste = try requireNonNeg(waste_percent);
    const bps = try requirePosInt(bundles_per_square);
    const roll_sqft = try requirePos(underlayment_sqft_per_roll);
    const mult = math.hypot(rise, 12.0) / 12.0;
    const sloped = fp * mult;
    const total = sloped * (1.0 + waste / 100.0);
    const squares = total / 100.0;
    return .{
        .pitch_multiplier = rRound(mult, 4),
        .sloped_sqft = rRound(sloped, 2),
        .total_sqft_with_waste = rRound(total, 2),
        .roofing_squares = rRound(squares, 2),
        .shingle_bundles = rCeil(squares * @as(f64, @floatFromInt(bps))),
        .underlayment_rolls = rCeil(total / roll_sqft),
    };
}

pub const SidingMaterialsResult = struct {
    net_sqft: f64,
    total_sqft_with_waste: f64,
    siding_squares: f64,
    panels_needed: i64,
};

pub fn sidingMaterials(
    wall_area_sqft: f64,
    openings_sqft: f64,
    waste_percent: f64,
    panel_coverage_sqft: f64,
) CalcError!SidingMaterialsResult {
    const wall = try requirePos(wall_area_sqft);
    const openings = try requireNonNeg(openings_sqft);
    if (openings >= wall) return CalcError.InvalidRange;
    const waste = try requireNonNeg(waste_percent);
    const panel_cov = try requirePos(panel_coverage_sqft);
    const net = wall - openings;
    const total = net * (1.0 + waste / 100.0);
    return .{
        .net_sqft = rRound(net, 2),
        .total_sqft_with_waste = rRound(total, 2),
        .siding_squares = rRound(total / 100.0, 2),
        .panels_needed = rCeil(total / panel_cov),
    };
}

pub const GutterDownspoutResult = struct {
    roof_drainage_sqft: f64,
    peak_runoff_gpm: f64,
    recommended_downspouts: i64,
};

pub fn gutterDownspoutSizing(
    roof_drainage_sqft: f64,
    rainfall_in_per_hr: f64,
    downspout_capacity_sqft: f64,
) CalcError!GutterDownspoutResult {
    const area = try requirePos(roof_drainage_sqft);
    const rain = try requirePos(rainfall_in_per_hr);
    const cap = try requirePos(downspout_capacity_sqft);
    const peak_gpm = area * rain * 0.01039;
    return .{
        .roof_drainage_sqft = rRound(area, 2),
        .peak_runoff_gpm = rRound(peak_gpm, 2),
        .recommended_downspouts = @max(@as(i64, 1), rCeil(area / cap)),
    };
}

// --- Concrete, Masonry & Paving ---

pub const ConcreteSlabResult = struct {
    area_sqft: f64,
    base_cubic_feet: f64,
    total_cubic_feet: f64,
    total_cubic_yards: f64,
    bags_60lb: i64,
    bags_80lb: i64,
};

pub fn concreteSlab(length_ft: f64, width_ft: f64, thickness_in: f64, waste_percent: f64) CalcError!ConcreteSlabResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const t = try requirePos(thickness_in);
    const waste = try requireNonNeg(waste_percent);
    const base_cuft = l * w * (t / 12.0);
    const total_cuft = base_cuft * (1.0 + waste / 100.0);
    return .{
        .area_sqft = rRound(l * w, 2),
        .base_cubic_feet = rRound(base_cuft, 2),
        .total_cubic_feet = rRound(total_cuft, 2),
        .total_cubic_yards = rRound(total_cuft / CUFT_PER_CUYD, 3),
        .bags_60lb = rCeil(total_cuft / 0.45),
        .bags_80lb = rCeil(total_cuft / 0.60),
    };
}

pub const SonotubeConcreteResult = struct {
    tube_count: i64,
    cubic_feet_per_tube: f64,
    total_cubic_feet: f64,
    total_cubic_yards: f64,
    bags_80lb: i64,
};

pub fn sonotubeConcrete(diameter_in: f64, depth_in: f64, tube_count: i64, waste_percent: f64) CalcError!SonotubeConcreteResult {
    const diam_ft = (try requirePos(diameter_in)) / 12.0;
    const depth_ft = (try requirePos(depth_in)) / 12.0;
    const count = try requirePosInt(tube_count);
    const waste = try requireNonNeg(waste_percent);
    const r = diam_ft / 2.0;
    const per_tube = math.pi * r * r * depth_ft;
    const total = per_tube * @as(f64, @floatFromInt(count)) * (1.0 + waste / 100.0);
    return .{
        .tube_count = count,
        .cubic_feet_per_tube = rRound(per_tube, 3),
        .total_cubic_feet = rRound(total, 3),
        .total_cubic_yards = rRound(total / CUFT_PER_CUYD, 3),
        .bags_80lb = rCeil(total / 0.60),
    };
}

pub const AsphaltTonnageResult = struct {
    area_sqft: f64,
    cubic_yards: f64,
    estimated_tons: f64,
};

pub fn asphaltTonnage(
    length_ft: f64,
    width_ft: f64,
    compacted_depth_in: f64,
    density_lb_per_cuft: f64,
    waste_percent: f64,
) CalcError!AsphaltTonnageResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const d = try requirePos(compacted_depth_in);
    const density = try requirePos(density_lb_per_cuft);
    const waste = try requireNonNeg(waste_percent);
    const cuft = l * w * (d / 12.0) * (1.0 + waste / 100.0);
    const tons = (cuft * density) / 2000.0;
    return .{
        .area_sqft = rRound(l * w, 2),
        .cubic_yards = rRound(cuft / CUFT_PER_CUYD, 3),
        .estimated_tons = rRound(tons, 2),
    };
}

// --- Decking, Fencing & Carpentry ---

pub const DeckBoardsResult = struct {
    deck_area_sqft: f64,
    board_rows: i64,
    total_linear_feet: f64,
    boards_needed: i64,
};

pub fn deckBoards(
    deck_length_ft: f64,
    deck_width_ft: f64,
    board_width_in: f64,
    board_gap_in: f64,
    board_length_ft: f64,
    waste_percent: f64,
) CalcError!DeckBoardsResult {
    const d_len = try requirePos(deck_length_ft);
    const d_wid = try requirePos(deck_width_ft);
    const b_wid = try requirePos(board_width_in);
    const gap = try requireNonNeg(board_gap_in);
    const b_len = try requirePos(board_length_ft);
    const waste = try requireNonNeg(waste_percent);
    const rows = rCeil((d_wid * 12.0) / (b_wid + gap));
    const total_lin = @as(f64, @floatFromInt(rows)) * d_len * (1.0 + waste / 100.0);
    return .{
        .deck_area_sqft = rRound(d_len * d_wid, 2),
        .board_rows = rows,
        .total_linear_feet = rRound(total_lin, 2),
        .boards_needed = rCeil(total_lin / b_len),
    };
}

pub const RailingBalustersResult = struct {
    balusters_needed: i64,
    actual_clear_spacing_in: f64,
    on_center_spacing_in: f64,
};

pub fn railingBalusters(railing_length_ft: f64, baluster_width_in: f64, max_clear_spacing_in: f64) CalcError!RailingBalustersResult {
    const run_in = (try requirePos(railing_length_ft)) * 12.0;
    const b_wid = try requirePos(baluster_width_in);
    const max_gap = try requirePos(max_clear_spacing_in);
    const n = @max(@as(i64, 1), rCeil((run_in - max_gap) / (b_wid + max_gap)));
    const nf = @as(f64, @floatFromInt(n));
    const actual_gap = (run_in - nf * b_wid) / (nf + 1.0);
    return .{
        .balusters_needed = n,
        .actual_clear_spacing_in = rRound(actual_gap, 3),
        .on_center_spacing_in = rRound(actual_gap + b_wid, 3),
    };
}

pub const FenceMaterialsResult = struct {
    sections: i64,
    posts_needed: i64,
    rails_needed: i64,
    pickets_needed: i64,
    concrete_bags_needed: i64,
};

pub fn fenceMaterials(
    run_length_ft: f64,
    post_spacing_ft: f64,
    rails_per_section: i64,
    picket_width_in: f64,
    picket_gap_in: f64,
    concrete_bags_per_post: i64,
    waste_percent: f64,
) CalcError!FenceMaterialsResult {
    const run = try requirePos(run_length_ft);
    const spacing = try requirePos(post_spacing_ft);
    const rails = try requirePosInt(rails_per_section);
    const p_wid = try requirePos(picket_width_in);
    const p_gap = try requireNonNeg(picket_gap_in);
    const bags_post = try requireNonNegInt(concrete_bags_per_post);
    const waste = try requireNonNeg(waste_percent);
    const sections = rCeil(run / spacing);
    const posts = sections + 1;
    const base_pickets = rCeil((run * 12.0) / (p_wid + p_gap));
    const total_pickets = rCeil(@as(f64, @floatFromInt(base_pickets)) * (1.0 + waste / 100.0));
    return .{
        .sections = sections,
        .posts_needed = posts,
        .rails_needed = sections * rails,
        .pickets_needed = total_pickets,
        .concrete_bags_needed = posts * bags_post,
    };
}

pub const BoardFeetResult = struct {
    board_feet_per_piece: f64,
    total_board_feet: f64,
    quantity: i64,
};

pub fn boardFeet(thickness_in: f64, width_in: f64, length_ft: f64, quantity: i64) CalcError!BoardFeetResult {
    const t = try requirePos(thickness_in);
    const w = try requirePos(width_in);
    const l = try requirePos(length_ft);
    const qty = try requirePosInt(quantity);
    const per_piece = (t * w * l) / 12.0;
    return .{
        .board_feet_per_piece = rRound(per_piece, 3),
        .total_board_feet = rRound(per_piece * @as(f64, @floatFromInt(qty)), 3),
        .quantity = qty,
    };
}

pub const StairGeometryResult = struct {
    riser_count: i64,
    actual_riser_in: f64,
    tread_count: i64,
    tread_depth_in: f64,
    total_run_in: f64,
    stringer_length_in: f64,
};

pub fn stairGeometry(total_rise_in: f64, target_riser_in: f64, tread_depth_in: f64) CalcError!StairGeometryResult {
    const rise = try requirePos(total_rise_in);
    const target = try requirePos(target_riser_in);
    const tread = try requirePos(tread_depth_in);
    const risers = @max(@as(i64, 1), rRoundInt(rise / target));
    const actual_riser = rise / @as(f64, @floatFromInt(risers));
    const treads = @max(@as(i64, 0), risers - 1);
    const total_run = @as(f64, @floatFromInt(treads)) * tread;
    const stringer = math.hypot(rise, total_run);
    return .{
        .riser_count = risers,
        .actual_riser_in = rRound(actual_riser, 3),
        .tread_count = treads,
        .tread_depth_in = rRound(tread, 2),
        .total_run_in = rRound(total_run, 2),
        .stringer_length_in = rRound(stringer, 2),
    };
}

pub const WheelchairRampResult = struct {
    run_inches: f64,
    run_feet: f64,
    angle_degrees: f64,
    intermediate_landings: i64,
};

pub fn wheelchairRampSlope(rise_in: f64, slope_ratio_denominator: f64, max_single_run_ft: f64) CalcError!WheelchairRampResult {
    const rise = try requirePos(rise_in);
    const denom = try requirePos(slope_ratio_denominator);
    const max_run = try requirePos(max_single_run_ft);
    const run_in = rise * denom;
    const run_ft = run_in / 12.0;
    const angle = math.atan2(@as(f64, 1.0), denom) * 180.0 / math.pi;
    const landings = @max(@as(i64, 0), rCeil(run_ft / max_run) - 1);
    return .{
        .run_inches = rRound(run_in, 2),
        .run_feet = rRound(run_ft, 2),
        .angle_degrees = rRound(angle, 2),
        .intermediate_landings = landings,
    };
}

// --- Interior Finishes, Insulation & Flooring ---

pub const PaintCoverageResult = struct {
    net_area_sqft: f64,
    total_coat_area_sqft: f64,
    exact_gallons: f64,
    gallons_to_buy: i64,
    quarts_equivalent: i64,
};

pub fn paintCoverage(wall_area_sqft: f64, coats: i64, coverage_sqft_per_gallon: f64, openings_sqft: f64) CalcError!PaintCoverageResult {
    const wall = try requirePos(wall_area_sqft);
    const openings = try requireNonNeg(openings_sqft);
    if (openings >= wall) return CalcError.InvalidRange;
    const c_cnt = try requirePosInt(coats);
    const cov = try requirePos(coverage_sqft_per_gallon);
    const net = wall - openings;
    const total_area = net * @as(f64, @floatFromInt(c_cnt));
    const exact_gal = total_area / cov;
    return .{
        .net_area_sqft = rRound(net, 2),
        .total_coat_area_sqft = rRound(total_area, 2),
        .exact_gallons = rRound(exact_gal, 2),
        .gallons_to_buy = rCeil(exact_gal),
        .quarts_equivalent = rCeil(exact_gal * 4.0),
    };
}

pub const DrywallSheetsResult = struct {
    total_area_sqft: f64,
    sheet_area_sqft: f64,
    sheets_needed: i64,
    joint_tape_feet: i64,
    screws_estimated: i64,
};

pub fn drywallSheets(surface_area_sqft: f64, sheet_length_ft: f64, sheet_width_ft: f64, waste_percent: f64) CalcError!DrywallSheetsResult {
    const area = try requirePos(surface_area_sqft);
    const s_len = try requirePos(sheet_length_ft);
    const s_wid = try requirePos(sheet_width_ft);
    const waste = try requireNonNeg(waste_percent);
    const sheet_sqft = s_len * s_wid;
    const total = area * (1.0 + waste / 100.0);
    const sheets = rCeil(total / sheet_sqft);
    return .{
        .total_area_sqft = rRound(total, 2),
        .sheet_area_sqft = rRound(sheet_sqft, 2),
        .sheets_needed = sheets,
        .joint_tape_feet = rCeil(@as(f64, @floatFromInt(sheets)) * (s_len + s_wid)),
        .screws_estimated = sheets * 32,
    };
}

pub const TileAndMortarResult = struct {
    total_area_sqft: f64,
    tiles_needed: i64,
    thinset_50lb_bags: i64,
    grout_10lb_bags: i64,
};

pub fn tileAndMortar(
    area_sqft: f64,
    tile_length_in: f64,
    tile_width_in: f64,
    waste_percent: f64,
    mortar_sqft_per_50lb_bag: f64,
    grout_sqft_per_10lb_bag: f64,
) CalcError!TileAndMortarResult {
    const area = try requirePos(area_sqft);
    const t_len = try requirePos(tile_length_in);
    const t_wid = try requirePos(tile_width_in);
    const waste = try requireNonNeg(waste_percent);
    const m_cov = try requirePos(mortar_sqft_per_50lb_bag);
    const g_cov = try requirePos(grout_sqft_per_10lb_bag);
    const tile_sqft = (t_len * t_wid) / 144.0;
    const total = area * (1.0 + waste / 100.0);
    return .{
        .total_area_sqft = rRound(total, 2),
        .tiles_needed = rCeil(total / tile_sqft),
        .thinset_50lb_bags = rCeil(total / m_cov),
        .grout_10lb_bags = rCeil(total / g_cov),
    };
}

pub const BacksplashTileResult = struct {
    net_area_sqft: f64,
    total_area_sqft: f64,
    tiles_needed: i64,
};

pub fn backsplashTile(width_in: f64, height_in: f64, tile_length_in: f64, tile_width_in: f64, waste_percent: f64) CalcError!BacksplashTileResult {
    const w = try requirePos(width_in);
    const h = try requirePos(height_in);
    const tl = try requirePos(tile_length_in);
    const tw = try requirePos(tile_width_in);
    const waste = try requireNonNeg(waste_percent);
    const net = (w * h) / 144.0;
    const total = net * (1.0 + waste / 100.0);
    const tile_sqft = (tl * tw) / 144.0;
    return .{
        .net_area_sqft = rRound(net, 2),
        .total_area_sqft = rRound(total, 2),
        .tiles_needed = rCeil(total / tile_sqft),
    };
}

pub const HardwoodFlooringResult = struct {
    net_area_sqft: f64,
    total_area_sqft: f64,
    boxes_needed: i64,
};

pub fn hardwoodFlooring(length_ft: f64, width_ft: f64, sqft_per_box: f64, waste_percent: f64) CalcError!HardwoodFlooringResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const box = try requirePos(sqft_per_box);
    const waste = try requireNonNeg(waste_percent);
    const net = l * w;
    const total = net * (1.0 + waste / 100.0);
    return .{
        .net_area_sqft = rRound(net, 2),
        .total_area_sqft = rRound(total, 2),
        .boxes_needed = rCeil(total / box),
    };
}

pub const CarpetAreaResult = struct {
    total_sqft: f64,
    total_sqyd: f64,
    linear_feet_of_roll: f64,
};

pub fn carpetArea(length_ft: f64, width_ft: f64, roll_width_ft: f64, waste_percent: f64) CalcError!CarpetAreaResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const roll_w = try requirePos(roll_width_ft);
    const waste = try requireNonNeg(waste_percent);
    const total = l * w * (1.0 + waste / 100.0);
    return .{
        .total_sqft = rRound(total, 2),
        .total_sqyd = rRound(total / 9.0, 2),
        .linear_feet_of_roll = rRound(total / roll_w, 2),
    };
}

pub const AtticInsulationResult = struct {
    added_r_value: f64,
    added_depth_in: f64,
    bags_needed: i64,
};

pub fn atticInsulation(
    attic_area_sqft: f64,
    target_r_value: f64,
    existing_r_value: f64,
    r_per_inch: f64,
    bag_coverage_sqft_at_r_added: f64,
) CalcError!AtticInsulationResult {
    const area = try requirePos(attic_area_sqft);
    const target = try requirePos(target_r_value);
    const existing = try requireNonNeg(existing_r_value);
    const rpi = try requirePos(r_per_inch);
    const bag_cov = try requirePos(bag_coverage_sqft_at_r_added);
    const added_r = @max(@as(f64, 0.0), target - existing);
    const added_in = added_r / rpi;
    const bags: i64 = if (added_r == 0.0) 0 else rCeil(area / bag_cov);
    return .{
        .added_r_value = rRound(added_r, 1),
        .added_depth_in = rRound(added_in, 2),
        .bags_needed = bags,
    };
}

// --- HVAC, Ventilation, Plumbing & Electrical Sizing ---

pub const BtuHvacResult = struct {
    estimated_btu_per_hr: i64,
    estimated_tons: f64,
    nominal_half_ton_step: f64,
};

pub fn btuHvacSizing(conditioned_sqft: f64, ceiling_height_ft: f64, btu_per_sqft: f64) CalcError!BtuHvacResult {
    const area = try requirePos(conditioned_sqft);
    const height = try requirePos(ceiling_height_ft);
    const factor = try requirePos(btu_per_sqft);
    const btu = area * factor * (height / 8.0);
    const tons = btu / 12000.0;
    return .{
        .estimated_btu_per_hr = rRoundInt(btu),
        .estimated_tons = rRound(tons, 2),
        .nominal_half_ton_step = rRound(@as(f64, @floatFromInt(rCeil(tons * 2.0))) / 2.0, 1),
    };
}

pub const CfmAirflowResult = struct {
    room_volume_cuft: f64,
    required_cfm: f64,
};

pub fn cfmAirflow(length_ft: f64, width_ft: f64, height_ft: f64, air_changes_per_hour: f64) CalcError!CfmAirflowResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const h = try requirePos(height_ft);
    const ach = try requirePos(air_changes_per_hour);
    const vol = l * w * h;
    const cfm = (vol * ach) / 60.0;
    return .{
        .room_volume_cuft = rRound(vol, 2),
        .required_cfm = rRound(cfm, 1),
    };
}

pub const BathroomExhaustResult = struct {
    cfm_by_area: f64,
    cfm_by_8_ach: f64,
    recommended_min_cfm: i64,
};

pub fn bathroomExhaustFan(area_sqft: f64, ceiling_height_ft: f64) CalcError!BathroomExhaustResult {
    const area = try requirePos(area_sqft);
    const height = try requirePos(ceiling_height_ft);
    const by_area = area;
    const by_ach = (area * height * 8.0) / 60.0;
    const rec = @max(@as(f64, 50.0), @max(by_area, by_ach));
    return .{
        .cfm_by_area = rRound(by_area, 1),
        .cfm_by_8_ach = rRound(by_ach, 1),
        .recommended_min_cfm = rCeil(rec),
    };
}

pub const DehumidifierResult = struct {
    area_sqft: f64,
    recommended_pints_per_day: i64,
};

pub fn dehumidifierSizing(area_sqft: f64, dampness: []const u8) CalcError!DehumidifierResult {
    const area = try requirePos(area_sqft);
    const trimmed = mem.trim(u8, dampness, " \t\r\n");
    const factor: f64 = if (ascii.eqlIgnoreCase(trimmed, "mild"))
        0.025
    else if (ascii.eqlIgnoreCase(trimmed, "moderate"))
        0.035
    else if (ascii.eqlIgnoreCase(trimmed, "very_damp"))
        0.050
    else if (ascii.eqlIgnoreCase(trimmed, "wet"))
        0.065
    else
        return CalcError.InvalidDampness;
    const pints = @max(@as(f64, 20.0), area * factor);
    return .{
        .area_sqft = rRound(area, 2),
        .recommended_pints_per_day = rCeil(pints),
    };
}

pub const WaterHeaterResult = struct {
    occupants: i64,
    peak_demand_gpm: f64,
    recommended_tank_fhr_gallons: i64,
};

pub fn waterHeaterSizing(
    occupants: i64,
    simultaneous_showers: i64,
    simultaneous_faucets: i64,
    shower_gpm: f64,
    faucet_gpm: f64,
) CalcError!WaterHeaterResult {
    const occ = try requirePosInt(occupants);
    const showers = try requireNonNegInt(simultaneous_showers);
    const faucets = try requireNonNegInt(simultaneous_faucets);
    const s_gpm = try requirePos(shower_gpm);
    const f_gpm = try requirePos(faucet_gpm);
    const peak_gpm = @as(f64, @floatFromInt(showers)) * s_gpm + @as(f64, @floatFromInt(faucets)) * f_gpm;
    const fhr = @max(@as(i64, 40), 20 + occ * 12 + showers * 10);
    return .{
        .occupants = occ,
        .peak_demand_gpm = rRound(peak_gpm, 2),
        .recommended_tank_fhr_gallons = fhr,
    };
}

pub const ElectricalPanelResult = struct {
    general_connected_va: i64,
    general_demand_va: i64,
    total_demand_va: i64,
    estimated_amps: f64,
};

pub fn electricalPanelLoad(
    conditioned_sqft: f64,
    small_appliance_circuits: i64,
    laundry_circuits: i64,
    fixed_appliances_va: f64,
    voltage: f64,
) CalcError!ElectricalPanelResult {
    const area = try requirePos(conditioned_sqft);
    const sa = try requireNonNegInt(small_appliance_circuits);
    const laundry = try requireNonNegInt(laundry_circuits);
    const fixed = try requireNonNeg(fixed_appliances_va);
    const volts = try requirePos(voltage);
    const general_va = area * 3.0 + @as(f64, @floatFromInt(sa)) * 1500.0 + @as(f64, @floatFromInt(laundry)) * 1500.0;
    const demand_general = @min(@as(f64, 3000.0), general_va) + @max(@as(f64, 0.0), general_va - 3000.0) * 0.35;
    const total_demand = demand_general + fixed;
    const amps = total_demand / volts;
    return .{
        .general_connected_va = rRoundInt(general_va),
        .general_demand_va = rRoundInt(demand_general),
        .total_demand_va = rRoundInt(total_demand),
        .estimated_amps = rRound(amps, 1),
    };
}

pub const SolarBatteryResult = struct {
    usable_kwh_required: f64,
    nominal_battery_kwh: f64,
};

pub fn solarBatterySizing(
    daily_load_kwh: f64,
    backup_days: f64,
    depth_of_discharge: f64,
    round_trip_efficiency: f64,
) CalcError!SolarBatteryResult {
    const load = try requirePos(daily_load_kwh);
    const days = try requirePos(backup_days);
    const dod = try requirePos(depth_of_discharge);
    const eff = try requirePos(round_trip_efficiency);
    if (dod > 1.0 or eff > 1.0) return CalcError.InvalidRange;
    const usable = load * days;
    const nominal = usable / (dod * eff);
    return .{
        .usable_kwh_required = rRound(usable, 2),
        .nominal_battery_kwh = rRound(nominal, 2),
    };
}

// --- Landscaping, Grading & Pool ---

pub const MulchVolumeResult = struct {
    cubic_feet: f64,
    cubic_yards: f64,
    bags_needed: i64,
};

pub fn mulchVolume(area_sqft: f64, depth_in: f64, bag_cuft: f64) CalcError!MulchVolumeResult {
    const area = try requirePos(area_sqft);
    const depth = try requirePos(depth_in);
    const bag = try requirePos(bag_cuft);
    const cuft = area * (depth / 12.0);
    return .{
        .cubic_feet = rRound(cuft, 2),
        .cubic_yards = rRound(cuft / CUFT_PER_CUYD, 3),
        .bags_needed = rCeil(cuft / bag),
    };
}

pub const GravelVolumeResult = struct {
    area_sqft: f64,
    cubic_yards: f64,
    estimated_tons: f64,
};

pub fn gravelVolume(
    length_ft: f64,
    width_ft: f64,
    depth_in: f64,
    tons_per_cubic_yard: f64,
    waste_percent: f64,
) CalcError!GravelVolumeResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const d = try requirePos(depth_in);
    const tpy = try requirePos(tons_per_cubic_yard);
    const waste = try requireNonNeg(waste_percent);
    const cuyd = (l * w * (d / 12.0) / CUFT_PER_CUYD) * (1.0 + waste / 100.0);
    return .{
        .area_sqft = rRound(l * w, 2),
        .cubic_yards = rRound(cuyd, 3),
        .estimated_tons = rRound(cuyd * tpy, 2),
    };
}

pub const ArtificialTurfResult = struct {
    net_area_sqft: f64,
    total_area_sqft: f64,
    roll_linear_feet: f64,
    infill_pounds: f64,
};

pub fn artificialTurfArea(
    length_ft: f64,
    width_ft: f64,
    roll_width_ft: f64,
    infill_lbs_per_sqft: f64,
    waste_percent: f64,
) CalcError!ArtificialTurfResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const rw = try requirePos(roll_width_ft);
    const infill = try requireNonNeg(infill_lbs_per_sqft);
    const waste = try requireNonNeg(waste_percent);
    const net = l * w;
    const total = net * (1.0 + waste / 100.0);
    return .{
        .net_area_sqft = rRound(net, 2),
        .total_area_sqft = rRound(total, 2),
        .roll_linear_feet = rRound(total / rw, 2),
        .infill_pounds = rRound(net * infill, 1),
    };
}

pub const GrassSeedResult = struct {
    area_sqft: f64,
    seed_pounds: f64,
};

pub fn grassSeed(area_sqft: f64, lbs_per_1000_sqft: f64) CalcError!GrassSeedResult {
    const area = try requirePos(area_sqft);
    const rate = try requirePos(lbs_per_1000_sqft);
    return .{
        .area_sqft = rRound(area, 2),
        .seed_pounds = rRound((area / 1000.0) * rate, 2),
    };
}

pub const PoolPumpResult = struct {
    pool_gallons: f64,
    turnover_hours: f64,
    required_gpm: f64,
};

pub fn poolPumpSizing(pool_gallons: f64, turnover_hours: f64) CalcError!PoolPumpResult {
    const gal = try requirePos(pool_gallons);
    const hrs = try requirePos(turnover_hours);
    return .{
        .pool_gallons = rRound(gal, 1),
        .turnover_hours = rRound(hrs, 2),
        .required_gpm = rRound(gal / (hrs * 60.0), 2),
    };
}

// --- Universal Geometry & Volume ---

pub const SquareFootageResult = struct {
    square_feet: f64,
    square_yards: f64,
    square_meters: f64,
    acres: f64,
};

pub fn squareFootage(length_ft: f64, width_ft: f64) CalcError!SquareFootageResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const sqft = l * w;
    return .{
        .square_feet = rRound(sqft, 2),
        .square_yards = rRound(sqft / 9.0, 3),
        .square_meters = rRound(sqft / SQFT_PER_SQM, 3),
        .acres = rRound(sqft / SQFT_PER_ACRE, 5),
    };
}

pub const CubicYardsResult = struct {
    cubic_feet: f64,
    cubic_yards: f64,
    cubic_meters: f64,
};

pub fn cubicYards(length_ft: f64, width_ft: f64, depth_ft: f64) CalcError!CubicYardsResult {
    const l = try requirePos(length_ft);
    const w = try requirePos(width_ft);
    const d = try requirePos(depth_ft);
    const cuft = l * w * d;
    return .{
        .cubic_feet = rRound(cuft, 3),
        .cubic_yards = rRound(cuft / CUFT_PER_CUYD, 3),
        .cubic_meters = rRound(cuft / CUFT_PER_CUM, 3),
    };
}

pub const PipeVolumeResult = struct {
    cubic_feet: f64,
    us_gallons: f64,
    liters: f64,
};

pub fn pipeVolume(inner_diameter_in: f64, length_ft: f64) CalcError!PipeVolumeResult {
    const d_ft = (try requirePos(inner_diameter_in)) / 12.0;
    const l = try requirePos(length_ft);
    const r = d_ft / 2.0;
    const cuft = math.pi * r * r * l;
    const gal = cuft * GAL_PER_CUFT;
    return .{
        .cubic_feet = rRound(cuft, 4),
        .us_gallons = rRound(gal, 3),
        .liters = rRound(gal * LITERS_PER_GAL, 3),
    };
}

pub const TankVolumeResult = struct {
    cubic_feet: f64,
    us_gallons: f64,
    liters: f64,
};

pub fn tankVolumeCylinder(diameter_ft: f64, height_ft: f64) CalcError!TankVolumeResult {
    const d = try requirePos(diameter_ft);
    const h = try requirePos(height_ft);
    const r = d / 2.0;
    const cuft = math.pi * r * r * h;
    const gal = cuft * GAL_PER_CUFT;
    return .{
        .cubic_feet = rRound(cuft, 2),
        .us_gallons = rRound(gal, 2),
        .liters = rRound(gal * LITERS_PER_GAL, 2),
    };
}

// --- OHQS v1.11.1 Offline Validators & §3.5 Physical Safety Helpers ---

const OFFICIAL_MUNICIPAL_HOSTS = [_][]const u8{
    "flrules.org",
    "www.davenportiowa.com",
    "www.houstonpermittingcenter.org",
    "dallascityhall.com",
    "www.denvergov.org",
};

pub fn ohqsHasPriceFigure(text: []const u8) bool {
    if (text.len < 2) return false;
    var i: usize = 0;
    while (i + 1 < text.len) : (i += 1) {
        if (text[i] == '$' and ascii.isDigit(text[i + 1])) return true;
    }
    return false;
}

fn containsIgnoreCase(haystack: []const u8, needle: []const u8) bool {
    if (needle.len == 0 or needle.len > haystack.len) return false;
    var i: usize = 0;
    while (i + needle.len <= haystack.len) : (i += 1) {
        if (ascii.eqlIgnoreCase(haystack[i .. i + needle.len], needle)) return true;
    }
    return false;
}

pub fn ohqsHasUnsafeSafetyPrompt(text: []const u8) bool {
    const banned = [_][]const u8{
        "open the panel",
        "open the breaker",
        "inside the breaker",
        "open only the outer hinged door",
        "open only the hinged outer door",
        "remove the panel cover",
        "abrir el panel",
        "dentro del panel",
        "abra solo la puerta",
    };
    for (banned) |pat| {
        if (containsIgnoreCase(text, pat)) return true;
    }
    return false;
}

pub fn ohqsIsOfficialMunicipalUrl(url: []const u8) bool {
    const trimmed = mem.trim(u8, url, " \t\r\n");
    if (!mem.startsWith(u8, trimmed, "https://")) return false;
    const after_scheme = trimmed["https://".len..];
    var end: usize = after_scheme.len;
    for (after_scheme, 0..) |ch, idx| {
        if (ch == '/' or ch == ':' or ch == '?' or ch == '#') {
            end = idx;
            break;
        }
    }
    const host = after_scheme[0..end];
    if (host.len == 0) return false;
    if (ascii.endsWithIgnoreCase(host, ".gov") or ascii.endsWithIgnoreCase(host, ".fl.us")) return true;
    for (OFFICIAL_MUNICIPAL_HOSTS) |allowed| {
        if (ascii.eqlIgnoreCase(host, allowed)) return true;
    }
    return false;
}

pub const OhqsQuestion = struct {
    id: []const u8,
    en_prompt: []const u8,
    es_prompt: []const u8,
    when_question: ?[]const u8 = null,
    when_values: []const []const u8 = &.{},
};

pub const OhqsForm = struct {
    pack_id: []const u8,
    license: []const u8,
    questions: []const OhqsQuestion,
};

pub const OhqsFiveModulePack = struct {
    pack_id: []const u8,
    license: []const u8,
    scope_items: []const []const u8,
    site_measurements: []const []const u8,
    exclusions: []const []const u8,
    photo_prompts: []const []const u8,
};

pub const OhqsCityOverlay = struct {
    overlay_id: []const u8,
    state: []const u8,
    status: []const u8,
    license: []const u8,
    disclaimer: []const u8,
    source_urls: []const []const u8,
};

pub fn ohqsConditionMatches(q: OhqsQuestion, answer_value: ?[]const u8) bool {
    if (q.when_question == null) return true;
    const val = answer_value orelse return false;
    for (q.when_values) |expected| {
        if (ascii.eqlIgnoreCase(val, expected)) return true;
    }
    return false;
}

pub fn ohqsValidateForm(form: OhqsForm) bool {
    if (!mem.eql(u8, form.license, "CC-BY-4.0")) return false;
    if (form.pack_id.len == 0 or form.questions.len == 0) return false;
    for (form.questions, 0..) |q, idx| {
        if (q.id.len == 0 or q.en_prompt.len == 0 or q.es_prompt.len == 0) return false;
        if (ohqsHasPriceFigure(q.en_prompt) or ohqsHasPriceFigure(q.es_prompt)) return false;
        if (ohqsHasUnsafeSafetyPrompt(q.en_prompt) or ohqsHasUnsafeSafetyPrompt(q.es_prompt)) return false;
        var j: usize = 0;
        var found_prior = false;
        while (j < idx) : (j += 1) {
            if (mem.eql(u8, form.questions[j].id, q.id)) return false;
            if (q.when_question) |wq| {
                if (mem.eql(u8, form.questions[j].id, wq)) found_prior = true;
            }
        }
        if (q.when_question != null and !found_prior) return false;
    }
    return true;
}

pub fn ohqsValidateFiveModulePack(pack: OhqsFiveModulePack) bool {
    if (!mem.eql(u8, pack.license, "CC-BY-4.0")) return false;
    if (pack.pack_id.len == 0) return false;
    if (pack.scope_items.len == 0 or pack.site_measurements.len == 0 or pack.exclusions.len == 0) return false;
    for (pack.scope_items) |s| {
        if (ohqsHasPriceFigure(s) or ohqsHasUnsafeSafetyPrompt(s)) return false;
    }
    for (pack.exclusions) |e| {
        if (ohqsHasPriceFigure(e)) return false;
    }
    for (pack.photo_prompts) |p| {
        if (ohqsHasPriceFigure(p) or ohqsHasUnsafeSafetyPrompt(p)) return false;
    }
    return true;
}

pub fn ohqsValidateCityOverlay(ov: OhqsCityOverlay) bool {
    if (!mem.eql(u8, ov.license, "CC-BY-4.0")) return false;
    if (ov.overlay_id.len == 0 or ov.state.len != 2) return false;
    const is_live = mem.eql(u8, ov.status, "published") or mem.eql(u8, ov.status, "verified_live");
    if (!is_live) return false;
    if (!containsIgnoreCase(ov.disclaimer, "not legal advice")) return false;
    if (ohqsHasPriceFigure(ov.disclaimer)) return false;
    if (ov.source_urls.len == 0) return false;
    for (ov.source_urls) |u| {
        if (!ohqsIsOfficialMunicipalUrl(u)) return false;
    }
    return true;
}

// --- Unit Tests (All 36 Pure-Math Calculators + OHQS v1.11.1 Validators) ---

test "catalog metadata and 36 calculators" {
    try std.testing.expectEqualStrings("1.0.0", PACKAGE_VERSION);
    try std.testing.expectEqualStrings("1.11.1", OHQS_VERSION);
    try std.testing.expectEqual(@as(usize, 36), CALCULATORS.len);
    for (CALCULATORS) |c| {
        try std.testing.expect(mem.startsWith(u8, c.web_url, "https://instabids.ai/us/calculators"));
    }
}

test "all 36 pure-math calculators 16-language numeric parity" {
    const rp = try roofPitch(6.0, 12.0);
    try std.testing.expectEqual(@as(f64, 6.0), rp.rise_per_12);
    try std.testing.expectEqual(@as(f64, 26.57), rp.angle_degrees);
    try std.testing.expectEqual(@as(f64, 50.0), rp.slope_percent);
    try std.testing.expectEqual(@as(f64, 1.118), rp.pitch_multiplier);

    const rs = try roofSquares(2000.0, 6.0, 10.0, 3, 400.0);
    try std.testing.expectEqual(@as(f64, 24.6), rs.roofing_squares);
    try std.testing.expectEqual(@as(i64, 74), rs.shingle_bundles);
    try std.testing.expectEqual(@as(i64, 7), rs.underlayment_rolls);

    const sm = try sidingMaterials(1200.0, 150.0, 10.0, 10.0);
    try std.testing.expectEqual(@as(f64, 1050.0), sm.net_sqft);
    try std.testing.expectEqual(@as(f64, 11.55), sm.siding_squares);
    try std.testing.expectEqual(@as(i64, 116), sm.panels_needed);

    const gd = try gutterDownspoutSizing(1500.0, 4.0, 600.0);
    try std.testing.expectEqual(@as(f64, 62.34), gd.peak_runoff_gpm);
    try std.testing.expectEqual(@as(i64, 3), gd.recommended_downspouts);

    const cs = try concreteSlab(20.0, 10.0, 4.0, 10.0);
    try std.testing.expectEqual(@as(f64, 200.0), cs.area_sqft);
    try std.testing.expectEqual(@as(f64, 2.716), cs.total_cubic_yards);
    try std.testing.expectEqual(@as(i64, 123), cs.bags_80lb);

    const sc = try sonotubeConcrete(12.0, 36.0, 4, 10.0);
    try std.testing.expectEqual(@as(i64, 4), sc.tube_count);
    try std.testing.expectEqual(@as(i64, 18), sc.bags_80lb);

    const at = try asphaltTonnage(40.0, 12.0, 3.0, 145.0, 5.0);
    try std.testing.expectEqual(@as(f64, 480.0), at.area_sqft);
    try std.testing.expectEqual(@as(f64, 9.14), at.estimated_tons);

    const db = try deckBoards(16.0, 12.0, 5.5, 0.125, 12.0, 10.0);
    try std.testing.expectEqual(@as(i64, 26), db.board_rows);
    try std.testing.expectEqual(@as(i64, 39), db.boards_needed);

    const rb = try railingBalusters(10.0, 1.5, 4.0);
    try std.testing.expectEqual(@as(i64, 22), rb.balusters_needed);
    try std.testing.expect(rb.actual_clear_spacing_in <= 4.0);

    const fm = try fenceMaterials(100.0, 8.0, 3, 5.5, 0.25, 2, 10.0);
    try std.testing.expectEqual(@as(i64, 13), fm.sections);
    try std.testing.expectEqual(@as(i64, 14), fm.posts_needed);
    try std.testing.expectEqual(@as(i64, 39), fm.rails_needed);
    try std.testing.expectEqual(@as(i64, 28), fm.concrete_bags_needed);

    const bf = try boardFeet(2.0, 6.0, 10.0, 8);
    try std.testing.expectEqual(@as(f64, 10.0), bf.board_feet_per_piece);
    try std.testing.expectEqual(@as(f64, 80.0), bf.total_board_feet);

    const sg = try stairGeometry(108.0, 7.25, 10.5);
    try std.testing.expectEqual(@as(i64, 15), sg.riser_count);
    try std.testing.expectEqual(@as(i64, 14), sg.tread_count);
    try std.testing.expectEqual(@as(f64, 147.0), sg.total_run_in);

    const wr = try wheelchairRampSlope(24.0, 12.0, 30.0);
    try std.testing.expectEqual(@as(f64, 24.0), wr.run_feet);
    try std.testing.expectEqual(@as(i64, 0), wr.intermediate_landings);

    const pc = try paintCoverage(800.0, 2, 350.0, 100.0);
    try std.testing.expectEqual(@as(f64, 700.0), pc.net_area_sqft);
    try std.testing.expectEqual(@as(i64, 4), pc.gallons_to_buy);

    const ds = try drywallSheets(640.0, 8.0, 4.0, 10.0);
    try std.testing.expectEqual(@as(i64, 22), ds.sheets_needed);
    try std.testing.expectEqual(@as(i64, 704), ds.screws_estimated);

    const tm = try tileAndMortar(200.0, 12.0, 12.0, 10.0, 80.0, 100.0);
    try std.testing.expectEqual(@as(i64, 220), tm.tiles_needed);
    try std.testing.expectEqual(@as(i64, 3), tm.thinset_50lb_bags);
    try std.testing.expectEqual(@as(i64, 3), tm.grout_10lb_bags);

    const bt = try backsplashTile(120.0, 18.0, 6.0, 3.0, 15.0);
    try std.testing.expectEqual(@as(f64, 15.0), bt.net_area_sqft);
    try std.testing.expectEqual(@as(i64, 138), bt.tiles_needed);

    const hf = try hardwoodFlooring(20.0, 15.0, 20.0, 10.0);
    try std.testing.expectEqual(@as(f64, 300.0), hf.net_area_sqft);
    try std.testing.expectEqual(@as(i64, 17), hf.boxes_needed);

    const ca = try carpetArea(15.0, 12.0, 12.0, 10.0);
    try std.testing.expectEqual(@as(f64, 198.0), ca.total_sqft);
    try std.testing.expectEqual(@as(f64, 22.0), ca.total_sqyd);
    try std.testing.expectEqual(@as(f64, 16.5), ca.linear_feet_of_roll);

    const ai = try atticInsulation(1200.0, 49.0, 14.0, 3.5, 40.0);
    try std.testing.expectEqual(@as(f64, 35.0), ai.added_r_value);
    try std.testing.expectEqual(@as(f64, 10.0), ai.added_depth_in);
    try std.testing.expectEqual(@as(i64, 30), ai.bags_needed);

    const hv = try btuHvacSizing(2000.0, 8.0, 25.0);
    try std.testing.expectEqual(@as(i64, 50000), hv.estimated_btu_per_hr);
    try std.testing.expectEqual(@as(f64, 4.5), hv.nominal_half_ton_step);

    const cfm = try cfmAirflow(20.0, 15.0, 8.0, 6.0);
    try std.testing.expectEqual(@as(f64, 2400.0), cfm.room_volume_cuft);
    try std.testing.expectEqual(@as(f64, 240.0), cfm.required_cfm);

    const fan = try bathroomExhaustFan(80.0, 9.0);
    try std.testing.expectEqual(@as(i64, 96), fan.recommended_min_cfm);

    const deh = try dehumidifierSizing(1000.0, "moderate");
    try std.testing.expectEqual(@as(i64, 35), deh.recommended_pints_per_day);

    const wh = try waterHeaterSizing(4, 2, 1, 2.0, 1.0);
    try std.testing.expectEqual(@as(f64, 5.0), wh.peak_demand_gpm);
    try std.testing.expectEqual(@as(i64, 88), wh.recommended_tank_fhr_gallons);

    const ep = try electricalPanelLoad(2000.0, 2, 1, 10000.0, 240.0);
    try std.testing.expectEqual(@as(i64, 10500), ep.general_connected_va);
    try std.testing.expectEqual(@as(i64, 5625), ep.general_demand_va);
    try std.testing.expectEqual(@as(i64, 15625), ep.total_demand_va);
    try std.testing.expectEqual(@as(f64, 65.1), ep.estimated_amps);

    const sb = try solarBatterySizing(30.0, 1.0, 0.85, 0.90);
    try std.testing.expectEqual(@as(f64, 30.0), sb.usable_kwh_required);
    try std.testing.expectEqual(@as(f64, 39.22), sb.nominal_battery_kwh);

    const mv = try mulchVolume(400.0, 3.0, 2.0);
    try std.testing.expectEqual(@as(f64, 100.0), mv.cubic_feet);
    try std.testing.expectEqual(@as(i64, 50), mv.bags_needed);

    const gv = try gravelVolume(20.0, 10.0, 4.0, 1.4, 10.0);
    try std.testing.expectEqual(@as(f64, 2.716), gv.cubic_yards);
    try std.testing.expectEqual(@as(f64, 3.8), gv.estimated_tons);

    const atf = try artificialTurfArea(30.0, 15.0, 15.0, 1.5, 10.0);
    try std.testing.expectEqual(@as(f64, 450.0), atf.net_area_sqft);
    try std.testing.expectEqual(@as(f64, 33.0), atf.roll_linear_feet);
    try std.testing.expectEqual(@as(f64, 675.0), atf.infill_pounds);

    const gs = try grassSeed(5000.0, 5.0);
    try std.testing.expectEqual(@as(f64, 25.0), gs.seed_pounds);

    const pp = try poolPumpSizing(15000.0, 8.0);
    try std.testing.expectEqual(@as(f64, 31.25), pp.required_gpm);

    const sf = try squareFootage(40.0, 25.0);
    try std.testing.expectEqual(@as(f64, 1000.0), sf.square_feet);
    try std.testing.expectEqual(@as(f64, 111.111), sf.square_yards);

    const cy = try cubicYards(9.0, 6.0, 3.0);
    try std.testing.expectEqual(@as(f64, 162.0), cy.cubic_feet);
    try std.testing.expectEqual(@as(f64, 6.0), cy.cubic_yards);

    const pv = try pipeVolume(4.0, 100.0);
    try std.testing.expect(pv.us_gallons > 65.0 and pv.liters > 245.0);

    const tv = try tankVolumeCylinder(6.0, 8.0);
    try std.testing.expect(tv.us_gallons > 1690.0 and tv.liters > 6400.0);

    try std.testing.expectError(CalcError.NonPositiveValue, concreteSlab(-1.0, 10.0, 4.0, 10.0));
    try std.testing.expectError(CalcError.InvalidRange, sidingMaterials(100.0, 100.0, 10.0, 10.0));
    try std.testing.expectError(CalcError.InvalidDampness, dehumidifierSizing(500.0, "flooded"));
    try std.testing.expectError(CalcError.InvalidRange, solarBatterySizing(20.0, 1.0, 1.2, 0.9));
    try std.testing.expectError(CalcError.NonPositiveValue, waterHeaterSizing(0, 2, 1, 2.0, 1.0));
}

test "OHQS v1.11.1 offline validators and §3.5 safety checks" {
    const cond_vals = [_][]const u8{"asphalt"};
    const valid_qs = [_]OhqsQuestion{
        .{ .id = "material", .en_prompt = "Roofing material", .es_prompt = "Material del techo" },
        .{ .id = "layers", .en_prompt = "Shingle layers", .es_prompt = "Capas de tejas", .when_question = "material", .when_values = &cond_vals },
    };
    try std.testing.expect(ohqsValidateForm(.{ .pack_id = "roof.replacement", .license = "CC-BY-4.0", .questions = &valid_qs }));
    try std.testing.expect(ohqsConditionMatches(valid_qs[1], "asphalt"));
    try std.testing.expect(!ohqsConditionMatches(valid_qs[1], "metal"));

    const price_bad = "Estimate $" ++ "500";
    try std.testing.expect(ohqsHasPriceFigure(price_bad));
    try std.testing.expect(!ohqsHasPriceFigure("Zero dollar estimates"));

    const bad_qs = [_]OhqsQuestion{
        .{ .id = "q1", .en_prompt = price_bad, .es_prompt = "Costo?" },
    };
    try std.testing.expect(!ohqsValidateForm(.{ .pack_id = "roof.replacement", .license = "CC-BY-4.0", .questions = &bad_qs }));

    const safe_scopes = [_][]const u8{"Remove worn shingles and install new underlayment."};
    const safe_meas = [_][]const u8{"Roof footprint area (sqft)"};
    const safe_excl = [_][]const u8{"Structural rafter redesign excluded"};
    const safe_photos = [_][]const u8{"From a safe distance on the ground, photograph the roof slope."};
    try std.testing.expect(ohqsValidateFiveModulePack(.{
        .pack_id = "roof.replacement",
        .license = "CC-BY-4.0",
        .scope_items = &safe_scopes,
        .site_measurements = &safe_meas,
        .exclusions = &safe_excl,
        .photo_prompts = &safe_photos,
    }));

    const unsafe_photos = [_][]const u8{"Please " ++ "open the panel" ++ " to take a photo."};
    try std.testing.expect(!ohqsValidateFiveModulePack(.{
        .pack_id = "electrical_panel.repair",
        .license = "CC-BY-4.0",
        .scope_items = &safe_scopes,
        .site_measurements = &safe_meas,
        .exclusions = &safe_excl,
        .photo_prompts = &unsafe_photos,
    }));

    const sf_urls = [_][]const u8{"https://www.sf.gov/information--check-if-your-construction-project-needs-permit"};
    try std.testing.expect(ohqsValidateCityOverlay(.{
        .overlay_id = "ca-san-francisco__work-exempt-from-permit-interior-roof-and-exterior",
        .state = "CA",
        .status = "published",
        .license = "CC-BY-4.0",
        .disclaimer = "Informational public-record summary only; not legal advice.",
        .source_urls = &sf_urls,
    }));

    const bad_urls = [_][]const u8{"https://example.com/not-official"};
    try std.testing.expect(!ohqsValidateCityOverlay(.{
        .overlay_id = "bad-overlay",
        .state = "CA",
        .status = "in_audit",
        .license = "CC-BY-4.0",
        .disclaimer = "Summary only.",
        .source_urls = &bad_urls,
    }));
}
