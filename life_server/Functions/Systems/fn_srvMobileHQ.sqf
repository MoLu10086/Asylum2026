// File: fn_srvMobileHQ.sqf
// Author: Henry
// Description: Handles server creating a police mobile HQ

// Gets positions and directions relative to HEMTT from mission.sqm
// private _mobileHQ = [];
// {_mobileHQ pushBack ([typeOf _x, cursorObject worldToModel (getPosATL _x), [vectorDir _x, vectorUp _x], getPosATL _x, getDir _x, true])} forEach ((nearestObjects [cursorObject, [], 200]) select {_x getVariable ["henry",  false] isEqualTo true});
// _mobileHQ;

params [
	["_playerObj", objNull, [objNull]],
	["_centerVehicle", objNull, [objNull]],
	["_level", 0, [0]]
];
// Array Format:
// IDX 0 - STRING - Classname of object
// IDX 1 - ARRAY - Model space position relative to center vehicle in original mission.sqm
// IDX 2 - ARRAY - Pitch and roll of object
// IDX 3 - ARRAY - Position of object above terrain level
// IDX 4 - SCALAR - Direction (yaw) of object in original mission.sqm
// IDX 5 - BOOLEAN - Flag to create simple object

// Find new rotations from original mission.sqm
private _newDirDiff = 90 - getDir _centerVehicle;

// Calculated offests and directions from HEMTT in original mission.sqm
private _objectsMobileHQ = [];

