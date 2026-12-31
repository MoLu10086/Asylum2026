// File: fn_holdObject.sqf
// Author: Paratus
// Description: Places an object in the world.

params [
  ["_item","",[""]]
];

if (_item isEqualTo "") exitWith {};

closeDialog 0;
closeDialog 0;

if !(isNull life_placing) exitWith {["You are already placing another object.", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west && ((player distance (getMarkerPos  "armory_marker")) < 200)) exitWith {["You cannot place checkpoint materials inside of the Evidence Lockup!", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west && ({player distance getMarkerPos format ["police_hq_%1",_x] < 75} count [1,2,3,4,5,6] > 0)) exitWith {["You cannot place checkpoint materials inside of Police HQs!", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west && ({player distance getMarkerPos format ["police_hq_%1",_x] < 125} count [5] > 0)) exitWith {["You cannot place checkpoint materials inside of Police HQs!", "basic"] spawn life_fnc_handleMessage};
if (!(playerSide isEqualTo west || playerSide isEqualTo independent) && (_item isNotEqualTo "ied") && !((call life_adminLevel) >= 3) && player distance arms_flag > 300 && player distance drug_flag > 300 && player distance wongs_flag > 300 && player distance oil_flag > 300) exitWith {["You can only place this object within 300m of a capture area (cartel).", "basic"] spawn life_fnc_handleMessage};

private _index = [_item, life_placeable] call life_fnc_index;
if (_index isEqualTo -1) exitWith {};

private _object = ((life_placeable select _index) select 1) createVehicle [0,0,0];
_object attachTo [player, [0, ((life_placeable select _index) select 4), 0]];
_object setDir ((life_placeable select _index) select 3);
_object setMass 0;
_object addEventHandler ["handleDamage", {
  private _damage = 0.5;
  private _asy_dmg = player;
  _asy_dmg setDamage (damage player + _damage)
}];

life_placing = _object;
