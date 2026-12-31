// File: fn_blackMarketCollect.sqf
// Description: Take what a drug house has produced. Holding gang only, not while a capture window is open. Fills what you can carry and leaves the rest.

params [
	["_flag", objNull, [objNull]]
];

if (isNull _flag) exitWith {};
if (life_action_in_use) exitWith {};
if (life_gang_data isEqualTo []) exitWith {};
if (!alive player || life_isDowned) exitWith {};
if (player getVariable ["ga_restrained", false]) exitWith {};

(_flag getVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1]]) params ["_owner", "_ownerName", "", "_contestEnd"];

if !(_owner isEqualTo (life_gang_data select 0)) exitWith {
	["This stash is not yours to open.", "basic"] spawn life_fnc_handleMessage;
};

// Shut for the whole capture window, for the holder as much as for anybody else.
// What is in the box is what the fight is over.
if (_contestEnd > -1) exitWith {
	["The stash is sealed while this place is being fought over.", "basic"] spawn life_fnc_handleMessage;
};

private _crate = _flag getVariable ["ga_bmCrate", objNull];
if (isNull _crate) exitWith {};

private _zone = ["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg;
if (_zone isEqualTo []) exitWith {};

private _drug = _zone select 3;
private _name = ["getName", _drug] call life_fnc_virtItemCfg;

(_crate getVariable ["ga_vinv", [[], 0]]) params ["_items", ""];
private _held = (_items param [_items findIf {(_x select 0) isEqualTo _drug}, [_drug, 0]]) select 1;

if (_held < 1) exitWith {[format ["There is no %1 stashed here yet.", _name], "basic"] spawn life_fnc_handleMessage;};

life_action_in_use = true;

// One at a time until the bag is full, so the count is what actually fitted
private _taken = 0;

for "_i" from 1 to _held do {
	if !([true, _drug, 1] call life_fnc_handleInv) exitWith {};
	_taken = _taken + 1;
};

life_action_in_use = false;

if (_taken isEqualTo 0) exitWith {["You cannot carry any more.", "basic"] spawn life_fnc_handleMessage;};

player setVariable ["gang_data", life_gang_data, true];

["collect", [_flag, _taken]] remoteExec ["TON_fnc_blackMarketSRV", 2];

private _left = _held - _taken;

[format ["You took %1 %2%3.", _taken, _name, if (_left > 0) then {format [", leaving %1 behind", _left]} else {""}], "basic"] spawn life_fnc_handleMessage;
