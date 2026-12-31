// File: fn_drugContainers.sqf
// Author: Fitz
// Description: Random drug container spawns
// Container: Land_Pod_Heli_Transport_04_covered_black_F

//Log
format ["-RandomEvent- -LOGGED(%1)- Drug Container drop started"] call A3Log;

//Possible locations
private _locations = [
	[13453.8,14570,0],
	[14228.7,15318.8,0],
	[6929.14,11282.6,0],
	[2387.27,22368.3,0],
	[17588.2,19358.2,0],
	[17853.3,8985.24,0],
	[23452.5,17675.8,0],
	[21766.8,11406.9,0],
	[23591.6,22420.8,0]
];

private _containerLocation = selectrandom _locations;
// Spawn containerDrop

private _selectedVehicle =  ["Land_Pod_Heli_Transport_04_covered_black_F"];
private _drugContainerDrop = createVehicle ["Land_Pod_Heli_Transport_04_covered_black_F", _containerLocation, [], 0, "CAN_COLLIDE"];

waitUntil {uiSleep 0.1; !isNil "_drugContainerDrop" && {!isNull _drugContainerDrop}};

[_drugContainerDrop] call life_fnc_clearVehicleAmmo;
_drugContainerDrop enableRopeAttach false;
_drugContainerDrop addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
_drugContainerDrop setVariable ["ga_vehOwners", [["000000000", "DrugContainerDrop"]], true];
_drugContainerDrop setVariable ["ga_side", "civ", true];
_drugContainerDrop setVariable ["ga_canSeize", false, false];
_drugContainerDrop setVariable ["ga_dbInfo", ["EVENTVEHICLE", 0], true];
_drugContainerDrop setVariable ["ga_drugcontainerdrop", true, true];
_drugContainerDrop disableTIEquipment true;
_drugContainerDrop setMass 300000;
_drugContainerDrop setPosATL _containerLocation;

// Bonus cargo - one processed drug spawns with the container (double the vehicle airdrop amounts, no gold bars)
private _bonusLootTable = [
	["heroinp", 120, 200],
	["scotch_2", 120, 200],
	["moonshine", 120, 200],
	["marijuana", 120, 200],
	["meth", 50, 60],
	["crankp", 80, 100]
];
private _bonusLoot = selectRandom _bonusLootTable;
_bonusLoot params ["_bonusItem", "_bonusMin", "_bonusMax"];
private _bonusQty = round (_bonusMin + random (_bonusMax - _bonusMin));
private _bonusWeight = ["getItemWeight", _bonusItem] call life_fnc_virtItemCfg;

private _containerInv = [[_bonusItem, _bonusQty]];
private _containerWeight = _bonusWeight * _bonusQty;

// Blueprints weigh 1, so the stored total has to account for the fragment
// dropChanceMultiplier in CfgBlueprints scales every blueprint source, this one included; 0 switches them all off
private _fragmentChance = 25 * (getNumber (missionConfigFile >> "CfgBlueprints" >> "dropChanceMultiplier"));
if (_fragmentChance > 0 && {(random 100) <= _fragmentChance}) then {
    private _fragment = selectRandom ["bp_huronF1", "bp_huronF2", "bp_huronF3"];
    _containerInv pushBack [_fragment, 1];
    _containerWeight = _containerWeight + (["getItemWeight", _fragment] call life_fnc_virtItemCfg);
};

_drugContainerDrop setVariable ["ga_vinv", [_containerInv, _containerWeight], true];
_drugContainerDrop setVariable ["ga_vcap", 1000, true];

["A container full of drugs has just fallen from a drug running plane, civilians will now be able to salvage drugs from its wreckage", "basic"] remoteExec ["life_fnc_handleMessage", west];
["Pablo's plane has lost a container, get over there and salvage drugs from its inventory before the police secure the area!", "basic"] remoteExec ["life_fnc_handleMessage", civilian];

// 300m redzone on crash site location
createMarkerLocal ["drug_container_drop", _containerLocation];
"drug_container_drop" setMarkerShapeLocal "ELLIPSE";
"drug_container_drop" setMarkerSizeLocal [300, 300];
"drug_container_drop" setMarkerTypeLocal "mil_dot";
"drug_container_drop" setMarkerBrushLocal "DiagGrid";
"drug_container_drop" setMarkerColorLocal "ColorRed";
"drug_container_drop" setMarkerText "Drug Container";

createMarkerLocal ["drug_container_drop_1", _containerLocation];
"drug_container_drop_1" setMarkerShapeLocal "ICON";
"drug_container_drop_1" setMarkerTypeLocal "respawn_para";
"drug_container_drop_1" setMarkerSizeLocal [1.3, 1.3];
"drug_container_drop_1" setMarkerColorLocal "ColorBlack";
"drug_container_drop_1" setMarkerText "Drug Container";

//Delete
uiSleep 1200;
deleteVehicle _drugContainerDrop;
deleteMarker "drug_container_drop";
deleteMarker "drug_container_drop_1";
format ["-RandomEvent- -LOGGED(%1)- Drug Container drop ended"] call A3Log;
