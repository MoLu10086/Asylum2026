//	File: fn_questAccept.sqf
//	Author: Mr. Slick & ObiWoki

if !(params [ ["_questID", -1, [0]] ]) exitWith {};

// Confirmation setup
private _selectedQuest = (["getQuestRowByID", _questID] call life_fnc_questsCfg);
private _questName = _selectedQuest param [8, "Error: No quest found"];

private _action = [
	format ["Do you want to activate quest: %1?", _questName],
	"Quest System",
	"Confirm",
	"Cancel"
] call BIS_fnc_guiMessage;
if !(_action) exitWith {};

closeDialog 0;

// Populate quest items and set quest active
life_questItems = [];
life_activeQuest = 0;
life_questProgress = [];

life_activeQuest = _questID;

life_questItems = ["getQuestRequirementItemsByID", _questID] call life_fnc_questsCfg;
[1] call life_fnc_questSync;

// retrieve text
private _selectedQuest = (["getQuestRowByID", _questID] call life_fnc_questsCfg);
private _questName = _selectedQuest param [8, "No Quest Name"];
private _details = _selectedQuest param [9, "No Quest Details"];
private _reward = _selectedQuest param [10, "No Quest Details"];


private _priorityType = if (life_tutorialActive) then {"shortwarning"} else {"event"};
[format ["<t align='center' size='1.5' color='#c154c1'>Quest Accepted</t><br/><br/>You've accepted the %1 quest. The quest will autocomplete when all requirements have been met.<br/><br/>%2<br/><br/>Completion of this quest will reward you with: %3", _questName, _details, _reward], _priorityType] spawn life_fnc_handleMessage;

playSound "questStart";

if (_questID == 250) then {
	if (SRV_civilianRestartQuests isEqualTo (SRV_civilianRestartQuests select {_X in life_completedQuests})) then {
		["action", "completeallcivilianrestartquests", 1] spawn life_fnc_handleQuest;
	};
};


//
// Tutorial stuff
// will be build from the ground up later
//


// if ((life_tutorialActive) && (life_forumsConnected) && (_questID isEqualTo 813)) then {
// 	[] spawn{
// 		uiSleep 5;
// 		["tutorial", "signupforums", 1] call life_fnc_handleQuest;
// 	};
// };



// private _createWaypoint = {
// 	params ["_posATL", "_questID"];
// 	private _color = [(profileNamespace getVariable ['IGUI_TACTPING_RGB_R', 0.6]), (profileNamespace getVariable ['IGUI_TACTPING_RGB_G', 0.6]), (profileNamespace getVariable ['IGUI_TACTPING_RGB_B', 0.6]), 1];
// 	private _handlerID = addMissionEventHandler ["Draw3D", format ["drawIcon3D ['a3\ui_f\data\IGUI\Cfg\TacticalPing\TacticalPingDefault_ca.paa', %1, %2, 1.5, 1.5, 0, '', 1, 0.05, 'TahomaB', 'center', true];", _color, _posATL]];


// 	life_tutorialTask = player createSimpleTask ["Tutorial Task"];
// 	player setCurrentTask life_tutorialTask;
// 	life_tutorialTaskPos = _posATL;
// 	life_tutorialTask setSimpleTaskDestination _posATL;
// 	life_tutorialTask setSimpleTaskDescription ["", ((["getQuestRowByID", _questID] call life_fnc_questsCfg) select 3), ""];
// 	life_tutorialTaskWaypoint = (findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw","
// 		(_this select 0) drawLine [
// 			getPos player,
// 			life_tutorialTaskPos,
// 			[0,0,1,1]
// 		];
// 	"];

//     [_questID, _posATL] spawn {
// 		params ["_questID", "_posATL"];
// 		for "_i" from 1 to 3 do {
// 			if !(life_activeQuest isEqualTo _questID) exitWith {};
// 			((nearestObjects [_posATL, [], 8]) select 0) say3D ["bombarm", 5000];
// 			uiSleep 12;
// 		};
// 	};

// 	waitUntil {uiSleep 1; !(life_activeQuest isEqualTo _questID)};
// 	removeMissionEventHandler ["Draw3D", _handlerID];
// 	(findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", life_tutorialTaskWaypoint];
// 	player removeSimpleTask life_tutorialTask
// };

// if (_questID < 800) exitWith {};
// switch (true) do {
// 	case (_questID in [800, 801, 808]): {
// 		waitUntil {!(life_vehicles isEqualTo [])};
// 		private _nearestCar = life_vehicles param [life_vehicles findIf {_x isKindOf "Car"}, objNull];
// 		if (isNull _nearestCar) then {
// 			private _nearestCar = [["car1_1_2", "car1_2_1_1", "car1_1", "car1_2", "car1_2_1_1_1"], player] call BIS_fnc_nearestPosition;
// 			[(getMarkerPos _nearestCar), _questID] spawn _createWaypoint;
// 		} else {
// 			[(getPosATL _nearestCar), _questID] spawn _createWaypoint;
// 		};
// 	};
// 	case (_questID isEqualTo 803): {
// 		private _nearestPeachField = [["peaches_2","peaches_3","peaches_4"], player] call BIS_fnc_nearestPosition;
// 		[(getMarkerPos _nearestPeachField), _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 804): {
// 		private _nearestShop = [["car1_1_2", "car1_2_1_1", "car1_1", "car1_2", "car1_2_1_1_1"], player] call BIS_fnc_nearestPosition;
// 		[(getMarkerPos _nearestShop), _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 805): {
// 		private _nearestMedical = [[[3771.55,12990.8,0], [14547.6,16677.5,0], [13711.6,18606.4,0], [25427.2,21249.1,0], [16661.8,12333.9,0]], player] call BIS_fnc_nearestPosition;
// 		[_nearestMedical, _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 806): {
// 		[[3637.26,13100.9,0], _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 807): {
// 		private _nearestStore = [[[14075.1,18560.8,0.458361], [3410.8,13199.9,0.505494], [16918,12680,0.331163]], player] call BIS_fnc_nearestPosition;
// 		[_nearestStore, _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 809): {
// 		private _nearestStore = [[[3629.62,13075.9,0], [10681.2,12216.7,0], [14028.8,18707.5,0], [16811.4,12572.4,0], [25664.4,21298.4,0]], player] call BIS_fnc_nearestPosition;
// 		[_nearestStore, _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 811): {
// 		private _nearestGas = [[[15316.8,17591.8,0], [9031.87,15714.3,0], [8491.75,18273.4,0], [3643.46,13175.6,0], [3751.83,13460.9,0], [19959.9,11432.3,0], [17431,13941,0], [20768,16666.1,0], [23361.7,19808.7,0]], player] call BIS_fnc_nearestPosition;
// 		[_nearestGas, _questID] spawn _createWaypoint;
// 	};
// 	case (_questID isEqualTo 812): {
// 		private _nearestCourthouse = [["courthouse_1", "courthouse_2", "courthouse_3", "courthouse_4", "courthouse_5"], player] call BIS_fnc_nearestPosition;
// 		[(getMarkerPos _nearestCourthouse), _questID] spawn _createWaypoint;
// 	};
// };
