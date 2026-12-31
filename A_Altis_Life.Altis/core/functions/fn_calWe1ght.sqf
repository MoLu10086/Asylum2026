// File: fn_calWeight.sqf
// Author: Gnashes
// Description: Calculates weight of player virtual inventory and updates life_carryWeight variable.

private _calcWeight = 0;
private _val = 0;
private _itemWeight = 0;
private _shortName = "";

{
	_val = missionNameSpace getVariable _x;
  if (_val > 0) then {
    _shortName = ["getShortName", _x] call life_fnc_virtItemCfg;
    _itemWeight = (["getItemWeight", _shortName] call life_fnc_virtItemCfg) * _val;
  	_calcWeight = _calcWeight + _itemWeight;
  };
} forEach ([1] call life_fnc_virtItemCfg);

life_carryWeight = _calcWeight;
