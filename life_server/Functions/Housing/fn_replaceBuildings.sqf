// Inspired by https://github.com/gruppe-adler/grad-randomizeMap

if !(isServer) exitWith {};

private _zones = [
	[[14051.5,18708,0.00131226], 175], // Athira
	[[3618.45,13120.2,0.00139236], 300], // Kavala
	[[10672.4,12267,0.00144005], 175], // Therisa
	[[16772.9,12688.9,0.00124931], 250], // Pyrgos
	[[25687.6,21338.4,0.0013485], 200], // Sofia
	[[16312.6,17258.2,0.00144958], 200] // Telos
];

private _replaceBuilding = {
	params [
		["_oldBuilding", objNull, [objNull]],
		["_replacementClassName", "", [""]]
	];

	private _pos = getPosWorld _oldBuilding;
	private _dir = getDir _oldBuilding;
	private _vectorDir = vectorDir _oldBuilding;
	private _up = vectorUp _oldBuilding;

	hideObjectGlobal _oldBuilding;
	_oldBuilding allowDamage false;
	_oldBuilding enableSimulationGlobal false;

	private _newBuilding = _replacementClassName createVehicle _pos;
	_newBuilding setDir _dir;
	_newBuilding setPosWorld _pos;
	_newBuilding setVectorDirAndUp [_vectorDir, _up];
};


private _purchasableHouses = ["getHouses"] call life_fnc_houseConfig;

{
	_x params ["_center", "_radius"];

	private _housesInRadius = nearestTerrainObjects [_center, ["House"], _radius, false, true];

	{
		private _house = _x;
		private _replacemementConfig = missionConfigFile >> "CfgBuildingReplacement" >> (typeOf _house);
		private _isReplaceable = isClass (_replacemementConfig) && !(isObjectHidden _x);

		if (_isReplaceable) then {
			private _replacementOptions = getArray (_replacemementConfig >> "replacementArray");

			if (_replacementOptions isEqualTo []) then {
				continue;
			};

			private _objectIdNumber = parseNumber (getObjectID _house);
			private _replacementIndex = round (_objectIdNumber random (count _replacementOptions));
			private _selectedReplacementClassName = _replacementOptions param [_replacementIndex, typeOf _house];

			if ((typeOf _house) isEqualTo _selectedReplacementClassName) then {
				continue;
			};

			private _originalIsPurchasable = (typeOf _house) in _purchasableHouses;

			// If the house being replaced is purchaseable, the replacement must be a valid purchaseable house
			if (_originalIsPurchasable) then {
				private _replacementIsPurchasable = _selectedReplacementClassName in _purchasableHouses;

				if (_replacementIsPurchasable) then {
					[_house, _selectedReplacementClassName] call _replaceBuilding;
				};
			// If the house being replaced is not purchaseable, it can be replaced with whatever
			} else {
				[_house, _selectedReplacementClassName] call _replaceBuilding;
			}
		};
	} forEach _housesInRadius;
} forEach _zones;