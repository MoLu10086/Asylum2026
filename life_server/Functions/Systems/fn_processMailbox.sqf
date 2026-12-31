// File: fn_processMailbox.sqf
// Author: Jesse "tkcjesse"

params [
	["_player",objNull,[objNull]],
	["_uid","",[""]]
];

if (_uid isEqualTo "" || isNull _player) exitWith {};
if !(_uid isEqualTo (getPlayerUID _player)) exitWith {
	(format ["-PID_SPOOF- Provided: %1 -- Server: %2", _uid, getPlayerUID _player]) call A3Log;
};

private _queryResult = [format ["SELECT id, value, type, classname, qty, fromName FROM mailbox WHERE pid='%1' AND active='1'",_uid], 2, true] call RDB_fnc_asyncCall;
if (count _queryResult isEqualTo 0) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[["You have no cash in your mailbox at this time.","basic"],"life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
	};
};

{
	_x params ["_id", "_value", "_type", "_classname", "_qty", "_fromName"];
	switch (_type) do {
		case 1: {
			// House Sale
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account for a house sale while you were offline!", [_value] call life_fnc_numberText], "basic"],"life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from their mailbox from a property sale.", [_value] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		};

		case 2: {
			// Admin Compensation
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account by an administrator from a compensation request!", [_value] call life_fnc_numberText], "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from their mailbox from administrator compensation.", [_value] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;

			["compmoneyreceived", floor _value] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
		};

		case 3: {
			// Exchange sale/comp
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account from the Asylum Exchange!", [_value] call life_fnc_numberText], "exchange"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOXEXCHANGE-", format ["Claimed $%1 from their mailbox via the Asylum Exchange. Info: (%2)(%3)", [_value] call life_fnc_numberText, _classname, _fromName], ASY_Server], 1] spawn RDB_fnc_asyncCall;
			format ["-EXCHANGEMAILBOX- (%1)(%2) Claimed $%3 from their mailbox via the Asylum Exchange. Info: (%4)(%5)", _uid, name _player, [_value] call life_fnc_numberText, _classname, _fromName] call A3Log;
			["exchangemoneysold", floor _value] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
		};

		case 4: {
			// Giveaway
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account from an Asylum Giveaway!", [_value] call life_fnc_numberText], "giveaway"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from their mailbox from an asylum giveaway", [_value] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
			["giveawaymoneywon", floor _value] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
		};

		case 5: {
			// Gang bank money transfer
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account from a gang bank wiretransfer!", [_value] call life_fnc_numberText], "weppurchase"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from a gang bank wiretransfer", [_value] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
			["gbtransferreceived", floor _value] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
		};

		case 6: {
			// Domination paycheck
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account from Domination!", [_value] call life_fnc_numberText], "domination"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};
			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from %2", [_value] call life_fnc_numberText, _classname], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		};

		case 7: {
			// Website Prize - Cash
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[2, _value, "ProcessMailbox"],"life_fnc_adjustMoney", remoteExecutedOwner, false] spawn life_fnc_MP;
				[[format ["$%1 has been added to your bank account from a website prize!", [_value] call life_fnc_numberText], "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
			};

			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed $%1 from their mailbox from a website prize.", [_value] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
			["websiteprizecash", floor _value] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
		};

		case 8: {
			// Website Prize - Virtual Item
			if !(remoteExecutedOwner isEqualTo 0) then {
				[[format ["%1x %2 has been added to your Asylum Exchange Storage from a website prize! Go to the Asylum Exchange to claim it.", _qty, _classname], "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
				private _insertQuery = format ["INSERT INTO exchange_storage (purchaserUID, soldFromUID, itemClassname, Quantity, isVirtualItem, sellingPricePer) VALUES ('%1', '%2', '%3', '%4', '1', '%5')", str _uid, str "76561198990000001", str _classname, _qty, 0];
				[_insertQuery, 1] call RDB_fnc_asyncCall;
			};

			[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed %1x %2 from their mailbox from a website prize.", _qty, _classname], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		};

		case 9: {
			// Website Prize - Vehicle
			if (isClass (configFile >> "CfgVehicles" >> _classname)) then {
				private _plate = round (random 999998);
				private _vehType = switch (true) do {
					case (_classname isKindOf ["Car", configFile >> "CfgVehicles"]): {"Car"};
					case (_classname isKindOf ["Tank", configFile >> "CfgVehicles"]): {"Car"};
					case (_classname isKindOf ["Air", configFile >> "CfgVehicles"]): {"Air"};
					case (_classname isKindOf ["Ship", configFile >> "CfgVehicles"]): {"Ship"};
					default {"Car"};
				};

				private _mods = [[0,0,0,0,0,0,0,0,0]] call RDB_fnc_mresArray;
				private _insertQuery = format ["INSERT INTO vehicles (side, classname, type, pid, alive, active, virt_inv, color, plate, phys_inv, mods) VALUES ('civ', '%1', '%2', '%3', '1', '0','""[[],0]""', '0', '%4','""[[],0]""','%5')", _classname, _vehType, _uid, _plate, _mods];
				[_insertQuery, 1] call RDB_fnc_asyncCall;

				if !(remoteExecutedOwner isEqualTo 0) then {
					[[format ["A %1 has been added to your garage from a website prize! Plate: %2", getText (configFile >> "CfgVehicles" >> _classname >> "displayName"), _plate], "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
				};

				[format ["UPDATE mailbox SET active='0' WHERE id='%1'", _id], 1] call RDB_fnc_asyncCall;
				[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, name _player, "-MAILBOX-", format ["claimed a %1 (plate %2) from their mailbox from a website prize.", _classname, _plate], ASY_Server], 1] spawn RDB_fnc_asyncCall;
			} else {
				(format ["-MAILBOXINVALID- %1 (%2) has an invalid vehicle classname '%3' in mailbox id %4 - leaving row active for admin review.", _uid, name _player, _classname, _id]) call A3Log;
			};
		};

		default {};
	};

	uiSleep 2;
} forEach _queryResult;
