// File: fn_wantedBounty.sqf
// Author: Tonic"
// Description: Checks if the person is on the bounty list and awards the cop for killing them.

params [
    ["_civ", objNull, [objNull]],
    ["_arrester", objNull, [objNull]],
    ["_cLogFlag", false, [false]],
    ["_bountyShare", false, [false]]
];

if (isNull _civ || isNull _arrester) exitWith {};

if ([_arrester, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _uid = _civ getVariable ["ga_steamid", getPlayerUID _civ];
private _wantedData = life_wanted_list getOrDefault [_uid, []];
private _wantedValue = _wantedData param [3, 0];

// A parole violator's bounty is mostly charges the APD was already paid for when they took the parole.
// Only what they picked up since is new money, so knock the banked amount off before rewarding it twice.
private _paroleEntry = (missionNamespace getVariable ["SRV_paroleList", createHashMap]) getOrDefault [_uid, []];

if ((_paroleEntry param [3, false]) && {(_paroleEntry param [8, 0]) > 0}) then {
    _wantedValue = (_wantedValue - (_paroleEntry param [8, 0])) max 0;
};

if (life_allPointsBulletin param [1, "hehe"] isEqualTo (getPlayerUID _civ)) then {
    _wantedValue = _wantedValue * 1.5;
    life_allPointsBulletin = [];
    publicVariable "life_allPointsBulletin";
};

if !(_cLogFlag) then {
    // Bounty hunter decided to share bounty with friends
    if (_bountyShare) then {
        private _friends = (units group _arrester) select {_arrester distance _x <= 100};
        private _original = _wantedValue;
        _wantedValue = selectMin [_wantedValue, life_arrest_cap];
        _wantedValue = round (_wantedValue / (count _friends));
        [_wantedValue, _wantedValue, _arrester, _original] remoteExec ["life_fnc_bountyReceive", _friends];
    // Regular arrest
    } else {
        [_wantedValue, _wantedValue, _arrester, _wantedValue] remoteExec ["life_fnc_bountyReceive", _arrester];
    };
} else {
    // Combat logged
    private _receivingMoney = false;

    if (_wantedData isEqualTo []) exitWith {
        deleteVehicle _civ;
    };

    // Prevent multiple arrest exploting
    if !(SRV_bonesBounty isEqualTo []) then {
        {
            _x params ["_arresterPID", "_wantedAmt"];

            if ((_arresterPID isEqualTo (getPlayerUID _arrester)) && (_wantedAmt isEqualTo _wantedValue)) exitWith {
                _receivingMoney = true;
            };
        } forEach SRV_bonesBounty;
    };

    if (_receivingMoney) exitWith {};

    SRV_bonesBounty pushBack [getPlayerUID _arrester, _wantedValue];

    if (isNull _civ) exitWith {};

    [_wantedValue, _wantedValue, _arrester, _wantedValue] remoteExec ["life_fnc_bountyReceive", _arrester];

    deleteVehicle _civ;
    private _srvBonesIdx = SRV_bonesBounty findIf {getPlayerUID _arrester in _x && _wantedValue in _x};

    if !(_srvBonesIdx isEqualTo -1) then {
        SRV_bonesBounty deleteAt _srvBonesIdx;
    };
};
