//	File: fn_evidenceLoot
//	Author: Jesse "tkcjesse" & Henry

SRV_evidence_vloot = +(profileNamespace getVariable ["serv_vLoot", []]);
SRV_evidence_ploot = +(profileNamespace getVariable ["serv_pLoot", []]);

// Loot table
private _randomLoot = [
	["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
	["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
	["srifle_DMR_03_tan_F","20Rnd_762x51_Mag", round random [5, 7, 10]],			12,
	["srifle_DMR_03_woodland_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
	["arifle_SPAR_03_snd_F","20Rnd_762x51_Mag", round random [5, 7, 10]],			12,
	["arifle_AK12_F","30Rnd_762x39_Mag_F", round random [5, 7, 10]],				12,
	["srifle_EBR_F","20Rnd_762x51_Mag", round random [5, 7, 10]],					12,
	["SMG_03C_TR_khaki","50Rnd_570x28_SMG_03", round random [5, 7, 10]],			13,
	["arifle_MXM_F","30Rnd_65x39_caseless_mag", round random [5, 7, 10]],			12,
	["LMG_03_F","200Rnd_556x45_Box_F", round random [1, 2, 3]],						7,
	["launch_RPG7_F","RPG7_F", round random [1, 2, 3]],								2,
	["V_HarnessOGL_brn", nil, nil],													5,
	["HandGrenade", nil, nil],														5,
	["LMG_Zafir_F","150Rnd_762x54_Box", round random [1, 2, 3]],					2,
	["arifle_RPK12_arid_F","75rnd_762x39_AK12_Arid_Mag_F", round random [1, 2, 3]],	5
];

private _pLoot = SRV_evidence_ploot;

// Generate and add physical loot
for "_i" from 1 to (floor random 10) do {
	private _item = selectRandomWeighted _randomLoot;

	if (("LMG_Zafir_F" in _item && (_pLoot findIf {"LMG_Zafir_F" in _x} isEqualTo -1)) || !("LMG_Zafir_F" in _item)) then {
		_pLoot append [[_item select 0, 1]];
		if !(isNil {_item select 1}) then {
			_pLoot append [[_item select 1, _item select 2]];
			_pLoot append [["optic_Arco_blk_F", 1]];
		};
	};
};

// Create the evidence truck
private _truck = "O_Truck_03_covered_F" createVehicle [20900.8, 19216, 1];
waitUntil {uiSleep 0.1; !isNil "_truck" && {!isNull _truck}};

[_truck] call life_fnc_clearVehicleAmmo;
_truck setDir 67.806;
_truck setPos [20900.8, 19216, 1];

clearWeaponCargoGlobal _truck;
clearMagazineCargoGlobal _truck;
clearBackpackCargoGlobal _truck;
clearItemCargoGlobal _truck;
_truck enableRopeAttach false;
_truck addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];

_truck setVariable ["ga_vehOwners", [["000000000", "Evidence Truck"]], true];

uiSleep 0.1;

// Add weapons and virtual items
{
	_truck addItemCargoGlobal _x;
} forEach _pLoot;

// Add virtual items & weight for the vehicle
private _totalWeight = 0;
private _itemWeight = 0;
private _vLoot = [SRV_evidence_vloot, 0];

if !(_vLoot isEqualTo ([[], 0])) then {
	{
		_x params [
			["_item", "", [""]],
			["_amount", 0, [0]]
		];

		if (_item isNotEqualTo "" && _amount isNotEqualTo 0) then {
			_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
			_totalWeight = _totalWeight + (_itemWeight * _amount);
		};
	} forEach (_vLoot param [0, []]);

	if !(_totalWeight isEqualTo (_vLoot param [1, 0])) then {
		_vLoot set [1, _totalWeight];
	};
};

_truck setVariable ["ga_vinv", _vLoot, true];

SRV_evidence_vloot = [];
SRV_evidence_ploot = [];
profileNamespace setVariable ["serv_vLoot", []];
profileNamespace setVariable ["serv_pLoot", []];

private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf SRV_evidence_dome) >> "numberOfDoors");
for "_i" from 1 to _doorCount do {
	SRV_evidence_dome setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
	SRV_evidence_dome animate [format ["Door_%1_rot", _i], 1];
};

// Count robbers and cops
private _nearbyPlayers = ((getMarkerPos "armory_marker") nearEntities ["CAManBase", 200]) select {isPlayer _x && alive _x && side _x isEqualTo civilian};

["evidencesdone", 1] remoteExec ["life_fnc_statArrUpdate", _nearbyPlayers];

private _robberPIDs = _nearbyPlayers apply {getPlayerUID _x};
private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

format ["-FEDEVENT- -LOGGED(%1)- Evidence Lockup Robbery truck spawned. Cops: %2, Robbers: %3, pLoot: %4, vLoot: %5", ASY_Server, _copPIDs, _robberPIDs, _pLoot, _vLoot] call A3Log;
