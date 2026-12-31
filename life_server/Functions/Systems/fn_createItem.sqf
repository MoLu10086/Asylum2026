// File: fn_createItem.sqf
// Author: Kurt
// Description: Drops an item on the ground.

params [
  ["_items", [], [[]]],
  ["_pos", [], [[]]],
  ["_class", "", [""]]
];

private _fnc_adjustArray = {
    params ["_item", "_count", "_array"];
    if (_item isNotEqualTo "") then {
        private _index = _array findIf {_item isEqualTo (_x param [0, ""])};
        if (_index isEqualTo -1) then {
            _array pushBack [_item, _count];
        } else {
            _array set [_index, [_item, ((_array param [_index, []]) param [1, 0]) + _count]];
        };
    };
    _array;
};

// detect a nearby container - if so then add to it, otherwise make a new one
private _checkPos = if (surfaceIsWater _pos) then {_pos} else {ASLToATL _pos};
private _nearbyCases = {!((_x getVariable ["ga_droppedItems", []]) isEqualTo []) && (isNull (_x getVariable ["ga_inUse", objNull]))} count (nearestObjects [_checkPos, [], 4]);
private _isDomination = false;
if ((_pos inPolygon (SRV_dominationEvent select 4)) && (SRV_dominationEvent select 0)) then {_isDomination = true;};

if (_nearbyCases isNotEqualTo 0) then {
	private _object = objNull;
	private _idx = (nearestObjects [_checkPos, [], 4]) findIf {!((_x getVariable ["ga_droppedItems", []]) isEqualTo []) && (isNull (_x getVariable ["ga_inUse", objNull]))};
	if !(_idx isEqualTo -1) then {_object = (nearestObjects [_checkPos, [], 4] select _idx);};

	private _currentItems = _object getVariable ["ga_droppedItems", []];

    if (_isDomination) then {
        {
    		_currentItems pushBack [_x select 0, _x select 1];
    	} forEach _items;
    } else {
        {
    		_currentItems = [_x select 0, _x select 1, _currentItems] call _fnc_adjustArray;
    	} forEach _items;
    };

	_object setVariable ["ga_droppedItems", _currentItems, true];

    if (_isDomination) then {
        _object setVariable ["ga_dom_objectCleanTime", serverTime + 60, 2];
    } else {
        [_object, 900] spawn TON_fnc_setCleanTime;
    };
} else {
    if (_isDomination) then {
        private _object = _class createVehicle _pos;
    	waitUntil {uiSleep 0.1; !isNil "_object" && !isNull _object};
        _object allowDamage false;
        _object enableSimulationGlobal true;
        _object setVariable ["ga_droppedItems", _items, true];
        _object setVariable ["ga_dom_objectCleanTime", serverTime + 60, 2];
    } else {
        private _object = createSimpleObject [_class, _pos];
    	waitUntil {(!isNil "_object") && (!isNull _object)};
    	_object setVariable ["ga_droppedItems", _items, true];
        [_object, 900] spawn TON_fnc_setCleanTime;
    };
};