// Standard objects
private _lvl1Objects = [
["Land_PCSet_01_case_F",[5.91008,4.21289,-1.81532],[[-1,1.19249e-008,0],[0,0,1]],[23537.9,17924.7,-0.0172637],270,true],
["Land_PCSet_Intel_02_F",[6.13116,4.23828,-0.913582],[[-0.707107,0.707107,0],[0,0,1]],[23538,17924.5,0.884],315,true],
["Land_PCSet_01_mouse_F",[6.18585,4.49023,-0.918648],[[-0.88227,-0.470744,0],[0,0,1]],[23538.2,17924.4,0.877984],241.917,true],
["Land_PCSet_Intel_01_F",[6.66827,4.02734,-0.913864],[[-1,1.19249e-008,0],[0,0,1]],[23537.8,17923.9,0.883489],270,true],
["Land_PCSet_01_keyboard_F",[6.53155,4.54297,-0.916656],[[-1,1.19249e-008,0],[0,0,1]],[23538.3,17924.1,0.879192],270,true],
["Land_OfficeChair_01_F",[6.08973,5.41992,-1.79565],[[0,1,0],[0,0,1]],[23539.2,17924.5,-0.00200009],0,true],
["Land_WaterCooler_01_new_F",[5.84559,5.9707,-1.79221],[[0,1,0],[0,0,1]],[23539.7,17924.8,0],0,true],
["Land_IPPhone_01_black_F",[7.23662,4.39453,-0.908112],[[-1,1.19249e-008,0],[0,0,1]],[23538.1,17923.4,0.887],270,true],
["Land_PortableDesk_01_black_F",[7.21278,4.31641,-1.79303],[[1,-4.37114e-008,0],[0,0,1]],[23538.1,17923.4,0.0024004],90,true],
["MetalBarrel_burning_F",[-8.15244,2.27539,-1.82927],[[0,1,0],[0,0,1]],[23536,17938.8,0],0,true],
["MetalBarrel_burning_F",[8.66007,-0.294922,-1.8085],[[0,1,0],[0,0,1]],[23533.4,17922,0],0,true],
["Land_Tablet_02_black_F",[8.05694,4.41406,-0.912178],[[0.938354,0.345675,0],[0,0,1]],[23538.2,17922.6,0.881438],69.777,true],
["Land_Laptop_03_black_F",[8.91632,4.32422,-0.913704],[[-0.99343,0.114445,0],[0,0,1]],[23538.1,17921.7,0.878708],276.572,true],
["SatelliteAntenna_01_Black_F",[10.0839,2.63281,-1.79221],[[-0.524759,0.851251,0],[0,0,1]],[23536.4,17920.5,0.00388479],328.348,true],
["Land_IPPhone_01_black_F",[9.52764,4.41406,-0.909401],[[-1,1.19249e-008,0],[0,0,1]],[23538.2,17921.1,0.881635],270,true],
["Land_PortableDesk_01_black_F",[9.68348,4.31641,-1.7887],[[1,-4.37114e-008,0],[0,0,1]],[23538.1,17920.9,0.0024004],90,true],
["Land_PCSet_Intel_02_F",[9.89482,4.29102,-0.900986],[[-0.819152,0.573576,0],[0,0,1]],[23538,17920.7,0.88982],305,true],
["Land_OfficeChair_01_F",[9.52139,5.03711,-1.79893],[[-0.790539,0.612412,0],[0,0,1]],[23538.8,17921.1,-0.00999999],307.764,true],
["Land_PCSet_01_mouse_F",[10.0979,4.48633,-0.902374],[[-0.986027,-0.166587,0],[0,0,1]],[23538.2,17920.5,0.887425],260.411,true],
["Land_PCSet_01_screen_F",[10.4437,4.11523,-0.905754],[[-1,1.19249e-008,0],[0,0,1]],[23537.9,17920.2,0.884682],270,true],
["Land_PCSet_01_keyboard_F",[10.43,4.44336,-0.906456],[[-0.999661,0.0260267,0],[0,0,1]],[23538.2,17920.2,0.882904],271.491,true],
["Land_PCSet_Intel_01_F",[10.9925,4.27344,-0.906944],[[-0.819152,-0.573576,0],[0,0,1]],[23538,17919.6,0.882],235,true],
["Land_PCSet_01_case_F",[11.1347,4.31445,-1.80814],[[-1,1.19249e-008,0],[0,0,1]],[23538,17919.5,-0.0195682],270,true],
["Land_TripodScreen_01_large_black_F",[6.24792,10.3008,-1.78384],[[-0.819152,-0.573576,0],[0,0,1]],[23544,17924.4,-0.00699997],235,true],
["Land_MedicalTent_01_NATO_generic_open_F",[-10.5977,-6.0625,-1.8618],[[0,1,0],[0,0,1]],[23527.7,17941.2,2.38419e-007],0,true],
["Land_MedicalTent_01_floor_dark_F",[-10.6465,-6.0625,-1.86189],[[0,1,0],[0,0,1]],[23527.7,17941.3,0],0,true],
["Land_ConnectorTent_01_NATO_closed_F",[8.93355,-8.74219,-1.83665],[[-1,1.19249e-008,0],[0,0,1]],[23525,17921.7,0],270,true],
["Land_Portable_generator_F",[12.4547,0.728516,-1.62459],[[0,1,0],[0,0,1]],[23534.5,17918.2,0.173805],0,true],
["Land_MedicalTent_01_NATO_generic_open_F",[10.2968,7.51953,-1.77917],[[-8.74228e-008,-1,0],[0,0,1]],[23541.3,17920.3,2.38419e-007],180,true],
["Land_MedicalTent_01_floor_dark_F",[10.2518,7.52734,-1.77922],[[0,1,0],[0,0,1]],[23541.3,17920.4,0],0,true],
["Land_PortableDesk_01_black_F",[12.1503,4.31055,-1.78439],[[1,-4.37114e-008,0],[0,0,1]],[23538,17918.5,0.0024004],90,true],
["Land_PCSet_01_mouse_F",[12.4046,4.46094,-0.898415],[[-0.910982,0.412446,0],[0,0,1]],[23538.2,17918.2,0.887424],294.359,true],
["Land_PCSet_Intel_02_F",[12.8147,4.0957,-0.901459],[[-1,1.19249e-008,0],[0,0,1]],[23537.8,17917.8,0.884896],270,true],
["Land_ConnectorTent_01_NATO_closed_F",[-13.4727,0.40625,-1.84492],[[0,1,0],[0,0,1]],[23534.1,17944.1,0],0,true],
["Land_PCSet_01_keyboard_F",[12.7894,4.50781,-0.901146],[[-1,1.19249e-008,0],[0,0,1]],[23538.2,17917.8,0.883855],270,true],
["Land_ConnectorTent_01_NATO_cross_F",[13.5995,-0.318359,-1.79993],[[0,1,0],[0,0,1]],[23533.4,17917,0],0,true],
["Land_ConnectorTent_01_NATO_cross_F",[-9.12709,10.0957,-1.80449],[[0,1,0],[0,0,1]],[23543.8,17939.7,0],0,true],
["Land_Computer_01_black_F",[13.1546,4.16406,-0.900383],[[0.999813,-0.0193339,0],[0,0,1]],[23537.9,17917.5,0.885151],91.1078,true],
["Land_TripodScreen_01_dual_v1_black_F",[8.56822,11.0391,-1.77028],[[-1,1.19249e-008,0],[0,0,1]],[23544.8,17922,0],270,true],
["Land_ConnectorTent_01_NATO_closed_F",[-13.4552,4.06055,-1.83251],[[0,1,0],[0,0,1]],[23537.8,17944.1,0],0,true],
["Land_PCSet_01_case_F",[13.4648,4.24023,-1.79826],[[-1,1.19249e-008,0],[0,0,1]],[23538,17917.2,-0.0135281],270,true],
["Land_OfficeChair_01_F",[9.85338,10.3086,-1.77374],[[0,1,0],[0,0,1]],[23544,17920.8,-0.00323677],0,true],
["Land_OfficeChair_01_F",[13.4491,5.03711,-1.79184],[[-0.617574,-0.786513,0],[0,0,1]],[23538.8,17917.2,-0.00978518],218.139,true],
["Land_Portable_generator_F",[14.6931,0.826172,-1.70533],[[0,1,0],[0,0,1]],[23534.6,17915.9,0.088805],0,true],
["Land_HBarrier_1_F",[3.8203,-14.3809,-1.86471],[[0,1,0],[0,0,1]],[23519.4,17926.8,0],0,true],
["Land_Laptop_unfolded_F",[10.3889,10.7793,-0.878807],[[-0.981057,0.193718,0],[0,0,1]],[23544.5,17920.2,0.889164],281.17,true],
["Land_HBarrier_1_F",[-3.52736,-14.5742,-1.87824],[[-8.74228e-008,-1,0],[0,0,1]],[23519.2,17934.1,0],180,true],
["Land_TripodScreen_01_dual_v1_black_F",[14.5936,4.50781,-1.78184],[[0.70219,0.711989,0],[0,0,1]],[23538.2,17916,0],44.603,true],
["Land_IPPhone_01_black_F",[11.1233,10.7539,-0.884377],[[0.991727,-0.128362,0],[0,0,1]],[23544.5,17919.5,0.882386],97.3749,true],
["Land_HBarrier_Big_F",[-8.40237,-13.0215,-1.88152],[[0.999391,-0.0348995,0],[0,0,1]],[23520.7,17939,0],92,true],
["Land_HBarrier_Big_F",[8.68748,-12.8789,-1.85109],[[0.999391,-0.0348995,0],[0,0,1]],[23520.9,17921.9,0],92,true],
["Land_Sign_WarningNoWeaponAltis_F",[6.55076,-14.0898,-1.85894],[[1,-0.000628396,0],[0,0,1]],[23519.6,17924.1,0],90.036,true],
["Land_Sign_WarningMilitaryArea_F",[-6.24806,-14.3125,-1.88212],[[1,-0.000628396,0],[0,0,1]],[23519.4,17936.9,0],90.036,true],
["Land_PortableDesk_01_black_F",[11.2889,10.832,-1.76381],[[1,-4.37114e-008,0],[0,0,1]],[23544.6,17919.3,0.0024004],90,true],
["Land_PCSet_Intel_01_F",[11.5315,10.877,-0.876167],[[0.819619,0.572909,0],[0,0,1]],[23544.6,17919.1,0.889455],55.0467,true],
["Land_HBarrier_1_F",[-3.46696,15.4863,-1.77631],[[-8.74228e-008,-1,0],[0,0,1]],[23549.2,17934.1,0],180,true],
["Land_HBarrier_1_F",[4.03499,15.4199,-1.76338],[[-8.74228e-008,-1,0],[0,0,1]],[23549.2,17926.6,0],180,true],
["Land_PCSet_01_keyboard_F",[12.1116,10.6367,-0.880493],[[0.99964,-0.0268433,0],[0,0,1]],[23544.4,17918.5,0.884938],91.5382,true],
["Land_HBarrier_Big_F",[-8.35758,14.0566,-1.78972],[[0.999391,-0.0348995,0],[0,0,1]],[23547.8,17939,0],92,true],
["Land_PCSet_01_screen_F",[12.1096,11.0371,-0.880081],[[0.999019,-0.0442743,0],[0,0,1]],[23544.8,17918.5,0.883999],92.5376,true],
["Land_PCSet_01_mouse_F",[12.4729,10.6719,-0.881523],[[0.986164,0.165774,0],[0,0,1]],[23544.4,17918.1,0.883152],80.4578,true],
["Land_Sign_WarningNoWeaponAltis_F",[-6.22087,15.377,-1.7815],[[-1,1.19249e-008,0],[0,0,1]],[23549.1,17936.8,0],270,true],
["Land_HBarrier_Big_F",[8.8768,14.0938,-1.75939],[[0.999391,-0.0348995,0],[0,0,1]],[23547.8,17921.7,0],92,true],
["Land_PCSet_Intel_02_F",[12.6858,10.8457,-0.879921],[[0.818687,-0.574239,0],[0,0,1]],[23544.6,17917.9,0.883789],125.046,true],
["Land_Sign_WarningMilitaryArea_F",[6.75765,15.3398,-1.75889],[[-1,1.19249e-008,0],[0,0,1]],[23549.1,17923.9,0],270,true],
["Land_OfficeChair_01_F",[13.7108,10.0527,-1.7646],[[0.461682,-0.887045,0],[0,0,1]],[23543.8,17916.9,0],152.504,true],
["Land_PCSet_01_case_F",[13.2596,10.834,-1.77074],[[1,-4.37114e-008,0],[0,0,1]],[23544.6,17917.4,-0.00798583],90,true],
["Land_Tablet_02_black_F",[13.5706,10.7949,-0.882164],[[-0.984262,0.176716,0],[0,0,1]],[23544.5,17917,0.880175],280.179,true],
["Land_PortableDesk_01_black_F",[13.7538,10.8379,-1.75947],[[1,-4.37114e-008,0],[0,0,1]],[23544.6,17916.9,0.0024004],90,true],
["Land_PortableServer_01_black_F",[14.5491,10.8164,-0.88089],[[-8.74228e-008,-1,0],[0,0,1]],[23544.6,17916.1,0.879653],180,true],
["Land_HBarrier_Big_F",[-18.1895,0.345703,-1.85339],[[0.0348995,0.999391,0],[0,0,1]],[23534.1,17948.8,0],2,true],
["Land_Router_01_black_F",[14.6969,10.7773,-0.533417],[[-0.707107,0.707107,0],[0,0,1]],[23544.5,17915.9,1.227],315,true],
["Land_HBarrier_Big_F",[18.4921,0.544922,-1.78843],[[0.0348995,0.999391,0],[0,0,1]],[23534.3,17912.1,0],2,true],
["Land_HBarrier_Big_F",[-14.9629,-13.0078,-1.89297],[[0.999391,-0.0348995,0],[0,0,1]],[23520.7,17945.6,0],92,true],
["Land_HBarrier_Big_F",[15.1777,-12.9297,-1.83988],[[0.999391,-0.0348995,0],[0,0,1]],[23520.8,17915.4,0],92,true],
["Land_HBarrier_Big_F",[-18.2461,-8.16211,-1.88232],[[0.0348995,0.999391,0],[0,0,1]],[23525.6,17948.9,0],2,true],
["Land_HBarrier_Big_F",[18.4472,-7.81836,-1.81684],[[0.0348995,0.999391,0],[0,0,1]],[23525.9,17912.2,0],2,true],
["Land_HBarrier_Big_F",[-18.1505,8.84961,-1.82452],[[0.0348995,0.999391,0],[0,0,1]],[23542.6,17948.8,0],2,true],
["Land_HBarrier_Big_F",[-14.922,14.0586,-1.80122],[[0.999391,-0.0348995,0],[0,0,1]],[23547.8,17945.5,0],92,true],
["Land_HBarrier_Big_F",[18.5272,9,-1.75973],[[0.0348995,0.999391,0],[0,0,1]],[23542.7,17912.1,0],2,true],
["Land_HBarrier_Big_F",[15.203,14.1172,-1.74822],[[0.999391,-0.0348995,0],[0,0,1]],[23547.9,17915.4,0],92,true],
["Land_HelipadCircle_F",[-0.132592,-25.7188,-1.91001],[[1,-4.37114e-008,0],[0,0,1]],[23508,17930.7,0],135,true]
];

