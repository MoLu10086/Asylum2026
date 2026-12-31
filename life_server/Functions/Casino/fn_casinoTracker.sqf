// File: fn_casinoTracker.sqf
// Author: WitZ
// Description: Black jack client
params [
    ["_playerObject", objNull, [objNull]],
    ["_typeGame", "", [""]],
    ["_paid", -1, [0]],
    ["_payout", -1, [0]]
];

if (isNull _playerObject || _typeGame isEqualTo "" || _paid isEqualTo -1 || _payout isEqualTo -1 || !(_typeGame in ["blackjack", "roulette", "phone_blackjack", "phone_coinflip", "phone_wheel", "phone_slots", "phone_roulette", "phone_hilo"])) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if (_paid isEqualTo 0 && _payout isEqualTo 0) exitWith {};

private _playerUID = getPlayerUID _playerObject;
if (_playerUID isEqualTo "") exitWith {};

private _query = format ["INSERT INTO casinostats (pid, typeGame, paidToCasino, payoutFromCasino, winloss) VALUES('%1', '%2', '%3', '%4', '%5')", _playerUID, _typeGame, _paid, _payout, (_payout - _paid)];
[_query, 1] call RDB_fnc_asyncCall;
