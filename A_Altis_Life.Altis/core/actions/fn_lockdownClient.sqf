params [
	["_hqID",-1,[0]],
	["_type",-1,[0]],
	["_npcObj",objNull,[objNull]]
];

if (_hqID isEqualTo -1 || _type isEqualTo -1 || isNull _npcObj) exitWith {};
if ([] call life_fnc_activeFederalEvent) exitWith {["There is already an active federal event"] spawn life_fnc_handleMessage; true};
if !(call life_copLevel >= 4) exitWith {["You are not authorized to lockdown this HQ", "basic"] spawn life_fnc_handleMessage;};
if ((SRV_lockdown select 4) > serverTime - 1800) exitWith {[format ["SWAT Command is unable to provide assistance at this time. Try again in %1 minute(s).", ceil( (((SRV_lockdown select 4) + 1800) - serverTime) / 60 ) ], "basic"] spawn life_fnc_handleMessage;};

private _civs =count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getPosATL player) <= 350});
if !(_civs >= 5)exitWith {["Who are you defending the HQ from?"] spawn life_fnc_handleMessage;};


private _action = [
	"Are you sure you want to lockdown this police HQ?",
	"APD HQ Lockdown Script",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if (_action) then {
["Locking the HQ gates", "basic"] spawn life_fnc_handleMessage;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Securing HQ Security Systems, please wait...";
_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;
private _startPos = getPos player;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.15;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (player distance _startPos > 10) exitWith {};
	if !(life_action_in_use) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if (_cp >= 1) exitWith { _success = true; };
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {["The lockdown process has failed.", "basic"] spawn life_fnc_handleMessage;};
private _player = player;
[[_hqID, _player], "TON_fnc_lockdownSRV"] spawn life_fnc_MP;
};
