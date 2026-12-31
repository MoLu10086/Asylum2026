// File: fn_moneySinkTiers.sqf
// Description: Shows every Money Sink tier, its cost and what it gives, with the player's progress marked. Read only.

private _tiers = ["getTiers"] call life_fnc_moneySinkCfg;
if (_tiers isEqualTo []) exitWith {
	["No Money Sink tiers are configured.", "basic"] spawn life_fnc_handleMessage;
};

private _next = life_moneySinkTier + 1;
private _lines = [];

{
	_x params ["_tier", "_name", "_cost", "_description"];

	// Owned, buyable now, or still locked. Tiers are bought in order, so anything past the next one is locked.
	(switch (true) do {
		case (life_moneySinkTier >= _tier): {["#8cff9b", "OWNED"]};
		case (_tier isEqualTo _next):       {["#ffe100", "NEXT"]};
		default                             {["#9a9a9a", "LOCKED"]};
	}) params ["_colour", "_status"];

	_lines pushBack format [
		"<t color='%1'>Tier %2 - %3 - $%4  [%5]</t><br/><t size='0.9'>%6</t>",
		_colour,
		_tier,
		_name,
		[_cost] call life_fnc_numberText,
		_status,
		_description
	];
} forEach _tiers;

private _footer = if (life_moneySinkTier >= (count _tiers)) then {
	"You own every tier."
} else {
	format ["Tiers must be bought in order. Next up is tier %1, at the ATM.", _next]
};

[
	parseText format ["%1<br/><br/><t size='0.9'>%2</t>", _lines joinString "<br/><br/>", _footer],
	format ["Money Sink - You Own %1 of %2", life_moneySinkTier, count _tiers]
] call BIS_fnc_guiMessage;
