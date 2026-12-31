// File: fn_storageLockerSRV.sqf
// Author: WitZ
// Description: Small storage lockers for players.
params [
	["_mode", "", [""]],
	["_dataArray", [], [[]]]
];

switch (_mode) do {
	case "fetchLocker": {
		_dataArray params [
			["_pid", "", [""]],
			["_object", objNull, [objNull]],
			["_side", "", [""]]
		];

		if (_pid isEqualTo "") exitWith {};
		if (_side isEqualTo "") exitWith {};
		if (isNull _object) exitWith {};

		private _query = format ["SELECT virt_inv, phys_inv, virt_cap, phys_cap FROM storage_lockers WHERE pid='%1' AND side = '%2'", _pid, _side];
		private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

		if (_queryResult isEqualType "" || count _queryResult isEqualTo 0) then {
			_query = format ["INSERT INTO storage_lockers (pid, virt_inv, phys_inv, side) VALUES('%1', '""[[],0]""', '""[[],0]""', '%2')", _pid, _side];
			[_query, 1] call RDB_fnc_asyncCall;

			[["init", [_pid, [[], 0], [[], 0], 100, 100]], "life_fnc_storageLocker", _object, false] spawn life_fnc_MP;
		} else {
			private _vInv = [_queryResult select 0] call RDB_fnc_mresToArray;
			private _pInv = [_queryResult select 1] call RDB_fnc_mresToArray;
			if (_vInv isEqualType "") then {_vInv = parseSimpleArray _vInv};
			if (_pInv isEqualType "") then {_pInv = parseSimpleArray _pInv};

			[["init", [_pid, _vInv, _pInv, _queryResult select 2, _queryResult select 3]], "life_fnc_storageLocker", _object, false] spawn life_fnc_MP;
		};
	};

	case "update": {
		_dataArray params [
			["_object", objNull, [objNull]],
			["_virt", [[], 0], [[]]],
			["_phys", [[], 0], [[]]],
			["_virtCap", 100, [0]],
			["_physCap", 100, [0]]
		];

		if ([_object, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		// Clean out nils
		private _cleanItemArray = [];
		_virt params ["_itemArray", "_totalItemCount"];

		{ if (!isNil "_x") then { _cleanItemArray pushBack _x }; } forEach _itemArray;
		_virt set [0, _cleanItemArray];

		// Prepare to store in the database
		_virt = [_virt] call RDB_fnc_mresArray;
		_phys = [_phys] call RDB_fnc_mresArray;

		private _side = [side _object] call life_fnc_sideString;

		private _query = format["UPDATE storage_lockers SET virt_inv='%3', phys_inv='%4', virt_cap='%5', phys_cap='%6' WHERE pid='%1' AND side='%2'", getPlayerUID _object, _side, _virt, _phys, _virtCap, _physCap];
		format ["-SRVSTORAGELOCKER- %1 - POS: %2 - %3 - %4", getPlayerUID _object, getposATL _object, _virt, _phys] call A3Log;

		// Send to extDB3
		[_query, 1] call RDB_fnc_asyncCall;
	};

	default {};
};