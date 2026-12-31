// File: fn_setPain.sqf
// Author: Paratus

params [
  ["_pain",0,[0]]
];

life_pain = _pain;

if (_pain > 0) then {
  player setVariable ["ga_pain", _pain, true];
  systemChat "You are in pain";
  profileNamespace setVariable ["ga_pain", _pain];

  _pain spawn{
    private _pain = _this;
    while {true} do {
      if !(_pain isEqualTo life_pain) exitWith {};
      resetCamShake;
      addCamShake [1, 2, _pain * 10];
      uiSleep 3.5;
    };
  };
}  else {
  if (player getVariable ["ga_pain", -1] > 0) then {
    player setVariable ["ga_pain", nil, true];
    profileNamespace setVariable ["ga_pain", _pain];
  };
};
