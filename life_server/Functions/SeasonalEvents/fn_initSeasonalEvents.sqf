// Author: ObiWoki
// File: fn_initSeasonalEvents.sqf
// Description: checks for active seasonal events and starts time to run

private _query = format ["SELECT identifier FROM seasonalevents WHERE active=1;"];
private _seasonalevents = ([_query, 2, true] call RDB_fnc_asyncCall);

if (_seasonalevents isEqualTo []) exitWith {};

{
	switch(_x param [0]) do {
		case "easter": {["start"] spawn TON_fnc_easterSeasonalEvent};
		case "halloween": {["start"] spawn TON_fnc_halloweenSeasonalEvent};
		case "winter": {[] spawn TON_fnc_winterSeasonalEvent; ['init'] spawn TON_fnc_xmasTreeAndPresentsSRV};
		case "communityevent": {["init"] spawn TON_fnc_communityEvent};
	};
	SRV_enabledSeasonalEvents pushBackUnique (_x param [0]);
} forEach _seasonalevents;

publicVariable "SRV_enabledSeasonalEvents";