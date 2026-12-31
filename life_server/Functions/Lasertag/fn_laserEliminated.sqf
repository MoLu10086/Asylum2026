/*
	File: fn_laserEliminated.sqf
	Author: Paratus

	Description:
	Tagged the F' up!
*/

params [
  ["_unit",objNull,[objNull]]
];

// Mark him dead
{
  _x params ["_playerObj", "_team", "_inLaser"];
  if (_playerObj isEqualTo _unit && _inLaser) then {
    (life_laser_players select _forEachIndex) set [2, false];
  };
} forEach life_laser_players;

// Update score to all living players
private _living = [];
{
  _x params ["_playerObj", "_team", "_inLaser"];
  if (_inLaser && (_playerObj distance (getMarkerPos "lasertag")) < 35) then {
    _living pushBack _x;
  };
} forEach life_laser_players;

private _blueAlive = 0;
private _redAlive = 0;

{
  _x params ["_playerObj", "_team", "_inLaser"];
  if (_team isEqualTo 1) then {
    _blueAlive = _blueAlive + 1;
  } else {
    _redAlive = _redAlive + 1;
  };
} forEach _living;

// Check to see if either team has been eliminated
if (_blueAlive isEqualTo 0 || _redAlive isEqualTo 0) then {
	life_laser_inprogress = false;
  {
    _x params ["_playerObj"];
    (owner _playerObj) publicVariableClient "life_laser_inprogress";
  } forEach life_laser_players;
} else {
// If both teams have players, update scores to all living
	life_laser_blue = _blueAlive;
	life_laser_red = _redAlive;
	{
    _x params ["_playerObj"];
    (owner _playerObj) publicVariableClient "life_laser_blue";
    (owner _playerObj) publicVariableClient "life_laser_red";
	} forEach _living;
};
