//	File: fn_tutorialSel.sqf
//	Author: ObiWoki

params ["_control", "_selectedIndex"];
disableSerialization;

// main
// Desc: handles the button clicking of quests (Starting quests and cancelling them)

// Find display
private _display = findDisplay 3200;
if (isNull _display) exitWith {};

// Controls
// retrieve controls
private _list = _display displayCtrl 3201;
// private _infoText = _display displayCtrl 3202;
private _tutorialName = _display displayCtrl 3203;
private _acceptButton = _display displayCtrl 3204;

// Find index (not same as _selectedIndex)
private _index = _list lbValue _selectedIndex;

// Find quest
private _selectedTutorial = ["getTutorialByID", _index] call life_fnc_tutorialCfg;
if (_selectedTutorial isEqualTo []) exitWith {};

// Retrieve all variables
_selectedTutorial params ["_id", "_legal", "_name", "_finishMessage", "_waypoints"];

// Update text
_tutorialName ctrlSetText _name;

_acceptButton ctrlEnable (life_activeTutorial == -1);

// button logic
switch (true) do {
	case (life_activeTutorial == -1): {
	 _acceptButton ctrlSetText "Accept Tutorial";
	 _acceptButton ctrlEnable true;
	};
	case (life_activeTutorial != -1): {
		private _tutorialName = (["getTutorialByID", life_activeTutorial] call life_fnc_tutorialCfg) param [2, "Error: No tutorial found"];
		_acceptButton ctrlSetText "Cancel active tutorial";
		_acceptButton buttonSetAction format [
			"[] spawn{
				private _action = [
					'Do you want to cancel your active tutorial: %1?',
					'Tutorial System',
					'Confirm',
					'Cancel'
				] call BIS_fnc_guiMessage;
				if !(_action) exitWith {};
				life_activeTutorial = -1;
				['You have canceled your active tutorial.', 'basic'] spawn life_fnc_handleMessage;
				closeDialog 0;
			};
			", _tutorialName
		 ];
	 _acceptButton ctrlEnable true;
	};
};

// Update info text
// private _text = parseText format ["<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>%1</t><br/><t size='0.50  '>&#160;</t><br/><t align='center' size='0.65'>Rewards</t><br/><t align='center' size='0.65'>%2</t>", _requirementText, _awardText];
// _infoText ctrlSetStructuredText _text;
