// File: fn_adminInfo.sqf
// Author: Bryan "Tonic" Boardwine
// Description: Output information received to admin menu.

params [
	["_playerBank", -1, [-1]],
	["_playerCash", -1, [-1]],
	["_playerUID", "", [""]],
	["_playerName", "", [""]],
	["_playerSteamName", "", [""]],
	["_playerOwner", -1, [-1]],
	["_player", objNull, [objNull]]
];

/*
format ["<t size='0.800' color='#ffffff'>Name: %1</t>
<t size='0.800' color='#ffffff'>Steam: %2</t>
<t size='0.800' color='#ffffff'>UID: %3</t>
<t size='0.800' color='#ffffff'>Cash: %4</t>
<t size='0.800' color='#ffffff'>Bank: %5</t>
<t size='0.800' color='#ffffff'>POS: %6</t>", _playerName, _playerSteamName,_playerUID, [_playerCash] call life_fnc_numberText, [_playerBank] call life_fnc_numberText, getPosATL _player];

format ["<t size='0.800' color='#ffffff'>Uniform: %1</t>
<t size='0.800' color='#ffffff'>Backpack: %2</t>
<t size='0.800' color='#ffffff'>Vest: %3</t>
<t size='0.800' color='#ffffff'>Primary Gun: %4</t>
<t size='0.800' color='#ffffff'>Primary Attach: %5</t>
<t size='0.800' color='#ffffff'>Handgun: %6</t>", _uniform, _backpack, _vest, _primaryWeapon, _attachments, _attachments];
*/


if (_playerOwner isEqualTo -1 || isNull _player) exitWith {};

disableSerialization;
private _display = findDisplay 12900;
if (isNull _display) exitWith {}; // Admin closed the menu before the query came back

private _leftText = _display displayCtrl 12944;
private _rightText = _display displayCtrl 12945;
private _myAsylum = _display displayCtrl 12913;

private _primaryWeapon = if (primaryWeapon _player isNotEqualTo "") then { ([primaryWeapon _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _handgunWeapon = if (handgunWeapon _player isNotEqualTo "") then { ([handgunWeapon _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _secondaryWeapon = if (secondaryWeapon _player isNotEqualTo "") then { ([secondaryWeapon _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _vest = if (vest _player isNotEqualTo "") then { ([vest _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _uniform = if (uniform _player isNotEqualTo "") then { ([uniform _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _backpack = if (backpack _player isNotEqualTo "") then { ([backpack _player] call life_fnc_fetchCfgDetails select 1) } else {"None"};
private _attachments = [];

private "_tmp";
if !(primaryWeapon _player isEqualTo "") then {
	{
		if !(_x isEqualTo "") then {
			_tmp = ([_x] call life_fnc_fetchCfgDetails select 1);
			_attachments pushBack _tmp;
		};
	} forEach (primaryWeaponItems _player);
};
if (_attachments isEqualTo []) then {_attachments = "None"};

// Get nearest town
private _nearestTown = "Unknown";
private _locations = nearestLocations [getPosATL _player, ["NameCityCapital", "NameCity"], 10000];
if (count _locations > 0) then {
	_nearestTown = text (_locations select 0);
};

// Calculate distance from admin
private _distance = round (player distance2D _player);

_leftText ctrlSetStructuredText parseText format ["<t size='0.800' color='#ffffff'>Name: %1</t><br/><t size='0.800' color='#ffffff'>Steam: %2</t><br/><t size='0.800' color='#ffffff'>UID: %3</t><br/><t size='0.800' color='#ffffff'>Cash: $%4</t><br/><t size='0.800' color='#ffffff'>Bank: $%5</t><br/><t size='0.800' color='#ffffff'>POS: %6</t><br/><t size='0.800' color='#ffffff'>Town: %7</t><br/><t size='0.800' color='#ffffff'>Distance: %8m</t>", _playerName, _playerSteamName,_playerUID, [_playerCash] call life_fnc_numberText, [_playerBank] call life_fnc_numberText, getPosATL _player, _nearestTown, _distance];
_rightText ctrlSetStructuredText parseText format ["<t size='0.700' color='#ffffff'>Uniform: %1</t><br/><t size='0.700' color='#ffffff'>Backpack: %2</t><br/><t size='0.700' color='#ffffff'>Vest: %3</t><br/><t size='0.700' color='#ffffff'>Primary Gun: %4</t><br/><t size='0.700' color='#ffffff'>Primary Attach: %5</t><br/><t size='0.700' color='#ffffff'>Handgun: %6</t><br/><t size='0.700' color='#ffffff'>Secondary: %7</t>", _uniform, _backpack, _vest, _primaryWeapon, _attachments, _handgunWeapon, _secondaryWeapon];
_myAsylum ctrlSetStructuredText parseText format ["<a align='center' valign='middle' href='https://my.asylum-redux.com/player-detail?playerid=%1'>MYASYLUM<' /></a>", _playerUID];
