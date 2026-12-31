// File: fn_initAircraftCarrier.sqf
// Author: Solarmender
// Description: Creates the aircraft carrier

/*
private _objects = [
    life_aircraftCarrierNPC_1, life_aircraftCarrierNPC_2, life_airCraftcarrierNPC_3, life_airCraftCarrierNPC_4, life_aircraftCarrierPierBox,
    life_aircraftCarrierPierLadder_1, life_aircraftCarrierPierLadder_2, life_aircraftCarrierPlatform_1, life_aircraftCarrierPlatform_2, life_aircraftCarrierRamp_1,
    life_aircraftCarrierRamp_2, life_aircraftCarrierStairs, civ_air_carrier_1, civ_air_carrier_2, civ_air_carrier_3,
	life_aircraftCarrierVR_1, life_aircraftCarrierVR_2
];

_objects apply {[_x, life_aircraftCarrier worldToModel (ASLToAGL getPosASL _x), 360 - (getDir life_aircraftCarrier - getDir _x)]};
*/

private _carrierPosition = [[1959.4, 13293, -2.19459], 1.81722]; // Kavala

/* private _carrierPosition = selectRandom [
    // Position, Rotation
 	[[15460.4, 14566.3, -2.19459], 118.064], // Pygros
 	[[1959.4, 13293, -2.19459], 1.81722] // Kavala
];
*/

private _aircraftCarrier = life_aircraftCarrier;
_aircraftCarrier setDir (_carrierPosition select 1);
_aircraftCarrier setPosWorld (_carrierPosition select 0);
[_aircraftCarrier] call BIS_fnc_Carrier01PosUpdate;

// Object positions
{
    _x params ["_object", "_relativePosition", "_dir"];

    private _position = ASLToATL (AGLToASL (life_airCraftCarrier modelToWorld _relativePosition));
    private _aircraftCarrierDir = _carrierPosition select 1;
    _object setDir (_aircraftCarrierDir + _dir);
    _object setPosATL _position;
} forEach [
    [life_aircraftCarrierNPC_1, [-30.6171, 112.186, 23.6349], 448.495],
    [life_aircraftCarrierNPC_2, [-30.5351, 114.549, 23.6349], 90.4844],
    [life_aircraftCarrierNPC_3, [-30.6659, 109.968, 23.6349], 449.546],
    [life_airCraftCarrierNPC_4, [18.9571, 179.502, 4.85944], 355.982],
    [life_aircraftCarrierPierBox, [26.0548, 173.064, 4.853], 183.985],
    [life_aircraftCarrierPierLadder_1, [22.7969, 182.064, 9.912], 92.581],
    [life_aircraftCarrierPierLadder_2, [28.0723, 182.041, 16.803], 92.546],
    [life_aircraftCarrierPlatform_1, [27.1055, 182.068, 12.955], 273.027],
    [life_aircraftCarrierPlatform_2, [32.4161, 181.833, 19.636], 273.027],
    [life_aircraftCarrierRamp_1, [20.7618, 182.272, 4.858], 274.161],
    [life_aircraftCarrierRamp_2, [30.1602, 181.971, 19.9519], 272.319],
    [life_aircraftCarrierStairs, [32.5352, 178.682, 17.192], 183.438],
    [civ_air_carrier_1, [-29.1659, 75.8008, 23.5598], 90.1451],
    [civ_air_carrier_2, [-27.6366, 134.671, 23.6144], 446.259],
    [civ_air_carrier_3, [-29.0214, 51.708, 23.5614], 448.786],
	[life_aircraftCarrierVR_1, [-1.35149,100.267,15.536], 170.956],
	[life_aircraftCarrierVR_2, [8.42781,101.809,15.536], 170.956]
];

// Marker positions - ["civ_sea_11", "civ_sea_12", "Rebelop_7"] apply {[life_airCraftCarrier worldToModel (getMarkerPos _x), 360 - (getDir life_aircraftCarrier - markerDir _x)]};
{
    _x params ["_markerName", "_relativePosition", "_dir"];

    private _aircraftCarrierDir = _carrierPosition select 1;
    _markerName setMarkerPosLocal (life_airCraftCarrier modelToWorld _relativePosition);
    _markerName setMarkerDir (_aircraftCarrierDir + _dir);
} forEach [
    ["civ_sea_11", [19.2364, 194.767, 0.100214], 362.085],
    ["civ_sea_12", [27.6075, 193.75, 0.0688892], 362.085],
    ["Rebelop_7", [-7.78508, 111.122, 0.00118263], 90]
];

"Rebelop_7" setMarkerDir 0;