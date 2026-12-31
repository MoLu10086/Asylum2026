// File: fn_manageSidechat.sqf

params [
    ["_enable", true, [true]],
    ["_unit", player, [objNull]]
];

private _radio = if (playerSide isEqualTo civilian) then {life_radio_civ} else {life_radio_med};

if (isNil "_radio") exitWith {["An error occurred. Please try again", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west || isNull _unit) exitWith {};

private _radioInfo = radioChannelInfo _radio;
private _radioUnits = _radioInfo select 3;

if (_enable) then {
    if !(_unit in _radioUnits) then {
        _radio radioChannelAdd [_unit];
    };
} else {
    _radio radioChannelRemove [_unit];
};
