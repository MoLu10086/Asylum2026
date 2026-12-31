//	File: fn_questMenu.sqf
//	Author: Jesse "tkcjesse" & Mr. Slick & ObiWoki

// function: _bookmarkQuest
// Desc: Double clicking a quest will remember the quest for next time you open the menu
private _bookmarkQuest = {
	params [["_control", controlNull], ["_selectedIndex", -1]];
	if (_selectedIndex isEqualTo -1) exitWith {};
	if (isNull _control) exitWith {};

	private _display = findDisplay 8100;
	if (isNull _display) exitWith {};

	// Controls
	private _list = _display displayCtrl 8101;
	private _infoText = _display displayCtrl 8102;
	private _questName = _display displayCtrl 8103;
	private _acceptButton = _display displayCtrl 8104;
	private _filter = _display displayCtrl 8105;
	private _filterType = _filter lbData (lbCurSel _filter);

	// Get filter
	private _isLifetimeFilter = (_filterType isEqualTo "Lifetime Quests");
	
	// Reset bookmarked quests
	private _bookMarkedQuest = if (_isLifetimeFilter) then {profileNamespace getVariable ["ga_questDoubleClickedIndexSeas", -1]} else {profileNamespace getVariable ["ga_questDoubleClickedIndex", -1]};

	// safety checks
	if ((lbCurSel _list) isEqualTo -1) exitWith {};
	if (call life_fnc_isDominationActive) exitWith {};

	// Find index (not same as _selectedIndex)
	private _index = _list lbValue _selectedIndex;

	if (_isLifetimeFilter) then {
		if (_selectedIndex isEqualTo _bookMarkedQuest) then {
			profileNamespace setVariable ["ga_questDoubleClickedIndexSeas", -1];
		} else {
			profileNamespace setVariable ["ga_questDoubleClickedIndexSeas", _selectedIndex]
		};
	} else {
		if (_selectedIndex isEqualTo _bookMarkedQuest) then {
			profileNamespace setVariable ["ga_questDoubleClickedIndex", -1];
		} else {
			profileNamespace setVariable ["ga_questDoubleClickedIndex", _selectedIndex]
		};
	};
};

