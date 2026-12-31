// File: fn_updateGangMem.sqf
params [
	["_sender", objNull, [objNull]],
	["_mode",0,[0]],
	["_gangID",-1,[0]],
	["_gangName","",[""]]
];

if (isNull _sender) exitWith {};
if ([_sender, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if (_gangName isEqualTo "" || _gangID isEqualTo -1) exitWith {};

private _query = "";

switch (_mode) do {
	case 0: {
		// Player got invited: _sender is invited player
		private _inviter = param [4, objNull, [objNull]]; // Object that invited the player
		private _rank = param [5, 0, [0]]; // Should be level 5 always
		private _inviterName = param [6, "", [""]];
		private _name = [name _sender] call RDB_fnc_mresString;

		_query = format ["SELECT id FROM gangmembers WHERE playerid='%1'", getPlayerUID _sender];
		private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

		["-GANGINVITE-", _sender, name _sender, format ["was invited gang %1 (%2) by %3 (%4)", _gangName, _gangID, _inviterName, getPlayerUID _inviter]] spawn TON_fnc_logIt;

		_query = if !(_queryResult isEqualTo []) then {
			format ["UPDATE gangmembers SET name='%1', gangname='%2', gangid='%3', `rank`='%4' WHERE id='%5'", _name, _gangName, _gangID, _rank, _queryResult select 0];
		} else {
			format ["INSERT INTO gangmembers (playerid,name,gangname,gangid,`rank`) VALUES('%1','%2','%3','%4','%5')", getPlayerUID _sender, _name, _gangName, _gangID, _rank];
		};
	};

	case 1: {
		//change gang information of player who is not connected
		private _uid = param [4,"",[""]];
		private _rank = param [5,0,[0]];
		if (_rank > 5) then {_rank = 5;};

		_query = if (_rank isEqualTo -1) then {
			format ["UPDATE gangmembers SET gangname='', gangid='-1', `rank`='-1' WHERE playerid='%1'", _uid];
		} else {
			format ["UPDATE gangmembers SET gangname='%1', gangid='%2', `rank`='%3' WHERE playerid='%4'", _gangName, _gangID, _rank, _uid];
		};

		if (_rank isEqualTo -1) then {
			["-GANGKICK-", _sender, name _sender, format ["kicked %1 from gang %2 (%3)", _uid, _gangName, _gangID]] spawn TON_fnc_logIt;
		};
	};

	case 2: {
		//change gang information of player who is connected
		private _playerObj = param [4,objNull,[objNull]];
		private _rank = param [5,0,[0]];
		private _name = [name _playerObj] call RDB_fnc_mresString;
		private _uid = getPlayerUID _playerObj;
		if (_rank > 5) then {_rank = 5;};

		_query = if (_rank isEqualTo -1) then {
			format ["UPDATE gangmembers SET gangname='', gangid='-1', `rank`='-1' WHERE playerid='%1'", _uid];
		} else {
			format ["UPDATE gangmembers SET gangname='%1', gangid='%2', `rank`='%3' WHERE playerid='%4'", _gangName, _gangID, _rank, _uid];
		};

		if !(isNull _playerObj) then {
			[_rank] remoteExec ["life_fnc_gangRanks", _playerObj];
		};

		if (_rank isEqualTo -1) then {
			["-GANGKICK-", _sender, name _sender, format ["kicked %1 (%2) from gang %3 (%4)", name _playerObj, _uid, _gangName, _gangID]] spawn TON_fnc_logIt;
		};
	};

	case 3: {
		//players name changed, update it so it appears correctly in gang member list
		private _playerObj = param [4,objNull,[objNull]];
		private _name = [name _playerObj] call RDB_fnc_mresString;
		_query = format ["UPDATE gangmembers SET name='%1' WHERE playerid='%2'", _name, getPlayerUID _playerObj];
	};
};

if (_query isEqualTo "") exitWith {};
[_query, 1] call RDB_fnc_asyncCall;
