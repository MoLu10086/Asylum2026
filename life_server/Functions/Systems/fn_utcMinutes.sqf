// File: fn_utcMinutes.sqf
// Description: Whole minutes elapsed since 1970-01-01 00:00 UTC, taken from systemTimeUTC.
//
// serverTime restarts from zero on every reboot, so anything that has to survive a restart - event
// schedules, capture windows, countdowns - is measured against this instead. It is wall clock, so it keeps advancing while the server is down.

private _fnc_daysFromCivil = {
	params ["_y", "_m", "_d"];

	// Howard Hinnant's days_from_civil. Shifting the year to start in March puts the leap day
	// at the end of the year, which makes the month-length pattern regular enough to close form.
	private _yy = _y - (if (_m <= 2) then {1} else {0});
	private _era = floor (_yy / 400);
	private _yoe = _yy - (_era * 400); // [0, 399]
	private _doy = floor (((153 * (_m + (if (_m > 2) then {-3} else {9}))) + 2) / 5) + _d - 1;
	private _doe = (_yoe * 365) + floor (_yoe / 4) - floor (_yoe / 100) + _doy;

	(_era * 146097) + _doe - 719468
};

(systemTimeUTC) params ["_year", "_month", "_day", "_hour", "_minute"];

((([_year, _month, _day] call _fnc_daysFromCivil) * 1440) + (_hour * 60) + _minute)
