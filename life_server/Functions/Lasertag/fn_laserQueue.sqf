/*
	File: fn_laserQueue.sqf
	Author: Paratus

	Description:
	Player has joined into next laser tag round
*/

params [
  ["_unit",objNull,[objNull]]
];

if (isNull _unit || !(alive _unit)) exitWith {};

if (life_laser_queue findIf {_x isEqualTo _unit} isEqualTo -1) then {
  life_laser_queue pushBack _unit;
};
