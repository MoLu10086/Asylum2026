// File: fn_phoneCallClient.sqf
// Author: Mr. Slick edited by infamous.
// Description: handles phonecalls...facetime added by infamous.

params [
    ["_caseType", "", [""]],
    "_phoneData"
];

switch (_caseType) do {

    case ("startPhoneCall"): {

		_phoneData params [
	  		["_button", controlNull, [controlNull]]
		];

		if (_button isEqualTo controlNull) exitWith {[format ["fucked %1", _this], "warning"] spawn life_fnc_handleMessage;};
		if !((lbCurSel 9501) >= 0) exitWith {["You must select a player you are trying to call!", "basic"] spawn life_fnc_handleMessage;};

        private _data = (lbData[9501, lbCurSel 9501]);

		if (_data in ["enginekillswitch", "remotebomb","ied"]) exitWith {

			private _plateID = -1;
			if (_data == "enginekillswitch") then {
				_plateID = life_engineKillSwitch param [1, 0];
			} else {
				_plateID = life_remoteExplosive param [1, 0];
			};

			if (_data == "ied") exitWith {["detonateBomb", life_IED] spawn life_fnc_boomBox;};

			private _target = vehicles param [vehicles findIf {_plateID isEqualTo (_x getVariable ["ga_dbInfo", []] param [1, -1])}, objNull];
			if !(isNull _target) exitWith {
				if (_data == "enginekillswitch") then {
					["callInKillSwitch", _target] spawn life_fnc_remoteEngineKillSwitch;
				} else {
					["callInBomb", _target] spawn life_fnc_remoteExplosive;
				};
			};
		};


        private _target = allPlayers param [allPlayers findIf {_data isEqualTo (getPlayerUID _x)}, objNull];
        if (isNull _target) exitWith {["The player you are trying to call can't be found", "basic"] spawn life_fnc_handleMessage;};
        if (((side _target) isEqualTo west) && ((life_is_arrested param [0, 0]) isEqualTo 1)) exitWith {["Prison inmates are not allowed to call officers of the law!", "basic"] spawn life_fnc_handleMessage;};
        if (_target getVariable ["ga_restrained", false]) exitWith {["This player is unable to take your call right now", "basic"] spawn life_fnc_handleMessage;};
        if ((_target distance (getMarkerPos "respawn_west")) < 1000) exitWith {["The player you are trying to call is currently not available."] spawn life_fnc_handleMessage};

		life_phoneCallStatus = 1; // ringing
		[] spawn life_fnc_cellphone_call;

		private _isFaceTime = ["PhoneCall with Video?", "Facetime", "Yes, Facetime", "No, Audio only"] call BIS_fnc_guiMessage;

		if (_isFaceTime) then {
			[["receivePhoneCall", [profileName, player, "facetime"]], "life_fnc_phoneCallClient", _target] spawn life_fnc_MP;
			life_phoneCallData = [player, profileName, _target, name _target, "facetime"];
		} else {
			[["receivePhoneCall", [profileName, player, ""]], "life_fnc_phoneCallClient", _target] spawn life_fnc_MP;
			life_phoneCallData = [player, profileName, _target, name _target, ""];
		};


		[format ["You have started calling %1", [name _target] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;

		[] spawn{
			for "_i" from 1 to 4 do {
				if (life_phoneCallStatus isNotEqualTo 1) exitWith {};
			    if !(life_isRingEnabled) exitWith {};
				playSound "PhoneDial";
				uiSleep 3;
			};
		};

		private _ringStart = time;

		waitUntil {uiSleep 1; ((_ringStart < time - 30) || (life_phoneCallStatus isNotEqualTo 1))};

		if ((_ringStart < time - 30) && (life_phoneCallStatus isEqualTo 1)) then {
			["declinePhoneCallReciever"] spawn life_fnc_phoneCallClient;
		};

		if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
    };

	// Reciever gets this from an RE from caller
    case ("receivePhoneCall"): {

		_phoneData params [
            ["_callerName", "", [""]],
            ["_callerObj", objNull, [objNull]],
			["_callType", "", [""]]
        ];

		if (life_phoneCallStatus isEqualTo 2) exitWith {}; // Already in a call

		if !(life_incomingCallsIgnored) then {
			if (_callType == "facetime") then {
            	[format ["%1 is video calling your phone! Press 8 to answer or 9 to decline.", _callerName], "phone_call"] spawn life_fnc_handleMessage;
			} else {
				[format ["%1 is calling your phone! Press 8 to answer or 9 to decline.", _callerName], "phone_call"] spawn life_fnc_handleMessage;
			};
            systemChat "You can also disable all incoming calls in your phone settings";

            [] spawn{
                for "_i" from 1 to 4 do {
                    if !(life_isRingEnabled) exitWith {};
                    if (life_phoneCallStatus isNotEqualTo 1) exitWith {};
                    playSound "PhoneRing";
                    uiSleep 3;
                };
            };
        };

		life_phoneCallStatus = 1; // ringing

		life_phoneCallData = [_callerObj, _callerName, player, profileName, _callType];

		private _ringStart = time;

		waitUntil {uiSleep 1; ((_ringStart < time - 30) || (life_phoneCallStatus isNotEqualTo 1))};

		// Check if we didnt answer in 30 seconds
		if ((_ringStart < time - 30) && (life_phoneCallStatus isEqualTo 1)) then {

            if !(life_incomingCallsIgnored) then {
            	[format ["You ignored the incoming phone call from %1", _callerName], "basic"] spawn life_fnc_handleMessage;
            };

			life_phoneCallStatus = 3; // Decline
			life_phoneCallData = [objNull, "", objNull, "", ""];
			if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};

			[] spawn{
				uiSleep 10;
				if (life_phoneCallStatus isEqualTo 3) then {
					life_phoneCallStatus = 0;
					if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
				};
			};
		};
	};

	// Spawned from reciever answering
	case ("answerPhoneCall"): {

        life_phoneCallData params [
            ["_callerObj", objNull, [objNull]],
            ["_callerName", "", [""]],
            ["_recieverObj", objNull, [objNull]],
            ["_recieverName", "", [""]],
			["_callType", "", [""]]
        ];

        if (isNull _callerObj || _callerName isEqualTo "") exitWith {};

		[format ["You have answered the phone call from %1", _callerName], "basic"] spawn life_fnc_handleMessage;

		// Add to channels (phone line etc)
		[["startPhoneCall", [_callerObj, player, _callType]], "TON_fnc_handlePhoneCallSRV", 2] spawn life_fnc_MP;
	};

	// If reciever pressed 9 to decline
	case ("declinePhoneCallReciever"): {

        life_phoneCallData params [
            ["_callerObj", objNull, [objNull]],
            ["_callerName", "", [""]],
            ["_recieverObj", objNull, [objNull]],
            ["_recieverName", "", [""]]
        ];

		life_phoneCallStatus = 3; // Decline
		life_phoneCallData = [objNull, "", objNull, "", ""];

		if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};

		// Drop back to idle before anything can exit out, or the phone stays on declined and no new call can start
		[] spawn{
			uiSleep 10;
			if (life_phoneCallStatus isEqualTo 3) then {
				life_phoneCallStatus = 0;
				if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
			};
		};

		// We are the caller giving up on our own outgoing call
		if (isNull _callerObj || {_recieverObj isNotEqualTo player}) exitWith {
			["Your phone call wasn't answered in time", "basic"] spawn life_fnc_handleMessage;
		};

		[format ["You declined the incoming phone call from %1", _callerName], "basic"] spawn life_fnc_handleMessage;

		[["declinePhoneCallCaller", [profileName]], "life_fnc_phoneCallClient", _callerObj] spawn life_fnc_MP;
	};

	// Spawned from reciever declined
	case ("declinePhoneCallCaller"): {

		_phoneData params [
		  ["_recieverName", "", [""]]
        ];

		[format ["%1 has declined your phone call!", _recieverName], "basic"] spawn life_fnc_handleMessage;

		life_phoneCallStatus = 3; // Decline
		life_phoneCallData = [objNull, "", objNull, "", ""];
		if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};

		[] spawn{
			uiSleep 10;
			if (life_phoneCallStatus isEqualTo 3) then {
				life_phoneCallStatus = 0;
				if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
			};
		};
	};

	// Spawned from either reciever or caller clicking on hang up button
	case ("endPhoneCall"): {

		_phoneData params [
			["_button", controlNull, [controlNull]]
		];

		if (_button isEqualTo controlNull) exitWith {};
		if (life_phoneCallStatus isNotEqualTo 2) exitWith {};

		private _dialogQuestion = [
			"Do you want to hang up your phone call?",
			"Hang Up",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;
		if !(_dialogQuestion) exitWith {};

		[["endPhoneCall", [life_phoneCallID, player]], "TON_fnc_handlePhoneCallSRV", 2] spawn life_fnc_MP;
        ["phoneCallEnded"] call life_fnc_phoneCallClient;
        uiSleep 0.5;

		if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
	};

	// Getting restrained drops whatever call is in progress, no confirmation
	case ("restrainedEndCall"): {

		switch (life_phoneCallStatus) do {

			// Still ringing, either an incoming call or one we placed ourselves
			case 1: {["declinePhoneCallReciever"] spawn life_fnc_phoneCallClient;};

			// Connected, so hang up on both ends
			case 2: {
				[["endPhoneCall", [life_phoneCallID, player]], "TON_fnc_handlePhoneCallSRV", 2] spawn life_fnc_MP;
				["phoneCallEnded"] call life_fnc_phoneCallClient;
			};
		};
	};

    case ("phoneCallEstablished"): {
        _phoneData params [
            ["_channelID", -1, [0]],
			["_callType", "", [""]]
        ];

        if (_channelID isEqualTo -1) exitWith {};

        life_phoneCallID = _channelID;
        life_phoneCallStatus = 2;
        ["Phone link established!"] spawn life_fnc_handleMessage;

		if (_callType == "facetime") then {["phoneFacetime"] spawn life_fnc_phoneCallClient};
        if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
    };

    case ("phoneLinesMaxed"): {
        life_phoneCallStatus = 0;
        life_phoneCallID = -1;
        life_phoneCallData = [objNull, "", objNull, "", ""];
        ["Phone lines are currently at maximum capacity, try again later!"] spawn life_fnc_handleMessage;

        if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
    };

    case ("phoneCallEnded"): {
        life_phoneCallStatus = 0;
        life_phoneCallID = -1;
        life_phoneCallData = [objNull, "", objNull, "", ""];
        ["Your phone call has ended"] spawn life_fnc_handleMessage;

		private _display = uiNameSpace getVariable ["ga_facetimeUI", displayNull];

		private _cameras = _display getVariable ["faceTimeCamera", []];

		{
			camDestroy _x;
		} forEach _cameras;

		cutText ["", "PLAIN"];

        if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
    };

	case ("phoneFacetime"): {

		//if (!life_facetimeAvailable) exitWith {["Facetime Disabled!"] spawn life_fnc_handleMessage;};
		if (!isPipEnabled) exitwith {{["You have Picture in Picture disabled, please enable it to use FaceTime", "basic"] spawn life_fnc_handleMessage};};
		life_phoneCallData params [
            ["_callerObj", objNull, [objNull]],
            ["_callerName", "", [""]],
            ["_recieverObj", objNull, [objNull]],
            ["_recieverName", "", [""]],
			["_callType", "", [""]]
        ];

		["Facetime activated!", "basic"] spawn life_fnc_handleMessage;

		// create facetime link
		private _facetimeUI = cutRsc ["facetimeUI", "PLAIN", 0];

		private _display = uiNameSpace getVariable ["ga_facetimeUI", displayNull];

		private _cam = "camera" camCreate [0,0,0];
		private _camTwo = "camera" camCreate [0,0,0];
		_cam cameraEffect ["Internal", "Back", "facetimecamera"];
		_camTwo cameraEffect ["Internal", "Back", "facetimecamerareplay"];

		// check if player is caller or reciever then create appropriate cameras
		if (player == _callerObj) then {
			_cam attachTo [_recieverObj, [0,0.5,1.7]];
			_cam camSetTarget _recieverObj;
			_cam camCommit 0;

			_camTwo attachTo [_callerObj, [0,0.5,1.7]];
			_camTwo camSetTarget _callerObj;
			_camTwo camCommit 0;

			_display setVariable ["faceTimeCamera",[_cam, _camTwo]];

		} else {
			_cam attachTo [_callerObj, [0,0.5,1.7]];
			_cam camSetTarget _callerObj;
			_cam camCommit 0;

			_camTwo attachTo [_recieverObj, [0,0.5,1.7]];
			_camTwo camSetTarget _recieverObj;
			_camTwo camCommit 0;

			_display setVariable ["faceTimeCamera",[_cam, _camTwo]];
		};
	};
};
