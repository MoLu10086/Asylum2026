// Author: Tonic edited by Infamous to include persistent temp house keys
// Description: A short function for telling the player to add a vehicle to his keychain.

params [
	["_vehicle",objNull,[objNull]],
	["_giver",objNull,[objNull]]
];

// this is called before life_vehicles is init so we must wait
waitUntil {!isnil "life_vehicles"};
if (isNull _vehicle) exitWith {};

if !(_vehicle in life_vehicles) then {
	life_vehicles pushBack _vehicle;

	// if is a house
	if (_vehicle isKindOf "House_F") then {
		//if session ID isnt up to date, update it
		if !(ASY_SessionID isEqualTo (profileNamespace getVariable ["asyv_lastSessionID", "0"])) then {profileNamespace setVariable ["asyv_lastSessionID", ASY_SessionID];};

		// save temp house keys in profileNameSpace(doesnt matter if manipulated; cross checks with house vars to make sure they're meant to have keys(in initplayerlocal))
		private _tempHouseKeys = profileNamespace getVariable ["asyv_tempHouseKeys", []];
		_tempHouseKeys pushBackUnique (getPos _vehicle);

		profileNamespace setVariable ["asyv_tempHouseKeys", _tempHouseKeys];
		saveProfileNamespace;
	};
};

if (!isNil "_giver" && !(isNull _giver)) then {
	private _name = getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName");
	[format ["%1 has given you keys for a %2", name _giver, _name], "basic"] spawn life_fnc_handleMessage;
};
