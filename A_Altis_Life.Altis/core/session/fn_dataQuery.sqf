// File: fn_dataQuery.sqf
// Author: Tonic
// Description: Starts the 'authentication' process and sends a request out to the server to check for player information.

if (life_session_completed) exitWith {};

life_loadingScreenStatus = format ["Sending Server Request For %1 (%2)", profileNameSteam, profileName];

[[player, playerSide], "RDB_fnc_queryRequest", false, false] call life_fnc_MP;
