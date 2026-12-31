// File: fn_medKit.sqf
// Author: Mr. Slick
// Description: Alternative to vanilla BIS fnc of healing a player via FAK

params [
  "",
  "",
  "",
  ["_target", objNull, [objNull]]
];

private _unit = cursorTarget;

if (_target isEqualTo player) then {
  _unit = player;
};

if (isNull _unit || !(_unit isKindOf "CAManBase") || !(isPlayer _unit) || !(alive _unit)) exitWith {["Not a valid target for first aid kit.", "basic"] spawn life_fnc_handleMessage};
if (player distance _unit > 6 || life_action_in_use) exitWith {};
if ("medic" in (toLower (animationState player))) exitWith {["You are currently already using a first aid kit!", "basic"] spawn life_fnc_handleMessage;};
if (toLower (animationState player) in ["amovpercmstpsnonwnondnon_amovpknlmstpsnonwnondnon", "amovpercmstpsraswpstdnon_amovpknlmstpsraswpstdnon", "amovpercmstpsraswrfldnon_amovpknlmstpsraswrfldnon", "amovpknlmstpsraswlnrdnon_amovpknlmstpsnonwnondnon"]) exitWith {};
if ((vehicle player) isKindOf "Air" && {(driver (vehicle player)) isEqualTo player}) exitWith {["You cannot use a first aid kit in the pilot seat of an aircraft"] spawn life_fnc_handleMessage};
if ((vehicle player) isKindOf "Air" && {[player] call life_fnc_isUnitCopilot}) exitWith {["You cannot use a first aid kit in the co-pilot seat of an aircraft"] spawn life_fnc_handleMessage};

life_action_in_use = true;

private _success = false;
private _text = format ["First Aiding %1", name _unit];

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
  case ((_unit isEqualTo player) && (stance player isEqualTo "PRONE")): {"AinvPpneMstpSlayWnonDnon_medic"};
  case (_unit isEqualTo player): {"Medic"};
  default {"MedicOther"};
};

if (_animation isEqualTo "AinvPpneMstpSlayWnonDnon_medic") then {player playMoveNow _animation} else {player playActionNow _animation;};

private _disallowedAnimationStates = ["aovrpercmstpsraswrfldf", "AovrPercMrunSrasWrflDf", "aovrpercmstpsraswpstdf"] apply {toLower _x};

private _getMedkitSleep = {
  private _delay = 0.073;

  private _infamyModifier = switch (true) do {
    case (!license_civ_rebel): {0};
    case (24 in life_infamy_talents): {0.14}; // Swift Medkit III
    case (23 in life_infamy_talents): {0.1}; // Swift Medkit II
    case (22 in life_infamy_talents): {0.06}; // Swift Medkit I
    default {0};
  };

  private _infamyReduction = _delay * _infamyModifier;
  _delay = _delay - _infamyReduction;

  _delay;
};

life_isHealing = true;
private _delay = call _getMedkitSleep;

for "_i" from 0 to 1 step 0 do {
    uiSleep _delay;
    _cP = _cP + 0.01;
    _progress progressSetPosition _cP;
    _pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
    if (!alive player || !alive _unit) exitWith {};
    //if !(isNull objectParent player) exitWith {player action ["Eject", vehicle player]};
    if (isWeaponDeployed player) exitWith {};
    if (player getVariable ["ga_downed",false]) exitWith {};
    if (player distance _unit > 7) exitWith {};
    // Backstop for the keyDown interrupt: catches any input method that gets the vehicle moving
    if (_inVehicle && {(driver (objectParent player)) isEqualTo player} && {abs (speed (objectParent player)) > 3}) exitWith {};
    if ((toLower (animationState player)) in _disallowedAnimationStates) exitWith {};
    if (_cP >= 1) exitWith { _success = true; };
    if !(life_action_in_use) exitWith {};
    if !(life_isHealing) exitWith {};
};

player forceWalk false;
life_action_in_use = false;
life_isHealing = false;

[_control_group] call life_fnc_deleteProgressBar;

if !(_inVehicle) then {
    player playActionNow "stop";
};

if !(_success) exitWith {
    if !(_inVehicle) then {
      player switchMove "stop";
    };

    ["First aid failed","basic"] spawn life_fnc_handleMessage;
};

private _useFirstAidKit = switch (true) do {
  case (life_coprole in ["all", "medic"] && 21 in life_cop_talents && (call life_copLevel >= 4)): {false};
  case (life_coprole in ["all", "medic"] && {14 in life_cop_talents}): {(random 10) < 7.5};
  case (life_coprole in ["all", "detective"] && {32 in life_cop_talents}): {(random 10) < 7.5};
  case (call (life_medicLevel) >= 4 && floor (random 3) isEqualTo 0): {false};
  case (452 in life_completedLifetimeQuests && playerSide isEqualTo civilian): {(random 10) < 2.5};
  case (35 in life_infamy_talents && license_civ_rebel): {(random 10) < 2.5}; //INFAMY
  default {true};
};

if (_useFirstAidKit && {!([false, "firstAidKit", 1] call life_fnc_handleInv)}) exitWith {
  ["You don't have a first aid kit to give!", "basic"] spawn life_fnc_handleMessage;
};

private _damage = if ((damage _unit) >= 0.25) then {0.25} else {damage _unit};
private _asy_dmg = _unit;

if (_unit isEqualTo player) then {
	_asy_dmg setDamage _damage;
	titleText ["You gave yourself a first aid heal","PLAIN DOWN"];
} else {
	_asy_dmg setDamage _damage;
	titleText [format ["You gave %1 a first aid heal.", name _unit],"PLAIN DOWN"];
    [[2, format ["%1 has given you a first aid heal.", profileName]], "life_fnc_broadcast", _unit] spawn life_fnc_MP;
};

[] call life_fnc_hudUpdate;


// HandleQuestActions (Search me to find all handlers)
["use", "fak", 1] spawn life_fnc_handleQuest;

if (playerSide isEqualTo independent) then {
  life_side_exp = life_side_exp + 5;
};

if (playerSide isEqualTo west && life_coprole in ["all", "medic", "detective"] && player != _unit) then {[20] spawn life_fnc_earnPrestige};
