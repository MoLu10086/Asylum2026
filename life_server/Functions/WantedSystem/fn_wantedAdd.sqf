// File: fn_wantedAdd.sqf
// Author: Tonic
// Description: Adds or appends a unit to the wanted list.

params [
	["_chargeID", "", [""]],
	["_player", objNull, [objNull]],
    ["_amountToAdd", 1, [0]]
];

// if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if (isNull _player) exitWith {};
if (ASY_Server isEqualTo 2) exitWith {};
if ((SRV_adminEvent select 2) == 5 && _player inArea "PurgeRedzone") exitWith {};
if (_player inPolygon (SRV_dominationEvent select 4)) exitWith {};

private _exit = false;
private _remoteExecOwner = remoteExecutedOwner;
if (_remoteExecOwner != 0 && (_remoteExecOwner != (owner _player))) then { // remotely executed
    if (_chargeID in ["manslaughter", "execution", "gang_homicide", "hit_and_run", "bank_robbery", "fed_reserve_robbery", "indian_casino_robbery", "srt_raid"]) exitWith {};
    private _players = allPlayers;
    private _findPlayer = _players findIf {(owner _x) isEqualTo _remoteExecOwner};

    if (_findPlayer != -1) then {
        private _realObject = _players select _findPlayer;
        if ((_player distance2d _realObject) > 50 && !((getPlayerUID _realObject) in SRV_adminList)) then {
            _exit = true;
            [_realObject, [150, name _player, getPlayerUID _player, (_player distance2d _realObject) ,_remoteExecOwner, owner _player, _chargeID]] spawn TON_fnc_wacServer;
        };
    };

    if (_chargeID == "admin_jailed") then {
        if ([_player, remoteExecutedOwner] call TON_fnc_validateRemoteExecutedAdmin) then {_exit = true};
    };
};
if (_exit) exitWith {};

private _uid = if (getPlayerUID _player isEqualTo "") then {_player getVariable ["ga_steamid", ""]} else {getPlayerUID _player};
private _name = if (name _player isEqualTo "") then {_player getVariable ["ga_name", ""]} else {name _player};

if (_uid isEqualTo "" || _chargeID isEqualTo "" || _name isEqualTo "") exitWith {};

[_chargeID, _uid, _amountToAdd] remoteExec ["life_fnc_wantedListAdd", _player];

private _chargeValue = ["getChargeValue", _chargeID] call life_fnc_wantedChargesConfig;
private _wantedData = life_wanted_list getOrDefault [_uid, []];

if !(_wantedData isEqualTo []) then {
    private _crimes = _wantedData select 2;
    private _crimeCount = _crimes getOrDefault [_chargeID, 0];

    _crimes set [_chargeID, _crimeCount + _amountToAdd];

    private _wantedAmount = [_crimes] call life_fnc_getWantedAmount;

    life_wanted_list set [_uid, [_name, _uid, _crimes, _wantedAmount]];
} else {
    private _crimesHashMap = createHashMapFromArray [[_chargeID, _amountToAdd]];
    private _wantedAmount = [_crimesHashMap] call life_fnc_getWantedAmount;

    life_wanted_list set [_uid, [_name, _uid, _crimesHashMap, _wantedAmount]]
};
