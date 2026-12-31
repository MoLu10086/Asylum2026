// File: fn_sellOil.sqf
// Author: Tonic
// Description: Sells the oil to the oil trader. Will be revised.

private _price = ["getLowestPrice", "oilp"] call life_fnc_virtItemCfg;
private _oilAmount = life_inv_oilp;

_price = _price * _oilAmount;

if ([false, "oilp", _oilAmount] call life_fnc_handleInv) then {
  life_cash = life_cash + _price;
  life_ucashCacheC = ((life_cash / 2) + 5);
  [0] call life_fnc_ClUpdatePartial;
  titleText [format ["You have sold %1 barrels of oil for $%2", _oilAmount, [_price] call life_fnc_numberText], "PLAIN DOWN"];
  // HandleQuestActions (Search me to find all handlers)
  ["sell", "oilp", _oilAmount] spawn life_fnc_handleQuest;
};
