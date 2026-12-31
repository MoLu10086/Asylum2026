/*
	File: fn_laserTag.sqf
	Author: Paratus

	Description:
	Handles main logic behind laser tag.
*/

while {true} do {
    if (count life_laser_queue < 2) then {
        if (count life_laser_queue isEqualTo 1) then {
            [[0, 1, 2], "The laser tag queue has elapsed but only you joined this session. Join again now to make it into the next session."] remoteExec ["life_fnc_broadcast", life_laser_queue select 0];
        };
        life_laser_queue = [];
        uiSleep 120;
    } else {
        // 2 or more players, game on!
        // Assign players into teams
        life_laser_players = [];
        private _team = 1;
        private _playerCount = 0;
        private _totalPlayers = selectMin[count life_laser_queue, 10];
        {
            if (alive _x && !(isNull _x) && isNull objectParent _x && (_x distance(_x getVariable["ga_laserPos", [0, 0, 0]]) < 15)) then {
                _playerCount = _playerCount + 1;
                if (_playerCount < 11) then {
                    if ((_forEachIndex + 1) <= ceil(_totalPlayers / 2)) then {
                        _team = 1;
                    } else {
                        _team = 2;
                    };
                    life_laser_players pushBack[_x, _team, true];
                } else {
                    [[0, 1, 2], "Sorry, you signed up for laser tag too late and didn't make this game (it filled). Sign up for the next one now!"] remoteExec ["life_fnc_broadcast", _x];
                };
            } else {
                if !(isNull _x) then {
                    [[0, 1, 2], "You were unable to attend this laser tag session. You likely moved too far from the laser tag NPC."] remoteExec ["life_fnc_broadcast", _x];
                };
            };
        } forEach life_laser_queue;

        if (_playerCount <= 1) exitWith {
            private _player = (life_laser_players select 0) select 0;
            if !(isNil "_player") then {[[0, 1, 2], "Not enough players joined successfully. Join again now to make it into the next session."] remoteExec ["life_fnc_broadcast", _player]};
            life_laser_players = [];
            life_laser_queue = [];
        };

        life_laser_queue = [];
        private _endTime = time + 180;

        // Position players and activate laser tag init on them
        private _blueStarts = [
            [22923.8, 16985.3, 0],
            [22923.5, 16986.9, 0],
            [22924.8, 16988.3, 0],
            [22925.8, 16986.3, 0],
            [22925.9, 16984.7, 0]
        ];
        private _redStarts = [
            [22917.8, 17028.8, 0],
            [22917.9, 17027.3, 0],
            [22916.5, 17025.7, 0],
            [22916.3, 17027.2, 0],
            [22916.2, 17028.7, 0]
        ];

        private _blueIndex = 0;
        private _redIndex = 0;

        if (isNull life_laser_group1) then {life_laser_group1 = createGroup civilian};
        if (isNull life_laser_group2) then {life_laser_group2 = createGroup civilian};
        if !(units life_laser_group1 isEqualTo []) then {units life_laser_group1 joinSilent grpNull};
        if !(units life_laser_group2 isEqualTo []) then {units life_laser_group2 joinSilent grpNull};

        {
            _x params ["_playerObj", "_team", "_inLaser"];
            if (_team isEqualTo 1) then {
                _playerObj setDir 90;
                _playerObj setPos (_blueStarts select _blueIndex);
                _blueIndex = selectMin [_blueIndex + 1, 4];
                [_playerObj] joinSilent life_laser_group1;
            } else {
                _playerObj setDir 270;
                _playerObj setPos(_redStarts select _redIndex);
                _redIndex = selectMin [_redIndex + 1, 4];
                [_playerObj] joinSilent life_laser_group2;
            };

            [_team, _endTime] remoteExec ["life_fnc_initLaser", _playerObj];
        } forEach life_laser_players;

        // Give the go ahead after a 20 second prep time
        life_laser_inprogress = true;

        {
            _x params ["_playerObj"];
            (owner _playerObj) publicVariableClient "life_laser_inprogress";
        } forEach life_laser_players;

        uiSleep 20;

        life_laser_begin = true;
        {
            _x params ["_playerObj"];
            (owner _playerObj) publicVariableClient "life_laser_begin";
        } forEach life_laser_players;

        // Match is now in progress!
        waitUntil {
            uiSleep 2;
            (time >= _endTime || !life_laser_inprogress)
        };

        // Time expired; if match is still going, end it
        uiSleep 3;

        private _living = [];
        {
            _x params ["_playerObj", "_team", "_inLaser"];
            if (_inLaser && !((_x select 0) getVariable ["ga_laserTagged", false])) then {
                _living pushBack _x;
            };
        } forEach life_laser_players;

        uiSleep 1;

        if (time >= _endTime) then {
            life_laser_inprogress = false;
            {
                _x params ["_playerObj", "_team", "_inLaser"];
                (owner _playerObj) publicVariableClient "life_laser_inprogress";
            } forEach _living;
        };

        private _blueAlive = 0;
        private _redAlive = 0;

        {
            _x params ["_playerObj", "_team", "_inLaser"];
            if (_team isEqualTo 1) then {
                _blueAlive = _blueAlive + 1;
            } else {
                _redAlive = _redAlive + 1;
            };
        } forEach _living;

        private _roundResult = switch (true) do {
            case (_blueAlive > _redAlive): {"the BLUE team won!"};
            case (_blueAlive < _redAlive): {"the RED team won!"};
            default {"the round was a draw."};
        };

        private _toSend = life_laser_players apply {_x select 0};

        uiSleep 1;

        [[0, 1, 2], format ["Laser tag round complete, %1", _roundResult]] remoteExec ["life_fnc_broadcast", _toSend];

        // Little delay before next round
        uiSleep 40;
    };
};
