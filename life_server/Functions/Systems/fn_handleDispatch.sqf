// File: fn_requestSuperior.sqf
// Author: Mitch
// Description: Handle the sending of dispatch messages

params [
	["_type",-2,[0]],
	["_sender",objNull,[objNull]],
	["_senderCopLvl",0,[0]],
	["_message","",[""]]
];

if (_message isEqualTo "" || _type isEqualTo -2) exitWith {};

switch (_type) do {
	case 0: {
		// Backup Request
		[_type, name _sender, _message, _sender, _senderCopLvl] remoteExec ["life_fnc_dispatchClientMessage", west];
	};

	case 1: {
		// Superior Request
		[_type, name _sender, _message, _sender, _senderCopLvl] remoteExec ["life_fnc_dispatchClientMessage", west];
	};

	case 2: {
		// Distress Beacon
		[_type, name _sender, _message, _sender, _senderCopLvl] remoteExec ["life_fnc_dispatchClientMessage", _sender];
	};
};