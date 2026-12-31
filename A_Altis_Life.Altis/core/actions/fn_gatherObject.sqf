// File: fn_gatherObject.sqf
// Author: Paratus
// Description: Get berries off that bush!

params [
  ["_item","",[""]],
  ["_max",0,[0]],
  ["_string","",[""]]
];

private _sickleBonusChancePercentage = 20; // 20% chance to get an extra item

private _bush = cursorObject;

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 2) exitWith {["This action is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;};
if ((str(_bush) find _string) isEqualTo -1) exitWith {};
if (_item isEqualTo "") exitWith {};
if (isNull _bush) exitWith {};
if (player distance (getMarkerPos "corrections") < 200) exitWith {["The roots of this plant are too sturdy for you to harvest from it.", "basic"] spawn life_fnc_handleMessage;};

private _count = ceil (random _max);

// Handle chance to get an extra item
if (life_inv_sickle >= 1) then {
  if (_item isEqualTo "barley" || _item isEqualTo "corn" || _item isEqualTo "rye") then {
    _rnd = random 100;
    if (_rnd < _sickleBonusChancePercentage) then {
      _count = _count + 1;
    };
  };
};

private _ownedTurfs = [] call life_fnc_getOwnedTurfs;

if ("syrta" in _ownedTurfs && (_item isEqualTo "barley" || _item isEqualTo "berry" || _item isEqualTo "corn")) then {
  private _random = random 100;

  if (_random > 70) then {
    _count = _count + 1;
  };
};

if ("rodo" in _ownedTurfs && (_item isEqualTo "ephedra" || _item isEqualTo "cocaine" || _item isEqualTo "heroin")) then {
  private _random = random 100;

  if (_random > 70) then {
    _count = _count + 1;
  };
};

if !(isNull objectParent player) exitWith {["You cannot gather from within your vehicle.", "basic"] spawn life_fnc_handleMessage;};
if !([true,_item,_count] call life_fnc_handleInv) exitWith {["You don't have room for that.", "basic"] spawn life_fnc_handleMessage;};

_bush setDamage 1;

private _name = ["getName", _item] call life_fnc_virtItemCfg;

player switchMove "AinvPercMstpSnonWnonDnon_Putdown_AmovPercMstpSnonWnonDnon";
titleText[format["You gathered %1 %2.",_count,_name],"PLAIN DOWN"];

if (_item isEqualTo "berry") then {["berries", _count] call life_fnc_statArrUpdate;};
if (_item isEqualTo "barley") then {
  ["barley", _count] call life_fnc_statArrUpdate;

  // HandleQuestActions (Search me to find all handlers)
	["collect", "barley", _count] call life_fnc_handleQuest;
};
if (_item isEqualTo "corn") then {["corn", _count] call life_fnc_statArrUpdate;};