// File: ch7Broadcast.sqf
// Description: Creates a paid for news broadcast

if ([] call life_fnc_checkIntegrity) exitWith {};

if ((time - life_last_broadcast) < 2700) exitWith {["A broadcast was sent within the last 45 minutes. Try again later", "basic"] spawn life_fnc_handleMessage};
if (life_atmcash < 30000) exitWith {["You do not have $30,000 in your bank to send a broadcast", "basic"] spawn life_fnc_handleMessage};

// Create dialog
disableSerialization;
["life_broadcast_menu"] call life_fnc_createDialog;

// Display and controls
private _display = findDisplay 10400;
private _headerInput = _display displayCtrl 10401;
private _messageInput = _display displayCtrl 10402;
private _sendButton = _display displayCtrl 10403;

private _message = "";

// Button action
_sendButton ctrlAddEventHandler ["ButtonClick", {
	_this spawn{
		params ["_control"];

		// Avoid errors
		_control ctrlEnable false;
		private _header = ctrlText 10401;
		private _message = ctrlText 10402;
		closeDialog 0;

		// Update money and broadcast
		life_atmcash = life_atmcash - 30000;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClupdatePartial;
		[[_header, _message, profileName], "life_fnc_showBroadcast", -2] spawn life_fnc_MP;
		life_last_broadcast = time;
		publicVariable "life_last_broadcast";
	};
}];

// Preview broadcast
70 cutrsc ["rscAAN", "plain", 0.001];
_display = uiNamespace getVariable ["BIS_AAN", displayNull];
if (isNull _display) exitWith {};

// Controls
private _textHeader = _display displayctrl 3001;
private _textLine = _display displayctrl 3002;
private _textClock = _display displayctrl 3003;

// Update text
while {!isNull (findDisplay 10400)} do {

	// Init
	_message = "";

	// Create extended message
	for "_i" from 1 to 20 do {_message = _message + format["%2 %1", (ctrlText _messageInput), "      --      "]};

	// Update text
	_textLine ctrlsetstructuredtext parseText _message;
	_textHeader ctrlsetstructuredtext parseText format["<t size='2'>%1</t><br />A paid message from %2", (ctrlText _headerInput), profileName];

	// Update time
	_textClock = _display displayCtrl 3003;
	_textClock ctrlSetText ([daytime, "HH:MM"] call BIS_fnc_timeToString);
};

// Exit
70 cutText ["", "plain"];
