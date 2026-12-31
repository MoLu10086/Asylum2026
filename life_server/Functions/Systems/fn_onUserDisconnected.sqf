params ["_networkId", "_clientStateNumber", "_clientState"];

private _userInfo = getUserInfo _networkId;
private _playerName = _userInfo param [3, ""];

if (_playerName isEqualTo "") exitWith {};

// If the player is not recently connected, send a disconnect message
if ((SRV_RecentlyConnectedPlayers find _networkId) isEqualTo -1) then {
	private _message = format ["Player %1 disconnected", _playerName];
	[_message] remoteExec ["systemChat", -2];
};