private _gearNPCobjects = [
	["C_IDAP_Man_AidWorker_06_F",[10.3184,7.51563,-1.77772],[[0,1,0],[0,0,1]],[23541.3,17920.3,0.00143886],0,true]
];

private _lvl2Objects = [
["Land_HBarrier_5_F",[-11.7439,-25.709,-1.93032],[[0,1,0],[0,0,1]],[23508,17942.4,0],0,true],
["Land_HBarrier_5_F",[11.719,-26.4375,-1.89168],[[0.0552987,0.99847,0],[0,0,1]],[23507.3,17918.9,0],3.17,true],
["Land_HBarrier_5_F",[-10.6287,-30.6348,-1.94505],[[-0.453991,0.891007,0],[0,0,1]],[23503.1,17941.2,0],333,true],
["Land_HBarrier_5_F",[10.1135,-30.9512,-1.90977],[[-0.554404,-0.832248,0],[0,0,1]],[23502.8,17920.5,0],213.67,true],
["Land_HBarrier_5_F",[6.3655,-34.3359,-1.9278],[[-0.87181,-0.489844,0],[0,0,1]],[23499.4,17924.3,0],240.67,true],
["Land_HBarrier_5_F",[-7.48021,-34.2461,-1.95176],[[0.843391,-0.5373,0],[0,0,1]],[23499.5,17938.1,0],122.5,true],
["Land_HBarrier_5_F",[1.48855,-35.5879,-1.94059],[[1,-4.37114e-008,0],[0,0,1]],[23498.1,17929.1,0],90,true],
["Land_HBarrier_5_F",[-2.75168,-35.6621,-1.94827],[[1,-4.37114e-008,0],[0,0,1]],[23498.1,17933.4,0],90,true]
];
private _vehicleNPCobjects = [
	["C_IDAP_Man_AidWorker_05_F",[6.27021,-7.67383,-1.83653],[[-0.157408,0.987534,0],[0,0,1]],[23526.1,17924.3,0.00143886],350.944,true]
];
private _lvl3Objects = [
["Land_GuardBox_01_brown_F",[-3.73893,-12.0156,-1.51995],[[0.999391,0.0348995,0],[0,0,1]],[23521.7,17934.4,0.35],88,true],
["Land_GuardBox_01_brown_F",[4.07541,12.9238,-1.42178],[[-0.999391,0.0348993,0],[0,0,1]],[23546.7,17926.5,0.35],272,true],
["Land_RoadBarrier_01_F",[0.322245,-14.0215,-1.86963],[[0.999391,0.0348995,0],[0,0,1]],[23519.7,17930.3,-2.38419e-007],88,false],
["Land_RoadBarrier_01_F",[0.0291335,14.9629,-1.77196],[[-1,1.19249e-008,0],[0,0,1]],[23548.7,17930.6,-2.38419e-007],270,false],
["Land_HBarrier_1_F",[4.03499,15.4199,-1.76339],[[-8.74228e-008,-1,0],[0,0,1]],[23549.2,17926.6,0],180,true],
["Land_Razorwire_F",[14.7801,-13.4824,-0.092453],[[0.999391,0.0348995,0],[0,0,1]],[23520.3,17915.8,1.75],88,true],
["Land_Razorwire_F",[-14.88,-13.668,-0.145065],[[0.999391,-0.0348995,0],[0,0,1]],[23520.1,17945.5,1.75],92,true],
["Land_Razorwire_F",[18.8367,-9.35352,-0.0713577],[[0.0348995,0.999391,0],[0,0,1]],[23524.4,17911.8,1.75],2,true],
["Land_Razorwire_F",[15.2038,14.5586,0.00327301],[[0.999391,-0.0348995,0],[0,0,1]],[23548.3,17915.4,1.75],92,true],
["Land_Razorwire_F",[-14.8607,14.918,-0.0481949],[[0.999391,-0.0348995,0],[0,0,1]],[23548.7,17945.5,1.75],92,true],
["Land_Razorwire_F",[-18.9152,-9.27734,-0.137268],[[0.0348995,0.999391,0],[0,0,1]],[23524.5,17949.5,1.75],2,true],
["Land_Razorwire_F",[19.0925,10.0195,-0.00527954],[[0.0348995,0.999391,0],[0,0,1]],[23543.8,17911.5,1.75],2,true],
["Land_Razorwire_F",[-19.0911,10.8477,-0.069397],[[0.0348995,0.999391,0],[0,0,1]],[23544.6,17949.7,1.75],2,true]
];
private _lvl4Objects = [
["Land_HBarrierTower_F",[15.9201,-9.08398,-1.82555],[[0.999391,-0.0348995,0],[0,0,1]],[23524.7,17914.7,0],92,true],
["Land_HBarrierTower_F",[-15.7812,10.7188,-1.81405],[[-1,1.19249e-008,0],[0,0,1]],[23544.5,17946.4,0],270,true]
];
// add object stuff
if (_level >= 0) then {
	_objectsMobileHQ append _lvl1Objects;
	_objectsMobileHQ append _gearNPCobjects;
	_objectsMobileHQ append _vehicleNPCobjects;
};

