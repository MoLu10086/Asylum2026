// File: fn_placeObject.sqf
// Author: Paratus
// Description: Places an object in the world.

if (isNull life_placing) exitWith {};

private _index = [typeOf life_placing, life_placeable] call life_fnc_index;
if (_index isEqualTo -1) exitWith {};

private _item = (life_placeable select _index) select 0;

if (playerSide isEqualTo west && ((player distance (getMarkerPos  "armory_marker")) < 200)) exitWith {["You cannot place checkpoint materials inside of the Evidence Lockup!", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west && ({player distance getMarkerPos format ["police_hq_%1",_x] < 75} count [1,2,3,4,5,6,7] > 0)) exitWith {["You cannot place checkpoint materials inside of Police HQs!", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west && ({player distance getMarkerPos format ["police_hq_%1",_x] < 125} count [5] > 0)) exitWith {["You cannot place checkpoint materials inside of Police HQs!", "basic"] spawn life_fnc_handleMessage};
if ((playerSide isEqualTo civilian) && (_item isNotEqualTo "ied") && !((call life_adminLevel) >= 3)&& (({player distance _x < 350} count [arms_flag, drug_flag, wongs_flag, oil_flag]) isEqualTo 0)) exitWith {["You can only place this object within 350m of a capture area (cartel).", "basic"] spawn life_fnc_handleMessage};

if !([false, _item, 1] call life_fnc_handleInv) exitWith {
    deleteVehicle life_placing;
    life_placing = objNull;
};

detach life_placing;
life_placing setPos [(getPos life_placing select 0), (getPos life_placing select 1), 0];
life_placing setVariable ["ga_owner", player, true];
life_placing setVariable ["ga_ownerID", getPlayerUID player, true];
life_placing setVariable ["ga_placedItem", true, true];
life_placing removeEventHandler ["HandleDamage", 0]; // Apparently; this keeps damage to the object from killing the person who placed it? ~Gnash
life_placing setVariable ["notBuyable",true,true];

if !((life_placeable select _index) select 5) then {
    life_placing allowDamage false;
};

if (_item isEqualTo "ied") then {["enableBomb",life_placing] spawn life_fnc_boomBox;};

life_placing = objNull;

