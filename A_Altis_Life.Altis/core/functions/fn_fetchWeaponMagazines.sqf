// File: fn_fetchWeaponMagazines.sqf
// Author: Pizza Man
// Description: Gets all the magazine class names for a weapon class

// Parameters
params [
	["_class", "", [""]]
];

// Exit checks
if (_class isEqualTo "") exitWith {};

// Init
private _magazineWellsMagazines = [];
private _magazineWells = getArray (configfile >> "CfgWeapons" >> _class >> "magazineWell");

// Fetch all weapon magazines
private _magazines = getArray (configfile >> "CfgWeapons" >> _class >> "magazines");
{_magazineWellsMagazines append (getArray (configfile >> "CfgMagazineWells" >> _x >> "BI_Magazines"))} forEach _magazineWells;
{_magazineWellsMagazines append (getArray (configfile >> "CfgMagazineWells" >> _x >> "BI_Enoch_Magazines"))} forEach _magazineWells;
{_magazines pushBackUnique _x} forEach _magazineWellsMagazines;

// Exit
_magazines
