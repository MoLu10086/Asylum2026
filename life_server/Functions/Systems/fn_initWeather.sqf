// File: initWeather.sqf

// Random time before new forecast
// true: forecast happens bewteen mintime and maxtime
// false: forecast happens at mintime
private _random = false;

// Min time seconds (real time) before a new weather forecast
private _mintime = 900;

// Max time seconds (real time) before a new weather forecast
private _maxtime = 14400;

// send sync data across the network each xxx seconds
// 60 seconds by default is a good value
// shortest time do not improve weather sync
private _timesync = 120;

// Snow / Rain
private _snowEnabled = profileNamespace getVariable ["snowEnabled", false];

// Snow / Rain settings
private _maxRainIntensity = 0.5;
private _minRainOvercast = 0.85;
if (_snowEnabled) then {
	_maxRainIntensity = 1;
	_minRainOvercast = 0.7;
};

/////////////////////////////////////////////////////////////////
// Do not edit below
/////////////////////////////////////////////////////////////////

if(_mintime > _maxtime) exitwith {hint format["Real weather: Max time: %1 can not be higher than Min time: %2", _maxtime, _mintime];};
private _timeforecast = _mintime;

setwind [0,0, true];

// apply initial weather server side
skipTime -24;
86400 setRain (SRV_wcweather select 0);
86400 setfog (SRV_wcweather select 1);
86400 setOvercast (SRV_wcweather select 2);
skipTime 24;
simulweatherSync;
// setdate (wcweather select 3);

// sync server & client weather & time
[_timesync] spawn {
	private["_timesync"];
	_timesync = _this select 0;

	while { true } do {
		SRV_wcweather set [3, date];
		publicvariable "SRV_wcweather";
		sleep _timesync;
	};
};

private _lastrain = 0;
private _rain = 0;
private _overcast = 0;

while {true} do {
	_overcast = random 1;
	if(_overcast > _minRainOvercast) then {
		_rain = random _maxRainIntensity;
	} else {
		_rain = 0;
	};
	// if((date select 3 > 2) and (date select 3 <6)) then {
	//     _fog = 0.4 + (random 0.6);
	// } else {
	//     if((_lastrain > 0.6) and (_rain < 0.2)) then {
	//         _fog = random 0.3;
	//     } else {
	//         _fog = 0;
	//     };
	// };
	_fog = 0;
	_lastrain = _rain;

	SRV_wcweather = [_rain, _fog, _overcast, date];
	60 setRain (SRV_wcweather select 0);
	60 setfog (SRV_wcweather select 1);
	60 setOvercast (SRV_wcweather select 2);

	if (profileNamespace getVariable ["snowEnabled", false]) then {
		[
			"a3\data_f\snowflake4_ca.paa", // rainDropTexture
			4, // texDropCount
			0.01, // minRainDensity
			25, // effectRadius
			0.05, // windCoef
			2.5, // dropSpeed
			0.5, // rndSpeed
			0.5, // rndDir
			0.07, // dropWidth
			0.07, // dropHeight
			[1, 1, 1, 0.75], // dropColor
			0.0, // lumSunFront
			0.2, // lumSunBack
			0.5, // refractCoef
			0.5, // refractSaturation
			true, // snow
			false // dropColorStrong
		]
		call BIS_fnc_setRain;
	} else {
		[] call BIS_fnc_setRain;
	};

	

	if(_random) then {
		_timeforecast = _mintime + (random (_maxtime - _mintime));
	};
	sleep _timeforecast;
};