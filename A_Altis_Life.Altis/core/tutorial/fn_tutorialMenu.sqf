//	File: fn_tutorialMenu.sqf
//	Author: ObiWoki
//  Desc: Shows all tutorials in the phone

// function: _populateList
// Desc: Populates the list with tutorials based on the chosen filter
private _populateList = {
	params [
	  ["_controlData", [], [[]]]
	];

	if (_controlData isEqualTo []) exitWith {};

	_controlData params ["_control", "_selectedIndex"];

	private _display = findDisplay 3200;
	if (isNull _display) exitWith {};

	private _list = _display displayCtrl 3201;
	// private _infoText = _display displayCtrl 3202;
	private _tutorialName = _display displayCtrl 3203;
	private _acceptButton = _display displayCtrl 3204;
	private _filter = _display displayCtrl 3205;
	private _filterType = _control lbData _selectedIndex;

	lbClear _list;

	// filtration of the list
	private _isLegalTutorialFilter = (_filterType isEqualTo "Legal tutorials");
	private _isIllegalTutorialFilter = (_filterType isEqualTo "Illegal tutorials");

	// Filter based on array
	private _tutorialCfg = ["getTutorialArray"] call life_fnc_tutorialCfg;
	private _tutorialCfg = switch (true) do {
		case (_isLegalTutorialFilter): {_tutorialCfg select {(_x param [1, -1]) == true}};
		case (_isIllegalTutorialFilter):  {_tutorialCfg select {(_x param [1, -1]) == false}};
		default {[]};
	};


	// Populate quest menu
	private _activeIndex = 0;
	{
		_x params ["_id", "_legal", "_name", "", "_waypoints"];

		private _index = _list lbAdd format ["%1", _name];
		_list lbSetValue [_index, _id];

		if (_id == life_activeTutorial) then {
			_activeIndex = _index;
		};
	} forEach _tutorialCfg;

	// Auto select
	switch (true) do {
		case (life_activeTutorial != -1): {_list lbSetCurSel _activeIndex};
		default {_list lbSetCurSel 0};
	};
};


// main
// desc: builds the quest menu
disableSerialization;

// Create display
createDialog "life_tutorial_menu";
waitUntil {!isNull (findDisplay 3200)};
private _display = findDisplay 3200;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

// retrieve controls
private _list = _display displayCtrl 3201;
// private _infoText = _display displayCtrl 3202;
private _tutorialName = _display displayCtrl 3203;
private _acceptButton = _display displayCtrl 3204;
private _filter = _display displayCtrl 3205;

// Event handler
_list ctrlAddEventHandler ["LBSelChanged", "_this spawn life_fnc_tutorialSel"];
_filter ctrlAddEventHandler ["LBSelChanged", format ["[_this] call %1;", _populateList]];

// Initial button logic for quests
if (life_activeTutorial == -1) then {
	_acceptButton ctrlSetText "Start tutorial";
	_acceptButton ctrlAddEventHandler ["ButtonClick", "[lbValue [3201, lbCurSel 3201]] spawn life_fnc_tutorialStart; (_this select 0) ctrlEnable false"];
} else {
	_acceptButton ctrlSetText "Cancel active tutorial";
};
_acceptButton ctrlEnable false;

// Reset controls
lbClear _list;

// Append tutorial filter when player is in tutorial
private _filtersToShow = ["Legal tutorials", "Illegal tutorials"];

// Setup of filters
{
	private _title = _x;
	private _index = _filter lbAdd _title;
	_filter lbSetData [_index, _x];
} forEach _filtersToShow;

// Set first filter active
_filter lbSetCurSel 0;
