// File: fn_gatherWater

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 2) exitWith {["This action is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;};
if !(surfaceIsWater position player) exitWith {};
if (life_action_in_use) exitWith {};
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if (life_action_gathering) exitWith {};

life_action_gathering = true;
life_action_in_use = true;
private _startPos = getPos player;
private _exit = false;
titleText["Collecting...","PLAIN DOWN"];

for "_i" from 0 to 1 step 0 do {
  uiSleep 5;
	if (_exit || (player distance2D _startPos) > 2 || !(isNull objectParent player)) exitWith {};
	if !(life_action_in_use) exitWith {};
  if !(surfaceIsWater position player) exitWith {};
	if ([true, "saltwater", 2] call life_fnc_handleInv) then {
		titleText["Collected 2 Salt Water.","PLAIN DOWN"];
		life_side_exp = life_side_exp + 1;
	} else {
		_exit = true;
	};
};

if (_exit) then {
	titleText["Collecting done. You can't hold more Salt Water.","PLAIN DOWN", 0.3];
} else {
	titleText["Collecting cancelled.","PLAIN DOWN"];
};

life_action_gathering = false;
life_action_in_use = false;
