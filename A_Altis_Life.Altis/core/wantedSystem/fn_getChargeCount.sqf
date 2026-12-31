// Description: Get amount of charges for a crime

params [
	["_chargeId", "", [""]]
];

private _chargeCount = A_stats_crimes getOrDefault [_chargeId, 0];

_chargeCount;
