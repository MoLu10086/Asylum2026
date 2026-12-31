// File: fn_blackMarketSeize.sqf
// Description: Raid a black market drug house and load its stash into a police
//   vehicle. Cops cannot take these zones - only empty them.

params [
	["_flag", objNull, [objNull]]
];

if (isNull _flag) exitWith {};
if !(playerSide isEqualTo west) exitWith {};
if (life_action_in_use) exitWith {};

private _zoneName = (["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg) param [1, "this drug house"];
(_flag getVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1]]) params ["", "_ownerName", "", "_contestEnd"];

// Sealed while the gangs are fighting over it - the APD wait their turn like
// everybody else.
if (_contestEnd > -1) exitWith {
	["That stash is sealed while the place is being fought over.", "basic"] spawn life_fnc_handleMessage;
};

private _action = [
	format ["<t align='center'>Seize the stash at %1?<br/><br/>Held by %2. Everything that fits goes into a nearby police vehicle.</t>", _zoneName, _ownerName],
	"Raid Drug House",
	"Seize",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

["seize", _flag] remoteExec ["TON_fnc_blackMarketSRV", 2];
