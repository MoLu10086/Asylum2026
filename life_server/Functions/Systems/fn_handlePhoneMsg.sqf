// File: fn_handlePhoneMsg.sqf
params [
	["_type",-2,[0]],
	["_sender",objNull,[objNull]],
	["_target",objNull,[objNull]],
	["_message","",[""]]
];

if (_message isEqualTo "" || _type isEqualTo -2) exitWith {};

if ([_sender, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _query = "";
switch (_type) do {
	case 0: {
		// Player to Player basic text
		if (isNull _target) exitWith {};
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", _target];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", ""%5"")",(getPlayerUID _sender),(getPlayerUID _target),[_message] call RDB_fnc_mresString,(name _sender),(name _target)];
	};

	case 1: {
		// Police
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", west];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),911,[_message] call RDB_fnc_mresString,(name _sender),911];
	};

	case 2: {
		// EMS
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", independent];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),811,[_message] call RDB_fnc_mresString,(name _sender),811];

	};

	case 3: {
		// To Online Admins
		private _sendArray = [];
		{
			if ((getPlayerUID _x) in SRV_adminList) then {_sendArray pushBackUnique _x;};
		} forEach allPlayers;

		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", _sendArray];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),411,[_message] call RDB_fnc_mresString,(name _sender),411];

		["admin_messages", ["1531253392649883760", "In-Game Admin Request", format ["**Player:** %1\n**Player ID:** %2\n**Message:** %3", [name _sender] call life_fnc_cleanName, getPlayerUID _sender, _message], "FF0000"]] call DiscordEmbedBuilder_fnc_buildCfg;
	};

	case 4: {
		// Taxi
		//[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", _target];
	};

	case 5: {
		// All Admins
		if ([_sender] call TON_fnc_isAdmin) exitWith {};
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", -2];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),311,[_message] call RDB_fnc_mresString,(name _sender),311];
	};

	case 6: {
		// Admin Msg to single player
		if (isNull _target) exitWith {};
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", _target];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", ""%5"")",(getPlayerUID _sender),(getPlayerUID _target),[format["ADMIN:: %1",_message]] call RDB_fnc_mresString,(name _sender),(name _target)];
	};

	case 7: {
		// Informants -- clientside
	};

	case 8: {
		// Informants -- clientside
	};

	case 9: {
		// Fugitive ping -- clientside
	};

	case 10: {
		// All Gov
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", -2];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),211,[_message] call RDB_fnc_mresString,(name _sender),211];
	};

	case 11: {
		// All Event
		[_type, name _sender, _message, _sender] remoteExec ["life_fnc_clientMessage", -2];
		_query = format ["INSERT INTO messages (fromID, toID, message, fromName, toName) VALUES('%1', '%2', '""%3""', ""%4"", '%5')",(getPlayerUID _sender),999,[_message] call RDB_fnc_mresString,(name _sender),999];
	};
};

if (_query isEqualTo "") exitWith {};
[_query, 1] call RDB_fnc_asyncCall;
