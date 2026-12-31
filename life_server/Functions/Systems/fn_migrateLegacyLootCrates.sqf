/*
	File: fn_migrateLegacyLootCrates.sqf
	Description:
	ONE-OFF ADMIN MIGRATION - NOT wired into init.sqf, NOT scheduled, NOT executed automatically.

	Converts every player's `keys` column to the new 3-slot crate scheme:
		index 0 -> lootcrate1 "Legacy Clothing Skins"
		index 1 -> lootcrate2 "Legacy Vehicle Horns"
		index 2 -> lootcrate3 "Legacy Vehicle Skins"

	Real production data contains TWO distinct shapes of `keys` values, which need two
	different fixes:

	1. TRUE LEGACY rows (more than 3 elements, e.g. an 8- or 16-element array) - these
	   predate the 3-crate consolidation and still use the old 17-crate-type layout.
	   These need the real category remap below (old type -> new bucket, NOT a positional
	   copy - e.g. old type 2 "Guardian Crate" is bucket 3 Vehicle Skins, not bucket 2).
	2. ALREADY NEW-FORMAT rows (3 or fewer elements, e.g. [10], [0,5], [0,0]) - these
	   already use the new positional scheme directly (index0/1/2 = Clothing/Horns/Skins)
	   but were never padded out to exactly 3 elements because SQF only extends an array
	   as far as the highest index that was ever `set`. These do NOT need remapping -
	   only appending trailing zeros so `_keys select 0/1/2` in fn_doOpenLootCrate.sqf
	   never hits an out-of-bounds/nil element.

	Old type (1-17) -> new bucket, and the 0-based JSON path used for the legacy remap:
		1  Loot Crate         -> 1 Clothing      ($[0])
		2  Guardian Crate     -> 3 Vehicle Skins ($[1])
		3  Aggressor Crate    -> 3 Vehicle Skins ($[2])
		4  Destruction Crate  -> 1 Clothing      ($[3])
		5  Revival Crate      -> 3 Vehicle Skins ($[4])
		6  Horn Crate 1       -> 2 Horns         ($[5])
		7  Horn Crate 2       -> 2 Horns         ($[6])
		8  Crypto Crate       -> 3 Vehicle Skins ($[7])
		9  Camo Crate 1       -> 3 Vehicle Skins ($[8]) [tie]
		10 Camo Crate 2       -> 3 Vehicle Skins ($[9]) [tie]
		11 Blasphemy Crate    -> 3 Vehicle Skins ($[10])
		12 Horn Crate 3       -> 2 Horns         ($[11])
		13 Retribution Crate  -> 1 Clothing      ($[12])
		14 Takeover Crate     -> 3 Vehicle Skins ($[13])
		15 Uniform Crate 1    -> 1 Clothing      ($[14])
		16 Vengeance Crate    -> 3 Vehicle Skins ($[15])
		17 Futuristic Crate   -> 3 Vehicle Skins ($[16])

	Both fixes run entirely in SQL (two single UPDATEs, no per-row round trip through SQF)
	since this runs against ~500k player rows. `keys` is stored as a plain bracketed array
	string (e.g. "[0,0,1,...]"), which is valid JSON, so JSON_EXTRACT/JSON_LENGTH can read
	it directly.

	Requires MySQL 5.7.8+ or MariaDB 10.2.7+ (JSON_EXTRACT/JSON_LENGTH support). Confirm your
	DB version supports this before running for real.

	IDEMPOTENT / safe to re-run: after both passes run once, every row has exactly 3 elements,
	so neither WHERE clause (JSON_LENGTH > 3 / JSON_LENGTH < 3) matches anymore - a second run
	is a safe no-op.

	BEFORE RUNNING FOR REAL:
	1. Back up the `players` table.
	2. Run with _dryRun = true first (default) - this only SELECTs counts for each of the two
	   categories and logs them, nothing is written to the DB.
	3. Test against a single known test account of each shape first if possible (add a WHERE
	   playerid='<uid>' clause to either query temporarily) and verify its `keys` value
	   before/after with a manual SELECT.
	4. Confirm JSON_VALID(`keys`) is true for all rows first - malformed data will make
	   JSON_EXTRACT return NULL for that row (handled via COALESCE(...,0), so a malformed row
	   degrades to "no keys found" rather than erroring, but it's worth checking
	   `SELECT playerid, keys FROM players WHERE NOT JSON_VALID(keys)` beforehand).

	Run manually from the server debug console (or a temporary admin exec) via:
		[false] call TON_fnc_migrateLegacyLootCrates;   // false = live run
		[true] call TON_fnc_migrateLegacyLootCrates;    // true  = dry run (default)
*/

