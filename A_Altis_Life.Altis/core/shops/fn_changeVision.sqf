// File: fn_changeVision.sqf
// Author: WitZ
// Description: Changes cam vision of the clothing store menu.

if (life_shop_cam_vision) then {
	life_shop_cam_vision = false;
	camUseNVG false;
} else {
	life_shop_cam_vision = true;
	camUseNVG true;
};