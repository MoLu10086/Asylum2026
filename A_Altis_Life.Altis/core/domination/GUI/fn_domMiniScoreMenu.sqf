// File: fn_domMiniScoreMenu.sqf
// Author: Mr. Slick
// Description: Shows all gangs on domination and their points

disableSerialization;
["life_dominationMiniScoreboard"] call life_fnc_createDialog;

// Init
private _asy_display = findDisplay 387000;
private _mainListGroup = _asy_display displayCtrl 387001;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;

private _alphaText = _asy_display displayCtrl 387002;
private _alphaProgress = _asy_display displayCtrl 387004;
private _alphaProgressText = _asy_display displayCtrl 387003;
private _bravoText = _asy_display displayCtrl 387005;
private _bravoProgress = _asy_display displayCtrl 387007;
private _bravoProgressText = _asy_display displayCtrl 387006;
private _charlieText = _asy_display displayCtrl 387008;
private _charlieProgress = _asy_display displayCtrl 387010;
private _charlieProgressText = _asy_display displayCtrl 387009;
private _deltaText = _asy_display displayCtrl 387011;
private _deltaProgress = _asy_display displayCtrl 387013;
private _deltaProgressText = _asy_display displayCtrl 387012;

{_x lnbAddColumn 0.6; _x lnbAddColumn 0.80;} forEach [_mainItemList];

{
	private _headerInfo = [["Gang", false], ["Points", true], ["Flags", true]];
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
			_control ctrlAddEventHandler ["ButtonClick", format ["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 387000) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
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
    _x params ["_xGangID", "_xGangName", "_xGangPoints"];

    if !(_xGangName in ["PrizePool", "Empty Spot"]) then {

        private _ownedFlags = count (domination_flags select {((_x getVariable ["ga_domEvent_data", [-1]]) param [0, -1]) isEqualTo _xGangID});
        private _rowIndex = _mainItemList lnbAddRow [_xGangName, str _xGangPoints, str _ownedFlags];

		_xGangName = _xGangName select [0, 18];

        _mainItemList lnbSetData [[_rowIndex, 0], _xGangName];
        _mainItemList lnbSetData [[_rowIndex, 1], str _xGangPoints];
        _mainItemList lnbSetData [[_rowIndex, 2], str _ownedFlags];

        _mainItemList lnbSetValue [[_rowIndex, 1], _xGangPoints];
        _mainItemList lnbSetValue [[_rowIndex, 2], _ownedFlags];
    };
} forEach (SRV_dominationEvent select 2);

{
	domination_flags params ["_domination_flag_1", "_domination_flag_2", "_domination_flag_3", "_domination_flag_4"];
	private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _x, "Capture Point"];
	private _maxTicks = if (_x inArea "domination_hotzone") then {600} else {300};
	private _currentTicks = (_x getVariable ["ga_domination_ticksLeft", 300]);
	private _progressBarPercent = (_currentTicks / _maxTicks);

	switch (_x) do {
		case (_domination_flag_1): {
			_alphaText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
			_alphaProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
			_alphaProgress progressSetPosition _progressBarPercent;
		};
		case (_domination_flag_2): {
			_bravoText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
			_bravoProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
			_bravoProgress progressSetPosition _progressBarPercent;
		};
		case (_domination_flag_3): {
			_charlieText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
			_charlieProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
			_charlieProgress progressSetPosition _progressBarPercent;
		};
		case (_domination_flag_4): {
			_deltaText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
			_deltaProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
			_deltaProgress progressSetPosition _progressBarPercent;
		};
	};
} forEach (SRV_dominationEvent select 1);

private _dominationData = +SRV_dominationData;

// Update progress bars
while {!isNull (findDisplay 387000)} do {

	private _alphaText = _asy_display displayCtrl 387002;
	private _alphaProgress = _asy_display displayCtrl 387004;
	private _alphaProgressText = _asy_display displayCtrl 387003;
	private _bravoText = _asy_display displayCtrl 387005;
	private _bravoProgress = _asy_display displayCtrl 387007;
	private _bravoProgressText = _asy_display displayCtrl 387006;
	private _charlieText = _asy_display displayCtrl 387008;
	private _charlieProgress = _asy_display displayCtrl 387010;
	private _charlieProgressText = _asy_display displayCtrl 387009;
	private _deltaText = _asy_display displayCtrl 387011;
	private _deltaProgress = _asy_display displayCtrl 387013;
	private _deltaProgressText = _asy_display displayCtrl 387012;

	if (_dominationData isNotEqualTo SRV_dominationData) then {
		_dominationData = +SRV_dominationData;

		private _asy_display = findDisplay 387000;
		private _mainListGroup = _asy_display displayCtrl 387001;
		private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
		lnbClear _mainItemList;
		{
		    _x params ["_xGangID", "_xGangName", "_xGangPoints"];

		    if !(_xGangName in ["PrizePool", "Empty Spot"]) then {

		        private _ownedFlags = count (domination_flags select {((_x getVariable ["ga_domEvent_data", [-1]]) param [0, -1]) isEqualTo _xGangID});
		        private _rowIndex = _mainItemList lnbAddRow [_xGangName, str _xGangPoints, str _ownedFlags];

				_xGangName = _xGangName select [0, 18];

		        _mainItemList lnbSetData [[_rowIndex, 0], _xGangName];
		        _mainItemList lnbSetData [[_rowIndex, 1], str _xGangPoints];
		        _mainItemList lnbSetData [[_rowIndex, 2], str _ownedFlags];

		        _mainItemList lnbSetValue [[_rowIndex, 1], _xGangPoints];
		        _mainItemList lnbSetValue [[_rowIndex, 2], _ownedFlags];
		    };
		} forEach (SRV_dominationEvent select 2);
	};

	{
		domination_flags params ["_domination_flag_1", "_domination_flag_2", "_domination_flag_3", "_domination_flag_4"];
		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _x, "Capture Point"];
		private _maxTicks = if (_x inArea "domination_hotzone") then {600} else {300};
		private _currentTicks = (_x getVariable ["ga_domination_ticksLeft", 300]);
		private _progressBarPercent = (_currentTicks / _maxTicks);

		switch (_x) do {
			case (_domination_flag_1): {
				_alphaText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
				_alphaProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
				_alphaProgress progressSetPosition _progressBarPercent;
			};
			case (_domination_flag_2): {
				_bravoText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
				_bravoProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
				_bravoProgress progressSetPosition _progressBarPercent;
			};
			case (_domination_flag_3): {
				_charlieText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
				_charlieProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
				_charlieProgress progressSetPosition _progressBarPercent;
			};
			case (_domination_flag_4): {
				_deltaText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1</t>", _defaultFlagName]);
				_deltaProgressText ctrlSetStructuredText parseText (format ["<t size='0.675' align='center' valign='middle' color='#ffffff'>%1/%2</t>", _currentTicks, _maxTicks]);
				_deltaProgress progressSetPosition _progressBarPercent;
			};
		};
	} forEach (SRV_dominationEvent select 1);

};
