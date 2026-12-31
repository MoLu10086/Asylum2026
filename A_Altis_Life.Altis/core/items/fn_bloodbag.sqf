// File: fn_bloodbag.sqf
// Author: Paratus
// Description: Puts blood in people.

params [
    "",
    "",
    "",
    ["_target", objNull, [objNull]]
];

private _unit = cursorTarget;

if (_target isEqualTo player) then {_unit = player};
if (damage player < 0.25 && ((player getVariable ["ga_can_revive", -1000]) > time)) exitWith {[format ["Because you have been revived recently, you cannot bloodbag for another %1 seconds", (player getVariable ["ga_can_revive", time]) - time], "basic"] spawn life_fnc_handleMessage;};
if (isNull _unit || !(_unit isKindOf "CAManBase") || !(isPlayer _unit) || !(alive _unit)) exitWith {["Not a valid target for blood bag.", "basic"] spawn life_fnc_handleMessage};
if (player distance _unit > 6 || life_action_in_use) exitWith {};
if ((vehicle player) isKindOf "Air" && {(driver (vehicle player)) isEqualTo player}) exitWith {["You cannot use a bloodbag in the pilot seat of an aircraft"] spawn life_fnc_handleMessage};
if ((vehicle player) isKindOf "Air" && {[player] call life_fnc_isUnitCopilot}) exitWith {["You cannot use a bloodbag in the co-pilot seat of an aircraft"] spawn life_fnc_handleMessage};

life_action_in_use = true;

private _success = false;
private _text = format ["Giving transfusion to %1", name _unit];

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _startPos = getPos player;
private _damage = damage player;
private _inVehicle = !(isNull objectParent player);

player forceWalk true;

private _animation = switch (true) do {
    case (_inVehicle): {""};
    case ((_unit isEqualTo player) && playerSide isEqualTo civilian && (stance player isEqualTo "PRONE") && (468 in life_completedLifetimeQuests)): {"AinvPpneMstpSnonWnonDnon_G01"};
    case (!(_unit isEqualTo player) && playerSide isEqualTo civilian && (stance player isEqualTo "PRONE") && (469 in life_completedLifetimeQuests)): {"AinvPpneMstpSnonWnonDnon_G01"};
    case ((_unit isEqualTo player) && playerSide isEqualTo independent && (stance player isEqualTo "PRONE") && (802 in life_completedLifetimeQuests)): {"AinvPpneMstpSnonWnonDnon_G01"};
    case (!(_unit isEqualTo player) && playerSide isEqualTo independent && (stance player isEqualTo "PRONE") && (803 in life_completedLifetimeQuests)): {"AinvPpneMstpSnonWnonDnon_G01"};
    case (!(_unit isEqualTo player) && playerSide isEqualTo west && (stance player isEqualTo "PRONE")): {"AinvPpneMstpSnonWnonDnon_G01"};
    default {"AinvPknlMstpSnonWnonDnon_medic_1"};
};

if (_animation isEqualTo "AinvPpneMstpSnonWnonDnon_G01") then {
    player playMoveNow "AinvPpneMstpSlayWnonDnon_medic";
} else {
    [_animation, 1.5] spawn life_fnc_handleAnim;
};

private _getBloodbagSleep = {
    params ["_unit"];

    private _delay = 0.2;

    private _multiplier = switch (true) do {
        case ((call life_medicLevel) >= 4): {0.25};
        case ((call life_medicLevel) >= 3): {0.5};
        case ((call life_medicLevel) >= 2): {0.8};
        case (life_coprole in ["all", "medic"] && {17 in life_cop_talents}): {0.5};
        case (life_coprole in ["all", "medic"] && {16 in life_cop_talents}): {0.75};
        case (life_coprole in ["all", "medic"] && {15 in life_cop_talents}): {0.85};
        case (life_coprole in ["all", "detective"] && {31 in life_cop_talents && !(_unit isEqualTo player)}): {0.75};
        default {1};
    };

    // Quest Stuff
    if (468 in life_completedLifetimeQuests && playerSide isEqualTo civilian) then {_multiplier = _multiplier - 0.15;};
    if (802 in life_completedLifetimeQuests && playerSide isEqualTo independent) then {_multiplier = _multiplier - 0.10;};

    private _infamyModifier = switch (true) do {
        case (!license_civ_rebel): {0};
        case (24 in life_infamy_talents): {0.14}; // Swift Medkit III
        case (23 in life_infamy_talents): {0.1}; // Swift Medkit II
        case (22 in life_infamy_talents): {0.06}; // Swift Medkit I
        default {0};
    };

    _multiplier = _multiplier - _infamyModifier;

    _delay * _multiplier;
};

