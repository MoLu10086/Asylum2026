// File: initServer.sqf
// Description: Starts the initialization of the server.

// Check that it's the server
if !(_this select 0) exitWith {};

bis_fnc_drawMinefields_active = true;

// Broadcast this first
ASY_worldName = switch (worldName) do {
    case ("blud_vidda"): {"Vidda"};
    case ("chernarus"): {"Chernarus Autumn"};
    case ("sara"): {"Sahrani"};
    case ("zargabad"): {"Zargabad"};
    case ("utes"): {"Utes"};
    default {worldName};
};
publicVariable "ASY_worldName";

ASY_Server = switch (profileName) do {
	case "AsylumServer1": {1};
	case "AsylumServer2": {2};
	case "AsylumServer3": {3};
	case "AsylumServer4": {4};
	default {1};
};
publicVariable "ASY_Server";

if (ASY_Server isEqualTo 2) then {
	switch (ASY_worldName) do {
		case ("Vidda"): {[] call life_fnc_mapDataVidda};
	    case ("Chernarus Autumn"): {[] call life_fnc_mapDataChernarus};
	    case ("Sahrani"): {[] call life_fnc_mapDataSahrani};
        case ("Zargabad"): {[] call life_fnc_mapDataZargabad};
        case ("Utes"): {[] call life_fnc_mapDataUtes};
        case ("Malden"): {[] call life_fnc_mapDataMalden};
	    default {[] call life_fnc_mapDataAltis};
	};
} else {
	[] call life_fnc_mapData;
};

{
	_x params ["", "", "", "", "_xIsServer"];
	if (_xIsServer) then {
		_x spawn life_fnc_createVehicleLocal;
	};
} forEach (allLocalMapEntities);

[] spawn compile PreprocessFileLineNumbers "\life_server\init.sqf";