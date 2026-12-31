//	Author: Jesse "tkcjesse" & Patato
//	Desc: Live feed cameras

params [
	["_camera", -2, [0]]
];
if (_camera isEqualTo -2) exitWith {};

// Destroy camera
if (_camera isEqualTo -1) exitWith {
	life_trafficCam cameraEffect ["terminate", "back"];
    camDestroy life_trafficCam;
    life_trafficCam = nil;
    player switchCamera cameraView;

    ["Security Camera Closed.", "basic"] spawn life_fnc_handleMessage;
};
//Location, Direction, Tilt,
private _locations = [
	[[20700.9, 16622.3,4.75],  348.01,-30], //Jewelry Store (Desk) - 0
	[[20705.3,16618.5,3.885],  39.926,-20], //Jewelry Front Gate - 1
	[[20705.3,16618.5,4.152],  282.05,-20], //Jewelry Back Gate - 2
    [[15960.5,17004.8,12.48],  248.96,-25], //Fed Reserve Gate (W) - 3
    [[16170.7,17012.9,12.501], 102.70,-25], //Fed Reserve Gate (E) - 4
    [[16107.5,16833.2,5.2641], 47.898,-25], //Fed Reserve Gate (SE) - 5
    [[16783.5,13600.4,3.5994], 167.36,-35], // Prison Laptop - 6
    [[14763.9,10736,3.81542],  158.25,-25], // Bank Vault - 7
    [[14792.3,10726.8,4.5219], 230.05,-35], // Bank Back Door - 8
    [[14772.9,10730.8,4.2407], 346.77,-25], // Bank Front Door - 9
    [[14039.6,18759.2,4.1268], 181.14,-20], // Athira Square - 10
    [[3679.47,13158.5,17.955], 210.28,-30], // Kavala Square - 11
    [[25717.5,21392.8,1.6039], 227.60,  0], // Sofia ATM - 12
    [[16739.4,12496.7,5.8656], 30.123,-20]  // Pyrgos Square 13
];

private _tilt = ((_locations select _camera) select 2);
life_trafficCam = "camera" camCreate ((_locations select _camera) select 0);
life_trafficCam camSetFov 0.7;
life_trafficCam setDir ((_locations select _camera) select 1);
[life_trafficCam, _tilt, 0] call BIS_fnc_setPitchBank;
life_trafficCam camCommit 0;
life_trafficCam switchCamera "INTERNAL";


["Press 4 to close the camera.", "basic"] spawn life_fnc_handleMessage;
