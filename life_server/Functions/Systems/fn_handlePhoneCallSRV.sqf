// File: fn_handlePhoneCallSRV.sqf
// Author: Mr. Slick
// Description:

params [
  ["_caseType", "", [""]],
  "_phoneData"
];

switch (_caseType) do {

    // RE'd when a caller requests a phone call and the other person accepts
    case ("startPhoneCall"): {

        _phoneData params [
            ["_callerObj", objNull, [objNull]],
            ["_recieverObj", objNull, [objNull]],
            ["_callType", "", [""]]
        ];

        diag_log _callType;
        if (isNull _recieverObj  || isNull _callerObj) exitWith {};

        // Find empty channel
        private _emptyChannelIDX = SRV_cellphoneChannels findIf { (_x param [1, []]) isEqualTo [] };
        private _channelID = (SRV_cellphoneChannels param [_emptyChannelIDX, []]) param [0, 0];

        if ((_emptyChannelIDX isNotEqualTo -1) && (_channelID isNotEqualTo -1)) then {

            // Remove old phones
            private _oldPlayers = (radioChannelInfo _channelID) param [3, []];
            { _channelID radioChannelRemove [_x] } forEach _oldPlayers;

            // Add players to channel array
            private _channel = SRV_cellphoneChannels param [_emptyChannelIDX, []];
            _channel set [1, [_callerObj, _recieverObj]];

            // Add players to radio channel
            { _channelID radioChannelAdd [_x] } forEach [_callerObj, _recieverObj];

            ["phoneCallEstablished", [_channelID, _callType]] remoteExec ["life_fnc_phoneCallClient", [_callerObj, _recieverObj]];
        } else {

            "phoneLinesMaxed" remoteExecCall ["life_fnc_phoneCallClient", [_callerObj, _recieverObj]];
        };
    };

    // RE'd when either call or reciever hung up
    case ("endPhoneCall"): {

        _phoneData params [
            ["_channelID", -1, [0]],
            ["_hungupObj", objNull, [objNull]]
        ];

        if (_channelID isEqualTo -1 || isNull _hungupObj) exitWith {};

        // Find our channel to remove players from
        private _arrayToCleanIDX = SRV_cellphoneChannels findIf { (_x param [0, 0]) isEqualTo _channelID };

        ((SRV_cellphoneChannels param [_arrayToCleanIDX, []]) param [1, []]) params [
            ["_callerObj", objNull, [objNull]],
            ["_recieverObj", objNull, [objNull]]
        ];

        { _channelID radioChannelRemove [_x] } forEach [_callerObj, _recieverObj];

        (SRV_cellphoneChannels param [_arrayToCleanIDX, []]) set [1, []];

        private _endForObj = if (_hungupObj isEqualTo _callerObj) then {_recieverObj} else {_callerObj};

        "phoneCallEnded" remoteExecCall ["life_fnc_phoneCallClient", _endForObj];
    };

    case ("initServer"): {

        // Create radio channels
        SRV_cellphoneChannels = [
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]],
            [radioChannelCreate [[0.8, 0, 0.6, 0.9], "Phone Call", "%UNIT_NAME", []]]
        ];

        {
            _x set [1, []];
        } forEach SRV_cellphoneChannels;

        uiSleep 120;

        // Start cleanup loop
        while {true} do {

            {
                _x params [
                  ["_channelID", 0, [0]],
                  ["_playerArray", [], [[]]]
                ];

                if (_playerArray isNotEqualTo []) then {
                    _playerArray params [
                      ["_callerObj", objNull, [objNull]],
                      ["_recieverObj", objNull, [objNull]]
                    ];

                    if (isNull _callerObj || isNull _recieverObj) then {
                        _x set [1, []];
                        "phoneCallEnded" remoteExecCall ["life_fnc_phoneCallClient", [_callerObj, _recieverObj]];
                    };
                };
            } forEach SRV_cellphoneChannels;

            uiSleep 60;
        };
    };
};
