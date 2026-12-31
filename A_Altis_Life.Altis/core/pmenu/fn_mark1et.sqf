// File: fn_mark1et.sqf
// Description: Market price list shown from the player menu.

private _filterFunction = {
	params [
	  ["_controlData", [], [[]]]
	];

	if (_selectedType isEqualTo "" || _controlData isEqualTo []) exitWith {};

	_controlData params ["_control", "_selectedIndex"];

	private _asy_display = findDisplay 5300;
	private _list = _asy_display displayCtrl 5301;
	private _details = _asy_display displayCtrl 5302;
	private _filterList = _asy_display displayCtrl 5303;
	private _filterType = _control lbData _selectedIndex;

	lbClear _list;

	private _shopInfo = [_filterType] call life_fnc_virt_shops;
	_shopInfo params [
		["_title", ""],
		["_buyItems", []],
		["_sellItems", []]
	];

	// This restart's in-demand items lead the list, as the phone's Market app orders them. See core\config\fn_marketDemandCfg.sqf.
	private _demandItems = ["getItems"] call life_fnc_marketDemandCfg;
	private _inDemand = _sellItems select {(_x param [0, _x]) in _demandItems};
	_sellItems = _inDemand + (_sellItems - _inDemand);

	{
		_x params ["_item"];
		private _price = (["getLowestPrice", _item] call life_fnc_virtItemCfg) * (["getMultiplier", _item] call life_fnc_marketDemandCfg);
		// Same ceiling the counter applies - quoting the uncapped number would advertise a price the sale does not honour.
		if (_item in _buyItems) then {
			_price = selectMin [_price, ["getBasePrice", _item] call life_fnc_virtItemCfg];
		};
		_price = floor _price;

		private _itemPic = ["getIcon", _item] call life_fnc_virtItemCfg;
		private _name = ["getName", _item] call life_fnc_virtItemCfg;
		if (_item in _demandItems) then {_name = format ["%1 (In demand!)", _name]};

		_index = _list lbAdd format ["%1", _name];
		_list lbSetTextRight [_index, format[" $%1", [_price] call life_fnc_numberText]];
		_list lbSetColorRight [_index, [0,0.75,0,1]];
		_list lbSetSelectColorRight [_index, [0,0.75,0,1]];
		_list lbSetPicture [_index, _itemPic];
		_list lbSetData [_index, _item];
		_list lbSetValue [_index, _price];
   } forEach _sellItems;
};

disableSerialization;

createDialog "life_market_menu";
waitUntil{!isNull (findDisplay 5300)};
private _display = findDisplay 5300;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

private _list = _display displayCtrl 5301;
private _details = _display displayCtrl 5302;
private _filterList = _display displayCtrl 5303;

_filterList lbSetCurSel 0;

{
	private _shopInfo = [_x] call life_fnc_virt_shops;
	_shopInfo params [
		["_title", ""],
		["_buyItems", []],
		["_sellItems", []]
	];

	private _index = _filterList lbAdd _title;
	_filterList lbSetData [_index, _x];
} forEach ["heroin", "wongs", "rebel", "market", "oil", "fishmarket", "diamond", "salt", "commod", "blackmarket", "union"];

_details ctrlSetStructuredText parseText "<t size='0.90' align='center'>Market Sell Prices:</t>";
_filterList ctrlAddEventHandler ["LBSelChanged", format ["[_this] call %1;", _filterFunction]];

_filterList lbSetCurSel 0;
