// File: fn_initConvoy.sqf
// Author: Solarmender
// Description: Initialize convoy on server

// robbery active, last robbery time
SRV_convoy_status = [false, -1800, -1, 0];
publicVariable "SRV_convoy_status";

// Make dropoff points invisible
life_convoy_markers = [
	["25%", [18857.25,15626.379]],
	["50%", [20120.729,12845.204]],
	["50%", [20769.607,18448.598]],
	["75%", [19365.521,9679.387]],
	["75%", [25440.121,19309.775]],
	["100%", [23014.18,7271.867]],
	["100%", [26734.98,21244.49]]
];