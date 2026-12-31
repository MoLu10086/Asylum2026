// File: fn_loginBonusInit.sqf
// Author: Mr. Slick
// Description: Called on civ init, sees if player should be given an award for logging on

life_loginBonusData params ["_playerUID", "_consecutiveDays", "_needsGift", "_wipeProgress"];

if (_consecutiveDays >= 101) exitWith {};
if !(_needsGift) exitWith {[format ["You have no login bonus loot at the moment! You have been playing every day for the past %1 day(s)", life_loginBonusData param [1, 0]], "basic"] spawn life_fnc_handleMessage;};
if (playerSide isNotEqualTo civilian) exitWith {["You must be on civilian to open a login bonus crate!", "basic"] spawn life_fnc_handleMessage;};
if !(isNull objectParent player) exitWith {["You must be outside a vehicle to check your login bonus!", "basic"] spawn life_fnc_handleMessage;};
if ((life_is_arrested select 0) isEqualTo 1) exitWith {["You cannot redeem your login bonus while you are in prison!", "basic"] spawn life_fnc_handleMessage;};


private _dialogQuestion = [
	"Do you want to open your login bonus crate?",
	"Asylum Login Bonus",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;
if !(_dialogQuestion) exitWith { ["You chose not open your Asylum Login Bonus Crate!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

private _tierTable = ["getCfg"] call life_fnc_loginBonusCfg;
private _rewardIDX = _tierTable findIf { (_x param [0, 0]) isEqualTo _consecutiveDays };
private _getPicture = {
	params ["_isPhysical", "_itemClassname"];
	if (_isPhysical) then {
		([_itemClassname] call life_fnc_fetchCfgDetails) param [2, ""]
	} else {
		["getIcon", _itemClassname] call life_fnc_virtItemCfg
	};
};

if (_rewardIDX isNotEqualTo -1) then {

	(["get3Tiers", _rewardIDX] call life_fnc_loginBonusCfg) params ["_previousTier", "_currentTier", "_nextTier"];
	// params ["_tierIDX", "_lootArray", "_isVirtual", "_isPhysical", "_isVehicle"];
	disableUserInput true;

	switch (_rewardIDX) do {
		case (0): {
			_nextTier = _currentTier;
			_currentTier = _previousTier;
			_previousTier = [];
		};
		case (50): {
			_nextTier = [];
		};
	};

	// Create dialog and show current reward earned
	["loginbonus_menu"] call life_fnc_createDialog;
	disableSerialization;
	waitUntil {!isNull (findDisplay 635000)};

	private _display = findDisplay 635000;
	private _tickBox1 = _display displayCtrl 635001;
	private _tickBox2 = _display displayCtrl 635002;
	private _tickBox3 = _display displayCtrl 635003;
	private _rewardFrame = _display displayCtrl 635005;
	private _closeButton = _display displayCtrl 635004;

	_closeButton ctrlEnable false;

	private _tickBox1Picture = if (_previousTier isNotEqualTo []) then {[!(_previousTier param [2, false]), ((_previousTier param [1, []]) param [0, ""])] call _getPicture} else {"images\asylum_logo.jpg"};
	private _tickBox2Picture = if (_currentTier isNotEqualTo []) then {[!(_currentTier param [2, false]), ((_currentTier param [1, []]) param [0, ""])] call _getPicture} else {"images\asylum_logo.jpg"};
	private _tickBox3Picture = if (_nextTier isNotEqualTo []) then {[!(_nextTier param [2, false]), ((_nextTier param [1, []]) param [0, ""])] call _getPicture} else {"images\asylum_logo.jpg"};

	private _randomPicture = "images\asylum_logo.jpg";

	_tickBox1 ctrlSetFade 0.65; _tickBox1 ctrlCommit 0;
	_tickBox3 ctrlSetFade 0.65; _tickBox3 ctrlCommit 0;
	_rewardFrame ctrlShow false;

	for "_i" from 1 to 12 do {
		playSound "loottick";
		_tickBox1 ctrlSetText format ["%1", _randomPicture];
		_tickBox2 ctrlSetText format ["%1", _randomPicture];
		_tickBox3 ctrlSetText format ["%1", _randomPicture];
		uiSleep 0.25;
		_tickBox1 ctrlSetText "";
		_tickBox2 ctrlSetText "";
		_tickBox3 ctrlSetText "";
		uiSleep 0.25;
	};

	_tickBox1 ctrlSetText "";
	_tickBox2 ctrlSetText "";
	_tickBox3 ctrlSetText "";

	uiSleep 1;

	_rewardFrame ctrlShow true;
	playSound (selectRandom ["lootreward1", "lootreward2", "lootreward3"]);

	_tickBox1 ctrlSetText format ["%1", _tickBox1Picture];
	_tickBox2 ctrlSetText format ["%1", _tickBox2Picture];
	_tickBox3 ctrlSetText format ["%1", _tickBox3Picture];

	disableUserInput false;
	[_rewardIDX] spawn life_fnc_loginBonusGive;
	_closeButton ctrlEnable true;
};
