// File: fn_playSound.sqf
// Author: Paratus
// Description: Plays a sound, allowing for MP.

params [
  ["_source", objNull, [objNull]],
  ["_sound", "", [""]],
  ["_isPlaySound", false, [false]]
];

if (isNull _source && !(_isPlaySound)) exitWith {};

if (_isPlaySound) then {
    playSound _sound;
} else {
    _source say3D _sound;
};
