// File: fn_rappelRope.sqf
// Description: Puts the rappelling ropes on a helicopter and takes them off once the last person is down. Must run where the helicopter is local, so fn_rappel remoteExecs it at the aircraft.

params [
	["_heli", objNull, [objNull]],
	["_add", true, [true]]
];

if (isNull _heli) exitWith {};
if !(_heli isKindOf "Air") exitWith {};

// Hand off if it reached the wrong machine
if !(local _heli) exitWith {_this remoteExec ["life_fnc_rappelRope", _heli]};

private _count = _heli getVariable ["ga_rappelCount", 0];

if (_add) then {
	if (_count isEqualTo 0) then {
		// Long enough to reach the deck from the height roping is allowed at
		private _length = (["maxAltitude"] call life_fnc_rappelCfg) + 5;

		// Matched against the model's own animation names; every helicopter spells its doors differently
		{
			_heli animate [_x, 1, false];
		} forEach ((animationNames _heli) select {
			private _name = toLower _x;
			(_name find "door" > -1) || {_name find "ramp" > -1}
		});

		// Hung outboard of the slide line so the rope runs beside the player, not through them
		private _ropes = (["anchors", typeOf _heli] call life_fnc_rappelCfg) apply {
			_x params ["_anchorX", "_anchorY"];
			private _outboard = _anchorX + (0.35 * (if (_anchorX >= 0) then {1} else {-1}));

			ropeCreate [_heli, [_outboard, _anchorY, -0.4], _length]
		};

		_heli setVariable ["ga_rappelRopes", _ropes];
	};

	_heli setVariable ["ga_rappelCount", _count + 1];
} else {
	_count = (_count - 1) max 0;
	_heli setVariable ["ga_rappelCount", _count];

	if (_count isEqualTo 0) then {
		{
			if !(isNull _x) then {ropeDestroy _x};
		} forEach (_heli getVariable ["ga_rappelRopes", []]);

		_heli setVariable ["ga_rappelRopes", []];
	};
};
