// File: fn_domGroupMenu.sqf
// Author: Mr. Slick
// Description: Shows all groups on domination

params ["_showCops","_target", "_caller", "_actionID"];

if (!alive player) exitWith {};

while { dialog } do { closeDialog 0 };

disableSerialization;
["life_dominationGroups"] call life_fnc_createDialog;

// Init
private _asy_display = findDisplay 385000;
private _mainTree = _asy_display displayCtrl 385001;

private _apdMembers = (allPlayers select {side _x isEqualTo west}) apply {name _x};
private _medicMembers = (allPlayers select {side _x isEqualTo independent}) apply {name _x};

private _gangGroups = ((allPlayers select {side _x isEqualTo civilian} apply {group _x}) select {((_x param [0, grpNull]) getVariable ["gang_name", "No Group"]) isNotEqualTo "No Group"});
private _gangGroups = _gangGroups arrayIntersect _gangGroups;
private _nonGangGroups = randomized_life_group_list apply {_x select 1};

if (_showCops) then {
	private _copParentText = if (ASY_Server isEqualTo 2) then {"SRT"} else {"APD"};
	private _copParent = _mainTree tvAdd [[], format ["%1 (%2)", _copParentText, count _apdMembers]];
};
private _civParent = _mainTree tvAdd [[], "Civilian"];
private _medicParent = _mainTree tvAdd [[], format ["%1 (%2)", "AFD", count _medicMembers]];

if (_showCops) then {
	if (_apdMembers isNotEqualTo []) then {
		{
			_mainTree tvAdd [[_copParent], _x];
		} forEach _apdMembers;
	};
};
if (_medicMembers isNotEqualTo []) then {
	{
		_mainTree tvAdd [[_medicParent], _x];
	} forEach _medicMembers;
};

if (_gangGroups isNotEqualTo []) then {
	{
		private _gangGroup = _x param [0, grpNull];
		private _gangName = _gangGroup getVariable ["gang_name", "No Group"];
		private _gangID = _gangGroup getVariable ["gang_name", -1];
		private _grpTag = _gangGroup getVariable ["ga_grpTag", ""];
		private _grpUnits = units _gangGroup;

		_gangName = _gangName select [0, 13];

		private _xCivParent = _mainTree tvAdd [[_civParent], format ["%1 %2 (%3)", _gangName, _grpTag, count _grpUnits]];

		{
			_mainTree tvAdd [[_civParent, _xCivParent], name _x];
		} forEach _grpUnits;

	} forEach ([(_gangGroups apply {[_x, count (units _x)]}), [], {_x select 1}, "DESCEND"] call life_fnc_sortArray);
};

if (randomized_life_group_list isNotEqualTo []) then {
	{
		(_x param [0, []]) params ["_groupName", "_group", "_boolean", "_ownerUID", "_password"];
		private _grpTag = _group getVariable ["ga_grpTag", "Grp"];
		private _grpUnits = units _group;
		private _xCivParent = _mainTree tvAdd [[_civParent], format ["%1 %2 (%3)", _groupName, _grpTag, count _grpUnits]];

		{
			_mainTree tvAdd [[_civParent, _xCivParent], name _x];
		} forEach _grpUnits;

	} forEach ([(randomized_life_group_list apply {[_x, count (units (_x select 1))]}), [], {_x select 1}, "DESCEND"] call life_fnc_sortArray);
};

tvExpandAll _mainTree;