life_isHealing = true;
private _delay = [_unit] call _getBloodbagSleep;

for "_i" from 0 to 1 step 0 do {
    uiSleep _delay;
    _cP = _cP + 0.01;
    _progress progressSetPosition _cP;
    _pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
    if (!alive player || !alive _unit) exitWith {};
    if (isWeaponDeployed player) exitWith {};
    if (player getVariable ["ga_downed",false]) exitWith {};
    if (player distance _unit > 7) exitWith {};
    // Backstop for the keyDown interrupt: catches any input method that gets the vehicle moving
    if (_inVehicle && {(driver (objectParent player)) isEqualTo player} && {abs (speed (objectParent player)) > 3}) exitWith {};
    if (_cP >= 1) exitWith { _success = true; };
    if !(life_action_in_use) exitWith {};
    if !(life_isHealing) exitWith {};
};

life_action_in_use = false;
life_isHealing = false;
player forceWalk false;

if (_animation isNotEqualTo "AinvPpneMstpSnonWnonDnon_G01" && !(_inVehicle)) then {
    [] spawn life_fnc_handleAnim;
};

[_control_group] call life_fnc_deleteProgressBar;

player playActionNow "stop";

if !(_success) exitWith {
    ["Transfusion failed.","basic"] spawn life_fnc_handleMessage;

    if (_animation isEqualTo "AinvPpneMstpSnonWnonDnon_G01" && !(_inVehicle)) then {
        player switchMove "stop";
    };
};

private _useBloodBag = switch (true) do {
    case (life_coprole in ["all", "medic"] && 21 in life_cop_talents && (call life_copLevel >= 4)): {false};
    case (life_coprole in ["all", "medic"] && {14 in life_cop_talents}): {(random 10) < 7.5};
    case (life_coprole in ["all", "detective"] && {32 in life_cop_talents}): {(random 10) < 7.5};
    case (call (life_medicLevel) >= 4 && floor (random 3) isEqualTo 0): {false};
    case (36 in life_infamy_talents && license_civ_rebel): {(random 10) < 2.5}; //INFAMY
    default {true};
};

if (_useBloodBag && {!([false, "bloodbag", 1] call life_fnc_handleInv)}) exitWith {
    ["You don't have a bloodbag to give!", "basic"] spawn life_fnc_handleMessage;
};

private _damage = 0;
private _asy_dmg = _unit;
["bloodbag", 1] call life_fnc_statArrUpdate;

if (_unit isEqualTo player) then {
    _asy_dmg setDamage _damage;
    titleText ["You give yourself a blood transfusion.","PLAIN DOWN"];

    // HandleQuestActions (Search me to find all handlers)
    ["action", "bloodbagself", 1] spawn life_fnc_handleQuest;
} else {
    _asy_dmg setDamage _damage;
    titleText [format ["You gave %1 a blood transfusion.", name _unit],"PLAIN DOWN"];
    [[0, format ["%1 has given you a blood transfusion.", profileName]], "life_fnc_broadcast", _unit] spawn life_fnc_MP;

    // HandleQuestActions (Search me to find all handlers)
    ["action", "bloodbagothers", 1] spawn life_fnc_handleQuest;
};

[] call life_fnc_hudUpdate;

if (playerSide isEqualTo independent) then {
    life_side_exp = life_side_exp + 5;
};

if (playerSide isEqualTo west && life_coprole in ["all", "medic", "detective"] && player != _unit) then {[100] spawn life_fnc_earnPrestige};