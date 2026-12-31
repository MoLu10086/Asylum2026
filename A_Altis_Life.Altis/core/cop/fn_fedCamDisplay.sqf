// File: fn_fedCamDisplay.sqf
// Author: Patato & Mitch
// Displays a security cam-like feed via PiP to a display.

params [
    "_Object",
    "_location"
];

if (!isPiPEnabled) exitWith {["Turn on PIP in settings!", "basic"] spawn life_fnc_handleMessage;};

// Location, Target
private _camPositions = [
    ["Jewel1",   [20705.3,16618.5,3.9],  [20727,16642,0]], //Front
    ["Jewel2",   [20705.3,16618.5,4.2],  [20681,16625,0]], //Back
    ["Jewel3",   [20701.8,16646.5,7.9],  [20824,16695,0]], //Roof
    ["Bank1",    [14766.3,10870.9,19],   [14844,10963,0]], //Construction
    ["Bank2",    [14808.9,10721.9,9.6],  [14768,10715,0]], //Back Entrance
    ["Bank3",    [14802.4,10724.8,4.2],  [14805,10741,0]], //Hallway
    ["Mental1",  [24093.3,15551.8,23],   [24085,15609,0]], //Chapal
    ["Mental2",  [24065.7,15519.9,7.9],  [24043,15519,0]], //Back Entrance
    ["Mental3",  [24135.3,15542.1,8.6],  [24097,15520,0]], //Loot
    ["Evidence1",[20867.9,19264.1,20],   [20846,19256,0]], //Back
    ["Evidence2",[20943.4,19278.1,26.5], [20930,19245,0]], //Dome Door
    ["Evidence3",[20943.3,19278.9,26.5], [20934,19317,0]], //North Gate
    ["Prison1",  [16774.9,13590.2,7.8],  [16760,13576,0]], //South
    ["Prison2",  [16519.6,13169.3,30],   [16561,13247,15]], //Side Bridge
    ["Prison3",  [16744,13637.5,15.5],   [16760,13660,0]], //Yard
    ["Reserve1", [16136.8,16911.4,10],   [16106,16956,0]], //Fuel Silo
    ["Reserve2", [16217.4,17051.2,5],    [16164,16906,0]], //NE Gate
    ["Reserve3", [16012.3,16881.1,5],    [16050,16868,0]], //SE Gate
    ["Air1",     [15282.9,17492.5,5],    [15288,17514.2,0]], //Gas Station
    ["Air2",     [15162,17368,6.5],      [15154,17365,0]], //W Gate
    ["Air3",     [15220.2,17309.7,5],    [15218,17298,0]], //E Gate
    ["Air4",     [15224.5,17330.9,4],    [15217,17333,0.5]], //Holding Cell
    ["Air5",     [15960.5,17004.8,12.5], [15932,16994,0]], //FED W
    ["Air6",     [16170.7,17012.9,12.5], [16211,17004,0]], //FED E
    ["Air7",     [16107.5,16833.2,5.2],  [16121,16840,0]], //FED SE
    ["Athira1",  [14009.6,18706.8,7],    [14034,18725,0]], //Athira Square
    ["Athira2",  [13806.8,18979.4,9],    [13822,18979,0]], //HQ Heli Pad
    ["Athira3",  [13802.4,18926.9,6],    [13810,18929,0]], //Gate
    ["Athira4",  [13770,18926.4,6],      [13785,18936,0]],//Vehicle Garage
    ["Pyrgos1",  [16793.1,12587.8,8.3],  [16766,12539,-10]], //Pyrgos Square
    ["Pyrgos2",  [17485.8,13208.2,16],   [17505,13199,0]], //Front Gate
    ["Pyrgos3",  [17322.5,13186.3,16],   [17360,13199,0]], //Yard
    ["Pyrgos4",  [17417.6,13124,4],      [17425,13122,0.5]], //Holding Cell
    ["Pyrgos5",  [16796.5,13609.9,7],    [16805,13579,0]], //Prison Gate
    ["Pyrgos6",  [16747.4,13656.7,4],    [16745,13659,2]], //Execution Chair
    ["Pyrgos7",  [16789.5,13617.9,6],    [16794,13613,3]], //Prison Stairs
    ["Kavala1",  [3333.6,12946.7,4],     [3339,12966,0]], //Front Gate
    ["Kavala2",  [3282.3,12963.6,2],     [3333,12963,0]], //ATM Machine
    ["Kavala3",  [3250.3,12957,18],      [3186,12901,0]], //Heli Pad
    ["Kavala4",  [3679.5,13158.5,17.9],  [3653,13113,0]], //Square
    ["Kavala5",  [3774.9,12977.7,3],     [3744,13000,0]], //Hospital
    ["Kavala6",  [3622.7,13081.6,7.7],   [3614,13127,0]], //Main Street
    ["Sofia1",   [25228.6,21057.7,5],    [25209,21065,0]], //Heli Pad
    ["Sofia2",   [25257.7,21082.9,25],   [25253,21023,0]], //Yard
    ["Sofia3",   [25247.2,21070.9,4],    [25245,21064,0]], //Holding Cell
    ["HW1",      [23294.8,19769.4,9],    [23298.5,19736.8,0]], //Yard
    ["HW2",      [23258.6,19738.6,3.5],  [23260.8,19745,.5]], //Back Gate
    ["HW3",      [23293.2,19729.8,2],    [23312,19732,0]], //Guard House
    ["Dump1",    [5782.62,20067.6,9],    [5775,20090,0]], //Front Area
    ["Fort1",    [12435,15178,9.5],      [12412,15063,0]], //Back Area
    ["Fort2",    [12463.5,15188.7,7.3],  [5782,20067,0]], //Landing Pad
    ["Kavsq1",   [3679.5,13158.5,17.9],  [3653,13113,0]], //Kav Square
    ["Gov1",     [16595,12819,17],       [16574,12774,0]] //Gov yard
];

private _fedCam = objNull;
private _camIndex = life_fed_cams findIf {_x select 0 == _location};
private _renderTarget = format ["renderTarget%1", _location];

if (_camIndex isEqualTo -1) then {
    _fedCam = "camera" camCreate [0, 0, 0];
    _fedCam camSetFov 0.5;
    _fedCam camCommit 0;
    _renderTarget setPiPEffect [0];
    _fedCam cameraEffect ["INTERNAL", "BACK", _renderTarget];
    _Object setObjectTexture [0, format ["#(argb,256,256,1)r2t(%1,1.0)", _renderTarget]];
    life_fed_cams pushBack [_location, _fedCam];

    private _index = _camPositions findIf {_x select 0 isEqualTo _location};
    private _temp = _camPositions select _index;
    _fedCam camSetPos (_temp select 1);
    _fedCam camSetTarget (_temp select 2);
    _fedCam camCommit 0;
} else {
    _fedCam = (life_fed_cams select _camIndex) select 1;

    // Turn off
    _fedCam cameraEffect ["terminate", "back", _renderTarget];
    camDestroy _fedCam;
    _Object setObjectTexture [0, "images\security_cam.jpg"];
    _fedCam = nil;

    // Delete from active cams
    life_fed_cams deleteAt _camIndex;
};