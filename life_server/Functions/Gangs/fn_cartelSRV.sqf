// File: fn_cartelSRV.sqf
// Author: Solarmender
// Description: Handles serverside cartel logic

// mode: 0 - Add money to cartel cache, 1 - Payout money for specific cartel, 2 - Payout money for all cartels, 3 - Log when cartel is capped fully
// cartelID: 0 - arms, 1 - drug, 2 - oil, 3 - wongs

params [
	["_mode", 0, [0]],
	["_cartelID", -1, [0]],
	["_moneyToAdd", -1, [0]],
	["_gangID", -1, [0]],
	["_flagObject", objNull, [objNull]],
	["_newGangID", -1, [0]]
];

switch (_mode) do {
	case 0: {
		private _rounded = round _moneyToAdd;

		if (_rounded > 0) then {
			uiSleep round(random(3));
			uiSleep round(random(6));
			uiSleep round(random(3));

			SRV_cartelTaxCache set [_cartelID, (SRV_cartelTaxCache select _cartelID) + _rounded];
		};
	};

	case 1: {
		// Function is called at the same time by everyone in a cartel when capped. Have to randomize here too
		uiSleep round(random(3));
		uiSleep round(random(6));
		uiSleep round(random(3));

		[_newGangID, _flagObject] call TON_fnc_changeGangFlag;

		private _change = SRV_cartelTaxCache select _cartelID;

		if (_gangID isEqualTo -1 || _change < 1000) exitWith {};

		SRV_cartelTaxCache set [_cartelID, 0];

		_query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangID];
		_queryResult = [_query, 2] call RDB_fnc_asyncCall;

		if (_queryResult isEqualTo []) exitWith {};

		private _cartelName = switch (_cartelID) do {
			case 0: {"Arms"};
			case 1: {"Drug"};
			case 2: {"Oil"};
			case 3: {"Wongs"};
		};
		
		format ["-GANGBANK(CARTELS)- %1 Cartel deposited funds to gang. Previous Gang funds: $%2, New Gang funds: $%3, Total Change: $%4, GangID: %5", _cartelName, [_queryResult select 0] call life_fnc_numberText, [(_queryResult select 0) + _change] call life_fnc_numberText, [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;

		_query = format["UPDATE gangs SET bank='%1' WHERE id='%2'", (_queryResult select 0) + _change, _gangID];
		[_query, 1] call RDB_fnc_asyncCall;

		private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','1','%3','%4')", format ["%1 Cartel", _cartelName], "SERVER", _change, _gangID];
		[_logHistory, 1] call RDB_fnc_asyncCall;
	};

	case 2: {
		{
			private _cartelID = (_x getVariable ["ga_capData", [0,"Neutral",-1]]) select 0;
			[1, _forEachIndex, -1, _cartelID] spawn TON_fnc_cartelSRV;
		} forEach [arms_flag, drug_flag, oil_flag, wongs_flag];
	};

	case 3: {
		// Refactor this after clientside cartel logic is rewritten
		uiSleep round(random(3));
		uiSleep round(random(6));
		uiSleep round(random(3));
		private _capTime = time;
		if (_capTime - (SRV_lastCartelCap select _cartelID) < 60) exitWith {};

		SRV_lastCartelCap set [_cartelID, _capTime];

		private _cartelName = switch (_cartelID) do {
			case 0: {"Arms"};
			case 1: {"Drug"};
			case 2: {"Oil"};
			case 3: {"Wongs"};
		};

		format ["-CARTEL- %1 Cartel was captured. GangID: %2", _cartelName, _gangID] call TON_fnc_diagLog;
	};
};
