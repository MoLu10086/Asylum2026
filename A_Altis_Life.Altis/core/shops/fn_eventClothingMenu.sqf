
// File: fn_eventClothingMenu.sqf
// Description: Free copy of fn_clothingMenu.sqf used by the admin Event Rebel Crate.
// Available to any side, no rebel license required, purchases wired to fn_eventBuyClothes (free).

if !(params ["_target", "_caller", "_actionID", ["_parameters","",["",[]]]]) exitWith {};

private _type = if !(_parameters isEqualType []) then {_parameters} else {_parameters select 0};

// Error checks
if ((player distance _target) > 7) exitWith {["You are too far away", "basic"] spawn life_fnc_handleMessage;};
if !((vehicle player) isEqualTo player) exitWith {["This action cannot be performed from within a vehicle", "basic"] spawn life_fnc_handleMessage;};
if (lineIntersects[eyePos player, aimPos _target, player, _target]) exitWith {["It would be hard to buy things through the wall, don't you think?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};
if (life_eviSpawn) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {["Put your hands down!", "basic"] spawn life_fnc_handleMessage;};

// Old - Head
private _oldFace = face player;
private _oldGlasses = goggles player;
private _oldHeadgear = headgear player;

// Handle simple items
private _findSimpleItems = {

	// Init
	if !(params [["_itemList", []]]) exitWith {[]};
	private _returnList = [];

	// Find all items to return
	{if !(_x in (magazines player)) then {_returnList pushBack _x}} forEach _itemList;

	// Exit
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

// Create clothing menu
["Life_Clothing"] call life_fnc_createDialog;
disableSerialization;

// Reset clothing purchase
life_clothing_store = _type;
life_clothesPurchased = nil;
life_clothing_purchase = [0,0,0,0,0];

// Create shop camera
life_shop_cam = if (isNull life_shop_cam) then {"camera" camCreate (getPosATL player)} else {life_shop_cam};
waitUntil {!isNull life_shop_cam};

// Start distance
private _distance = 4;

// Find camera destination
while {_distance > 1} do {

	// Trace camera to make sure it doesn't go through walls
	if (!lineIntersects [ATLToASL (player modelToWorld [1, _distance,2]), ATLToASL (player modelToWorld [0,0,1]), player]) exitWith {};
	_distance = _distance - 0.5;
};

// Configure shop camera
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

// Switch to camera view
life_shop_cam cameraEffect ["internal", "back"];

// Find display
private _display = findDisplay 3100;
if (isNull _display) exitWith {};

// Controls
private _list = _display displayCtrl 3101;
private _filter = _display displayCtrl 3102;
private _total = _display displayCtrl 3106;
private _price = _display displayCtrl 3107;
private _cancel = _display displayCtrl 1000;
private _purchase = _display displayCtrl 1001;
private _vision = _display displayCtrl 1002;

// Reset
_purchase ctrlEnable false;
{lbClear _x} forEach [_filter, _list];
{_x ctrlSetText "FREE"} forEach [_total, _price];

// Find filters needed for shop
for "_selection" from 0 to 4 do {

	// Find clothing for filter
	private _clothesFound = switch (_type) do {
		case "civ": {[_selection] call life_fnc_clothing_civ};
		case "cop": {[_selection] call life_fnc_clothing_cop};
		case "rebcloth": {[_selection] call life_fnc_clothing_reb};
		case "dive": {[_selection] call life_fnc_clothing_dive};
		case "copdive": {[_selection] call life_fnc_clothing_copdive};
		case "kart": {[_selection] call life_fnc_clothing_kart};
		case "med": {[_selection] call life_fnc_clothing_med};
	};

	// If clothing was found add filter
	if !(_clothesFound isEqualTo []) then {

		// Add filter to list
		private _index = switch (_selection) do {
			case 0: {_filter lbAdd "Uniforms"};
			case 1: {_filter lbAdd "Headgear"};
			case 2: {_filter lbAdd "Glasses"};
			case 3: {_filter lbAdd "Vests"};
			case 4: {_filter lbAdd "Backpacks"};
		};

		// Configure index
		_filter lbSetValue [_index, _selection];
	};
};

// Pile old gear
private _oldLoadout = [_oldUniform, _oldHeadgear, _oldGlasses, _oldVest, _oldBackpack];

// Event handlers
_purchase ctrlSetEventHandler ["ButtonClick", format["[%1] call life_fnc_eventBuyClothes", [_type, _oldUniform, _oldHeadgear, _oldGlasses, _oldVest, _oldBackpack]]];
_vision ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_changeVision"];
_list ctrlSetEventHandler ["LBSelChanged", format["[_this, '%1', %2] call life_fnc_changeClothes", _type, _oldLoadout]];
_filter ctrlSetEventHandler ["LBSelChanged", format["[_this, '%1', %2] call life_fnc_eventClothingFilter", _type, _oldLoadout]];
_filter lbSetCurSel 0;

// Wait until dialog closed
waitUntil {isNull _display};

// Sync bank and cash
[6] call life_fnc_ClupdatePartial;

// Exit camera and destroy
life_shop_cam cameraEffect ["terminate", "back"];
camDestroy life_shop_cam;
life_clothing_store = "";

camUseNVG false;
life_shop_cam_vision = false;
// Check if player purchased any clothing
if (isNil "life_clothesPurchased") exitWith {

	// Restore old gear
	if !(_oldUniform isEqualTo "") then {player forceAddUniform _oldUniform} else {removeUniform player};
	if !(_oldHeadgear isEqualTo "") then {player addHeadgear _oldHeadgear} else {removeHeadgear player};
	if !(_oldGlasses isEqualTo "") then {player addGoggles _oldGlasses} else {removeGoggles player};

	// Check if player had a backpack
	if !((backpack player) isEqualTo "") then {
		if (_oldBackpack isEqualTo "") then {removeBackpack player} else {

			// Add back items
			removeBackpack player;
			player addBackpack _oldBackpack;
			clearAllItemsFromBackpack player;
			if ((count _oldBackpackItems) > 0) then {{[_x, true, true] call life_fnc_handleItem} forEach _oldBackpackItems};
		};
	};

	// Return uniform items
	if (((count _oldUniformItems) >= 1) && !((uniform player) isEqualTo "")) then {{[_x,true,false,false,true] call life_fnc_handleItem} forEach _oldUniformItems};

	// Check if player had a vest
	if !((vest player) isEqualTo "") then {
		if (_oldVest isEqualTo "") then {removeVest player} else {

			// Add back items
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
