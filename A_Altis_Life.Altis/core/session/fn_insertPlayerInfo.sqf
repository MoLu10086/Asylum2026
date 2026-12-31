// File: fn_insertPlayerInfo.sqf
// Author: Tonic
// Description: Creates a new player entry in the database
if (life_session_completed) exitWith {}; //Why did this get executed when the client already initialized? Fucking arma...

life_loadingScreenStatus = "The Server Didn't Find Any Info Matching Your UID. Sending Request To Add You...";

[[player, getPlayerUID player, profileName],"RDB_fnc_insertRequest",false,false] spawn life_fnc_MP;
