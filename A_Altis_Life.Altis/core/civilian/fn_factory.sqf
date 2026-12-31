// File: fn_factory.sqf
// Description: Factory config

params [
  ["_factoryType","",[""]]
];

if !(isNull (findDisplay 1800)) exitWith {};

["life_factory_menu"] call life_fnc_createDialog;
disableSerialization;
waitUntil {!isNull (findDisplay 1800)};

private _display = findDisplay 1800;
private _recipeList = _display displayCtrl 1850;

private _recipes = [_factoryType] call life_fnc_factoryRecipeList;

if (_recipes isEqualTo []) exitWith {};
lbClear _recipeList;

life_garageCount = -1;
[[getPlayerUID player, playerSide, player], "TON_fnc_garageCount", 2] spawn life_fnc_MP;

private _gang_id = life_gang_data param [0, -5];
private _armsOwner = [_gang_id, arms_flag] call life_fnc_doesGangGetCartelBenefits;
private _armsVeh = ["B_G_Offroad_01_armed_F", "O_LSV_02_armed_F", "LMG_03_F", "RPG7_F", "launch_RPG7_F", "V_HarnessOGL_brn"];

{
	private _show = if (_x in _armsVeh) then {_armsOwner} else {true};

	if (_show) then {
		(switch (true) do {
			case (isClass (configFile >> "CfgWeapons" >> _x)): {["CfgWeapons", getText (configFile >> "CfgWeapons" >> _x >> "displayName"), getText (configFile >> "CfgWeapons" >> _x >> "picture")]};
			case (isClass (configFile >> "CfgVehicles" >> _x)): {["CfgVehicles", getText (configFile >> "CfgVehicles" >> _x >> "displayName"), getText (configFile >> "CfgVehicles" >> _x >> "picture")]};
			case (isClass (configFile >> "CfgMagazines" >> _x)): {["CfgMagazines", getText (configFile >> "CfgMagazines" >> _x >> "displayName"), getText (configFile >> "CfgMagazines" >> _x >> "picture")]};
			default {[configNull, (["getName", _x] call life_fnc_virtItemCfg), (["getIcon", _x] call life_fnc_virtItemCfg)]};
		}) params ["_cfgType", "_name", "_icon"];

		if (_x isEqualTo "V_HarnessOGL_brn") then {_name = "Suicide Vest";};

		private _index = _recipeList lbAdd _name;
		_recipeList lbSetData [_index, _x];
		_recipeList lbSetPicture [_index, _icon];
	};
} forEach _recipes;

private _name = switch (toLower _factoryType) do {
	case "weapons": {"Firearm Production Factory"};
	case "vehicles": {"Vehicle Production Factory"};
	case "blackmarket": {"Black Market Production"};
	default {"Factory Production"};
};

(_display displayCtrl 1835) ctrlSetText _name;
lbSetCurSel [1850, 0];
