#include "..\macro.h"
// File: fn_initCop.sqf
// Author: Tonic
// Description: Cop Initialization file.

waitUntil {!(isNull (findDisplay 46))};

// Whitelist check
if ((call(life_copLevel) isEqualTo 0) && (call(life_adminLevel) isEqualTo 0)) exitWith {
	["NotWhitelisted",false,true] call BIS_fnc_endMission;
	[["-NOTWHITELISTED-", player, (profileName), format ["Had his mission ended prematurely because he is not a cop nor an admin, coplevel: %1, adminlevel: %2, PID: %3", call(life_copLevel), call(life_adminLevel), _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	uiSleep 15;
};

if (((str player) in ["cop_warrant_1","cop_warrant_2","cop_warrant_3","cop_medic_1","cop_medic_2","cop_medic_3","cop_detective_1","cop_detective_2","cop_detective_3"]) && !((call life_copLevel) >= 3)) exitWith {
	["NotWhitelisted",false,false] call BIS_fnc_endMission;
	[["-NOTWHITELISTED-", player, (profileName), format ["Had his mission ended prematurely because he is trying to log into a slot which he is not whitelisted for on cop, coplevel: %1, adminlevel: %2, PID: %3", call(life_copLevel), call(life_adminLevel), _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	uiSleep 15;
};

if (((str player) in ["cop_17"]) && (call(life_copLevel) <= 3)) exitWith {
	["SGTSlot",false,false] call BIS_fnc_endMission;
	[["-NOTWHITELISTED-", player, (profileName), format ["Had his mission ended prematurely because he is trying to log into a slot which he is not whitelisted for on cop, coplevel: %1, adminlevel: %2, PID: %3", call(life_copLevel), call(life_adminLevel), _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	uiSleep 15;
};

if (((str player) in ["cop_capt"]) && (call(life_copLevel) <= 5)) exitWith {
	["SGTSlot",false,false] call BIS_fnc_endMission;
	[["-NOTWHITELISTED-", player, (profileName), format ["Had his mission ended prematurely because he is trying to log into a slot which he is not whitelisted for on cop, coplevel: %1, adminlevel: %2, PID: %3", call(life_copLevel), call(life_adminLevel), _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	uiSleep 15;
};

private _inSheriffSlot = (str player) in ["cop_sheriff_1","cop_sheriff_2","cop_sheriff_3","cop_sheriff_4","cop_sheriff_5","cop_sheriff_6"];

// Below 20 players, only 3 of the 6 Sheriff slots are usable; all 6 open up once pop clears 20.
if (_inSheriffSlot && ((count allPlayers) < 20) && (({_x getVariable ["ga_isSheriff", false]} count allPlayers) >= 3)) exitWith {
	["TooManySheriffs",false,false] call BIS_fnc_endMission;
	[["-NOTWHITELISTED-", player, (profileName), format ["Had his mission ended prematurely because he is trying to log into a Sheriff slot while the server is under 20 population and 3 Sheriffs are already online, coplevel: %1, adminlevel: %2, PID: %3", call(life_copLevel), call(life_adminLevel), _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	uiSleep 15;
};

//if (((str player) in ["cop_14","cop_15"]) && !(call(life_copLevel) isEqualTo 1)) exitWith {
// ["RASlot",false,false] call BIS_fnc_endMission;
// uiSleep 15;
//};

// Global mobilization DLC check
if (isClass (configFile >> "CfgVehicles" >> "gm_ge_army_iltis_cargo")) exitWith {
	["BadDLC",false,false] call BIS_fnc_endMission;
	uiSleep 15;
};

// Sheriffs excluded, same as life_fnc_policeRequired and fn_settingsMenu's cop count.
private _copCount = {(side _x isEqualTo west) && !(_x getVariable ["ga_isSheriff", false])} count allPlayers;
private _civCount = {side _x in [civilian, independent]} count allPlayers;
private _minCiv = 25;
private _minCop = 1;

//So cops can log in right after restart
if (_civCount < _minCiv) then {
	_civCount = _minCiv;
};

// Divide by 0 is bad for ratios
if (_copCount < _minCop) then {
	_copCount = _minCop;
};

if (!(call life_fnc_isDominationActive) && (_civCount / _copCount) < 3.5 && !((str player) in ["cop_17", "cop_capt"])) exitWith {
	["TooManyCops",false,false] call BIS_fnc_endMission;
	uiSleep 15;
};

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if ((ASY_Server isEqualTo 2) && (_copCount > 10)) exitWith {
	["SRTmoreThan10On",false,true] call BIS_fnc_endMission;
	uiSleep 15;
};

if ((ASY_Server isEqualTo 2) && (call life_copLevel <= 1)) exitWith {
	["SRTnotSufficientRank",false,true] call BIS_fnc_endMission;
	uiSleep 15;
};

if ((ASY_Server isEqualTo 2) && !(SRV_dominationSrtActive)) exitWith {
	["SRTnotAllowed",false,true] call BIS_fnc_endMission;
	uiSleep 15;
};

["waitForPlay"] call life_fnc_welcomeUI;

player setVariable ["ga_copLevel", call life_copLevel, true];
player setVariable ["ga_copRetiredLevel", call life_copRetiredLevel, true];
player setVariable ["ga_nonlethal", true, true];

life_coprole = switch (true) do {
	case (ASY_Server isEqualTo 2): {""};
	case (call life_copLevel >= 6 || call life_adminLevel >= 3): {"all"};
	case ((str player) in ["cop_warrant_1","cop_warrant_2","cop_warrant_3"]): {"warrant"};
	case ((str player) in ["cop_medic_1","cop_medic_2","cop_medic_3"]): {"medic"};
	case ((str player) in ["cop_detective_1","cop_detective_2","cop_detective_3"]): {"detective"};
	case (_inSheriffSlot): {"sheriff"};
	default {""};
};

// Detective perks follow the slot and nothing else. Neither rank nor admin level inherits them,
// so an admin who wants undercover gear takes an undercover slot like everyone else.
life_isDetective = if (ASY_Server isEqualTo 2) then {false} else {(str player) in ["cop_detective_1","cop_detective_2","cop_detective_3"]};

player setVariable ["ga_copRole", life_coprole, true];

// Sheriff status follows the slot, not the role. A LT or admin in a sheriff slot matches the "all"
// case above and never reaches the sheriff case, so the cop counts need a flag of their own.
player setVariable ["ga_isSheriff", _inSheriffSlot, true];

if !(call life_fnc_isDominationActive) then {
	if (life_isDetective) then {
		player setVariable ["ga_showrank", false, true];
	} else {
		player setVariable ["ga_showrank", true, true];
	};
};

[] call life_fnc_spawnMenu;
waitUntil {!isNull (findDisplay 38500)}; // Wait for the spawn selection to be open.
waitUntil {isNull (findDisplay 38500)}; // Wait for the spawn selection to be done.

life_maxWeight = 90;
life_maxTalents = 20;

if ((call life_copLevel) > 2) then {life_maxTalents = life_maxTalents + (2 * ((call life_copLevel) - 2));};
[] spawn life_fnc_trackMarkers;

[uniform player, "setUniform", ""] call life_fnc_clothingTextures;

/*[] spawn{
	uiSleep 5;
	[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Important Notice<br/><br/></t></t></t>The server is currently running as Asylum Server #%1. This server will load different housing data depending on the weekday to mimic either Asylum Server 1 or 2.<br/><br/>The next restart will load housing data for Asylum Server #%2.<br/><br/>The schedule is as follows:<br/>Sunday - Server 2<br/>Monday - Server 1<br/>Tuesday - Server 2<br/>Wednesday - Server 2<br/>Thursday - Server 1<br/>Friday - Server 1<br/>Saturday - Server 1<br/><br/>For current server time and date visit the following link: https://time.is/UTC<br/><br/>More information regarding this can be found on the website: https://my.asylum-redux.com.",ASY_Server,nextServerProfile], "servernotice"] spawn life_fnc_handleMessage;
};*/

life_track_radius = switch (true) do {
	case (8 in life_cop_talents): {200};
	case (7 in life_cop_talents): {300};
	case (6 in life_cop_talents): {400};
	case (5 in life_cop_talents): {500};
	case (4 in life_cop_talents): {800};
	case (3 in life_cop_talents): {900};
	case (2 in life_cop_talents): {1000};
	default {1400};
};

// --- RA/SGT restricted slots
//if !((str player) in ["cop_12","cop_13","cop_14","cop_15"]) exitWith {};
//private _action = [
// "The cop slot you are in is reserved for either ride-along usage only or for SGT+ to conduct administrative matters of the APD. <br/><br/>If you are a SGT+ this slot is NOT meant for gameplay (General policing/House Raids/Rebel Raids/Fed Events/etc). It's intended use is for conducting ride-alongs or other duties that you are required to perform. Your time in this slot is monitored and logged. Misuse of the slot is subject to Owner Level Administrative Action. By agreeing to slot usage you are agreeing with these terms. <br/><br/>If you have questions regarding acceptable use of this slot please contact an Owner or Community Manager.",
// "Slot Usage Confirmation",
// "Accept",
// "Decline"
//] call BIS_fnc_guiMessage;

//if !(_action) exitWith {
// ["NotWhitelisted",false,false] call BIS_fnc_endMission;
// uiSleep 15;
//};

private _copAll = count (allPlayers select { (_x getVariable ["ga_copRole", ""] isEqualTo "all") });
private _copDetective = count (allPlayers select { (_x getVariable ["ga_copRole", ""] isEqualTo "detective") });
private _copMedic = count (allPlayers select { (_x getVariable ["ga_copRole", ""] isEqualTo "medic") });
private _copWarrant = count (allPlayers select { (_x getVariable ["ga_copRole", ""] isEqualTo "warrant") });
player setVariable ["ga_eventSpawn", false, false];

if (life_coprole in ["all", "warrant", "detective", "medic"]) then {
	if (_copAll > 0 || _copDetective > 0 || _copMedic > 0 || _copWarrant > 0) then {
		[["-JESSELOG-", player, profileName, format ["logged on with %1 cops online. %2 detectives, %3 cop medics, %4 warrant officers and %5 cop role all online.", _copCount, _copDetective, _copMedic, _copWarrant, _copAll]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
};
