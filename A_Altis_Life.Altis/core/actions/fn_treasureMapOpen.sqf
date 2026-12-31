// File: fn_treasureMapOpen.sqf
// Author: Henry
// Description: Open treasure map dialog.

// Check for new map
if (isNil "life_treasureSpot") then {[] call life_fnc_treasureChestCreate;};

// Create display
disableSerialization;
createDialog "Life_TreasureMap";
private _display = findDisplay 74700;
if (isNull _display) exitWith {};

// Controls
private _treasureMap = _display displayCtrl 74701;
_treasureMap ctrlEnable false;

// Adjust map to focus on treasure
_treasureMap ctrlMapAnimAdd [0, 0.01, (life_treasureSpot select 1)];
ctrlMapAnimCommit _treasureMap;

// Draw the 'x' that marks where the treasure is burried
_treasureMap ctrlSetEventHandler ["Draw", format["(_this select 0) drawIcon ['\A3\ui_f\data\map\markers\handdrawn\destroy_ca.paa', [1, 0, 0, 1], %1, 100, 100, 45]", (life_treasureSpot select 0)]];
