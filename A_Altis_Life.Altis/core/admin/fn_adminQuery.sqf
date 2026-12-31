// File: fn_adminQuery.sqf
// Author: Tonic
// Description: Starts the query on a player.

disableSerialization;
private _display = findDisplay 12900;
private _text = _display displayCtrl 12944;
(_display displayCtrl 12913) ctrlSetStructuredText parseText ""; // Drop the previous player's MyAsylum link
private _info = lbData [12901, lbCurSel 12901];

_info = missionNamespace getVariable _info;
if (isNil "_info") exitWith {_text ctrlSetText "Player no longer exists?";};
if (isNull _info) exitWith {_text ctrlSetText "Player no longer exists?";};

[[player],"life_fnc_adminPlayerQuery",_info,false] spawn life_fnc_MP;
_text ctrlSetText "Querying player...";
