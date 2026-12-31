// File: fn_changeClothes.sqf
// Author: Tonic & Pizza Man
// Description: Used in the clothing store to show a 'preview' of the piece of clothing.

params [
	"_basic",
	["_type", ""],
	["_oldLoadout", ""]
];

if (_type isEqualTo "") exitWith {};
disableSerialization;

// Find main display
private _display = findDisplay 3100;
if (isNull _display) exitWith {};

// Controls
_basic params ["_list", "_selection"];
private _filter = _display displayCtrl 3102;
private _totalText = _display displayCtrl 3106;
private _priceText = _display displayCtrl 3107;
private _purchase = _display displayCtrl 1001;

// Error checks
if (_selection isEqualTo -1) exitWith {};
if (isNull _display) exitWith {};
if (isNull player) exitWith {};

// Gather data from selection
private _boxSelection = parseSimpleArray format["%1",_list lbData _selection];
_boxSelection params ["_data", "_customTexture"];
private _price = _list lbValue _selection;

// Find filter type
private _filterSelection = _filter lbValue (lbCurSel _filter);

// Gather all old gear classes
private _oldLoadout = parseSimpleArray format["%1", _oldLoadout];
if !(_oldLoadout isEqualType []) exitWith {};
private _oldItem = _oldLoadout select _filterSelection;

// Add item to player if it passes handling or add face to player
if !(_type isEqualTo "faces") then {
	[_data,true,nil,nil,nil,nil,nil,true] call life_fnc_handleItem;
	} else {
		player setFace _data;
};

// Update textures Locally to see them and save the current selection textures
private _isPack = getNumber(configFile >> "CfgVehicles" >> _data >> "isBackpack");
private _itemType = getNumber(configFile >> "CfgWeapons" >> _data >> "ItemInfo" >> "type");
if !(_customTexture isEqualTo "") then {
	if (_itemType isEqualTo 801) then {
		player setObjectTexture [0, _customTexture];
		life_clothingShop_skins set [0, _customTexture];

		private _idx = [uniform player, "getID", _customTexture] call life_fnc_clothingTextures;
		private _textureRow = [uniform player, "getRowByID", _idx] call life_fnc_clothingTextures;

		if !(_textureRow param [11, ""] isEqualTo "") then {
			player setObjectTexture [1, _textureRow select 11];
		};
	};
	if (_isPack isEqualTo 1) then {
		(unitBackpack player) setObjectTexture [0, _customTexture];
		life_clothingShop_skins set [1, _customTexture];
	};
} else {
	if (_itemType isEqualTo 801) then {
		life_clothingShop_skins set [0, ""];
	};
	if (_isPack isEqualTo 1) then {
		life_clothingShop_skins set [1, ""];
	};
};

// Init current gear
private _currentLoadout = [uniform player, headgear player, goggles player, vest player, backpack player];
private _currentItem = _currentLoadout select _filterSelection;

// Update section purchase value
private _price = if (_currentItem isEqualTo _oldItem) then {0} else {_price};
life_clothing_purchase set [_filterSelection, _price];

// Start price
private _totalPrice = 0;

// Calculate total price value
{if !(_x isEqualTo 0) then {_totalPrice = _totalPrice + _x}} forEach life_clothing_purchase;

// Update text
private _formatTextTotal = if !(life_bloodMoneyShop) then {format ["$%1", [_totalPrice] call life_fnc_numberText]} else {format ["%1 BM", [_totalPrice] call life_fnc_numberText]};
private _formatTextPrice = if !(life_bloodMoneyShop) then {format ["$%1", [_price] call life_fnc_numberText]} else {format ["%1 BM", [_price] call life_fnc_numberText]};
_totalText ctrlSetText _formatTextTotal;
_priceText ctrlSetText _formatTextPrice;

// Exit with removing the item
if (_data isEqualTo "remove") exitWith {

	// Remove item
	if !(_currentItem isEqualTo _oldItem) then {

		// Item specific commands
		switch (_filterSelection) do {
			case 0: {removeUniform player; if !(_oldItem isEqualTo "") then {player forceAddUniform _oldItem}};
			case 1: {removeHeadgear player; if !(_oldItem isEqualTo "") then {player addHeadgear _oldItem}};
			case 2: {removeGoggles player; if !(_oldItem isEqualTo "") then {player addGoggles _oldItem}};
			case 3: {removeVest player; if !(_oldItem isEqualTo "") then {player addVest _oldItem}};
			case 4: {removeBackpack player; if !(_oldItem isEqualTo "") then {player addBackpack _oldItem}};
		};
	};
};

// Enable purchase button
if (!ctrlEnabled _purchase) then {_purchase ctrlEnable true};
