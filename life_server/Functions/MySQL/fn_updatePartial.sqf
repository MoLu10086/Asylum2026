// File: fn_updatePartial.sqf
// Author: Tonic
// Description: Takes partial data of a player and updates it, this is meant to be less network intensive towards data flowing through it for updates.

params [
	["_playerObject", objNull, [objNull]],
	["_side", sideUnknown, [sideUnknown]],
	["_uid", "", [""]],
	["_mode", -1, [0]],
	"_value",
	"_value2"
];

if (isNull _playerObject || _uid isEqualTo "" || _side isEqualTo sideUnknown) exitWith {};

private _uid = if (getPlayerUID _playerObject isEqualTo "") then {_playerObject getVariable ["ga_steamid", ""]} else {getPlayerUID _playerObject};
if (_uid isEqualTo "" || _side isEqualTo sideUnknown) exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _query = "";
private _gearColumn = switch (true) do {
	case ((ASY_Server isEqualTo 1) && (_side isEqualTo civilian)): {"civ_gear"};
	case ((ASY_Server isEqualTo 1) && (_side isEqualTo west)): {"cop_gear"};
	case (_side isEqualTo independent): {"med_gear"};
	case ((ASY_Server isEqualTo 2) && (_side isEqualTo civilian)): {"dom_gear"};
	case ((ASY_Server isEqualTo 2) && (_side isEqualTo west)): {"srt_gear"};
	default {"civ_gear"};
};

