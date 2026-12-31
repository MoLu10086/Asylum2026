// Description: Checks the gangid of all online players and returns an array of gangs online players

params [
	["_gangID", 0, [0]]
];

if (_gangID isEqualTo 0) exitWith {["Failed to fetch online members.","basic"] spawn life_fnc_handleMessage; [];};

playableUnits select {(_x getVariable ["gang_data", [-1]] select 0) isEqualTo _gangID};
