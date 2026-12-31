// File: fn_adminSetPos.sqf

params [
  ["_self",true,[true]]
];

if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};

private _asy_pos = parseSimpleArray (ctrlText 12929);

if (_self) then {
  player setPosATL _asy_pos;
} else {
  if ((lbCurSel 12901) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
  private _unit = lbData [12901, lbCurSel 12901];
  _unit = missionNamespace getVariable _unit;
  _unit setPosATL _asy_pos;
};
