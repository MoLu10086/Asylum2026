// File: fn_factoryLBChange.sqf
// Author: Paratus
// Description: Opens the factory UI and populates recipes

if (isNull (findDisplay 1800)) exitWith {};
disableSerialization;
ctrlEnable [1830, false];

private _display = findDisplay 1800;
private _recipeItems = _display displayCtrl 1860;
private _title = _display displayCtrl 1865;
private _description = _display displayCtrl 1855;
private _class = lbData [1850, lbCurSel 1850];
private _skinsList = _display displayCtrl 1804;
lbClear _skinsList;
_skinsList ctrlEnable false;

private _name = "Item";
private _index = -1;
private _items = [_class] call life_fnc_recipeDiscount;
private _desc = "No description available.";

(switch (true) do {
	case (isClass (configFile >> "CfgWeapons" >> _class)): {["CfgWeapons", getText (configFile >> "CfgWeapons" >> _class >> "displayName")]};
	case (isClass (configFile >> "CfgVehicles" >> _class)): {["CfgVehicles", getText (configFile >> "CfgVehicles" >> _class >> "displayName")]};
	case (isClass (configFile >> "CfgMagazines" >> _class)): {["CfgMagazines", getText (configFile >> "CfgMagazines" >> _class >> "displayName")]};
	default {["virtual", (["getName", _class] call life_fnc_virtItemCfg)]};
}) params [
	"_cfgClass", "_displayName"
];

switch (_cfgClass) do {
	case "CfgWeapons": {
		_name = _displayName;
		private _prices = life_factory_prices;
		_index = [_class, _prices] call life_fnc_index;
		_desc = format ["<t size='1'>Sell Price: <t color='#8cff9b'>$%1</t><br/>Type: %2", [0.65 * ((_prices select _index) select 1)] call life_fnc_numberText, getText (configFile >> "cfgWeapons" >> _class >> "descriptionShort")];
	};

	case "CfgVehicles": {
		private _vehicleInfo = ([_class] call life_fnc_fetchVehInfo) params ["_class", "_scope", "_pic", "_displayName", "_vehicleClass", "_side", "_faction", "_superClass", "_speed", "_armor", "_transportSoldier", "_enginePower", "_fuelCap"];
		_name = _displayName;
		private _cfgRow = ["getVehicleRowParsed", "", _class] call life_fnc_vehicleConfig;
		private _buyPrice = _cfgRow select 7;
		private _sellPrice = _buyPrice * 0.65;
		private _trunkSpace = _cfgRow select 10;

		_desc = format ["<t size='1'>Base Price: <t color='#8cff9b'>$%1</t>  Sell Price: <t color='#8cff9b'>$%2</t><br/>Max Speed: %3 km/h<br/>Horse Power: %4<br/>Passenger Seats: %5<br/>Trunk Capacity: %6<br/>Fuel Capacity: %7<br/>Armor Rating: %8",
			[_buyPrice] call life_fnc_numberText,
			[_sellPrice] call life_fnc_numberText,
			_speed,
			_enginePower,
			_transportSoldier,
			_trunkSpace,
			_fuelCap,
			_armor
		];

		private _textureArray = ["allClass", _class] call life_fnc_vehicleTextures;
		private _copLevel = call life_copLevel;
		private _medicLevel = call life_medicLevel;
		private _donorLevel = call life_donorLevel;
		private _adminLevel = call life_adminLevel;

		for "_i" from 0 to (count(_textureArray)-1) do {
			private _temp = _textureArray select _i;
			if ((((_temp select 2) select 0) in ["civ","reb"]) && ((_temp select 3) isEqualTo "")) then {
				if ( (_copLevel >= _temp select 4) && (_medicLevel >= _temp select 5) && (_adminLevel >= _temp select 6) && ((_donorLevel >= _temp select 7) || ((getPlayerUID player) in (_temp select 9))) ) then {
					if ((_temp select 8) isEqualTo -1) then {
						_skinsList lbAdd format ["%1", _temp select 10];
						_skinsList lbSetValue [(lbSize _skinsList) -1, _temp select 0];
					} else {
						if ((_temp select 8) in life_lootRewards) then {
							_skinsList lbAdd format ["%1", _temp select 10];
							_skinsList lbSetValue [(lbSize _skinsList) -1, _temp select 0];
						};
					};
				};
			};
		};

		// Toggle vehicle skins list
		_skinsList ctrlEnable ((lbSize _skinsList) >= 1);
		_skinsList lbSetCurSel 0;
	};

	case "CfgMagazines": {
		_name = _displayName;
		_desc = "Ammunition for a weapon";
	};

	case "virtual": {
		_name = _displayName;
		_desc = "Advanced Asembly Parts";
	};

};

_title ctrlSetStructuredText parseText format ["<t size='1.75'>%1</t>", _name];
_description ctrlSetStructuredText parseText _desc;
lbClear _recipeItems;

private _canCraft = _items findIf {missionNamespace getVariable (_x select 0) < (_x select 1)} isEqualTo -1;

{
	_x params ["_item", "_amount"];

	private _color = if ((missionNamespace getVariable _item) >= _amount) then {[0,1,0,1]} else {[1,0,0,1]};
	private _text = if (_item isEqualTo "life_cash") then {
		format ["$%1", [_amount] call life_fnc_numberText];
	} else {
		format ["%1x %2", _amount, ["getName", _item] call life_fnc_virtItemCfg];
	};

	_index = _recipeItems lbAdd _text;
	_recipeItems lbSetColor [_index, _color];
} forEach _items;

if (_items isEqualTo []) then {
	_canCraft = false;
	_recipeItems lbAdd "You do not know how to produce this item.";
};

private _isVehicleRecipe = isClass (configFile >> "CfgVehicles" >> _class);

ctrlEnable [1830, _canCraft];
if (isClass (configFile >> "cfgMagazines" >> _class)) exitWith {ctrlEnable [1832, false]; ctrlEnable [1833, false];};
ctrlEnable [1832, _canCraft];

// Market sell is for immediate cash and doesn't support vehicles - use the Asylum Exchange for those instead
ctrlEnable [1833, _canCraft && !_isVehicleRecipe];

// Disable "List on Exchange" if the player has no free Asylum Exchange listing slots for this item's type
if (_canCraft) then {
	[_class, _isVehicleRecipe] spawn {
		params ["_class", "_isVehicleRecipe"];

		private _requested = missionNamespace getVariable ["life_exchangeRequested", false];
		if (!_requested) then {
			life_exchangeRequested = false;
			[[7, [0, getPlayerUID player, player]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
			waitUntil {uiSleep 0.1; life_exchangeRequested};
		};

		if (isNull (findDisplay 1800) || {(lbData [1850, lbCurSel 1850]) != _class}) exitWith {};

		(missionNamespace getVariable ["life_exchangeMaxListings", [0, 0, 0]]) params ["_maxVirtualListing", "_maxPhysicalListing", "_maxVehicleListing"];
		private _atCap = if (_isVehicleRecipe) then {_maxVehicleListing >= 20} else {_maxPhysicalListing >= 20};

		if (_atCap) then {ctrlEnable [1832, false];};
	};
};
