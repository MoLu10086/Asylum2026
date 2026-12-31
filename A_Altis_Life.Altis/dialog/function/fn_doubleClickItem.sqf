// File: fn_doubleClickItem.sqf
// Description: Allows the user to double click an item in truck or shop sell to auto fill the full quantity.

params [
	["_list",0,[0]], // List the item is in
	["_box",0,[0]], // Box to contain the item qty
	["_remove",false,[false]], // true = taking from storage, false = putting storage/selling
	["_physicalStorage",false,[false]] // true = physical storage, false = virtual storage
];

disableSerialization;

private _ctrl = lbData [_list, lbCurSel _list];
private _num = 1;

if !(_physicalStorage) then {
	if (_remove) then {
		private _index = [_ctrl, (life_trunk_vehicle getVariable "ga_vinv") select 0] call life_fnc_index;
		private _data = (life_trunk_vehicle getVariable "ga_vinv") select 0;
		_num = (_data select _index) select 1;
	} else {
		private _var = format ["life_inv_%1", _ctrl];
		_num = missionNamespace getVariable _var;
	};
} else {
	if (_remove) then {
		private _index = [_ctrl, (life_trunk_vehicle getVariable "ga_pinv") select 0] call life_fnc_index;
		private _data = (life_trunk_vehicle getVariable "ga_pinv") select 0;
		_num = (_data select _index) select 1;
	} else {
		_num = lbValue [_list, lbCurSel _list];
	};
};

ctrlSetText [_box, format ["%1", _num]];
