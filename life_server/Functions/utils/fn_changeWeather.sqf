// File: fn_changeWeather.sqf
params [
	["_playerObject", objNull, [objNull]],
	["_function", "", [""]]
];

if (isNull _playerObject) exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_playerObject] call TON_fnc_isAdmin) exitWith {};

switch (_function) do
{
	case "snow": {

		profileNameSpace setVariable ["snowEnabled", true];

		[
			"a3\data_f\snowflake4_ca.paa", // rainDropTexture
			4, // texDropCount
			0.01, // minRainDensity
			25, // effectRadius
			0.05, // windCoef
			2.5, // dropSpeed
			0.5, // rndSpeed
			0.5, // rndDir
			0.07, // dropWidth
			0.07, // dropHeight
			[1, 1, 1, 0.75], // dropColor
			0.0, // lumSunFront
			0.2, // lumSunBack
			0.5, // refractCoef
			0.5, // refractSaturation
			true, // snow
			false // dropColorStrong
		]
		call BIS_fnc_setRain;

		if !(remoteExecutedOwner isEqualTo 0) then {
			["Weather has been set to snow!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
		};

		["-ADMINACTION-", _playerObject, name _playerObject, "changed weather to snow"] spawn TON_fnc_logIt;
	};
	case "rain": {

		profileNameSpace setVariable ["snowEnabled", false];

		[] call BIS_fnc_setRain;

		if !(remoteExecutedOwner isEqualTo 0) then {
			["Weather has been set to rain!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
		};

		["-ADMINACTION-", _playerObject, name _playerObject, "changed weather to rain"] spawn TON_fnc_logIt;
	};
	default {
		if !(remoteExecutedOwner isEqualTo 0) then {
			["Unknown weather type!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
		};
	};
};
