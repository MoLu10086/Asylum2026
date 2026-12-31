// File: fn_sendText.sqf

if !(params[["_button", controlNull], ["_mode", -1]]) exitWith {};
disableSerialization;

// Message to be sent
private _message = ctrlText 3001;

// Error checks
if ((!alive player) || (isNull player)) exitWith {};
if (_mode isEqualTo 4) exitWith {["This message type is currently disabled.", "basic"] spawn life_fnc_handleMessage;};
if ((_message isEqualTo "") && !(_mode in [4])) exitWith {["You must enter a message to send!", "basic"] spawn life_fnc_handleMessage;};

private _disallowedContent = ["<br/>", "<t", "<img", "<a"] apply {toLower _x};
if !(_disallowedContent findIf {_x in toLower _message} isEqualTo -1) exitWith {systemChat format ["Your message contains disallowed content: %1", _disallowedContent select {_x in toLower _message} joinString ", "]};

// Text mode
switch (_mode) do {

	// Basic
	case 0: {

		// Error checks
		if !((lbCurSel 3002) >= 0) exitWith {["You must select a player you are sending the text to!", "basic"] spawn life_fnc_handleMessage;};
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};

		// Find target
		private _target = allPlayers param[allPlayers findIf {(lbData[3002, lbCurSel 3002]) isEqualTo (getPlayerUID _x)}, objNull];
		if (isNull _target) exitWith {["The player you are trying to message can't be found", "basic"] spawn life_fnc_handleMessage;};

		// More error checks
		if (((side _target) isEqualTo west) && ((life_is_arrested select 0) isEqualTo 1)) exitWith {["Prison inmates are not allowed to message officers of the law!", "basic"] spawn life_fnc_handleMessage;};

		// Send text
		[] spawn life_fnc_cellphone;
		[[_mode,player,_target,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
		[format["You sent %1 a message: %2", [name _target] call life_fnc_cleanName, _message], "basic"] spawn life_fnc_handleMessage;
	};

	// Police
	case 1: {

		// Error checks
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};

		// Find target
		private _target = "The Police";

		// More error checks
		if ((life_is_arrested select 0) isEqualTo 1) exitWith {["Prison inmates are not allowed to message officers of the law!", "basic"] spawn life_fnc_handleMessage;};

		// Send text and position
		[] spawn life_fnc_cellphone;
		[[_mode,player,objNull,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
		[format["You sent %1 a message: %2", _target, _message], "basic"] spawn life_fnc_handleMessage;
	};

	// EMT
	case 2: {

		// Error checks
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};

		// Find target
		private _target = "Emergency Medical";

		// Send text and position
		[] spawn life_fnc_cellphone;
		[[_mode,player,objNull,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
		[format["You sent %1 a message: %2", _target, _message], "basic"] spawn life_fnc_handleMessage;
	};

	// Admins
	case 3: {

		// Error checks
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};

		// Find target
		private _target = "The Admins";

		// Send text and position
		[] spawn life_fnc_cellphone;
		[[_mode,player,objNull,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
		[format["You sent %1 a message: %2", _target, _message], "basic"] spawn life_fnc_handleMessage;
	};

	// Taxi
	case 4: {

		// Error checks
		if ((life_last_taxi > 0) && ((time - life_last_taxi) < 300)) exitWith {["You may only call for a taxi once every 5 minutes.","basic"] spawn life_fnc_handleMessage;};

		// Request Taxi
		life_last_taxi = time;
		//[player] remoteExecCall ["life_fnc_taxiRequest", civilian];
		//[player] remoteExecCall ["life_fnc_taxiRequest", independent];

		// Inform player
		["A taxi has been called. Note that taxis are not always available.","basic"] spawn life_fnc_handleMessage;
	};

	// ALL
	case 5: {
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};
		// Error checks
		if ((call life_adminLevel) <= 1) exitWith {["You are not an admin!", "basic"] spawn life_fnc_handleMessage;};

		// Send text
		[] spawn life_fnc_cellphone;
		[format["Message Sent To All: %1", _message], "basic"] spawn life_fnc_handleMessage;
		[[_mode,player,objNull,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
	};

	// Admin
	case 6: {

		// Error checks
		if ((call life_adminLevel) <= 1) exitWith {["You are not an admin!", "basic"] spawn life_fnc_handleMessage;};
		if !((lbCurSel 3002) >= 0) exitWith {["You must select a player you are sending the text to!", "basic"] spawn life_fnc_handleMessage;};
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};

		// Find target
		private _target = allPlayers param[allPlayers findIf {(lbData[3002, lbCurSel 3002]) isEqualTo (getPlayerUID _x)}, objNull];
		if (isNull _target) exitWith {["The player you are trying to message can't be found", "basic"] spawn life_fnc_handleMessage;};

		// Send admin message
		[] spawn life_fnc_cellphone;
		[[_mode,player,_target,_message],"TON_fnc_handlePhoneMsg",false] call life_fnc_MP;
		[format["Admin Message Sent To: %1 - Message: %2", [name _target] call life_fnc_cleanName, _message], "basic"] spawn life_fnc_handleMessage;
	};

	// Gov all
	case 7: {

		// Error checks
		if ((getPlayerUID player) isNotEqualTo (SRV_governorData param [0, "GovUID"]))  exitWith {["You are not the governor!", "basic"] spawn life_fnc_handleMessage;};
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};
		if (serverTime < (profileNamespace getVariable ["ga_lastgov_message", [0, 0]] param [1, 0])) exitWith {
			[format ["You have sent a recent governor message! Try again in %1 second(s).", round ((profileNamespace getVariable ["ga_lastgov_message", [0, 0]] param [1, 0]) - serverTime)], "basic"] spawn life_fnc_handleMessage;
		};

		// Send text
		[] spawn life_fnc_cellphone;
		[format ["Message Sent To All: %1", _message], "basic"] spawn life_fnc_handleMessage;
		[[10, player, objNull, _message],"TON_fnc_handlePhoneMsg", false] call life_fnc_MP;
		profileNameSpace setVariable ["ga_lastgov_message", [ASY_instance_id, serverTime + 1800]];
	};

	// Event All
	case 8: {
		if ((call life_eventCoordinatorLevel) <= 0) exitWith {};
		if ((count _message) > 280) exitWith {["The message you entered is too long to send!", "basic"] spawn life_fnc_handleMessage;};
		
		// Send text
		[] spawn life_fnc_cellphone;
		[format ["Message Sent To All: %1", _message], "basic"] spawn life_fnc_handleMessage;
		[[11, player, objNull, _message],"TON_fnc_handlePhoneMsg", false] call life_fnc_MP;
	};
};