// add vehicle NPC and vehicle stuff
if (_level >= 1) then {
	_objectsMobileHQ append _lvl2Objects;
};
if (_level >= 2) then {
	_objectsMobileHQ append _lvl3Objects;
};
if (_level >= 3) then {
	_objectsMobileHQ append _lvl4Objects;
};
private _gearNPC = objNull;
private _vehicleNPC = objNull;
private _vehicleSpawnPoint = objNull;
private _deletableObjects = [];

_centerVehicle enableRopeAttach false;
_centerVehicle enableSimulationGlobal false;

createMarker ["cop_mobile_hq_location_1", getPos _centerVehicle];
"cop_mobile_hq_location_1" setMarkerShapeLocal "ICON";
"cop_mobile_hq_location_1" setMarkerTypeLocal "mil_dot";
"cop_mobile_hq_location_1" setMarkerSizeLocal [1, 1];
"cop_mobile_hq_location_1" setMarkerColorLocal "ColorBlue";
"cop_mobile_hq_location_1" setMarkerText "COP Mobile HQ";

createMarker ["cop_mobile_hq_location_2", getPos _centerVehicle];
"cop_mobile_hq_location_2" setMarkerSizeLocal [100, 100];
"cop_mobile_hq_location_2" setMarkerBrushLocal "Border";
"cop_mobile_hq_location_2" setMarkerColorLocal "ColorBlue";
"cop_mobile_hq_location_2" setMarkerShapeLocal "ELLIPSE";
"cop_mobile_hq_location_2" setMarkerText "COP Mobile HQ";


