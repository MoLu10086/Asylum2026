// File: warningClientAdmin.sqf
//Handles the admin warning people
//Fitz

if ((call life_adminLevel) <= 3) exitWith {closeDialog 0;};
if ((lbCurSel 12901) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
private _unit = lbData [12901, lbCurSel 12901];
_unit = missionNamespace getVariable _unit;

//if (isNil "_unit" || {isNull _unit} || {_unit isEqualTo player}) exitWith {};

private _action = [
	format ["Are you sure you wish to use your adiminstrative powers to warn %1?",[name _unit] call life_fnc_cleanName],
	format ["Deciding the fate of %1...", [name _unit] call life_fnc_cleanName],
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

private _violation = "";
private _severity = 0;

[[player ,_unit,1, "warning"], "TON_fnc_warningSystem", 2] spawn life_fnc_MP;
