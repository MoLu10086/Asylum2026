// File: fn_wantedRemoveCharge.sqf
// Description: Removes a single charge

params [
	["_uid", "", [""]],
	["_name", "", [""]],
	["_crimeID", "", [""]],
	["_count", -1, [0]]
];

if (_uid isEqualTo "" || _crimeID isEqualTo "" || _name isEqualTo "" || _count isEqualTo -1) exitWith {};

private _player = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid}, objNull];

[_uid, _crimeID, _count] remoteExecCall ["life_fnc_removeWantedCharges", _player];

private _wantedData = life_wanted_list getOrDefault [_uid, []];
if (_wantedData isEqualTo []) exitWith {};

private _crimes = _wantedData select 2;
private _val = _wantedData select 3;
private _chargeCount = _crimes getOrDefault [_crimeID, 0];

if (_chargeCount <= 0) exitWith {};

private _chargeValue = ["getChargeValue", _crimeID] call life_fnc_wantedChargesConfig;

if (_count >= _chargeCount) then {
	_crimes deleteAt _crimeID;
} else {
	_crimes set [_crimeID, _chargeCount - _count];
};

if (_crimes isEqualTo createHashMap) then {
	life_wanted_list deleteAt _uid;
} else {
	private _wantedAmount = [_crimes] call life_fnc_getWantedAmount;
	life_wanted_list set [_uid, [_name, _uid, _crimes, _wantedAmount]];
};
