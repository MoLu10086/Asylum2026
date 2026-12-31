/// File: fn_showBroadcast.sqf
/// Author: Paratus
/// Description: Show the AAN ticker

disableserialization;
params["_header", "_message", "_sponsor"];

// Wait until both dialogs are closed
waitUntil {(isNull (findDisplay 10400)) && (isNull (uiNamespace getVariable ["BIS_AAN", displayNull]))};

// Create display
70 cutrsc ["rscAAN", "plain", 0.001];
private _display = uinamespace getVariable ["BIS_AAN", displayNull];
if (isNull _display) exitWith {};

// Controls
private _textHeader = _display displayCtrl 3001;
private _textMessage = _display displayCtrl 3002;
private _textClock = _display displayCtrl 3003;

// Init
private _text = "";

// Create extended message
for "_i" from 1 to 25 do {_text = _text + format["%2 %1", _message, "      --      "]};

// Update text
_textMessage ctrlSetStructuredText parseText _text;
_textHeader ctrlSetStructuredText parseText format["<t size='2'>%1</t><br />A paid message from %2", _header, _sponsor];

// Update time
_textClock ctrlSetText ([daytime, "HH:MM"] call BIS_fnc_timeToString);

// Update size
private _textLinePos = ctrlPosition _textMessage;
_textLinePos set [2, 100];
_textMessage ctrlSetPosition _textLinePos;
_textMessage ctrlCommit 0;

// Animate
_textLinePos set [0, -100];
_textMessage ctrlSetPosition _textLinePos;
_textMessage ctrlCommit 1500;

// Exit
uiSleep 30;
70 cutFadeOut 1000;
