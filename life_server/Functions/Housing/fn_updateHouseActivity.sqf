// File: fn_updateHouseActivity.sqf
params [
	["_uid","",[""]]
];
if (_uid in SRV_SyncdHouses) exitWith {};

[format["UPDATE %1 SET last_active = NOW() WHERE pid='%2'",SRV_houseTable,_uid],1] spawn RDB_fnc_asyncCall;

SRV_SyncdHouses pushBackUnique _uid;