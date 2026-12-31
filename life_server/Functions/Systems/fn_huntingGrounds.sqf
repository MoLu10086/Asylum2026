// File: fn_huntingGrounds.sqf
// Author: Henry
// Description: Manage hunting ground animals serverside.

// Trigger cannot suspend on its own
if !(canSuspend) exitWith {_this spawn TON_fnc_huntingGrounds;};

// Limit to one spawned thread
if (SRV_huntingGround) exitWith {};
SRV_huntingGround = true;

// Init
private _animalCount = 0;
private _triggerPos = [14254, 21937, 0];
private _animals = [];
private _initialSpawn = true;
private _initialAnimals = 18;
private _maxAnimals = 65;
private _nearbyPlayers = (_triggerPos nearEntities [["CAManBase"], 500]) select {
	isPlayer _x && side _x isEqualTo civilian && alive _x
};

// Config
private _animalArray = [
	"Cock_random_F", 18,
	"Hen_random_F", 18,
	"Fin_random_F", 8,
	"Alsatian_Random_F", 8,
	"Goat_random_F", 24,
	"Sheep_random_F", 24
];

// Spawn script
private _animalSpawn = {
	// Init
	private _animalClass = selectRandomWeighted _animalArray;

	// Spawm
	private _animal = createAgent [_animalClass, _triggerPos, [], 400, "FORM"];
	_animals pushBack _animal;
};

// Spawn animals gradually
while {count _nearbyPlayers >= 1} do {

	// Init
	_animalCount = count _animals;

	// Initial spawn
	if (_animalCount <= _initialAnimals && _initialSpawn) then {
		for "_i" from 1 to _initialAnimals do {
			[] call _animalSpawn;
		};
		_initialSpawn = false;
	};

	// Gradual spawn
	if (_animalCount < _maxAnimals) then {[] call _animalSpawn;};

	// Delete stray animals
	{if ((_x distance2D [14254, 21937, 0]) > 500) then {deleteVehicle _x};} forEach _animals;

	// Update count
	_animals = _animals select {!isNull _x};
	_animalCount = count _animals;

	// Randomly notify players
	private _random = floor (random 100);
	if (_random < 20) then {
		private _animalTrack = _animals select ((count _animals) - 1);
		if !(isNull _animalTrack) then {
			{
				// Find direction to source
				private _vectorDiff = (getPosASL _animalTrack) vectorDiff (getPosASL _x);
				private _direction = (_vectorDiff select 0) atan2 (_vectorDiff select 1);
				if (_direction < 0) then {_direction = 360 + _direction};
				private _compass = ["north", "north east", "east", "south east", "south", "south west", "west", "north west", "north"];
				private _bearing = _compass select (round (_direction / 45));
				[[[0, 2], format ["You see animal tracks leading to the %1.", _bearing]], "life_fnc_broadcast", _x, false, false] spawn life_fnc_MP;
			} forEach _nearbyPlayers;
		};
	};

	// Delay
	uiSleep 30;

	// Update
	_nearbyPlayers = (_triggerPos nearEntities [["CAManBase"], 500]) select {
		isPlayer _x && side _x isEqualTo civilian && alive _x
	};
};

// Cleanup animals
{
	deleteVehicle _x;
} forEach _animals;

// Reset variable
SRV_huntingGround = false;
