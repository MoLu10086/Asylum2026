// File: fn_initGasStations.sqf
// Author: ObiWoki
// Description: Initialize gas stations

{
	private _door = _x select 9;
	{_door animate [_x, 0] } forEach (animationNames _door);
	private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
	for "_i" from 1 to _numberOfDoors do {
		_door animate [format ["door_%1_rot", _i], 0];
		_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
	};
} forEach [SRV_ownableGasStation_athira, SRV_ownableGasStation_pyrgos, SRV_ownableGasStation_kavala];

{
	_x setMarkerText "Ownable gas station - setting up";
} forEach ["owngas_athira", "owngas_pyrgos", "owngas_kavala"];

uiSleep 30;

{
	_x setMarkerText "Ownable gas station - FOR RENT";
} forEach ["owngas_athira", "owngas_pyrgos", "owngas_kavala"];

// buyTimeStamp, ownerTimeOut, ownerUID, moneyInSafe, moneyEarnedTotal, beingRaided, raidSucces, lastRaid, raider, door, vault, marker
SRV_ownableGasStation_athira = [0, 0, "", 0, 0, false, false, -1, "", life_athira_ownablegasstation_door, life_athira_ownablegasstation_vault, "owngas_athira"];
publicVariable "SRV_ownableGasStation_athira";
SRV_ownableGasStation_pyrgos = [0, 0, "", 0, 0, false, false, -1, "", life_pyrgos_ownablegasstation_door, life_pyrgos_ownablegasstation_vault, "owngas_pyrgos"];
publicVariable "SRV_ownableGasStation_pyrgos";
SRV_ownableGasStation_kavala = [0, 0, "", 0, 0, false, false, -1, "", life_kavala_ownablegasstation_door, life_kavala_ownablegasstation_vault, "owngas_kavala"];
publicVariable "SRV_ownableGasStation_kavala";

[] spawn TON_fnc_handleGasStations;