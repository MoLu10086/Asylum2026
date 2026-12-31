// File: fn_vehicleRepairSRV.sqf
// Author: Mr. Slick
// Description: Repairs and refuels requested vehicle in DB

params [
    "_vehiclePlateID",
	["_playerUID", "", [""]],
	["_vehicleDisplayName", "", [""]],
	["_repairPriceTotal", "", [""]],
    ["_gangGarage", false, [false]],
    ["_gangID", 0, [0]]
];

if (isNil "_vehiclePlateID" || _playerUID isEqualTo "" || _vehicleDisplayName isEqualTo "" || _repairPriceTotal isEqualTo "") exitWith {};
if (_gangID isEqualTo 0 && _gangGarage) exitWith {};

if (_gangGarage) then {
    if !(remoteExecutedOwner isEqualTo 0) then {
        [format ["UPDATE vehicles SET vehwear='%3' WHERE plate='%1' AND gangid='%2'", _vehiclePlateID, _gangID, [0, 1, 1]], 1] call RDB_fnc_asyncCall;
        [format ["Your gang's %1 has been completely repaired and refueled for $%2.", _vehicleDisplayName, _repairPriceTotal], "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };

} else {
    if !(remoteExecutedOwner isEqualTo 0) then {
        private _aliveCheck = [format ["SELECT alive FROM vehicles WHERE plate='%1' AND pid='%2'", _vehiclePlateID, _playerUID], 2] call RDB_fnc_asyncCall;
        if (_aliveCheck isEqualTo [] || {(_aliveCheck select 0) isEqualTo 0}) exitWith {
            ["This vehicle is destroyed and can no longer be repaired.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
        };

        [format ["UPDATE vehicles SET vehwear='%3', alive='1', active='0' WHERE plate='%1' AND pid='%2'", _vehiclePlateID, _playerUID, [0, 1, 1]], 1] call RDB_fnc_asyncCall;
        [format ["Your %1 has been completely repaired and refueled for $%2.", _vehicleDisplayName, _repairPriceTotal], "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };
};
