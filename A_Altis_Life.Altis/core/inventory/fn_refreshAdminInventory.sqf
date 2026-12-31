// File: fn_refreshAdminInventory.sqf
// Author: Tonic
// Modified by: Kurt
// Description: Populates the list of virtual and physical items in the inventory.

params [
	["_veh",objNull,[objNull]],
	["_isVirtual",true,[true]]
];
if (isNull _veh || !alive _veh) exitWith {closeDialog 0;};
disableSerialization;

private _tInv = (findDisplay 4500) displayCtrl 4502;
private _pInv = (findDisplay 4500) displayCtrl 4503;
private _storeBtn = (findDisplay 4500) displayCtrl 4508;
private _takeBtn = (findDisplay 4500) displayCtrl 4507;
private _pEdit = (findDisplay 4500) displayCtrl 4506;
private _tEdit = (findDisplay 4500) displayCtrl 4505;
private _pDropBtn = (findDisplay 4500) displayCtrl 4522;
private _tDropBtn = (findDisplay 4500) displayCtrl 4521;

lbClear _tInv;
lbClear _pInv;

private _data = [[],0];

_pDropBtn ctrlEnable !life_is_virtual;
_tDropBtn ctrlEnable !life_is_virtual;

if (_isVirtual) then {

	_data = _veh getVariable ["ga_vinv",[[],0]];
	private _inventory = _data select 0;
	private _weight = _data select 1;

	ctrlSetText[4504,format["Weight: %1/%2",_weight,(_veh getVariable ["ga_vcap",100])]];

	{
		_itemName = ["getName", _x] call life_fnc_virtItemCfg;
		_itemShort = ["getShortName",_x] call life_fnc_virtItemCfg;
		_itemPic = ["getIcon", _itemShort] call life_fnc_virtItemCfg;

		_index = _pInv lbAdd (format ["%1",_itemName]);
		_pInv lbSetData [_index, _itemShort];
		_pInv lbSetPicture [_index, _itemPic];
	} forEach ([1] call life_fnc_virtItemCfg);

	// Every virtual item in the game, in whatever order fn_virtItemCfg declares them. Sorted it is findable.
	lbSort _pInv;

	// Trunk Inventory Items
	{
		_x params ["_varName", "_value"];
		if (_value > 0) then {
			_itemName = ["getName", _varName] call life_fnc_virtItemCfg;

			_index = _tInv lbAdd (format ["[%1] - %2", _value, _itemName]);
			_tInv lbSetData [_index, _varName];
			_tInv lbSetPicture [_index, ["getIcon", _varName] call life_fnc_virtItemCfg];
		};
	} forEach _inventory;
} else {

	_data = _veh getVariable ["ga_pinv",[[],0]];
	private _inventory = _data select 0;
	private _weight = _data select 1;

	ctrlSetText[4504,format["Weight: %1/%2",_weight,(_veh getVariable ["ga_phys_cap",100])]];

	// Alphabetical, except that a weapon's magazines are lifted out of the run and hung underneath it.
	// A magazine used by several weapons appears under each of them - that is the point.
	private _details = [];
	private _lookup = createHashMap;       // classname -> [display name, icon]
	private _weaponMags = createHashMap;   // weapon -> its magazines
	private _claimed = createHashMap;      // magazines belonging to a listed weapon
	private _weapons = [];
	private _loose = [];

	for "_i" from 0 to (count(missionConfigFile >> "CfgWeights")-1) do {
		private _className = (configName ((missionConfigFile >> "CfgWeights") select _i));
		_details = [_className] call life_fnc_fetchCfgDetails;

		if !(count _details isEqualTo 0) then {
			private _str = format["%1",(getText(configFile >> (_details select 6) >> _className >> "DisplayName"))];
			private _icon = getText(configFile >> (_details select 6) >> _className >> "picture");

			_lookup set [_className, [_str, _icon]];

			// Index 7 already folds in the magazines of every muzzle, so underbarrel launchers come along with the rifle.
			private _mags = _details select 7;

			// Sort on [name, classname] string pairs only - never on anything the engine cannot compare.
			if (_mags isEqualTo []) then {
				_loose pushBack [toLower _str, _className];
			} else {
				_weaponMags set [_className, _mags];
				_weapons pushBack [toLower _str, _className];
				{_claimed set [_x, true]} forEach _mags;
			};
		};
	};

	// Everything that is not somebody's magazine keeps its alphabetical place
	private _ordered = _loose select {!(_claimed getOrDefault [(_x select 1), false])};
	_ordered append _weapons;
	_ordered sort true;

	{
		private _className = _x select 1;
		(_lookup get _className) params ["_str", "_icon"];

		_pInv lbAdd format["%1",_str];
		_pInv lbSetData [(lbSize _pInv)-1,_className];
		_pInv lbSetValue [(lbSize _pInv)-1,200];
		_pInv lbSetPicture [(lbSize _pInv)-1,_icon];

		// Its magazines, in their own alphabetical order, indented under it
		private _mags = [];
		{
			if (_x in _lookup) then {_mags pushBackUnique [toLower ((_lookup get _x) select 0), _x]};
		} forEach (_weaponMags getOrDefault [_className, []]);

		_mags sort true;

		{
			private _magClass = _x select 1;
			(_lookup get _magClass) params ["_magName", "_magIcon"];

			_pInv lbAdd format["    %1",_magName];
			_pInv lbSetData [(lbSize _pInv)-1,_magClass];
			_pInv lbSetValue [(lbSize _pInv)-1,200];
			_pInv lbSetPicture [(lbSize _pInv)-1,_magIcon];
		} forEach _mags;
	} forEach _ordered;

	//Trunk Inventory Items
	{
		private _details = [_x select 0] call life_fnc_fetchCfgDetails;
    	_str = format["%1",(getText(configFile >> (_details select 6) >> _x select 0 >> "DisplayName"))];
		_shrt = _x select 0;
		private _icon = getText(configFile >> (_details select 6) >> _x select 0 >> "picture");
		_tInv lbAdd format["[%1] - %2",_x select 1,_str];
		_tInv lbSetData [(lbSize _tInv)-1,_shrt];
		_tInv lbSetValue [(lbSize _tInv)-1,_x select 1];
		_tInv lbSetPicture [(lbSize _tInv)-1,_icon];
	} forEach _inventory;
};


