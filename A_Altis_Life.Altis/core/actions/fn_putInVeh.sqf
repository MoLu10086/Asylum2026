// File: fn_putInVeh.sqf

params [
	["_vehicle",objNull,[objNull]]
];

private _nearest = life_escort;

if (isNull _nearest) exitWith {};
if (!isPlayer _nearest || !alive _nearest) exitWith {["You can't put a dead body in your vehicle. The upholstery will stink.", "basic"] spawn life_fnc_handleMessage;};
if (_nearest distance player > 10) exitWith {["You are too far away from the player", "basic"] spawn life_fnc_handleMessage;};
if !(_nearest getVariable ["ga_restrained",false]) exitWith {["Can't put someone in a vehicle when they're not restrained.", "basic"] spawn life_fnc_handleMessage;};

[[false],"life_fnc_setUnconscious",_nearest] spawn life_fnc_MP;
detach _nearest;
life_escort = objNull;

_nearest setVariable ["ga_escorting",nil,true];
_nearest setVariable ["ga_transporting",true,true];
_nearest action ["getInCargo", _vehicle];

uiSleep 1;

private _countCargo = (count fullCrew [_vehicle, "cargo", true]);
private _countTurret = (count fullCrew [_vehicle, "turret", true]);
private _totalCount = _countCargo + _countTurret;
private _seats = [];

for "_x" from 0 to _totalCount do {_seats pushBack _x};

if (typeOf _vehicle in ["O_T_LSV_02_unarmed_F", "B_T_LSV_01_unarmed_F", "C_Offroad_01_comms_F", "C_Offroad_02_unarmed_F"]) then {
	[[_vehicle], "life_fnc_putInVehAction", _nearest] spawn life_fnc_MP;
} else {
	{
		scopeName "positionLoop";
		if (vehicle _nearest isEqualTo _nearest) then {
			_nearest action ["getInCargo", _vehicle, _x];
			_nearest action ["getInCommander", _vehicle];
			_nearest action ["getInTurret", _vehicle, [_x]];
		} else {
			breakOut "positionLoop";
		};
	} forEach _seats;
};

//_vehicle setVariable ["ga_isTransporting",true,true];
player setVariable ["ga_escortObj", nil];
