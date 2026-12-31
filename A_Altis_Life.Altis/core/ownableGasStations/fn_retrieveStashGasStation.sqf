// File: fn_retrieveStas.sqf
// Author: ObiWoki
// Description: rent the gas station

private _data = switch (true) do {
	case ((player distance (getMarkerPos "owngas_athira")) < 30): {[SRV_ownableGasStation_athira, "SRV_ownableGasStation_athira"]};
	case ((player distance (getMarkerPos "owngas_pyrgos")) < 30): {[SRV_ownableGasStation_pyrgos, "SRV_ownableGasStation_pyrgos"]};
	case ((player distance (getMarkerPos "owngas_kavala")) < 30): {[SRV_ownableGasStation_kavala, "SRV_ownableGasStation_kavala"]};
	default {[]};
};

private _pubVarName = _data select 1;
private _data = _data select 0;

if (count _data == 0) exitWith {["Something went wrong, contact a developer!", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 2) != (getPlayerUID player) && (_data select 8) != (getPlayerUID player)) exitWith {["You can not retrieve stash money when you are not the owner nor the raider!", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 8) == (getPlayerUID player) && !(_data select 6)) exitWith {["You are not finished with the raid yet buddy, I don't know how you got in here but you will have to wait a bit!", "basic"] spawn life_fnc_handleMessage;};

private _dialogQuestion = [
	"Do you wish to retrieve the vaults cash?",
	"Ownable Gas Station",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_dialogQuestion) exitWith {};

if (player getVariable ["ga_downed",false]) exitWith {["Do you really think you can do this whilst being downed?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["Try putting your hands down first", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {["Woah buddy shake off the heat", "basic"] spawn life_fnc_handleMessage;};
if !(alive player) exitWith {["You are as dead as a doornail, try being alive first", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {["You are already using something else", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 5) && (_data select 2) == (getPlayerUID player)) exitWith {["What are you doing there is a raid ongoing", "basic"] spawn life_fnc_handleMessage;};


private _cashEarned = (_data select 3);
_data set [3, 0];
publicVariable _pubVarName;

[format["You have looted the $%1 cash from the vault into your pockets, quickly run towards an ATM", _cashEarned], "basic"] spawn life_fnc_handleMessage;

life_cash = life_cash + _cashEarned;
life_ucashCacheC = ((life_cash / 2) + 5);
[0] call life_fnc_ClUpdatePartial;

[["-OWNABLEBUSINESS-", player, (profileName), format ["(%1) has just looted the business %2 for a total of $%3", (getPlayerUID player), (_data select 11), _cashEarned]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
