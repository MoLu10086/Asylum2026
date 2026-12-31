// File: fn_evidenceVaultOpen.sqf
// Author: Henry
// Description: Client handling of the evidence vault opening

params ["_target", "_caller", "_actionId", "_arguments"];

if !(playerside isEqualTo civilian) exitWith { ["You must be a civilian!", "basic"] spawn life_fnc_handleMessage; };
if ((SRV_evidence_status select 1) || !(SRV_evidence_status select 0)) exitWith { ["You must hack the electric fence first.", "basic"] spawn life_fnc_handleMessage; };
if (life_evidence_dome getVariable ["ga_vaultBreached", false]) exitWith { ["The vault is already breached.", "basic"] spawn life_fnc_handleMessage; };

if (life_inv_demoCharge <= 0) exitWith {["You need a demo charge to breach.", "basic"] spawn life_fnc_handleMessage;};

life_evidence_dome = nearestObject [getMarkerPos "armory_vault", "Land_Dome_Big_F"];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
life_action_in_use = true;

// Init [out of 100]
private _increment = 1;
private _totalTime = 30;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _text = "Breaching Evidence Lockup";

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate action
private _duration = 20;
private _animation = "AinvPknlMstpSnonWnonDnon_medic_1";
[_animation, _duration] spawn life_fnc_handleAnim;

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

	// Loop delay
	uiSleep _loopDelay;

	// Error checks
	if (isNull _progressBar) exitWith {["You have failed to breach the vault.", "basic"] spawn life_fnc_handleMessage; false};

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	if ((speed player) >= 2) exitWith {["You have failed to breach the vault.", "basic"] spawn life_fnc_handleMessage; false};
	if !(isNull objectParent player) exitWith {["You have failed to breach the vault.", "basic"] spawn life_fnc_handleMessage; false};
	if (!life_action_in_use || !alive player) exitWith {["You have failed to breach the vault.", "basic"] spawn life_fnc_handleMessage; false};

	false;
};

// Update
life_action_in_use = false;
[] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Check to toggle
if (_isSuccess) then {
	life_evidence_dome setVariable ["ga_vaultBreached", true, true];

	["Stand back! The breach charge is set!", "basic"] spawn life_fnc_handleMessage;
	playSound "bombarm";
	[false, "demoCharge", 1] call life_fnc_handleInv;

	uiSleep 5;

	private _asy_dmg = "ModuleExplosive_DemoCharge_F" createVehicle (getMarkerPos "armory_vault");
	uiSleep 0.5;
	_asy_dmg setDamage 1;

	life_evidence_dome setVariable ["bis_disabled_Door_3", 0, true]; //open this door
	life_evidence_dome animate ["door_3_rot", 1];

	private _groupMems = (units group _caller) apply {[getPlayerUID _x, name _x]};

	[[0,1,2],"The evidence lockup vault has been breached!"] remoteExec ["life_fnc_broadcast",west];

	[[_groupMems], "TON_fnc_evidenceTruck", 2, false, false] spawn life_fnc_MP;
};
