// File: fn_marketSel.sqf

if !(params["_control", "_index"]) exitWith {};
disableSerialization;

// Find display
private _display = findDisplay 5300;
if (isNull _display) exitWith {};

// Controls
private _list = _display displayCtrl 5301;
private _details = _display displayCtrl 5302;
private _baseText = _display displayCtrl 5303;
private _currentText = _display displayCtrl 5304;

// Figure item info
private _item = _list lbData _index;
private _price = _list lbValue _index;

// Find base price
private _itemBuyInfo = buy_array param[buy_array findIf {(_x select 0) isEqualTo _item}, ["", -1]];
private _basePrice = [_item, _itemBuyInfo select 1, 0, false] call life_fnc_calcPrice;

// Update text
_details ctrlSetStructuredText parseText format["<t size='0.90' align='center'>%1</t>", [[_item, 0] call life_fnc_varHandle] call life_fnc_varToStr];
//_baseText ctrlSetStructuredText parseText format["<t size='0.75' align='center'>Base: <t color='#00ccaa'>$%1</t></t>", [_basePrice] call life_fnc_numberText];
//_currentText ctrlSetStructuredText parseText format["<t size='0.75' align='center'>Current: <t color='#00ccaa'>$%1</t></t>", [_price] call life_fnc_numberText];
