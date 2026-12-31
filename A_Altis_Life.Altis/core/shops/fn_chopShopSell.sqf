// File: fn_chopShopSell.sqf
// Author: Tonic & ObiWoki
// Description: Sells the selected vehicle off.

disableSerialization;
if ((lbCurSel 39402) isEqualTo -1) exitWith { ["You didn't select a vehicle to chop.","basic"] spawn life_fnc_handleMessage; };

private _vehicle = lbData [39402, lbCurSel 39402];
_vehicle = objectFromNetId _vehicle; // this seems overrated

// sanity checks
if (isNull _vehicle) exitWith {["Null vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (player distance (_vehicle) > 25) exitWith {["The vehicle is too far away.", "basic"] spawn life_fnc_handleMessage;};
if !(_vehicle getVariable ["ga_canChop", true]) exitWith {["You cannot chop this vehicle as it's not registered with the DMV!", "basic"] spawn life_fnc_handleMessage;};
if !(_vehicle getVariable ["ga_side", ""] in ["civ","cop"]) exitWith { ["This vehicle cannot be chopped.","basic"] spawn life_fnc_handleMessage; };
if (_vehicle getVariable ["ga_gettingClaimed", false]) exitWith { ["You can't chop this vehicle while it's being claimed.","basic"] spawn life_fnc_handleMessage; };
if (_vehicle getVariable ["ga_gettingChopped", false]) exitWith { ["This vehicle is already being chopped.","basic"] spawn life_fnc_handleMessage; };
if (typeOf _vehicle isEqualTo "I_Plane_Fighter_04_F") exitWith {["This air vehicle cannot be claimed.", "basic"] spawn life_fnc_handleMessage;};
if (_vehicle getVariable ["ga_supplyDrop", false]) exitWith {["This single use vehicle cannot be claimed nor chopped.", "basic"] spawn life_fnc_handleMessage;};


// set chopping
_vehicle setVariable ["ga_gettingChopped", true, true];
closeDialog 0;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Chopping vehicle...";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

// set user busy
life_action_in_use = true;

// some variables preamtive of going into chopping
private _success = false;
private _startPos = getPosASL player;

for "_i" from 0 to 1 step 0 do {
	// 30 seconds to chop a vehicle seems alright?
	uiSleep 0.3;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];

	// Sanity checks
  	if !(alive player) exitWith {};
	if !(alive _vehicle) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if (player distance2D _startPos > 2) exitWith {};
	if (player distance2D _vehicle > 22) exitWith {};
	if (player getVariable ["ga_downed",false]) exitWith {};
	if (player getVariable ["ga_surrendered",false]) exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith { _success = true; };
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// set user not busy
life_action_in_use = false;

// set vehicle no longer being chopped and check for succes
_vehicle setVariable ["ga_gettingChopped", false, true];
if !(_success) exitWith { ["The chopping process was interrupted.", "basic"] spawn life_fnc_handleMessage; };

private _price = ([_vehicle] call life_fnc_chopShopCalcPrice) param [0, -1];
if (_price <= 0) exitWith {["Failed to get the value of this vehicle!", "basic"] spawn life_fnc_handleMessage;};

private _ownedTurfs = [] call life_fnc_getOwnedTurfs;
if ("zaros" in _ownedTurfs) then {
	private _zarosBonus = _price * 0.15;
	_price = _price + _zarosBonus;
};

// Update cash and serverside solve chopshop
private _price2 = life_cash + _price;

private _objects = attachedObjects _vehicle;

// check if vehicle has objects or not

{
	// delete those objects
	deleteVehicle _x;
} forEach _objects;


[[player,_vehicle,_price,_price2],"TON_fnc_srvChopShopSell",false,false] spawn life_fnc_MP;


// set tracer
[[getPlayerUID player, "ga_choptrace", time],"TON_fnc_varPersist", 2] spawn life_fnc_MP;
life_lastPersistVar = ["ga_choptrace", (time + 30)];

[] spawn{
	private _time = time;
	waitUntil {uiSleep 1; (life_cash isEqualTo 0) || ((time - _time) > 200)};
	if (life_cash isEqualTo 0) then {[[getPlayerUID player, "ga_choptrace", -1000],"TON_fnc_varPersist", 2] spawn life_fnc_MP;};
};

// update stats
["vehchop", 1] call life_fnc_statArrUpdate;

// inform player of chop succes
["The chop shop has consumed the vehicle!", "basic"] spawn life_fnc_handleMessage;

// 6% of the money received for chopping the vehicle (which is 60% of the vehicle's buy price)
[_price * 0.006] call life_fnc_addInfamy;

// HandleQuestActions (Search me to find all handlers)
if (_vehicle getVariable ["ga_side", ""] == "cop") then {
	if ( typeOf _vehicle isEqualTo "C_Hatchback_01_sport_F") then {
		["chop", "cophatchback", 1] call life_fnc_handleQuest;
	};
	if (typeOf _vehicle isEqualTo "B_Heli_Light_01_F") then {
		["chop", "cophummingbird", 1] call life_fnc_handleQuest;
	};
	if (typeOf _vehicle isEqualTo "O_MRAP_02_F") then {
		["chop", "copifrit", 1] call life_fnc_handleQuest;
	};
};

if (_vehicle getVariable ["ga_side", ""] == "civ") then {
	if (typeOf _vehicle isEqualTo "O_Heli_Light_02_unarmed_F") then {
		["chop", "civorca", 1] call life_fnc_handleQuest;
	};
	if (typeOf _vehicle isEqualTo "O_MRAP_02_F") then {
		["chop", "civifrit", 1] call life_fnc_handleQuest;
};
if (typeOf _vehicle isEqualTo "O_Heli_Light_02_unarmed_F") then {
		["chop", "orcalifetime", 1] call life_fnc_handleQuest;
	};
};