// File: fn_turnedIn.sqf
// Author: Paratus
// Description: Wanted player has turned themselves in!

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
    ["_jail", false,[false]]
];

if !(isNull life_escort) then {[] call life_fnc_stopEscorting;};

private _bountyAmount = life_wantedAmount;
if (_bountyAmount <= 0) exitWith {};
if (player getVariable ["ga_restrained", false]) exitWith {["Turning yourself in is not available while restrained!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["Turning yourself in is not available while your hands are up!", "basic"] spawn life_fnc_handleMessage;};
if (_jail && (_bountyAmount > 100000)) exitWith {["You cannot turn yourself in to jail at this time. Pay your warrant value in full instead.", "basic"] spawn life_fnc_handleMessage;};

private _action = false;
private _exit = false;

if (_jail) then {
  private _curPos = getPos player;

  _action = [
    	"Are you sure you want to turn yourself in and go to prison?",
    	"Go To Prison",
    	"Yes",
    	"No"
    ] call BIS_fnc_guiMessage;

    if (!(_action) || (_curPos distance (getPos player) >= 10) || (player getVariable ["ga_restrained", false])) exitWith {_exit = true;};
    [[getPlayerUID player],"TON_fnc_setPrison",false,false] spawn life_fnc_MP;
    [player,false] spawn life_fnc_pris0n;
    _exit = true;

    if (life_allPointsBulletin param [1, "hehe"] isEqualTo (getPlayerUID player)) then {
      life_allPointsBulletin = [];
      publicVariable "life_allPointsBulletin";
    };
};

if (_exit) exitWith {};

_action = [
	format["You are currently wanted for $%1! Pay this off in full now?", [_bountyAmount] call life_fnc_numberText],
	"Pay Off Bounty",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

if (life_atmcash >= _bountyAmount) then {
    [] call life_fnc_clearBounty;
    life_atmcash = life_atmcash - _bountyAmount;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);
    [1] call life_fnc_ClUpdatePartial;
} else {
    ["You cannot afford to pay your fines in full. Consider serving a prison sentence instead.", "basic"] spawn life_fnc_handleMessage;
};
