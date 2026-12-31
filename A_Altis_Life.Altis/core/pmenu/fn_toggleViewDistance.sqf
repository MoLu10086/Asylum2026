/// File: fn_toggleViewDistance.sqf
/// Description: Toggles view distance between current setting and 500m

if (isNil "life_viewDistanceToggle_original") then {
	life_viewDistanceToggle_original = [tawvd_foot, tawvd_car, tawvd_air];
};

if (isNil "life_viewDistanceToggle_at500") then {
	life_viewDistanceToggle_at500 = false;
};

if (life_viewDistanceToggle_at500) then {
	tawvd_foot = life_viewDistanceToggle_original select 0;
	tawvd_car = life_viewDistanceToggle_original select 1;
	tawvd_air = life_viewDistanceToggle_original select 2;
	life_viewDistanceToggle_at500 = false;
	["View distance restored", "system"] spawn life_fnc_handleMessage;
} else {
	tawvd_foot = 500;
	tawvd_car = 500;
	tawvd_air = 500;
	life_viewDistanceToggle_at500 = true;
	["View distance set to 500m", "system"] spawn life_fnc_handleMessage;
};

[] call life_fnc_updateViewDistance;
