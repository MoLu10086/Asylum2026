// File: fn_medicSplit.sqf

params [
  ["_medics",[],[]],
  ["_amount",0,[0]]
];

if (_medics isEqualTo [] || _amount <= 0) exitWith {};

[[2, _amount, "medSplit"], "life_fnc_adjustMoney", _medics] spawn life_fnc_MP;
["moneyearnedmedic", _amount] remoteExec ["life_fnc_statArrUpdate", _medics];
