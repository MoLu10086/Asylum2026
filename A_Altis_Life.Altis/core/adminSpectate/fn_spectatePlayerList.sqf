// File: fn_spectatePlayerList.sqf
// Description: Refreshes/sorts/hides the left-side "click to spectate" player list dialog
// (spectatePlayerList, idd 345100) shown while using Spectate(ESP).

params [["_mode", -1, [0]]];
if (_mode isEqualTo -1) exitWith {};
if ((call life_adminLevel) <= 1) exitWith {};
if (isNil "suspectESP_suspectObj") exitWith {};

disableSerialization;

private _display = findDisplay 345100;
if (isNull _display) exitWith {};

switch (_mode) do {

	// 1: Rebuild rows per current sort mode + reselect/highlight current target
	case 1: {
		private _listBox = _display displayCtrl 159104;
		if (isNull _listBox) exitWith {};

		private _sortMode = if (isNil "suspectESP_listSortMode") then {0} else {suspectESP_listSortMode};

		lbClear _listBox;

		private _addRow = {
			params ["_lb", "_p"];
			(switch (side _p) do {
				case civilian: {[[0.7,0,1,1], (group _p) getVariable ["ga_grpTag", ""]]};
				case west: {[[0,0.5,1,1], _p getVariable ["ga_copLevel", 0]]};
				case independent: {[[0,0.5,0,1], _p getVariable ["ga_medLevel", 0]]};
				default {[[1,1,1,1], ""]};
			}) params ["_color", "_tag"];

			if (side _p isEqualTo west) then {
				_tag = switch (_tag) do {
					case 1: {"[Cadet] "};
					case 2: {"[Constable] "};
					case 3: {"[Corporal] "};
					case 4: {"[Sergeant] "};
					case 5: {"[Lieutenant] "};
					case 6: {"[Captain] "};
					case 7: {"[Chief of Police] "};
					default {""};
				};
			};
			if (side _p isEqualTo independent) then {
				_tag = switch (_tag) do {
					case 1: {"[EMR]"};
					case 2: {"[EMT]"};
					case 3: {"[AEMT]"};
					case 4: {"[Paramedic]"};
					case 5: {"[Asst. Chief]"};
					case 6: {"[Chief]"};
					default {""};
				};
			};

			private _idx = _lb lbAdd format ["%1 %2", name _p, _tag];
			_lb lbSetColor [_idx, _color];
			_lb lbSetData [_idx, str _p];
		};

		private _alivePlayers = allPlayers select {alive _x};

		if (_sortMode isEqualTo 1) then {
			private _cops = _alivePlayers select {side _x isEqualTo west};
			private _civs = _alivePlayers select {side _x isEqualTo civilian};
			private _meds = _alivePlayers select {side _x isEqualTo independent};

			_cops = [_cops, [], {name _x}, "ASCEND"] call life_fnc_sortArray;
			_meds = [_meds, [], {name _x}, "ASCEND"] call life_fnc_sortArray;
			_civs = [_civs, [], {[(group _x) getVariable ["ga_grpTag", ""], name _x]}, "ASCEND"] call life_fnc_sortArray;

			{ [_listBox, _x] call _addRow; } forEach _cops;
			{ [_listBox, _x] call _addRow; } forEach _civs;
			{ [_listBox, _x] call _addRow; } forEach _meds;
		} else {
			{ [_listBox, _x] call _addRow; } forEach _alivePlayers;
			lbSort _listBox;
		};

		if !(isNil "suspectESP_suspectObj") then {
			private _curStr = str suspectESP_suspectObj;
			private _selIdx = -1;
			for "_i" from 0 to ((lbSize _listBox) - 1) do {
				if ((_listBox lbData _i) isEqualTo _curStr) exitWith {_selIdx = _i;};
			};
			if (_selIdx >= 0) then {_listBox lbSetCurSel _selIdx;};
		};
	};

	// 2: Toggle hide/show (buttons + title stay visible; only the listbox hides)
	case 2: {
		private _listBox = _display displayCtrl 159104;
		private _hideBtn = _display displayCtrl 159101;
		if (isNull _listBox) exitWith {};

		suspectESP_listHidden = if (isNil "suspectESP_listHidden") then {true} else {!suspectESP_listHidden};
		_listBox ctrlShow !suspectESP_listHidden;
		_hideBtn ctrlSetText (if (suspectESP_listHidden) then {"Show"} else {"Hide"});
	};

	// 3: Switch to A-Z sort
	case 3: {
		suspectESP_listSortMode = 0;
		[1] call life_fnc_spectatePlayerList;
	};

	// 4: Switch to Grouped sort
	case 4: {
		suspectESP_listSortMode = 1;
		[1] call life_fnc_spectatePlayerList;
	};
};
