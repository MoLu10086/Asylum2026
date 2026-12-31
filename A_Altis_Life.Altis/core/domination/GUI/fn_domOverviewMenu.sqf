// File: fn_domOverviewMenu.sqf
// Author: Mr. Slick
// Description: Shows at the end of domination, all types of stuff

disableSerialization;
["dominationScoreBoard"] call life_fnc_createDialog;

private _asy_display = findDisplay 386000;
if (isNull _asy_display) exitWith {};

// Controls
private _mainListGroup = _asy_display displayCtrl 386001;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;

// Create list columns
{_x lnbAddColumn 0.185; _x lnbAddColumn 0.325; _x lnbAddColumn 0.415; _x lnbAddColumn 0.505; _x lnbAddColumn 0.595; _x lnbAddColumn 0.69; _x lnbAddColumn 0.805; _x lnbAddColumn 0.87; } forEach [_mainItemList];

{
	private _headerInfo = [["Player", false], ["Gang", false], ["Kills", true], ["Deaths", true], ["K/D", true], ["Captures", true], ["Headshots", true], ["Rips", true], ["$ Spent", true]];
	private _idx = _forEachIndex;

	// Controls
	private _itemListGroup = _x;
	private _itemList = _x controlsGroupCtrl 1000;

	// Init
	private _itemListWidth = (ctrlPosition _itemList) select 2;
	private _columnPositions = lnbGetColumnsPosition _itemList;

	{

		// Init
		private _currentColumnPosition = _x * _itemListWidth;
		(_headerInfo select _forEachIndex) params [
			["_headerText", ""],
			["_sortByValue", false]
		];

		// Figure column positions
		private _nextColumnPosition = if !(_forEachIndex isEqualTo ((count _columnPositions) - 1)) then {_columnPositions select (_forEachIndex + 1)} else {1};
		_nextColumnPosition = _nextColumnPosition * _itemListWidth;

		// Create and configure control
		private _control = _asy_display ctrlCreate ["Life_RscListNBoxHeaderButton", 1002, _itemListGroup];
		_control ctrlSetPosition [_currentColumnPosition, 0, (_nextColumnPosition - _currentColumnPosition) + 0.0002, 0.05];
		private _arrows = if (_idx in [0, 1, 2]) then {"<img image='icons\arrows.paa'/></t>"} else {""};
		_control ctrlSetStructuredText parseText format["<t size='0.8'>%1</t><t align='right' size='0.6'>%2", _headerText, _arrows];
		_control ctrlCommit 0;

		if (_idx isEqualTo 0) then {
			// Add event handler
			_control ctrlAddEventHandler ["ButtonClick", format ["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 386000) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
			if (_forEachIndex isEqualTo 0) then {[_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort};
		};
	} forEach _columnPositions;
} forEach [_mainListGroup];

// Show needed controls
private _allControls = allControls _asy_display;
{waitUntil {ctrlCommitted _x}; _x ctrlSetFade 0; _x ctrlCommit 0.05;} forEach _allControls;
ctrlSetFocus _mainItemList;

// Reset
_mainItemList ctrlSetFade 1.00;
_mainItemList ctrlCommit 0.00;
lbClear _mainItemList;

{
	_x params [
		["_xPlayerUID", "", [""]],
		["_xPlayerName", "", [""]],
		["_xPlayerGang", "", [""]],
		["_xPlayerGangID", -1, [0]],
		["_xPlayerKills", 1, [0]],
		["_xPlayerDeaths", 1, [0]],
		["_xPlayerCaptures", 0, [0]],
		["_xPlayerHeadshots", 0, [0]],
		["_xPlayerArmorRips", 0, [0]],
		["_xPlayerMoneySpent", 0, [0]]
	];

	_xPlayerKills = selectMax [_xPlayerKills, 1];
	_xPlayerDeaths = selectMax [_xPlayerDeaths, 1];

	// Trim for menu
	_xPlayerGang = _xPlayerGang select [0, 11];
	_xPlayerName = _xPlayerName select [0, 24];

	private _killDeathRatio = (_xPlayerKills / _xPlayerDeaths) toFixed 2;
    private _rowIndex = _mainItemList lnbAddRow [_xPlayerName, _xPlayerGang, str _xPlayerKills, str _xPlayerDeaths, _killDeathRatio, str _xPlayerCaptures, str _xPlayerHeadshots, str _xPlayerArmorRips, format ["$%1", [_xPlayerMoneySpent] call life_fnc_numberText]];

	_mainItemList lnbSetData [[_rowIndex, 0], _xPlayerName];
	_mainItemList lnbSetData [[_rowIndex, 1], _xPlayerGang];

	_mainItemList lnbSetValue [[_rowIndex, 2], _xPlayerKills];
	_mainItemList lnbSetData [[_rowIndex, 2], _xPlayerKills];

	_mainItemList lnbSetValue [[_rowIndex, 3], _xPlayerDeaths];
	_mainItemList lnbSetData [[_rowIndex, 3], _xPlayerDeaths];

	_mainItemList lnbSetValue [[_rowIndex, 4], _xPlayerDeaths];
	_mainItemList lnbSetData [[_rowIndex, 4], _xPlayerDeaths];

	_mainItemList lnbSetValue [[_rowIndex, 5], _killDeathRatio];
	_mainItemList lnbSetData [[_rowIndex, 5], _killDeathRatio];

	_mainItemList lnbSetValue [[_rowIndex, 6], _xPlayerCaptures];
	_mainItemList lnbSetData [[_rowIndex, 6], _xPlayerCaptures];

	_mainItemList lnbSetValue [[_rowIndex, 7], _xPlayerHeadshots];
	_mainItemList lnbSetData [[_rowIndex, 7], _xPlayerHeadshots];

	_mainItemList lnbSetValue [[_rowIndex, 8], _xPlayerArmorRips];
	_mainItemList lnbSetData [[_rowIndex, 8], _xPlayerArmorRips];

	_mainItemList lnbSetValue [[_rowIndex, 9], _xPlayerMoneySpent];
	_mainItemList lnbSetData [[_rowIndex, 9], _xPlayerMoneySpent];
} forEach SRV_dominationStats;

(findDisplay 386000) displaySetEventHandler ["keyDown", "_this call life_fnc_displayHandler"];

waitUntil {isNull (findDisplay 386000)};
