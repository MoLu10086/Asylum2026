// File: fn_dominationEvent.sqf
// Author: ObiWoki
// Description: Domination vehicle checks to see outside of zone

params [
	["_caseType", "", [""]],
	["_vehicle", objNull, [objNull]]
];

switch (_caseType) do {
	case ("initLoop"): {
		[] spawn {
			uiSleep 5;
			private _dominationPolygon = (SRV_dominationEvent select 4);
			while {SRV_dominationEvent select 0} do {
				{
					if (isNull _x || (damage _x >= 1)) then {SRV_strifeDominationVehicles deleteAt _forEachIndex;};
					if !(_x inPolygon _dominationPolygon) then {["handleRemoval", _x] spawn TON_fnc_SRVHandleStrifeVehicles;};
				} forEach SRV_strifeDominationVehicles;
				uiSleep 5;
			};


			uiSleep 3;
			{
				private _driverObject =  driver _vehicle;
				if !(isNull _driverObject) then {
					[format ["Hey soldier, your vehicle has been brought back to the garage because domination ended!"], "dom_event_short"] remoteExec ["life_fnc_handleMessage", driver _vehicle];
				};
				deleteVehicle _x;
			} forEach SRV_strifeDominationVehicles;
		};
	};
	case ("addVehicle"): {
		if (isNull _vehicle) exitWith {};
		SRV_strifeDominationVehicles pushBack _vehicle;
	};
	case ("handleRemoval"): {
		private _driverObject =  driver _vehicle;
		if !(isNull _driverObject) then {
			[format ["What are you doing soldier! You left the zone, Turn around immediately or else your vehicle will explode! I'll give you 3 seconds"], "dom_event_short"] remoteExec ["life_fnc_handleMessage", driver _vehicle];
		};
		uiSleep 3;
		if !(_vehicle inPolygon (SRV_dominationEvent select 4) && !(isNull _vehicle)) then {_vehicle setDamage 1;};
	};
};