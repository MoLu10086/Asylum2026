// File: fn_calculateWarRating.sqf
// Author: Mr. Slick

params [
	["_deadLoadoutPrice", -1, [0]],
	["_killerLoadoutPrice", -1, [0]]
];

if ((_deadLoadoutPrice >= 20000) && (_killerLoadoutPrice >= 20000)) exitWith {10}; // mk1 kills mk1
if ((_deadLoadoutPrice >= 20000) && (_killerLoadoutPrice <= 5000)) exitWith {15}; // rook kills mk1
if ((_deadLoadoutPrice <= 20000) && (_deadLoadoutPrice >= 5000) && (_killerLoadoutPrice <= 20000) && (_killerLoadoutPrice >= 5000)) exitWith {7}; // 15k-5k gets 7
if ((_deadLoadoutPrice <= 5000) && (_killerLoadoutPrice >= 20000)) exitWith {5}; // mk1 kills rook
if ((_deadLoadoutPrice <= 5000) && (_killerLoadoutPrice <= 5000)) exitWith {5}; // rook kills rook
if (true) exitWith {5};
