// File: fn_isDST.sqf
// Description: Returns true if the current UTC date falls within US Daylight Saving Time
// (2nd Sunday of March 2AM local - 1st Sunday of November 2AM local). Used to auto-adjust
// the hardcoded timezone offsets used by event schedulers instead of manually flipping them.

private _fnc_dayOfWeek = {
	params ["_y", "_m", "_d"];
	private _yy = _y;
	private _mm = _m;
	if (_mm < 3) then { _mm = _mm + 12; _yy = _yy - 1; };
	private _k = _yy % 100;
	private _j = floor (_yy / 100);
	private _h = (_d + floor ((13 * (_mm + 1)) / 5) + _k + floor (_k / 4) + floor (_j / 4) + 5 * _j) mod 7;
	(_h + 6) mod 7 // 0 = Sunday ... 6 = Saturday
};

private _fnc_nthSunday = {
	params ["_y", "_m", "_n"];
	private _firstSunday = 1 + ((7 - ([_y, _m, 1] call _fnc_dayOfWeek)) mod 7);
	_firstSunday + (7 * (_n - 1))
};

(systemTimeUTC) params ["_year", "_month", "_day"];

if (_month > 3 && _month < 11) exitWith {true};
if (_month == 3) exitWith {_day >= ([_year, 3, 2] call _fnc_nthSunday)};
if (_month == 11) exitWith {_day < ([_year, 11, 1] call _fnc_nthSunday)};
false
