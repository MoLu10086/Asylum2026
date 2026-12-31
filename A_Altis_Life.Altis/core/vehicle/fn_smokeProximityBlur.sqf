// File: fn_smokeProximityBlur.sqf
// Description: Blurs and greys out the screen the closer the player gets to an active vehicle
// smoke cloud - mild at the edge of the effect radius, ramping up sharply near the canisters
// themselves. Spawned once per discharge from core\vehicle\fn_attachVehicleSmokeEffect.sqf.

if !(canSuspend) exitWith {
	_this spawn life_fnc_smokeProximityBlur;
};

params [
	["_shells", [], [[]]]
];

private _radius = 12;
private _maxBlur = 1.5;
private _maxTint = 0.6;
private _blurRampFraction = 0.5;

private _blurEffect = ppEffectCreate ["DynamicBlur", 650];
_blurEffect ppEffectEnable true;

private _tintEffect = ppEffectCreate ["ColorCorrections", 1550];
_tintEffect ppEffectEnable true;

private _curRatio = -1;
private _timeout = time + 60;
while {time < _timeout && {{!isNull _x} count _shells > 0}} do {
	private _nearestDist = _radius;
	{
		if !(isNull _x) then {
			private _d = player distance2D _x;
			if (_d < _nearestDist) then {_nearestDist = _d};
		};
	} forEach _shells;

	private _ratio = (1 - (_nearestDist / _radius)) max 0;

	if !(_ratio isEqualTo _curRatio) then {
		_curRatio = _ratio;
		private _tintPower = _ratio ^ 2;
		private _blurPower = ((_ratio / _blurRampFraction) min 1) ^ 3;

		_blurEffect ppEffectAdjust [_maxBlur * _blurPower];
		_blurEffect ppEffectCommit 0.3;

		_tintEffect ppEffectAdjust [1.0, 1.0, 0.0, [0.55, 0.55, 0.55, _maxTint * _tintPower], [1.0, 1.0, 1.0, 1.0], [1.0, 1.0, 1.0, 0.0]];
		_tintEffect ppEffectCommit 0.3;
	};

	uiSleep 0.25;
};

_blurEffect ppEffectAdjust [0];
_blurEffect ppEffectCommit 1;
_tintEffect ppEffectAdjust [1.0, 1.0, 0.0, [0.55, 0.55, 0.55, 0], [1.0, 1.0, 1.0, 1.0], [1.0, 1.0, 1.0, 0.0]];
_tintEffect ppEffectCommit 1;
uiSleep 1;
ppEffectDestroy _blurEffect;
ppEffectDestroy _tintEffect;
