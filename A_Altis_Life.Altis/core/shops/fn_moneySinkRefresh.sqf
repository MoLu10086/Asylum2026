// File: fn_moneySinkRefresh.sqf
// Description: Puts the owned tier in brackets on the ATM's Money Sink button, on open and after a purchase.

disableSerialization;

private _display = findDisplay 2700;
if (isNull _display) exitWith {};

private _button = _display displayCtrl 2712;
if (isNull _button) exitWith {};

private _maxTier = ["getMaxTier"] call life_fnc_moneySinkCfg;
_button ctrlSetText format ["Money Sink (%1)", life_moneySinkTier];

private _tooltip = if (life_moneySinkTier >= _maxTier) then {
	"You own every Money Sink tier."
} else {
	private _next = life_moneySinkTier + 1;
	format [
		"Next: tier %1, %2 - $%3. %4",
		_next,
		["getName", _next] call life_fnc_moneySinkCfg,
		[["getCost", _next] call life_fnc_moneySinkCfg] call life_fnc_numberText,
		["getDescription", _next] call life_fnc_moneySinkCfg
	]
};

_button ctrlSetTooltip _tooltip;
