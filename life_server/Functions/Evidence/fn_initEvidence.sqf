// File: fn_initEvidence.sqf
// Author: Henry
// Description: Initialize evidence robbery objects

private _domePos = [20892.8,19227.2,0];

// Initialize objects
SRV_evidence_dome = nearestObject [_domePos, "Land_Dome_Big_F"];
SRV_evidence_dome setVariable ["ga_bombPlanted", false, true];
SRV_evidence_dome setVariable ["ga_evidenceOpen", false, true];
//evidenceLaptop - 1=online, 2=disabling, 3=offline
evidenceLaptop setVariable ["ga_laptopstatus", 1, true];

private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf SRV_evidence_dome) >> "numberOfDoors");
for "_i" from 1 to _doorCount do {
	SRV_evidence_dome setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
	SRV_evidence_dome animate [format ["Door_%1_rot", _i], 0];
};

SRV_evidence_dome setVariable ["ga_eviDomeOpen", false, true];
SRV_evidence_dome allowDamage false;

{
	private _wall = createSimpleObject ["Land_Mil_WallBig_4m_F", getPosASL _x];
	_wall setDir (getDir _x);
	private _pitchBank = _x call BIS_fnc_getPitchBank;
	[_wall, _pitchBank select 0, _pitchBank select 1] call BIS_fnc_setPitchBank;
} forEach (nearestTerrainObjects [_domePos, ["WALL"], 200, true, true] select {(str(_x) find "mil_wallbig_4m_f") >= 0});

{
	private _wall = createSimpleObject ["Land_Mil_WallBig_Corner_F", getPosASL _x];
	_wall setDir (getDir _x);
	private _pitchBank = _x call BIS_fnc_getPitchBank;
	[_wall, _pitchBank select 0, _pitchBank select 1] call BIS_fnc_setPitchBank;
} forEach (nearestTerrainObjects [_domePos, ["WALL"], 200, true, true] select {(str(_x) find "mil_wallbig_corner_f") >= 0});