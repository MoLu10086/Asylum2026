// File: fn_rappel.sqf
// Description: Fast rope out of a helicopter cargo door. Arma has no rappelling of its own, so this attaches the player and walks the attachment offset downwards a step at a time.

if (life_rappelling) exitWith {};

private _heli = objectParent player;

private _classes = ["classes"] call life_fnc_rappelCfg;
private _minAlt = ["minAltitude"] call life_fnc_rappelCfg;
private _maxAlt = ["maxAltitude"] call life_fnc_rappelCfg;
private _maxSpeed = ["maxSpeed"] call life_fnc_rappelCfg;
private _rate = ["descentRate"] call life_fnc_rappelCfg;

if (isNull _heli) exitWith {};
if !((typeOf _heli) in _classes) exitWith {["This helicopter has nothing to rope from.", "basic"] spawn life_fnc_handleMessage;};

private _anchors = ["anchors", typeOf _heli] call life_fnc_rappelCfg;
if (player isEqualTo (driver _heli)) exitWith {["Somebody has to fly it.", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {};
if (!alive player || life_isDowned) exitWith {};
if (player getVariable ["ga_restrained", false]) exitWith {["Not with your hands bound.", "basic"] spawn life_fnc_handleMessage;};

private _alt = (getPosATL _heli) select 2;
if (_alt < _minAlt) exitWith {[format ["You are only %1m up - just get out.", round _alt], "basic"] spawn life_fnc_handleMessage;};
if (_alt > _maxAlt) exitWith {[format ["Too high to rope out. Get below %1m.", _maxAlt], "basic"] spawn life_fnc_handleMessage;};
if ((speed _heli) > _maxSpeed) exitWith {["Tell your pilot to hold it steady.", "basic"] spawn life_fnc_handleMessage;};

// Model space X tells us which side of the cabin they sat on, read before they leave the seat
private _model = _heli worldToModel (getPosWorld player);
private _anchor = _anchors select (if ((_model select 0) >= 0) then {0} else {1});
_anchor params ["_anchorX", "_anchorY"];

life_rappelling = true;
life_action_in_use = true;

[_heli, true] remoteExec ["life_fnc_rappelRope", _heli];

private _offsetZ = -1.2;

moveOut player;
player attachTo [_heli, [_anchorX, _anchorY, _offsetZ]];

private _anim = if ((primaryWeapon player) isEqualTo "") then {"LadderCivilStatic"} else {"LadderRifleStatic"};
player switchMove _anim;

// 45 is X. A raw keycode because nothing in Arma's control list means 'let go of a rope'
private _cutHandler = (findDisplay 46) displayAddEventHandler ["KeyDown", {
	params ["", "_key"];

	if (_key isEqualTo 45) then {life_rappelling = false};

	false
}];

["Roping out. Press X to cut loose.", "basic"] spawn life_fnc_handleMessage;

private _step = 0.05;
private _warned = false;
private _struck = false;

// Carried across the sleep: the heli moves the player during it, so both ends of the sweep are needed
private _last = getPosASL player;

while {true} do {
	uiSleep _step;

	if (isNull _heli || {!alive _heli}) exitWith {};
	if !(alive player) exitWith {};
	if !(life_rappelling) exitWith {};      // they cut the rope
	if (life_isDowned) exitWith {};

	// The pilot pulling away does not drop you, it only stops the descent
	private _heliAlt = (getPosATL _heli) select 2;
	private _hold = ((speed _heli) > _maxSpeed) || {_heliAlt > _maxAlt};

	private _from = _last;

	if (_hold) then {
		if !(_warned) then {
			_warned = true;
			["The helicopter is moving - you are holding on until it settles.", "basic"] spawn life_fnc_handleMessage;
		};
	} else {
		_warned = false;
		_offsetZ = _offsetZ - (_rate * _step);
		player attachTo [_heli, [_anchorX, _anchorY, _offsetZ]];
	};

	// Attachment switches collision off, so sweep the ground actually covered, heli movement included
	private _now = getPosASL player;
	private _travel = _now vectorDiff _from;

	_last = _now;

	// Reach past the end point so contact registers as the body arrives, not once it is inside
	private _lead = if ((vectorMagnitude _travel) > 0.001) then {
		(vectorNormalized _travel) vectorMultiply 0.5
	} else {
		[0, 0, -0.5]
	};

	private _end = _now vectorAdd _lead;

	// lineIntersectsSurfaces excludes the aircraft but not the rope, which hangs on the player's own line
	private _ropeObjects = ropes _heli;
	private _blocked = -1;

	// Feet, chest and head. One ray from the feet misses walls the legs pass and the head hits
	{
		private _lift = [0, 0, _x];
		private _hits = lineIntersectsSurfaces [_from vectorAdd _lift, _end vectorAdd _lift, player, _heli, true, 5, "GEOM", "NONE"];

		private _real = _hits findIf {
			private _hit = _x select 2;
			private _parent = _x select 3;

			!(_hit in _ropeObjects) && {!(_parent in _ropeObjects)} && {!(_hit isEqualTo _heli)} && {!(_parent isEqualTo _heli)}
		};

		if (_real > -1) exitWith {_blocked = _real};
	} forEach [0.2, 0.9, 1.6];

	if (_blocked > -1) exitWith {_struck = true};
	if (((getPosATL player) select 2) <= 0.7) exitWith {};
};

(findDisplay 46) displayRemoveEventHandler ["KeyDown", _cutHandler];

detach player;
player switchMove "";

life_rappelling = false;
life_action_in_use = false;

if (_struck) then {
	["You hit something on the way down and lost the rope.", "basic"] spawn life_fnc_handleMessage;
};

[_heli, false] remoteExec ["life_fnc_rappelRope", _heli];
