// File: fn_moneySinkCfg.sqf
// Description: Tiers for the Money Sink, bought one at a time and in order from the ATM. A tier is permanent once bought.

params [
	["_mode", "", [""]],
	["_tier", 0, [0]]
];

if (_mode isEqualTo "") exitWith {};

// TIER ARRAY FORMATTING:
// IDX 0 - SCALAR - Tier number, must stay contiguous from 1 upwards or the buy order breaks
// IDX 1 - STRING - Display name
// IDX 2 - SCALAR - Cost, taken from the bank
// IDX 3 - STRING - What the tier unlocks, shown in the purchase prompt
private _tiers = [
	[1, "Lockpick Kit", 500000, "Spawn with 15 lockpicks."],
	[2, "Free Parking", 1500000, "Pull vehicles from any garage without paying the fee."],
	[3, "Carryall", 3000000, "Spawn wearing a carryall backpack."]
];

private "_return";
switch (_mode) do {
	case "getTiers": {
		_return = _tiers;
	};

	case "getMaxTier": {
		_return = count _tiers;
	};

	// The whole row, or [] when the tier does not exist
	case "getTier": {
		_return = _tiers param [_tiers findIf {(_x select 0) isEqualTo _tier}, []];
	};

	case "getName": {
		_return = (_tiers param [_tiers findIf {(_x select 0) isEqualTo _tier}, []]) param [1, ""];
	};

	case "getCost": {
		_return = (_tiers param [_tiers findIf {(_x select 0) isEqualTo _tier}, []]) param [2, 0];
	};

	case "getDescription": {
		_return = (_tiers param [_tiers findIf {(_x select 0) isEqualTo _tier}, []]) param [3, ""];
	};

	// Does the player own this tier? Tiers are cumulative, so owning 3 means owning 1 and 2.
	// PARKED: the money sink is shelved, and answering no here turns every perk off at once. The tier is still read from and written to the database, so nobody loses what they bought.
	case "hasTier": {
		_return = false;
		// _return = (life_moneySinkTier >= _tier);
	};
};

_return
