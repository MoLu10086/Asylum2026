// File: fn_dominationRepack.sqf

private _repackedMagazines = [];
private _currentMagazines = magazines player;

{
	private _magClassname = _x;
	if !(_magClassname in _repackedMagazines) then {

		private _MagCapacity = getNumber (configFile >> "CfgMagazines" >> _magClassname >> "count");
        private _totalAmmoCount = 0;

		if (_MagCapacity > 1) then {

			{
				if ((_x param [0, ""]) isEqualTo _magClassname) then {
					_totalAmmoCount = _totalAmmoCount + (_x param [1, 0]);
				};
			} forEach magazinesAmmo player;

			player removeMagazines _magClassname;

			while {_totalAmmoCount isNotEqualTo 0} do {
				private _magAmmo = _totalAmmoCount min _MagCapacity;
				player addMagazine [_magClassname, _magAmmo];

				_totalAmmoCount = _totalAmmoCount - _magAmmo;
			};
		};

		_repackedMagazines pushBack _magClassname;
	};
} forEach _currentMagazines;
