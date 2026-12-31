params ["_networkId", "_clientStateNumber", "_clientState"];

private _userInfo = getUserInfo _networkId;
private _playerName = _userInfo param [3, ""];
private _playerStillOnline = false;

if (_playerName isEqualTo "") exitWith {};

// Add the player to the recently connected players list
SRV_RecentlyConnectedPlayers pushBack _networkId;

// Wait for 10 seconds to allow bans to be processed
uiSleep 10;

// Check if the player with the specified networkId is still online
{
    if (_x == _networkId) exitWith {
        _playerStillOnline = true;
    };
} forEach allUsers;

if (_playerStillOnline) then {
	// Player didn't get disconnected, send fake connected message
	private _message = format ["Player %1 connected", _playerName];
	[_message] remoteExec ["systemChat", -2];
};

// Remove the player from the recently connected players list
SRV_RecentlyConnectedPlayers = SRV_RecentlyConnectedPlayers - [_networkId];