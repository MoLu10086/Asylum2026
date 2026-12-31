#include "..\..\macro.h"
// File: fn_cellphone.sqf

if (player getVariable["ga_restrained", false] && (call life_adminLevel) <= 1) exitWith {["You cannot open your cell phone when you're restrained!", "basic"] spawn life_fnc_handleMessage;};
disableSerialization;

// Create display if needed
private _newLoad = if (isNull (findDisplay 3000)) then {

	// Create display
	createDialog "life_cell_phone";
	waitUntil{!isNull (findDisplay 3000)};

	// Status bar
	[findDisplay 3000] spawn life_fnc_p_updateMenu;

	true
} else {false};

// Find display
private _display = findDisplay 3000;

// Controls
private _messageInput = _display displayCtrl 3001;
private _playerList = _display displayCtrl 3002;
private _basicText = _display displayCtrl 3003;
private _policeText = _display displayCtrl 3004;
private _medicText = _display displayCtrl 3005; // Adjusted Sort Order
private _textAdmins = _display displayCtrl 3006;
private _taxiRequest = _display displayCtrl 3009; // Adjusted Sort Order
private _allText = _display displayCtrl 3008;
private _adminText = _display displayCtrl 3007;
private _messageHistory = _display displayCtrl 3010;


//_textAdmins ctrlSetText "Send To Online Admins";
_allText ctrlSetText "Admin Message to All";
_adminText ctrlSetText "Admin Message Send";


// Reset controls
lbClear _playerList;
_messageInput ctrlSetText "";

// Figure admin controls
if ((call life_adminLevel) >= 2) then {

	// Add button handler
	if (_newLoad) then {
		_allText ctrlAddEventHandler ["ButtonClick", "[_this select 0, 5] call life_fnc_sendText"];
		_adminText ctrlAddEventHandler ["ButtonClick", "[_this select 0, 6] call life_fnc_sendText"];
	};
} else {

	// Disable admin controls
	{
   	 	_x ctrlEnable false;
   	 	_x ctrlShow false;
  	} forEach [_adminText, _allText];

	// Check if player is the governor
	if ((getPlayerUID player) isEqualTo (SRV_governorData param [0, "GovUID"])) then {

		// Figure button
		_allText ctrlShow true;
		_allText ctrlSetText "Gov. Message All";
		_allText ctrlEnable true;

		if (_newLoad) then {_allText ctrlAddEventHandler ["ButtonClick", "[_this select 0, 7] call life_fnc_sendText"]};
	};

	if ((call life_eventCoordinatorLevel) > 0) then {
		_allText ctrlSetText "Event Message ALL";
		_allText ctrlAddEventHandler ["ButtonClick", "[_this select 0, 8] call life_fnc_sendText"];
		_allText ctrlEnable true;
   	 	_allText ctrlShow true;
	};
};

// Event handlers
if (_newLoad) then {
	_messageHistory ctrlAddEventHandler ["ButtonClick", "['message_history', false, false] call life_fnc_createDialog;"];
	{(_x select 0) ctrlAddEventHandler ["ButtonClick", format["[_this select 0, %1] call life_fnc_sendText", _x select 1]]} forEach [
		[_basicText, 0],
		[_policeText, 1],
		[_medicText, 2],
		[_textAdmins, 3]
		//[_taxiRequest, 4]
	];
};

// Populate players list
private _allPlayers = allPlayers - [player];

{

	// Init
	_x params [["_unit", objNull]];

	// Conditions
	if (!isNull _unit && alive _unit) then {

		// Populate list
		private _index = _playerList lbAdd format ["%1", name _x];
		_playerList lbSetData [_index, getPlayerUID _x];
	};
} forEach _allPlayers;

// Auto select
lbSort _playerList;
if ((lbSize _playerList) >= 1) then {_playerList lbSetCurSel 0} else {

	// Disable controls
	_messageInput ctrlSetText "Nobody alive to text";
	{_x ctrlEnable false} forEach [_messageInput, _playerList, _basicText, _policeText, _medicText, _textAdmins, _taxiRequest, _allText, _adminText];
};

// Disable Taxi/Med - V2
{
  _x ctrlShow false;
} forEach [_taxiRequest];