// function: _populateList
// Desc: Populates the list with quests based on the chosen filter
private _populateList = {
	params [
	  ["_controlData", [], [[]]]
	];

	if (_selectedType isEqualTo "" || _controlData isEqualTo []) exitWith {};

	_controlData params ["_control", "_selectedIndex"];

	private _display = findDisplay 8100;
	if (isNull _display) exitWith {};

	private _list = _display displayCtrl 8101;
	private _infoText = _display displayCtrl 8102;
	private _questName = _display displayCtrl 8103;
	private _acceptButton = _display displayCtrl 8104;
	private _filter = _display displayCtrl 8105;
	private _filterType = _control lbData _selectedIndex;

	lbClear _list;

	private _isDomination = call life_fnc_isDominationActive;

	// filtration of the list
	private _isRestartFilter = (_filterType isEqualTo "Restart Cycle Quests");
	private _isLifetimeFilter = (_filterType isEqualTo "Lifetime Quests");
	private _isTutorialFilter = (_filterType isEqualTo "Tutorial Quests");

	// Filter based on array
	private _questCfg = ["getQuestArray"] call life_fnc_questsCfg;
	private _questCfg = switch (true) do {
		case (_isTutorialFilter): {_questCfg select {(_x param [2, -1] == 0)}};
		case (_isRestartFilter):  {_questCfg select {(_x param [2, -1] == 1)}};
		case (_isLifetimeFilter): {_questCfg select {(_x param [2, -1] == 2)}};
		default {[]};
	};

	// populate only 8 restart quests for civs
	if (_isRestartFilter) then {
		if (playerSide == civilian) then {
			_questCfg = _questCfg select {(_x param [0, -1] in SRV_civilianRestartQuests) || _x param [0, -1] == 250};
		};
	};

	// Filter domination
	private _questCfg = switch (true) do {
		case (_isDomination): {_questCfg select {(_x param [4, -1])}};
		default {_questCfg select {!(_x param [4, -1])}};
	};

	// Populate quest menu
	private _activeIndex = 0;
	{
		_x params ["_id", "_faction", "_questType", "_multiStage", "_domination", "", "", "", "_nameText", "_requirementText", "_awardText"];
		// hide everything above 1000 from players because hidden quests are fun
		if (_id < 1000) then {
			private _color = switch (true) do {
				case (_id in life_completedLifetimeQuests): {[0, 1, 0, 1]};
				case (_id in life_completedQuests): {[0, 1, 0, 1]};
				case (_id isEqualTo life_activeQuest): {[1,0,0,1]};
				case (_questType == 2): {[0, 0.71, 0.84, 1]};
				default {[]};
			};

			if (playerSide isEqualTo _faction) then {
				private _index = _list lbAdd format ["%1", _nameText];
				_list lbSetValue [_index, _id];
				if (_color isNotEqualTo []) then {
					_list lbSetColor [_index, _color];
					_list lbSetSelectColor [_index, _color];
				};
				if (_id isEqualTo life_activeQuest) then {
					_activeIndex = _index;
				};
			};
		};
	} forEach _questCfg;

	// Check for bookmarked
	private _bookMarkedQuest = if (_isLifetimeFilter) then {profileNamespace getVariable ["ga_questDoubleClickedIndexSeas", -1]} else {profileNamespace getVariable ["ga_questDoubleClickedIndex", -1]};
	private _bookMarkedQuest = if (call life_fnc_isDominationActive) then {-1} else {_bookMarkedQuest};

	// Auto select
	if (_isLifetimeFilter) then {
		if (_bookMarkedQuest isNotEqualTo -1) then {
			_list lbSetCurSel _bookMarkedQuest;
		} else {
			_list lbSetCurSel 0;
		};
	} else {
		switch (true) do {
			case (_bookMarkedQuest isNotEqualTo -1): {_list lbSetCurSel _bookMarkedQuest};
			case (!(life_tutorialActive) && (life_activeQuest isEqualTo 0)): {_list lbSetCurSel 0};
			case ((life_tutorialActive) && (life_activeQuest isNotEqualTo 0)): {_list lbSetCurSel _activeIndex};
			case (life_activeQuest isNotEqualTo 0): {_list lbSetCurSel _activeIndex};
			case (life_tutorialActive): {_list lbSetCurSel (lbSize _list)};
			default {_list lbSetCurSel 0};
		};
	};
};


// main
// desc: builds the quest menu
disableSerialization;

// Create display
createDialog "life_quest_menu";
waitUntil {!isNull (findDisplay 8100)};
private _display = findDisplay 8100;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

// retrieve controls
private _list = _display displayCtrl 8101;
private _infoText = _display displayCtrl 8102;
private _questName = _display displayCtrl 8103;
private _acceptButton = _display displayCtrl 8104;
private _filter = _display displayCtrl 8105;
private _questCfg = ["getQuestArray"] call life_fnc_questsCfg;

// Event handler
_list ctrlAddEventHandler ["LBSelChanged", "_this spawn life_fnc_questSel"];
_list ctrlAddEventHandler ["LBDblClick", format ["_this call %1", _bookmarkQuest]];
_filter ctrlAddEventHandler ["LBSelChanged", format ["[_this] call %1;", _populateList]];

// Initial button logic for quests
if (life_activeQuest isEqualTo 0) then {
	_acceptButton ctrlSetText "Accept Quest";
	_acceptButton ctrlAddEventHandler ["ButtonClick", "[lbValue [8101, lbCurSel 8101]] spawn life_fnc_questAccept; (_this select 0) ctrlEnable false"];
} else {
	_acceptButton ctrlSetText "Cancel Active Quest";
};
_acceptButton ctrlEnable false;

// Reset controls
lbClear _list;

// Append tutorial filter when player is in tutorial
private _filtersToShow = ["Restart Cycle Quests", "Lifetime Quests"];
if (false) then {_filtersToShow pushBack "Tutorial Quests"};

// Setup of filters
{
	private _title = _x;
	private _index = _filter lbAdd _title;
	_filter lbSetData [_index, _x];
} forEach _filtersToShow;

// Set first filter active
_filter lbSetCurSel 0;