switch (_mode) do {
	case 0: {
		if (_value >= 100000000) exitWith {};

		format ["Partial Sync (Cash) - %1 - %2 - Cash: %3 - Position: %4", _uid, _side, [_value] call life_fnc_numberText, getPos _playerObject] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_numberSafe;
		_query = format ["UPDATE players SET cash='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 1: {
		if (_value >= 1000000000) exitWith {};

		format ["Partial Sync (Bank) - %1 - %2 - Bank: %3 - Position: %4", _uid, _side, [_value] call life_fnc_numberText, getPos _playerObject] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_numberSafe;
		_query = format ["UPDATE players SET bankacc='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 2: {
		// License related and load-bearing - leave it in place.
		for "_i" from 0 to (count _value) -1 do {
			_bool = [(_value select _i) select 1] call RDB_fnc_bool;
			_value set [_i, [(_value select _i) select 0, _bool]];
		};
		_value = [_value] call RDB_fnc_mresArray;
		_query = switch (_side) do {
			case west: {format ["UPDATE players SET cop_licenses='%1' WHERE playerid='%2'", _value, _uid]};
			case civilian: {format ["UPDATE players SET civ_licenses='%1' WHERE playerid='%2'", _value, _uid]};
			case independent: {format ["UPDATE players SET med_licenses='%1' WHERE playerid='%2'", _value, _uid]};
		};
	};

	case 3: {
		format ["Partial Sync (Gear) - %1 - %2 - Gear: %3", _uid, _side, _value] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_mresArray;
		_query = switch (_side) do {
			case west: {format ["UPDATE players SET %3='%1' WHERE playerid='%2'", _value, _uid, _gearColumn]};
			case civilian: {format ["UPDATE players SET %3='%1' WHERE playerid='%2'", _value, _uid, _gearColumn]};
			case independent: {format ["UPDATE players SET med_gear='%1' WHERE playerid='%2'", _value, _uid]};
		};
	};

	case 4: {
		_value = [_value] call RDB_fnc_mresArray;
		_value2 = [_value2] call RDB_fnc_numberSafe;
		_query = switch (_side) do {
			case west: {format ["UPDATE players SET cop_talents='%1', cop_exp='%2' WHERE playerid='%3'", _value, _value2, _uid]};
			case civilian: {format ["UPDATE players SET civ_talents='%1', civ_exp='%2' WHERE playerid='%3'", _value, _value2, _uid]};
			case independent: {format ["UPDATE players SET med_talents='%1', med_exp='%2' WHERE playerid='%3'", _value, _value2, _uid]};
		};
	};

	case 5: {
		_query = format ["UPDATE players SET arrested='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 6: {
		if (_value >= 100000000) exitWith {};
		if (_value2 >= 1000000000) exitWith {};

		format ["Partial Sync (Cash/Bank) - %1 - %2 - Cash: %3 - Bank: %4 - Position: %5", _uid, _side, [_value] call life_fnc_numberText, [_value2] call life_fnc_numberText, getPos _playerObject] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_numberSafe;
		_value2 = [_value2] call RDB_fnc_numberSafe;
		_query = format ["UPDATE players SET cash='%1', bankacc='%2' WHERE playerid='%3'", _value, _value2, _uid];
	};

	case 7: {
		_query = format ["UPDATE players SET achieve='%1' WHERE playerid='%2'", _value, _uid]
	};

	case 8: {
		if !(_value isEqualType createHashMap) exitWith {};

		private _chargeIdentifiers = ["getChargeIdentifiers"] call life_fnc_wantedChargesConfig;

		private _columnUpdates = _chargeIdentifiers apply {
			private _chargeCount = _value getOrDefault [_x, 0];

			format ["%1 = '%2'", _x, _chargeCount];
		};

		private _updateString = _columnUpdates joinString ", ";
		private _wantedAmount = [_value] call life_fnc_getWantedAmount;

		private _sideString = [_side] call life_fnc_sideString;
		_query = format ["UPDATE player_charges SET wanted_amount = %1, %2 WHERE playerid='%3' AND side = '%4'", _wantedAmount, _updateString, _uid, _sideString];
	};

	case 9: {
		// Default to [] so a missing/wrong-typed element 4 fails the count check below. A non-empty
		// default would pass any length test and overwrite the player's stats with placeholder values.
		_value = param [4, [], [[]]];

		if !((count _value) isEqualTo 17) exitWith {
			_query = "";
			format ["-STATSYNC- Rejected stats array for %1 (%2) - expected 17 elements, got %3: %4", _uid, _side, count _value, _value] call TON_fnc_diagLog;
		};

		if ((_value findIf {!(_x isEqualType 0)}) isNotEqualTo -1) exitWith {
			_query = "";
			format ["-STATSYNC- Rejected stats array for %1 (%2) - non-numeric element: %3", _uid, _side, _value] call TON_fnc_diagLog;
		};

		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET stats='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 10: {
		if (ASY_Server isEqualTo 2) exitWith {}; // Dont sync pos on dom
		_value = param [4,[],[[]]];
		format ["Partial Sync (Pos) - %1 - %2 - %3", _uid, _side, _value] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET coords='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 11: {
		_value = [[[],[],[],["U_C_Poloshirt_blue",[]],[],[],"","",[],["ItemMap","","","ItemCompass","ItemWatch",""]],[[],0],[-1,-1]];
		_value = [_value] call RDB_fnc_mresArray;
		_value2 = [[]] call RDB_fnc_mresArray;
		if (ASY_Server isEqualTo 1) then {
			_query = format ["UPDATE players SET cash='0', %4='%1', coords='%2' WHERE playerid='%3'", _value, _value2, _uid, _gearColumn];
		} else {
			_query = format ["UPDATE players SET cash='0', %4='%1' WHERE playerid='%3'", _value, _value2, _uid, _gearColumn];
		};
		format ["Partial Sync (Civ Death) - %1 - %2", _uid, _side] call TON_fnc_diagLog;
	};

	case 12: {
		_value = [[["SMG_05_F","","","optic_ACO_grn_smg",["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",30],[],""],["U_Rangemaster",[]],["V_Rangemaster_belt",[["30Rnd_9x21_Mag",1,30],["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],[[],0],[-1,-1]];
		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET cash='0', %3='%1' WHERE playerid='%2'", _value, _uid, _gearColumn];
		format ["Partial Sync (Cop Death) - %1 - %2", _uid, _side] call TON_fnc_diagLog;
	};

	case 13: {
		_value = [[[],[],[],["U_Marshal",[]],[],["B_Messenger_Black_F",[]],"","G_Respirator_white_F",[],["ItemMap","ItemGPS","","","","Integrated_NVG_F"]],[[],0],[-1,-1]];
		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET cash='0', med_gear='%1' WHERE playerid='%2'", _value, _uid];
		format ["Partial Sync (Medic Death) - %1 - %2", _uid, _side] call TON_fnc_diagLog;
	};

	case 14: {
		_value2 = [_value2] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET honor='%1', honor_talents='%2' WHERE playerid='%3'", _value, _value2, _uid];
	};

	case 15: {
		_query = format ["UPDATE players SET title='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 16: {
		_value2 = [_value2] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET prestige='%1', prestige_talents='%2' WHERE playerid='%3'", _value, _value2, _uid];
	};

	// UNDERCOVER GEAR ONLY!!!
	case 17: {
		format ["Partial Sync (Gear) - %1 - %2 (Undercover) - Gear: %3", _uid, _side, _value] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET undercover_gear='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 18: {
		format ["Partial Sync (Blood Money) - %1 - %2 - Blood Money: %3 - Position: %4", _uid, _side, [_value] call life_fnc_numberText, getPos _playerObject] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_numberSafe;
		_query = format ["UPDATE players SET bloodmoney='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 19: {
		_query = switch (_side) do {
			case west: {format ["UPDATE players SET cop_title='%1' WHERE playerid='%2'", _value, _uid]};
			case civilian: {format ["UPDATE players SET civ_title='%1' WHERE playerid='%2'", _value, _uid]};
			case independent: {format ["UPDATE players SET med_title='%1' WHERE playerid='%2'", _value, _uid]};
			default {""};
		};
	};

	case 20: {
		_value = [(parseSimpleArray _value)] call RDB_fnc_mresArray;
		_value2 = [(parseSimpleArray _value2)] call RDB_fnc_mresArray;
		format ["Partial Sync (Quests) - %1 - Completed Seas Quests: %2 - Seas Quests Progress: %3", _uid, _value, _value2] call TON_fnc_diagLog;
		_query = format ["UPDATE players SET completed_quests='%1', progress_quests='%2' WHERE playerid='%3'", _value, _value2, _uid];
	};

	case 21: {
		_value = [_value] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET gov_data='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 22: {
		_value = [_value] call RDB_fnc_numberSafe;
		_value2 = [_value2] call RDB_fnc_mresArray;
		_query = format ["UPDATE players SET infamy='%1', infamy_talents='%2' WHERE playerid='%3'", _value, _value2, _uid];
	};

	case 23: {
		// Medic prestige
	};

	case 24: {
		_query = format ["UPDATE players SET new_player='0' WHERE playerid='%1'", _uid];
	};

	case 25: {
		if (_value >= 1000000000) exitWith {};
		format ["Partial Sync (MoneyPrestige) - %1 - %2 - Bank: %3 - Position: %4", _uid, _side, [_value] call life_fnc_numberText, getPos _playerObject] call TON_fnc_diagLog;
		_value = [_value] call RDB_fnc_numberSafe;
		_query = format ["UPDATE players SET money_prestige='%1' WHERE playerid='%2'", _value, _uid];
	};

	case 26: {
		// Money sink tier. Bounded here as well as on the client so a forged packet cannot
		// write an arbitrary tier, and never lowered -- tiers are bought in order and kept.
		if !(_value isEqualType 0) exitWith {};
		private _tier = round _value;
		if (_tier < 0 || _tier > (["getMaxTier"] call life_fnc_moneySinkCfg)) exitWith {
			format ["-MONEYSINK- Rejected tier %1 for %2 (%3)", _value, _uid, _side] call TON_fnc_diagLog;
		};

		format ["Partial Sync (MoneySink) - %1 - %2 - Tier: %3", _uid, _side, _tier] call TON_fnc_diagLog;
		_query = format ["UPDATE players SET money_sink_tier='%1' WHERE playerid='%2' AND money_sink_tier < '%1'", _tier, _uid];
	};
};

if (_query isEqualTo "") exitWith {};
[_query, 1] call RDB_fnc_asyncCall;
