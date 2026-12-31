// File: fn_groupBrowser.sqf
// Author: Tonic
// Description: Fills out the group 'browser' menu with groups.

disableSerialization;

waitUntil {!isNull (findDisplay 2520)};
private _dialog = findDisplay 2520;
private _list = _dialog displayCtrl 2521;

private _sortedPlayers = randomized_life_group_list;
_sortedPlayers sort true;

{
	_x params ["_name", "_group", "_locked", "_ownerPID", "_password"];
	if !(isNull _group) then {
		private _extra = if (_locked) then {"[PASS]"} else {"[UNLOCKED]"};

		private _index = _list lbAdd format ["%1 [Members: %2] - %3", _name, count (units _group), _extra];
		_list lbSetData [_index, _name];
	};
} forEach (_sortedPlayers);

if (lbSize _list isEqualTo 0) then {
	_list lbAdd "No groups are available. Create one instead!";
	(_dialog displayCtrl 2522) ctrlEnable false;
};
