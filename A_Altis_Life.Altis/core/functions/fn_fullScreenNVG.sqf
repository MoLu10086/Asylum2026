//	File: fn_fullScreenNVG.sqf
//	Author: Henry
//	Description: Full screen NVG through key override

// Check for toggle
if (currentVisionMode player isEqualTo 1) then {

	// Disable scripted NVG
	player action ["nvGogglesOff", player];
	player linkItem (life_fullScreenNVG select 1);
	life_fullScreenNVG = [false, ""];

} else {

	// Save NVG
	life_fullScreenNVG = [true, hmd player];

	// Disable and remove vanilla NVG
	player action ["nvGogglesOff", player];
	player unlinkItem (life_fullScreenNVG select 1);

	// Enable scripted NVG
	player action ["nvGoggles", player];
};
