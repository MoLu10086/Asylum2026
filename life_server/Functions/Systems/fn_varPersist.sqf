/*
	File: fn_varPersist.sqf
	Author: Paratus

	Description:
	Sets a variable on a player, and re-sets it if they log back in!
*/

params [
	["_uid","",[""]],
	["_variable","",[""]],
	["_value",-1,[false,0,"",objNull,[]]]
];

if (_uid isEqualTo "" || _variable isEqualTo "") exitWith {};

private _index = life_var_persist findIf {(_x select 0) isEqualTo _uid};

if (_index isEqualTo -1) then {
  life_var_persist pushBack [_uid, [[_variable, _value]]];
} else {
  private _newVariable = (life_var_persist select _index) select 1;
  private _idx = _newVariable findIf {(_x select 0) == _variable};
  if (_idx isEqualTo -1) then {
    _newVariable pushBack [_variable, _value];
  } else {
    _newVariable set [_index, [_variable, _value]];
  };
  life_var_persist set [_index, [_uid, _newVariable]];
};

private _unit = allPlayers param [allPlayers findIf {(getPlayerUID _x isEqualTo _uid)}, objNull];

if !(isNull _unit) then {
  _unit setVariable [_variable, _value, true];
};
