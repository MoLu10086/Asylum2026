// File: fn_getOwnedTurfs.sqf
// Author: WitZ
// Description: Return all owned turfs by for the player's gang
params [
	["_type", "ALL", [""]]
];

private _turfArray = [];
private _gangID = life_gang_data param [0, -1];

{
	private _turfData = _x getVariable ["ga_turf_data", [-5, "Unknown", false]];
	private _turfGangId = _turfData param [0, -5];

	if (_gangID isEqualTo _turfGangID) then {
		private _turfName = switch (str _x) do {
			case "rodo_flag": {"rodo"};
			case "syrta_flag": {"syrta"};
			case "panagia_flag": {"panagia"};
			case "zaros_flag": {"zaros"};
			//case "pstash_flag": {"pstash"};
			//case "astash_flag": {"astash"};
			//case "kstash_flag": {"kstash"};

			default {"whut"};
		};

		_turfArray pushBack _turfName;
	};
} forEach [rodo_flag, syrta_flag, panagia_flag, zaros_flag];

_turfArray;