// File: fn_removeLicenses.sqf
// Author: Tonic
// Description: Used for stripping certain licenses off of civilians as punishment.

params [
    ["_state",1,[0]]
];

switch (_state) do
{
	//Death while being wanted
	case 0:
	{
		license_civ_rebel = false;
		license_civ_driver = false;
		license_civ_heroin = false;
		license_civ_marijuana = false;
		license_civ_coke = false;
	};
	
	//Jail licenses
	case 1:
	{
		license_civ_gun = false;
		license_civ_rebel = false;
		license_civ_driver = false;
	};
	
	//Remove motor vehicle licenses
	case 2:
	{
		if (license_civ_driver || license_civ_air || license_civ_truck || license_civ_boat) then {
			license_civ_driver = false;
			license_civ_air = false;
			license_civ_truck = false;
			license_civ_boat = false;
			["You have lost all your motor vehicle licenses for vehicular manslaughter.", "basic"] spawn life_fnc_handleMessage;
		};
	};
	
	//Killing someone while owning a gun license
	case 3:
	{
		if (license_civ_gun) then {
			license_civ_gun = false;
			["You have lost your firearms license for manslaughter.", "basic"] spawn life_fnc_handleMessage;
		};
	};
};