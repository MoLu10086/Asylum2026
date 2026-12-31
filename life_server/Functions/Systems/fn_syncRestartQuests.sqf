// File: fn_syncRestartQuests.sqf
// Author: Mr. Slick

params [
  ["_mode", -1, [0]],
  "_questData"
];


switch (_mode) do {

	// Spawned from fn_queryRequest.sqf
	case (0): {

		_questData params [
		  ["_playerUID", "", [""]],
		  ["_playerObj", objNull, [objNull]]
		];

		private _playerQuestDataIDX = SRV_restartQuestsData findIf { (_x select 0) isEqualTo _playerUID };
		private _questData = [0, [], []];

		if (_playerQuestDataIDX isNotEqualTo -1) then {
			private _storedArray = SRV_restartQuestsData param [_playerQuestDataIDX, ["", 0, [], []]];
			_questData = +[_storedArray param [1, 0], _storedArray param [2, []], _storedArray param [3, []]];
		};

		[0, _questData] remoteExec ["life_fnc_questSync", _playerObj];
	};

	// Update array - spawned from TON_fnc_clientDisconnect
	case (1): {

		_questData params [
		  ["_playerObj", objNull, [objNull]],
		  ["_playerUID", "", [""]]
		];

		(_playerObj getVariable ["ga_restartQuestData", [0, [], []]]) params [
			["_questID", 0, [0]],
			["_questProgress", [], [[]]],
			["_completedQuests", [], [[]]]
		];

		private _playerQuestDataIDX = SRV_restartQuestsData findIf { (_x select 0) isEqualTo _playerUID };

		if (_playerQuestDataIDX isNotEqualTo -1) then {
			(SRV_restartQuestsData param [_playerQuestDataIDX, ["", 0, [], []]]) set [1, _questID];
			(SRV_restartQuestsData param [_playerQuestDataIDX, ["", 0, [], []]]) set [2, _questProgress];
			(SRV_restartQuestsData param [_playerQuestDataIDX, ["", 0, [], []]]) set [3, _completedQuests];
		} else {
			SRV_restartQuestsData pushBack [_playerUID, _questID, _questProgress, _completedQuests];
		};
	};
};
