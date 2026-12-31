// File: fn_gangBank.sqf
// Mode 0 - Get Bank Amount, Mode 1 - Withdrawal/Deposit, Mode 2 - Server Side Adjusting (cartels, shops) -- Mode 2 requires an object as well, Mode 3 - Serverside event paychecks

params [
	["_mode",0,[0]],
	["_data", [], [[]]]
];

private ["_query", "_queryResult"];

switch (_mode) do {
	case 0: {
		_data params [
			["_gangID",-1,[0]],
			["_unit",objNull,[objNull]],
			["_change",0,[0]],
			["_cash",0,[0]],
			["_cashRand",0,[0]],
			["_eventType", "", [""]],
			["_sendingUID", "", [""]]
		];

		if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		if (isNull _unit || _gangID isEqualTo -1) exitWith {};
		if (owner _unit isEqualTo 0) exitWith {};
		private _name = [name _unit] call RDB_fnc_mresString;

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		["life_gfunds_active", false] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		["life_gangfund_ready", true] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		["life_gang_funds", _queryResult select 0] remoteExec ["life_fnc_netSetVar", owner _unit, false];
	};

	case 1: {
		_data params [
			["_gangID",-1,[0]],
			["_unit",objNull,[objNull]],
			["_change",0,[0]],
			["_cash",0,[0]],
			["_cashRand",0,[0]],
			["_eventType", "", [""]],
			["_sendingUID", "", [""]]
		];

		if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		if (isNull _unit || _gangID isEqualTo -1) exitWith {};
		if (owner _unit isEqualTo 0) exitWith {};
		private _name = [name _unit] call RDB_fnc_mresString;

		if (_change <= 0) then {
			//random uiSleep times to prevent multiple players from withdrawing funds at the same time to dupe money
			uiSleep round(random(3));
			uiSleep round(random(6));
			uiSleep round(random(3));
		};

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		if (((_queryResult select 0) + _change) >= 0) then {
			if (isNull _unit) exitWith {};
			if (owner _unit isEqualTo 0) exitWith {};

			_query = format ["UPDATE gangs SET bank='%1' WHERE id='%2'", (_queryResult select 0) + _change, _gangID];

			if (_change > 0) then {
				format ["-GANGBANK- Player %1(%2) deposited funds to gang. Previous Gang funds: $%3, New Gang funds: $%4, Total Change: $%5, GangID: %6", _name, getPlayerUID _unit, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;

				private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','1','%3','%4')", _name, getPlayerUID _unit, _change, _gangID];
				[_logHistory, 1] call RDB_fnc_asyncCall;

				if (_change >= 999999) then {
					["-MONEYWARNING-", _unit, _name, format ["deposited funds to gang. Previous Gang funds: $%1, New Gang funds: $%2, Total Change: $%3, GangID: %4",  [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID]] spawn TON_fnc_logIt;
				};
			} else {
				format ["-GANGBANK- Player %1(%2) withdrew funds from gang. Previous Gang funds: $%3, New Gang funds: $%4, Total Change: $%5, GangID: %6", _name, getPlayerUID _unit, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;

				private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','2','%3','%4')", _name, getPlayerUID _unit, _change * -1, _gangID];
				[_logHistory, 1] call RDB_fnc_asyncCall;
			};

			[_query, 1] call RDB_fnc_asyncCall;

			if (isNull _unit) exitWith {};
			if (owner _unit isEqualTo 0) exitWith {};

			if (_change <= 0) then {
				["life_cash", _cash - _change] remoteExec ["life_fnc_netSetVar", owner _unit, false];
			};
			["life_gfunds_active", false] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		} else {
			if (isNull _unit) exitWith {};

			if (_change >= 0) then {
				["life_cash", _cash] remoteExec ["life_fnc_netSetVar", owner _unit, false];
			};
			["life_ucashCacheC", _cashRand] remoteExec ["life_fnc_netSetVar", owner _unit, false];

			["Transaction failed to process. Insufficient funds.","basic"] remoteExec ["life_fnc_handleMessage", owner _unit, false];
			["life_gfunds_active", false] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		};
	};

	case 2: {
		_data params [
			["_gangID",-1,[0]],
			["_unit",objNull,[objNull]],
			["_change",0,[0]],
			["_cash",0,[0]],
			["_cashRand",0,[0]],
			["_eventType", "", [""]],
			["_sendingUID", "", [""]]
		];

		if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		if (isNull _unit || _gangID isEqualTo -1) exitWith {};
		if (owner _unit isEqualTo 0) exitWith {};
		private _name = [name _unit] call RDB_fnc_mresString;

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		if (_change > 0) then {
			format ["-GANGBANK(SERVER)- Player %1(%2) deposited funds to gang. Previous Gang funds: $%3, New Gang funds: $%4, Total Change: $%5, GangID: %6", _name, getPlayerUID _unit, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;
		} else {
			format ["-GANGBANK(SERVER)-Player %1(%2) withdrew funds from gang. Previous Gang funds: $%3, New Gang funds: $%4, Total Change: $%5, GangID: %6", _name, getPlayerUID _unit, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;
		};

		if (((_queryResult select 0) + _change) >= 0) then {
			_query = format["UPDATE gangs SET bank='%1' WHERE id='%2'", (_queryResult select 0) + _change, _gangID];

			[_query, 1] call RDB_fnc_asyncCall;
		};
	};

	// Event payment, currently only used for domination
	case 3: {
		_data params [
			["_gangID",-1,[0]],
			["_unit",objNull,[objNull]],
			["_change",0,[0]],
			["_cash",0,[0]],
			["_cashRand",0,[0]],
			["_eventType", "", [""]],
			["_sendingUID", "", [""]]
		];

		if (isNull _unit || _gangID isEqualTo -1) exitWith {};
		if (owner _unit isEqualTo 0) exitWith {};
		private _name = [name _unit] call RDB_fnc_mresString;

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		format ["-GANGBANK(SERVER)- %1 Event deposited funds to gang. Previous Gang funds: $%2, New Gang funds: $%3, Total Change: $%4, GangID: %5", _eventType, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;

		if (((_queryResult select 0) + _change) >= 0) then {
			_query = format["UPDATE gangs SET bank='%1' WHERE id='%2'", (_queryResult select 0) + _change, _gangID];
			[_query, 1] call RDB_fnc_asyncCall;
		};

		private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','1','%3','%4')", format ["%1 Event", _eventType], "SERVER", _change, _gangID];
		[_logHistory, 1] call RDB_fnc_asyncCall;
	};

	// Money transfer
	case 4: {
		_data params [
			["_gangID",-1,[0]],
			["_unit",objNull,[objNull]],
			["_transferAmount",0,[0]],
			["_cash",0,[0]],
			["_cashRand",0,[0]],
			["_eventType", "", [""]],
			["_sendingUID", "", [""]],
			["_tax", 0, [0]]
		];

		if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		if (isNull _unit || _gangID isEqualTo -1) exitWith {};
		if (owner _unit isEqualTo 0) exitWith {};
		private _name = [name _unit] call RDB_fnc_mresString;

		if (_sendingUID isEqualTo "") exitWith {};

		uiSleep round(random(3));
		uiSleep round(random(6));
		uiSleep round(random(3));

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		private _gangBalance = _queryResult select 0;
		private _transferAmountWithTax = _transferAmount + _tax;

		if (_gangBalance > _transferAmountWithTax) then {
			if (isNull _unit) exitWith {};
			if (owner _unit isEqualTo 0) exitWith {};

			_query = format ["UPDATE gangs SET bank='%1' WHERE id='%2'", _gangBalance - _transferAmountWithTax, _gangID];
			[_query, 1] call RDB_fnc_asyncCall;

			format [
				"-GANGBANKTRANSFER- Player %1(%2) wiretransfered gang funds to gang member: %7. Previous Gang funds: $%3, New Gang funds: $%4, Total Change: $%5, GangID: %6",
				_name, getPlayerUID _unit, [_gangBalance] call life_fnc_numberText, [_gangBalance - _transferAmountWithTax] call life_fnc_numberText, [_transferAmountWithTax] call life_fnc_numberText, _gangID, _sendingUID
			] call TON_fnc_diagLog;

			private _logHistory = format [
				"INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','3','%3','%4')",
				format ["%1(%2) to", name _unit, getPlayerUID _unit], _sendingUID, -_transferAmountWithTax, _gangID
			];

			[_logHistory, 1] call RDB_fnc_asyncCall;

			private _insertQuery = format [
				"INSERT INTO mailbox (pid, classname, value, type, qty, active, fromPid, fromName) VALUES('%1','%2','%3','5','1','1','%4','%5')",
				_sendingUID, format ["Gang Money Transfer ID: %1", _gangID], _transferAmount, (getPlayerUID _unit), name _unit
			];

			[_insertQuery, 1] call RDB_fnc_asyncCall;

			if (isNull _unit) exitWith {};
			if (owner _unit isEqualTo 0) exitWith {};

			["life_gfunds_active", false] remoteExec ["life_fnc_netSetVar", owner _unit, false];
			["Wired transfer to gang member completed"] remoteExec ["life_fnc_handleMessage", owner _unit, false];

			private _player = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _sendingUID}, objNull];

			if !(isNull _player) then {
				["A gang bank wiretransfer is awaiting in your mailbox!"] remoteExec ["life_fnc_handleMessage", _player, false];
			};
		} else {
			if (isNull _unit) exitWith {};

			["Transaction failed to process. Insufficient funds.","basic"] remoteExec ["life_fnc_handleMessage", owner _unit, false];
			["life_gfunds_active", false] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		};
	};

	// Cartel Bonus
	case 5: {
		_data params [
			["_unit", objNull, [objNull]],
			["_gangID", -1, [0]],
			["_zone", "", [""]],
			["_moneyPrice", 0, [0]]
		];

		private _exit = false;
		if (isRemoteExecuted) then {
			if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {_exit = true};
			if (_moneyPrice > 175000) exitWith {[_unit, [302, _fnc_scriptNameParent, format["passed higher amount of money than allowed. (%1)", _moneyPrice]]] call TON_fnc_wacServer; _exit = true};
			if (_moneyPrice <= 0) exitWith {_exit = true};
			if (isNull _unit || _gangID isEqualTo -1) exitWith {_exit = true};
			if (owner _unit isEqualTo 0) exitWith {_exit = true};
		};

		if (_exit == true) exitWith {};

		private _eventType = switch (_zone) do {
			case "arms": {"Arms Dealer Capture Bonus"};
			case "drug": {"Drug Cartel Capture Bonus"};
			case "oil": {"Oil Cartel Capture Bonus"};
			case "wongs": {"Wong Triad Capture Bonus"};
			case "hotzone" : {"Hotzone Cartel Capture Bonus"};
			default {""};
		};

		if (_eventType isEqualTo "") exitWith {};

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		format ["-GANGBANK(SERVER)- %1 deposited funds to gang. Previous Gang funds: $%2, New Gang funds: $%3, Total Change: $%4, GangID: %5", _eventType, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _moneyPrice] call life_fnc_numberText, [_moneyPrice] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;

		if (((_queryResult select 0) + _moneyPrice) >= 0) then {
			_query = format["UPDATE gangs SET bank='%1' WHERE id='%2'", (_queryResult select 0) + _moneyPrice, _gangID];
			[_query, 1] call RDB_fnc_asyncCall;
		};

		private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','1','%3','%4')", _eventType, "SERVER", _moneyPrice, _gangID];
		[_logHistory, 1] call RDB_fnc_asyncCall;
	};
};
