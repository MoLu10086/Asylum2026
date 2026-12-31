// File: TON_fnc_randomHotzone.sqf
// Author: Fitz
// Description: Handles the spawning of hotzones at different illegal areas after fed events

if (SRV_HotzoneActive) exitWith {};

private _zones =[
	"arms_cartel",
	"wongs_cartel",
	"oil_cartel",
	"drug_cartel"
];

SRV_HotzoneActive = true;
publicVariable "SRV_HotzoneActive";

private _marker = "drug_cartel";

//private _marker = selectRandom _zones;
private _flag = switch (_marker) do {
	case "arms_cartel" : {[arms_flag, "Arms Cartel"]};
	case "wongs_cartel" : {[wongs_flag, "Wongs Cartel"]};
	case "oil_cartel" : {[oil_flag, "Oil Cartel"]};
	case "drug_cartel" : {[drug_flag, "Drug Cartel"]};
};
_flag params ["_flagObj","_name"];

private _location = getPos _flagObj;

createMarkerLocal ["hotzone", (getPos _flagObj) ];
"hotzone" setMarkerShapeLocal "ELLIPSE";
"hotzone" setMarkerSizeLocal [300, 300];
"hotzone" setMarkerTypeLocal "mil_dot";
"hotzone" setMarkerBrushLocal "DiagGrid";
"hotzone" setMarkerColorLocal "ColorRed";
"hotzone" setMarkerText "Hotzone";

createMarkerLocal ["hotzone_1", (getPos _flagObj)];
"hotzone_1" setMarkerShapeLocal "ICON";
"hotzone_1" setMarkerTypeLocal "respawn_para";
"hotzone_1" setMarkerSizeLocal [1.3, 1.3];
"hotzone_1" setMarkerColorLocal "ColorBlack";
"hotzone_1" setMarkerText "Hotzone";

format ["-RandomEvent- -LOGGED(%1)- Hotzone event started - flag: ", ASY_Server, _marker] call A3Log;

[format ["A Hotzone has been activated at %1, it will last for 20 minutes.  All kills within the zone give 2x blood money, and the gang who owns the cartel at the end will receive a 300k bonus.", _name], "basic"] remoteExec ["life_fnc_handleMessage", [civilian,west,independent]];

uiSleep 1200;

deleteMarker "hotzone";
deleteMarker "hotzone_1";

private _captureData = _flagObj getVariable ["ga_capData", [0, "Neutral", 0.5]];
_captureData params ["_gangID", "_gangName"];

[format ["The Hotzone has ended, %1 gang has received the bonus for owning the cartel", _gangName], "basic"] remoteExec ["life_fnc_handleMessage", [civilian,west,independent]];

[3, [_gangID, _flagObj, 300000, 0, 0, "Random Hotzone"]] spawn TON_fnc_gangBank;

uiSleep 5;

SRV_HotzoneActive = false;
publicVariable "SRV_HotzoneActive";

format ["-RandomEvent- -LOGGED(%1)- Hotzone event Ended - bonus to Gang: %2:%3", ASY_Server, _gangName, _gangID] call A3Log;