params [
	["_dryRun", true, [true]]
];

private _legacyCountQuery = "SELECT COUNT(*) FROM `players` WHERE JSON_LENGTH(`keys`) > 3";
private _shortCountQuery = "SELECT COUNT(*) FROM `players` WHERE JSON_LENGTH(`keys`) < 3";

diag_log format ["[migrateLegacyLootCrates] Starting (_dryRun=%1)", _dryRun];

private _legacyCount = [_legacyCountQuery, 2] call RDB_fnc_asyncCall;
private _shortCount = [_shortCountQuery, 2] call RDB_fnc_asyncCall;
diag_log format ["[migrateLegacyLootCrates] True legacy rows (>3 elements, need category remap): %1", _legacyCount];
diag_log format ["[migrateLegacyLootCrates] Already-new-format rows (<3 elements, need padding only): %1", _shortCount];

if (_dryRun) exitWith {
	diag_log "[migrateLegacyLootCrates] Dry run only - no rows modified. Re-run with [false] to apply.";
};

// --- Pass 1: true legacy rows - real category remap ---
private _clothingSum = "COALESCE(JSON_EXTRACT(`keys`,'$[0]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[3]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[12]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[14]'),0)";
private _hornsSum = "COALESCE(JSON_EXTRACT(`keys`,'$[5]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[6]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[11]'),0)";
private _skinsSum = "COALESCE(JSON_EXTRACT(`keys`,'$[1]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[2]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[4]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[7]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[8]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[9]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[10]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[13]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[15]'),0) + COALESCE(JSON_EXTRACT(`keys`,'$[16]'),0)";

private _remapExpr = format ["CONCAT('[', %1, ',', %2, ',', %3, ']')", _clothingSum, _hornsSum, _skinsSum];
private _remapQuery = format ["UPDATE `players` SET `keys` = %1 WHERE JSON_LENGTH(`keys`) > 3", _remapExpr];

[_remapQuery, 1] call RDB_fnc_asyncCall;
diag_log "[migrateLegacyLootCrates] Pass 1 (legacy remap) issued.";

// --- Pass 2: already-new-format rows - pad to exactly 3 elements, no remap ---
private _padExpr = "CONCAT('[', COALESCE(JSON_EXTRACT(`keys`,'$[0]'),0), ',', COALESCE(JSON_EXTRACT(`keys`,'$[1]'),0), ',', COALESCE(JSON_EXTRACT(`keys`,'$[2]'),0), ']')";
private _padQuery = format ["UPDATE `players` SET `keys` = %1 WHERE JSON_LENGTH(`keys`) < 3", _padExpr];

[_padQuery, 1] call RDB_fnc_asyncCall;
diag_log "[migrateLegacyLootCrates] Pass 2 (pad short arrays) issued.";

diag_log "[migrateLegacyLootCrates] Both passes issued (async). Waiting briefly before verifying...";
uiSleep 5;

private _remainingLegacy = [_legacyCountQuery, 2] call RDB_fnc_asyncCall;
private _remainingShort = [_shortCountQuery, 2] call RDB_fnc_asyncCall;
diag_log format ["[migrateLegacyLootCrates] Remaining >3-element rows (should be 0): %1", _remainingLegacy];
diag_log format ["[migrateLegacyLootCrates] Remaining <3-element rows (should be 0): %1", _remainingShort];

private _sampleQuery = "SELECT playerid, `keys` FROM `players` LIMIT 20";
private _sample = [_sampleQuery, 2, true] call RDB_fnc_asyncCall;
diag_log format ["[migrateLegacyLootCrates] Sample of 20 rows post-migration (spot-check these look like 3-element arrays): %1", _sample];
diag_log "[migrateLegacyLootCrates] Done.";
