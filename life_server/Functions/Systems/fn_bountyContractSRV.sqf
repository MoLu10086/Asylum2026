// File: fn_bountyContractSRV.sqf
// Description: Player placed kill contracts. Server owns the list; clients only ever ask.
//
// Contracts last the restart and are never written to the database -- that is the point,
// the money leaves the economy when a restart wipes an unclaimed one.
//
// SRV_bountyContracts entry:
//   [targetUID, targetName, placerUID, placerName, total, contributions]
//   contributions: [[uid, name, amount], ...] -- the placer is the first entry.
//
// SRV_bountyContractLedger: [[placerUIDs], [targetUIDs]]
//   Who has used their one placement, and who has already been a target, for this restart.
//   Kept apart from the live list on purpose: a claimed contract leaves the list but must
//   NOT free either party up again. Only a cancel clears a ledger entry.
//
// Both are publicVariable'd on every change so the phone renders without asking.

params [
	["_caseType", "", [""]],
	["_data", [], [[]]]
];

#define CONTRACT_MIN 50000
#define CONTRACT_MAX 999999
#define CONTRACT_FEE 0.05

switch (_caseType) do {

	case ("initServer"): {
		SRV_bountyContracts = [];
		SRV_bountyContractLedger = [[], []];
		publicVariable "SRV_bountyContracts";
		publicVariable "SRV_bountyContractLedger";
	};

	case ("place"): {
		_data params [
			["_placer", objNull, [objNull]],
			["_targetUID", "", [""]],
			["_amount", 0, [0]]
		];

		if (isNull _placer || _targetUID isEqualTo "") exitWith {};
		if ([_placer, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		private _placerUID = getPlayerUID _placer;

		// Every refusal refunds, because the placer's client has already taken the money - keeping the debit on the client matches every other purchase here.
		private _refuse = {
			params ["_why"];
			[_amount, _why] remoteExec ["life_fnc_bountyContractRefund", _placer];
		};

		if (_amount < CONTRACT_MIN || _amount > CONTRACT_MAX) exitWith {
			["That contract amount is not allowed."] call _refuse;
		};

		if ((side _placer) isNotEqualTo civilian) exitWith {
			["Only civilians can place contracts."] call _refuse;
		};

		if (_targetUID isEqualTo _placerUID) exitWith {
			["You cannot place a contract on yourself."] call _refuse;
		};

		private _target = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _targetUID}, objNull];
		if (isNull _target) exitWith {
			["That player is no longer on the server."] call _refuse;
		};

		if ((side _target) isNotEqualTo civilian) exitWith {
			["Contracts can only be placed on civilians."] call _refuse;
		};

		// Ledger, not the live list -- a resolved contract still counts against both.
		if (_targetUID in (SRV_bountyContractLedger select 1)) exitWith {
			["That player has already had a contract on them this restart."] call _refuse;
		};

		if (_placerUID in (SRV_bountyContractLedger select 0)) exitWith {
			["You have already placed a contract this restart."] call _refuse;
		};

		private _targetName = [name _target] call life_fnc_cleanName;
		private _placerName = [name _placer] call life_fnc_cleanName;

		SRV_bountyContracts pushBack [_targetUID, _targetName, _placerUID, _placerName, _amount, [[_placerUID, _placerName, _amount]]];
		(SRV_bountyContractLedger select 0) pushBackUnique _placerUID;
		(SRV_bountyContractLedger select 1) pushBackUnique _targetUID;
		publicVariable "SRV_bountyContracts";
		publicVariable "SRV_bountyContractLedger";

		// The target is told, but not by whom - a reason to watch their back without it turning into a revenge lookup.
		[format ["A contract of $%1 has been placed on you. Someone wants you dead.", [_amount] call life_fnc_numberText], "warning"] remoteExec ["life_fnc_handleMessage", _target];
		[format ["Your contract on %1 is active. It pays out to whoever kills them.", _targetName], "success"] remoteExec ["life_fnc_handleMessage", _placer];

		[["-CONTRACT-", _placer, _placerName, format ["placed a $%1 contract on %2 (%3).", _amount, _targetName, _targetUID]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	/*
		One top up per player per contract. The placer is recorded as the first contribution, so the
		same "have you already put money on this" check stops them raising their own contract.

		This deliberately does not touch the ledger: backing someone else's contract never uses up
	*/
	case ("add"): {
		_data params [
			["_backer", objNull, [objNull]],
			["_targetUID", "", [""]],
			["_amount", 0, [0]]
		];

		if (isNull _backer || _targetUID isEqualTo "") exitWith {};
		if ([_backer, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		private _backerUID = getPlayerUID _backer;

		private _refuse = {
			params ["_why"];
			[_amount, _why] remoteExec ["life_fnc_bountyContractRefund", _backer];
		};

		if (_amount < CONTRACT_MIN || _amount > CONTRACT_MAX) exitWith {
			["That amount is not allowed."] call _refuse;
		};

		if ((side _backer) isNotEqualTo civilian) exitWith {
			["Only civilians can back contracts."] call _refuse;
		};

		if (_targetUID isEqualTo _backerUID) exitWith {
			["You cannot add to the contract on yourself."] call _refuse;
		};

		private _idx = SRV_bountyContracts findIf {(_x select 0) isEqualTo _targetUID};
		if (_idx isEqualTo -1) exitWith {
			["That contract is no longer active."] call _refuse;
		};

		private _contract = SRV_bountyContracts select _idx;

		// Catches the placer too -- they are contribution zero.
		if !(((_contract select 5) findIf {(_x select 0) isEqualTo _backerUID}) isEqualTo -1) exitWith {
			["You have already put money on that contract."] call _refuse;
		};

		private _backerName = [name _backer] call life_fnc_cleanName;

		_contract set [4, (_contract select 4) + _amount];
		(_contract select 5) pushBack [_backerUID, _backerName, _amount];
		publicVariable "SRV_bountyContracts";

		private _targetName = _contract select 1;
		private _total = _contract select 4;

		// The target may have left between the contract being placed and this top up;
		// the disconnect cancel will clear it, but this can still land in between.
		private _target = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _targetUID}, objNull];
		if !(isNull _target) then {
			[format ["%1 added $%2 to the contract on you. It now stands at $%3.", _backerName, [_amount] call life_fnc_numberText, [_total] call life_fnc_numberText], "warning"] remoteExec ["life_fnc_handleMessage", _target];
		};
		[format ["You added $%1 to the contract on %2. It now stands at $%3.", [_amount] call life_fnc_numberText, _targetName, [_total] call life_fnc_numberText], "success"] remoteExec ["life_fnc_handleMessage", _backer];

		[["-CONTRACT-", _backer, _backerName, format ["added $%1 to the contract on %2 (%3), now $%4.", _amount, _targetName, _targetUID, _total]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	case ("claim"): {
		_data params [
			["_victim", objNull, [objNull]],
			["_killer", objNull, [objNull]]
		];

		if (isNull _victim || isNull _killer) exitWith {};
		if ([_victim, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
		if (_victim isEqualTo _killer) exitWith {};

		// Civilians only. Police are paid for arrests elsewhere, and paying them for kills
		// would push them the wrong way.
		if ((side _killer) isNotEqualTo civilian) exitWith {};

		private _victimUID = getPlayerUID _victim;
		private _idx = SRV_bountyContracts findIf {(_x select 0) isEqualTo _victimUID};
		if (_idx isEqualTo -1) exitWith {};

		(SRV_bountyContracts select _idx) params ["", "_targetName", "", "_placerName", "_total"];

		// The list entry goes; the ledger entries stay, so neither party gets a second turn.
		SRV_bountyContracts deleteAt _idx;
		publicVariable "SRV_bountyContracts";

		[_total, _targetName] remoteExec ["life_fnc_bountyContractPayout", _killer];

		[[0, format ["%1 collected a $%2 contract on %3.", [name _killer] call life_fnc_cleanName, [_total] call life_fnc_numberText, _targetName]], "life_fnc_broadcast", -2, false, false] spawn life_fnc_MP;

		[["-CONTRACT-", _killer, [name _killer] call life_fnc_cleanName, format ["collected the $%1 contract on %2, placed by %3.", _total, _targetName, _placerName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	/*
		A target who leaves cannot be killed, so their contract is voided rather than left to rot until
		restart. Every backer is refunded and both parties come off the ledger, so the placer really is
		free to start again. Called from fn_clientDisconnect with the leaving player's uid.
	*/
	case ("cancel"): {
		_data params [["_uid", "", [""]]];
		if (_uid isEqualTo "") exitWith {};

		private _idx = SRV_bountyContracts findIf {(_x select 0) isEqualTo _uid};
		if (_idx isEqualTo -1) exitWith {};

		(SRV_bountyContracts select _idx) params ["_targetUID", "_targetName", "", "", "_total", "_contributions"];

		SRV_bountyContracts deleteAt _idx;
		(SRV_bountyContractLedger select 1) deleteAt ((SRV_bountyContractLedger select 1) find _targetUID);

		{
			_x params ["_backerUID", "", "_amount"];

			// Free the placer to place again. Backers were never rationed, so only the
			// first entry actually clears anything.
			private _lidx = (SRV_bountyContractLedger select 0) find _backerUID;
			if (_lidx isNotEqualTo -1) then {(SRV_bountyContractLedger select 0) deleteAt _lidx};

			// Refunds can only reach someone still on the server. A backer who has also left loses their stake -
			// it is a sink either way, and there is nowhere to put it without persisting contracts to the database.
			private _backer = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _backerUID}, objNull];
			if !(isNull _backer) then {
				[_amount, format ["%1 left the server, so the contract was cancelled.", _targetName]] remoteExec ["life_fnc_bountyContractRefund", _backer];
			};
		} forEach _contributions;

		publicVariable "SRV_bountyContracts";
		publicVariable "SRV_bountyContractLedger";

		[["-CONTRACT-", objNull, "System", format ["cancelled the $%1 contract on %2 (%3) -- target disconnected. %4 backer(s) refunded.", _total, _targetName, _targetUID, count _contributions]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
};
