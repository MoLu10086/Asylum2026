#include "\A3\ui_f\hpp\defineCommonGrids.inc"

// File: fn_onGameInterrupt.sqf
// Author: Tonic
// Description: Controls suicide and disconnect buttons and creates menu buttons

params [
	["_display", displayNull, [displayNull]]
];

if (isNull _display) exitWith {};

if ([] call life_fnc_checkIntegrity) exitWith {};

disableSerialization;
private _asy_display = _display;
private _abort = _asy_display displayCtrl 104;
private _save = _asy_display displayCtrl 103;
private _respawn = _asy_display displayCtrl 1010;
private _fieldManual = _asy_display displayCtrl 122;
private _optionsButton = _asy_display displayCtrl 101;

{_x ctrlEnable false} forEach [_abort, _save, _respawn, _fieldManual];

_respawn ctrlSetText "Cannot Suicide";
_abort ctrlSetText "Cannot Abort";
_respawn buttonSetAction "life_suicide = true;";

// Custom Asylum footer text
private _versionNr = ctrlText ((findDisplay 0) displayCtrl 118);
private _versionFooter = _asy_display displayCtrl 1005;
_versionFooter ctrlSetText format ["my.asylum-redux.com | %1", _versionNr];

// Create Asylum Forums button
private _asylumForums = _asy_display ctrlCreate ["AsylumForumsLinkButton", -1];
_asylumForums ctrlSetText "Asylum Forums";
_asylumForums ctrlSetTooltip "Open the Asylum Forums webpage";
_asylumForums ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	13 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

// Hide ctrl for now.
_asylumForums ctrlShow false;

// Create Asylum Discord button
private _asylumDiscord = _asy_display ctrlCreate ["AsylumDiscordLinkButton", -1];
_asylumDiscord ctrlSetText "Asylum Discord";
_asylumDiscord ctrlSetTooltip "Connect to the Asylum Discord Server";
_asylumDiscord ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	11.9 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

// Create Asylum Teamspeak button
private _asylumTeamspeak = _asy_display ctrlCreate ["AsylumTeamspeakLinkButton", -1];
_asylumTeamspeak ctrlSetText "Asylum TeamSpeak";
_asylumTeamspeak ctrlSetTooltip "Connect to the Asylum TeamSpeak Server";
_asylumTeamspeak ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	10.8 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

// Create Asylum Wiki button
private _asylumWiki = _asy_display ctrlCreate ["AsylumWikiLinkButton", -1];
_asylumWiki ctrlSetText "Asylum Gameplay Wiki";
_asylumWiki ctrlSetTooltip "Open the Asylum Gameplay Wiki webpage";
_asylumWiki ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	9.7 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

// Create Asylum Header button
private _asylumMyAsylum = _asy_display ctrlCreate ["AsylumMyAsylumButton", -1];
_asylumMyAsylum ctrlSetText "My Asylum";
_asylumMyAsylum ctrlSetTooltip "Open your MyAsylum";
_asylumMyAsylum ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	8.6 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

// Create Asylum Header button
private _asylumHeader = _asy_display ctrlCreate ["Life_EscapeMenuHeader", -1];
_asylumHeader ctrlSetStructuredText parseText "<t font='PuristaMedium'>ASYLUM REDUX</t>";
_asylumHeader ctrlSetPosition [
	1 * GUI_GRID_W + GUI_GRID_X,
	7.5 * GUI_GRID_H + GUI_GRID_Y,
	15 * (((safezoneW / safezoneH) min 1.2) / 40),
	1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
];

{
	_x ctrlCommit 0;
} forEach [_asylumHeader, _asylumWiki, _asylumTeamspeak, _asylumDiscord, _asylumForums, _asylumMyAsylum];

// Assign custom uiNamspace variable
uiNamespace setVariable ["BIS_DisplayInterrupt_ServerButtons", [_asylumHeader, _asylumWiki, _asylumTeamspeak, _asylumDiscord, _asylumForums, _asylumMyAsylum]];

// Move buttons when options are expanded
_optionsButton ctrlAddEventHandler ["ButtonClick", {
	_this spawn{

		// Init uiNamespace variables
		private _buttons = uiNamespace getVariable ["BIS_DisplayInterrupt_ServerButtons", []];
		private _isExpanded = uiNamespace getvariable ["BIS_DisplayInterrupt_isOptionsExpanded", false];
		{
			// Init button positions and padding
			private _buttonPosition = ctrlPosition _x;
			private _padding = ((_buttonPosition select 1) - GUI_GRID_Y) / GUI_GRID_H;

			// Condition check
			if (_isExpanded) then {

				// Options collapsed
				_x ctrlSetPosition [
					(_buttonPosition select 0),
					((_padding + 4.4) * GUI_GRID_H + GUI_GRID_Y),
					(_buttonPosition select 2),
					(_buttonPosition select 3)
				];
			} else {

				// Options expanded
				_x ctrlSetPosition [
					(_buttonPosition select 0),
					((_padding - 4.4) * GUI_GRID_H + GUI_GRID_Y),
					(_buttonPosition select 2),
					(_buttonPosition select 3)
				];
			};

			// Delay
			_x ctrlCommit 0.2;
		} forEach _buttons;
	};
}];

private _enableButtons = {
	if (( !(isNil "life_session_completed") && { !(player getVariable ["ga_restrained", false]) && life_session_completed && !(life_isDowned) && !(player getVariable ["ga_escorting", false]) && !(player getVariable ["ga_transporting", false]) && ((life_is_arrested select 0) isEqualTo 0) && !life_killedByElectricChair})) then {true} else {false}
};

private _counter = 0;

while {true} do {
	private _sync = true;

	waitUntil{uiSleep 0.01; !isNull (findDisplay 49)};

	if (isNull (findDisplay 49)) exitWith {};

	if (life_session_completed && life_quitWelcomeUI && _sync) then {[] call life_fnc_ClupdateRequest};
	_sync = false;
	if (alive player) then {life_suicide = nil};

	private _canEscTime = if (call life_adminLevel >= 2 || isServer) then {time + 1} else {time + 15};
	private _escTime = time;
	_usebleCtrl = call _enableButtons;

	while {!isNull (findDisplay 49) && _usebleCtrl} do {
		if (_canEscTime >= time) then {
			_abort ctrlSetText format ["Quit Asylum [%1]", round (_canEscTime - time)];
			_respawn ctrlSetText format ["Suicide [%1]", round (_canEscTime - time)];
			_abort ctrlEnable false;
			_respawn ctrlEnable false;
			_abort ctrlCommit 0;
			_respawn ctrlCommit 0;
		} else {
			_abort ctrlSetText "Quit Asylum Life";
			_respawn ctrlSetText "Suicide";
			_abort ctrlEnable true;
			_respawn ctrlEnable true;
			_abort ctrlCommit 0;
			_respawn ctrlCommit 0;
		};

		_usebleCtrl = call _enableButtons;
	};

	if (!_usebleCtrl) then {
		_respawn ctrlSetText "Cannot Suicide";
		_abort ctrlSetText "Cannot Abort";
		_abort ctrlEnable false;
		_respawn ctrlEnable false;
		_abort ctrlCommit 0;
		_respawn ctrlCommit 0;

		if ((life_is_arrested select 0) isEqualTo 1) then {
			_abort ctrlSetText "Quit Asylum Life";
			_abort ctrlEnable true;
			_abort ctrlCommit 0;
		};
	};
};