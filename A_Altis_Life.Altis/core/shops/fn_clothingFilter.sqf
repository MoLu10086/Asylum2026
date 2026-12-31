
// File: fn_clothingFilter.sqf
// Author: Tonic & Pizza Man
// Description: Functionality for filtering clothing types in the menu.

params ["_basic", ["_type", ""], ["_oldLoadout", ""]];
_basic params["_filter", "_selection"];
if (_type isEqualTo "") exitWith {};
disableSerialization;

// Get filter selection
private _selection = _filter lbValue _selection;

// Check if backpacks selected
if (_selection isEqualTo 4) then {

	// Start dist
	private _distance = -4;

	// Find camera destination
	while {_distance < -1} do {

		// Trace camera to make sure it doesn't go through walls
		if (!lineIntersects [ATLToASL (player modelToWorld [1, _distance,2]), ATLToASL (player modelToWorld [0,-.15,1.3]), player]) exitWith {};
		_distance = _distance + 0.5;
	};

	// Animate camera
	life_shop_cam camSetTarget (player modelToWorld [0,-.15,1.3]);
	life_shop_cam camSetPos (player modelToWorld [1, _distance,2]);
	life_shop_cam camCommit 1;
} else {

	// Start dist
	private _distance = 4;

	// Find camera destination
	while {_distance > 1} do {

		// Trace camera to make sure it doesn't go through walls
		if (!lineIntersects [ATLToASL (player modelToWorld [1, _distance,2]), ATLToASL (player modelToWorld [0,0,1]), player]) exitWith {};
		_distance = _distance - 0.5;
	};

	// Animate camera
	life_shop_cam camSetTarget (player modelToWorld [0,0,1]);
	life_shop_cam camSetPos (player modelToWorld [1, _distance,2]);
	life_shop_cam camCommit 1;
};

// Find display
private _display = findDisplay 3100;
if (isNull _display) exitWith {};

// Controls
disableSerialization;
private _list = _display displayCtrl 3101;
private _cancel = _display displayCtrl 1000;
private _priceText = _display displayCtrl 3107;

// Reset
lbClear _list;

// Gather clothing data
private _items = switch (_type) do {
	case "civ": {[_selection] call life_fnc_clothing_civ};
	case "cop": {[_selection] call life_fnc_clothing_cop};
	case "skip": {[_selection] call life_fnc_clothing_reb};
	case "rebcloth": {[_selection] call life_fnc_clothing_reb};
	case "dive": {[_selection] call life_fnc_clothing_dive};
	case "copdive": {[_selection] call life_fnc_clothing_copdive};
	case "kart": {[_selection] call life_fnc_clothing_kart};
	case "barber": {[_selection] call life_fnc_clothing_barber};
	case "faces": {[_selection] call life_fnc_clothing_faces};
	case "med": {[_selection] call life_fnc_clothing_med};
	default {[]};
};

// Error checks
if !(_items isEqualType []) exitWith {};
if (_items isEqualTo []) exitWith {};

// Gather all old gear classes
private _oldLoadout = parseSimpleArray format["%1", _oldLoadout];
if !(_oldLoadout isEqualType []) exitWith {};
private _oldItem = _oldLoadout select _selection;

// Reset text to zero
private _priceTextFormat = if !(life_bloodMoneyShop) then {"$0"} else {"0 BM"};
_priceText ctrlSetText _priceTextFormat;

// Add remove index
private _index = _list lbAdd "Remove purchase";
_list lbSetData [_index, str["remove",""]];
_list lbSetValue [_index, 0];

// Add default icon
if !(_oldItem isEqualTo "") then {_list lbSetPicture [_index, ([_oldItem] call life_fnc_fetchCfgDetails) select 2]};

private _ownAndInFortress = ([["gang_fortress_marker"], 400, player] call life_fnc_inZone) && (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1]));

{

	// Find item details
	private _details = [_x select 0] call life_fnc_fetchCfgDetails;

	// Initalize details vars
	if (_details params["_class", "_displayName", "_picture"]) then {

		// Error check
		if !(isClass (configFile >> (_details select 6) >> _class)) exitWith {};

		// Figure price
		private _price = _x select 2;

		// Community goals
		/*
		private _price = switch (life_configuration select 12) do {
			case 1: {_price * 0.95};
			case 2: {_price * 0.93};
			case 3: {_price * 0.85};
			case 4: {_price * 0.75};
			default {_price};
		};
		*/

		// Clear decimals numbers
		_price = if (life_bloodMoneyShop || (_type isEqualTo "rebcloth")) then {_price} else {_price + (_price * (call life_fnc_getGovTax))};
		_price = round(_price);

		_price = if (_ownAndInFortress) then {_price - (_price * 0.15)} else {_price};
		_price = if (call life_fnc_isDominationActive) then {_price - (_price * 0.10)} else {_price};

		// Check for missing data
		private _displayName = if (isNil {_x select 1}) then {_displayName} else {_x select 1};
		private _customTexture = if (isNil {_x select 3}) then {""} else {_x select 3};
		private _picture = if (_type isEqualTo "faces") then {""} else {_picture};

		// Populate list
		private _index = _list lbAdd format["%1", _displayName];
		_list lbSetPicture [_index, _picture];
		_list lbSetData [_index, str([_x select 0, _customTexture])];
		_list lbSetValue [_index, _price];
	};
} forEach _items;

// Set focus
ctrlSetFocus _list;

// Scroll bug fix
_list lbSetCurSel -1;
