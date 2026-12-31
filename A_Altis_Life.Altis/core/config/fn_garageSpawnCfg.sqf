// File: fn_garageSpawnCfg.sqf
// Author: Jesse "tkcjesse"
// Returns back the spawn for player owned garages so we know where to put the vehicle
params [
	["_house", "", [""]]
];
if (_house isEqualTo "") exitWith {[]};


private _return = switch (_house) do {
	case "Land_i_Garage_V1_F": {[0,0,0]};
	case "Land_i_Garage_V2_F": {[0,0,0]};
	case "Land_i_Garage_V1_dam_F": {[0,0,0]};
	case "Land_i_Garage_V2_dam_F": {[0,0,0]};
	case "Land_i_Shed_Ind_F": {[0,0,0]};
	default {[]};
};

_return;