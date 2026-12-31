// File: fn_getGangParticipants.sqf
// Author: Mr. Slick

params [
	["_gangID", -1, [0]]
];

private _participants = []; // UIDs

{
	_x params [
		["_xPlayerUID", "", [""]],
		["_xPlayerName", "", [""]],
		["_xPlayerGang", "", [""]],
		["_xPlayerGangID", -1, [0]]
	];

	private _unit = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _xPlayerUID}, objNull];
	private _unitGangID = (_unit getVariable ["gang_data", [-5]]) param [0, -5];

	if ((_unitGangID > 0) && (_xPlayerGangID isNotEqualTo _unitGangID)) then {
		_xPlayerGangID = _unitGangID;
	};

	if ((_xPlayerGangID isEqualTo _gangID) && (_xPlayerUID in SRV_dominationUIDsForPaycheck)) then {
		_participants pushBackUnique _xPlayerUID;
	};
} forEach SRV_dominationStats;

_participants