for "_i" from 0 to count _objectsMobileHQ -1 do {
	// uiSleep to simulate building
	uiSleep 0.3;

	// Error checks
	if (isNull _centerVehicle) exitWith {};
	if !(alive _centerVehicle) exitWith {};
	if (speed _centerVehicle > 0) exitWith {};

	// Select random HQ part
	private _randomObjConfig = _objectsMobileHQ select _i;

	// Create objects based on HEMTT position and direction
	private _posWorld = _centerVehicle modelToWorld (_randomObjConfig select 1); // THIS IS AGL
	private _posATL = _randomObjConfig select 3;

	private _asy_obj = createVehicle [_randomObjConfig select 0, (ASLToATL (AGLtoASL _posWorld)), [], 0, "CAN_COLLIDE"];
	_asy_obj enableSimulationGlobal !(_randomObjConfig select 5);

	if ((_randomObjConfig select 0) == "Land_TripodScreen_01_large_black_F") then {
		private _Imagepath = selectRandom ["images\billboardapd.jpg","images\billboardmedic.jpg","images\billboardplus.jpg"];
		_asy_obj setObjectTextureGlobal [0,_Imagepath];
	};

	switch (_randomObjConfig select 0) do {
		case ("C_IDAP_Man_AidWorker_06_F"): {_gearNPC = _asy_obj;};
		case ("C_IDAP_Man_AidWorker_05_F"): {_vehicleNPC = _asy_obj;};
		case ("Land_HelipadCircle_F"): {_vehicleSpawnPoint = _asy_obj;};
	};

	// Set direction first then position to maintain correct location
	_asy_obj setVectorDirAndUp [((_randomObjConfig select 2) select 0), ((_randomObjConfig select 2) select 1)];

	// Rotate objects same amount as HEMTT
	_asy_obj setDir (_randomObjConfig select 4) - _newDirDiff;
	_asy_obj setPosATL [(_posWorld) select 0, (_posWorld) select 1, _posATL select 2];
	_deletableObjects pushBack _asy_obj;
	_asy_obj allowDamage false;
};


