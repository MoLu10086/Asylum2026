//	File: fn_getStatValue.sqf
//	Author: WitZ
params [
	["_statName", "", [""]]
];

private _return = asyv_statTotals getOrDefault [_statName, 0];

_return;