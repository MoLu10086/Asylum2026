
// File: fn_clothingMenu.sqf
// Author: Tonic & Pizza Man
// Description: Opens and initializes the clothing store menu.

if !(params ["_target", "_caller", "_actionID", ["_parameters","",["",[]]]]) exitWith {};

private _type = if !(_parameters isEqualType []) then {_parameters} else {_parameters select 0};
private _bloodMoneyShop = if !(_parameters isEqualType []) then {false} else {_parameters select 1};

if ((player distance _target) > 7) exitWith {["You are too far away", "basic"] spawn life_fnc_handleMessage;};
if !((vehicle player) isEqualTo player) exitWith {["This action cannot be performed from within a vehicle", "basic"] spawn life_fnc_handleMessage;};
if (lineIntersects[eyePos player, aimPos _target, player, _target]) exitWith {["It would be hard to buy things through the wall, don't you think?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};

if ((_type in ["civ", "dive", "rebcloth", "kart", "skip"]) && !(playerSide isEqualTo civilian) && !(life_isDetective)) exitWith {["You need to be a civilian to use this store!", "basic"] spawn life_fnc_handleMessage;};
if ((_type in ["cop", "copdive"]) && !(playerSide isEqualTo west)) exitWith {["You need to be a cop to use this store!", "basic"] spawn life_fnc_handleMessage;};
if ((_type in ["med"]) && !(playerSide isEqualTo independent)) exitWith {["You need to be a medic to use this store!", "basic"] spawn life_fnc_handleMessage;};
if (life_eviSpawn) exitWith {};
//if (!isNil "serverRestartLock") exitWith {hintSilent "You cannot access this menu right now. Try again after the restart!"};
if (player getVariable ["ga_surrendered",false]) exitWith {["Put your hands down!", "basic"] spawn life_fnc_handleMessage;};

if ((_type isEqualTo "rebcloth") && !(license_civ_rebel) && !(_target getVariable ["ga_turfCloth", false])) exitWith {["You don't have a rebel license to buy from this shop.", "basic"] spawn life_fnc_handleMessage;};
if ((_type isEqualTo "skip") && !(license_civ_bounty)) exitWith {["You don't have a bounty hunter license to buy from this shop.", "basic"] spawn life_fnc_handleMessage;};

// Old - Head
private _oldFace = face player;
private _oldGlasses = goggles player;
private _oldHeadgear = headgear player;

// Handle simple items
private _findSimpleItems = {

	if !(params [["_itemList", []]]) exitWith {[]};
	private _returnList = [];

	{if !(_x in (magazines player)) then {_returnList pushBack _x}} forEach _itemList;

	_returnList
};

// Old - Uniform
private _oldUniform = uniform player;
private _oldUniformItems = [uniformItems player] call _findSimpleItems;

// Old - Vest
private _oldVest = vest player;
private _oldVestItems = [vestItems player] call _findSimpleItems;

// Old - Backpack
private _oldBackpack = backpack player;
private _oldBackpackItems = [backpackItems player] call _findSimpleItems;

// Old - variables
private _oldMagazines = magazinesAmmo player;
private _oldTexture = player getVariable ["ga_customTexture", []];

// Fetch their current gear in case of death
life_dead_gear = [player] call life_fnc_fetchDeadGear;

["Life_Clothing"] call life_fnc_createDialog;
disableSerialization;

// Reset clothing purchase
life_clothing_store = _type;
life_clothesPurchased = nil;
life_clothing_purchase = [0,0,0,0,0];

// Create shop camera
life_shop_cam = if (isNull life_shop_cam) then {"camera" camCreate (getPosATL player)} else {life_shop_cam};
waitUntil {!isNull life_shop_cam};

private _distance = 4;

while {_distance > 1} do {

	// Trace camera to make sure it doesn't go through walls
	if (!lineIntersects [ATLToASL (player modelToWorld [1, _distance,2]), ATLToASL (player modelToWorld [0,0,1]), player]) exitWith {};
	_distance = _distance - 0.5;
};

life_shop_cam camSetTarget (player modelToWorld [0,0,1]);
life_shop_cam camSetPos (player modelToWorld [1,_distance,2]);
life_shop_cam camSetFOV 0.33;
life_shop_cam camSetFocus [50, 0];
life_shop_cam camCommit 0;
showCinemaBorder false;

if (currentVisionMode player isEqualTo 1) then {
	camUseNVG true;
	life_shop_cam_vision = true;
} else {
	life_shop_cam_vision = false;
};

life_shop_cam cameraEffect ["internal", "back"];

private _display = findDisplay 3100;
if (isNull _display) exitWith {};

if (_bloodMoneyShop) then {life_bloodMoneyShop = true};
private _preBloodMoney = life_bloodMoney;

// Handle restarts
/*
[_display] spawn{

	// Server event handler
	while {!isNull (_this select 0)} do {

		// Check if server is restarting
		if (!isNil "serverRestartLock") exitWith {hintSilent "You cannot access this menu right now. Try again after the restart!"; closeDialog 0};

		// Lapse
		uiSleep 0.50;
	};
};
*/

private _list = _display displayCtrl 3101;
private _filter = _display displayCtrl 3102;
private _total = _display displayCtrl 3106;
private _price = _display displayCtrl 3107;
private _cancel = _display displayCtrl 1000;
private _purchase = _display displayCtrl 1001;
private _vision = _display displayCtrl 1002;

_purchase ctrlEnable false;
{lbClear _x} forEach [_filter, _list];
{_x ctrlSetText "$0"} forEach [_total, _price];

if !(_type isEqualTo "faces") then {

	for "_selection" from 0 to 4 do {

		private _clothesFound = switch (_type) do {
			case "civ": {[_selection] call life_fnc_clothing_civ};
			case "cop": {[_selection] call life_fnc_clothing_cop};
			case "skip": {[_selection] call life_fnc_clothing_reb};
			case "rebcloth": {[_selection] call life_fnc_clothing_reb};
			case "dive": {[_selection] call life_fnc_clothing_dive};
			case "copdive": {[_selection] call life_fnc_clothing_copdive};
			case "kart": {[_selection] call life_fnc_clothing_kart};
			case "med": {[_selection] call life_fnc_clothing_med};
			//case "barber": {[_selection] call life_fnc_clothing_barber};
			//case "faces": {[_selection] call life_fnc_clothing_faces};
		};

		if !(_clothesFound isEqualTo []) then {

			private _index = switch (_selection) do {
				case 0: {_filter lbAdd "Uniforms"};
				case 1: {_filter lbAdd "Headgear"};
				case 2: {_filter lbAdd "Glasses"};
				case 3: {_filter lbAdd "Vests"};
				case 4: {_filter lbAdd "Backpacks"};
			};

			_filter lbSetValue [_index, _selection];
		};
	};
} else {

	_filter lbAdd "Faces";
};

// Pile old gear
private _oldLoadout = [_oldUniform, _oldHeadgear, _oldGlasses, _oldVest, _oldBackpack];

_purchase ctrlSetEventHandler ["ButtonClick", format["[%1] call life_fnc_buyClothes", [_type, _oldUniform, _oldHeadgear, _oldGlasses, _oldVest, _oldBackpack]]];
_vision ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_changeVision"];
_list ctrlSetEventHandler ["LBSelChanged", format["[_this, '%1', %2] call life_fnc_changeClothes", _type, _oldLoadout]];
_filter ctrlSetEventHandler ["LBSelChanged", format["[_this, '%1', %2] call life_fnc_clothingFilter", _type, _oldLoadout]];
_filter lbSetCurSel 0;

// Wait until dialog closed
waitUntil {isNull _display};

// Sync bank and cash
[6] call life_fnc_ClupdatePartial;

if (life_bloodMoneyShop) then {
	life_bloodMoneyShop = false;
	if !(life_bloodMoney isEqualTo _preBloodMoney) then {
		[18] call life_fnc_ClupdatePartial;
	};
};

life_shop_cam cameraEffect ["terminate", "back"];
camDestroy life_shop_cam;
life_clothing_store = "";

camUseNVG false;
life_shop_cam_vision = false;
if (isNil "life_clothesPurchased") exitWith {

	// Restore old gear
	if (_type isEqualTo "faces") exitWith {player setFace _oldFace};
	if !(_oldUniform isEqualTo "") then {player forceAddUniform _oldUniform} else {removeUniform player};
	if !(_oldHeadgear isEqualTo "") then {player addHeadgear _oldHeadgear} else {removeHeadgear player};
	if !(_oldGlasses isEqualTo "") then {player addGoggles _oldGlasses} else {removeGoggles player};

	if !((backpack player) isEqualTo "") then {
		if (_oldBackpack isEqualTo "") then {removeBackpack player} else {

			removeBackpack player;
			player addBackpack _oldBackpack;
			clearAllItemsFromBackpack player;
			if ((count _oldBackpackItems) > 0) then {{[_x, true, true] call life_fnc_handleItem} forEach _oldBackpackItems};
		};
	};

	if (((count _oldUniformItems) >= 1) && !((uniform player) isEqualTo "")) then {{[_x,true,false,false,true] call life_fnc_handleItem} forEach _oldUniformItems};

	if !((vest player) isEqualTo "") then {
		if (_oldVest isEqualTo "") then {removeVest player} else {

			removeVest player;
			player addVest _oldVest;
			if ((count _oldVestItems) > 0) then {{[_x,true,false,false,true] call life_fnc_handleItem} forEach _oldVestItems};
		};
	};

	// Check to re-add old magazines
	if ((count _oldMagazines) > 0) then {{player addMagazine _x} forEach _oldMagazines};

  	if !(alive player) then {
        life_dead_gear set [5, _oldVest];
    };
	// Set old skins
	[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
	[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
};