[1,"Your mobile HQ is ready for use."] remoteExec ["life_fnc_broadcast", _playerObj];
_centerVehicle enableSimulationGlobal true;

// Delete old HQ objects after 28 minutes
[_deletableObjects, _centerVehicle] spawn{

	params [
		["_deletableObjects", [], [[]]],
		["_centerVehicle", objNull, [objNull]]
	];

	private _startTimerTime = serverTime;
	waitUntil {uiSleep 5; ((_startTimerTime < serverTime - 1700) && !(life_adminCircle select 0)) || ((isNull _centerVehicle) && !(life_adminCircle select 0)) || (!(alive _centerVehicle) && !(life_adminCircle select 0))};


	{deleteVehicle _x; uiSleep 0.1;} forEach _deletableObjects;

	deleteMarker "cop_g_air_mobile";
	deleteMarker "cop_mobile_hq_location_1";
	deleteMarker "cop_mobile_hq_location_2";

	SRV_mobileHQ set [1, objnull];
	publicVariable "SRV_mobileHQ";
};

// Early destroyed vehicle check
if (isNull _centerVehicle) exitWith {};
if !(alive _centerVehicle) exitWith {};

SRV_mobileHQ = [serverTime, _centerVehicle, false, [_level, _gearNPC, _vehicleNPC]];
publicVariable "SRV_mobileHQ";

if !(isNull _vehicleSpawnPoint) then {
	createMarker ["cop_g_air_mobile", position _vehicleSpawnPoint];
};

["setupShops"] remoteExec ["life_fnc_clientMobileHQ", west];