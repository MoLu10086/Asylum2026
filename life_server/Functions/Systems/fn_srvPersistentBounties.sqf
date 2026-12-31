// File: fn_srvPersistentBounties

params [
  ["_unitPID","",[""]]
];

if (_unitPID isEqualTo "") exitWith {};

private _index = SRV_persistentBounties findIf {(_x select 0) isEqualTo _unitPID};
if (_index isEqualTo -1) exitWith {};

private _player = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _unitPID}, objNull];

if !(isNull _player) then {
  [(SRV_persistentBounties select _index) select 1] remoteExec ["life_fnc_fetchPersistentBounties", _player];
};
