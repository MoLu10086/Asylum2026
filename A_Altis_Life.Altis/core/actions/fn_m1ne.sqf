// File: fn_m1ne.sqf
// Author: Paratus
// Description: Master mining script!

params [
	["_zone","",[""]],
	["_distance",0,[0]]
];

if (life_action_in_use) exitWith {};
if (life_inv_pickaxe < 1) exitWith { ["You must have a pickaxe in order to gather this resource.", "basic"] spawn life_fnc_handleMessage; };

private _yield = switch (true) do {
	case (_zone in ["mine_2","mine_3","mine_4","mine_5"]): {1}; // Medium
	case (_zone in ["mine_1","mine_6"]): {2}; // High
};

titleText [format ["Mining..."], "PLAIN DOWN"];
PlaySound "pickaxe";

life_action_gathering = true;
life_action_in_use = true;
private _startPos = getPos player;
private _delay = 3;
private _ironChance = 3;
private _diamondChance = 3;
private _random = "";
private _gathered = [];
private _exit = false;
["AinvPercMstpSnonWnonDnon_Putdown_AmovPercMstpSnonWnonDnon", 2.5] spawn life_fnc_handleAnim;

for "_i" from 0 to 1 step 0 do {
	private _amount = 1;
	uiSleep _delay;
	_random = if ((life_is_arrested select 0) isEqualTo 0) then {
		switch (true) do {
			//case (random 1000 < 1): { "cryptoCooler"; };
			case (random 2000 < 1): { "treasuremap"; };
			case (random 5000 < 2): { "goldnugget"; };
			case (random 250 < 3): { "diamondf"; };
			case (floor ((random 13) * _yield) < 1): { "rock"; };
			case (floor (random (500 / _yield)) < 1): { "diamondf"; };
			case (floor (random (_ironChance / _yield)) < 1): { "ironore"; };
			case (floor (random (_diamondChance / _yield)) < 1): { "diamond"; };
			case (floor (random (2 / _yield)) < 1): { "copperore"; };
			case (floor (random (4 / _yield)) < 1): { "sand"; };
			default {"rock"};
		};
	};


	if ([true, _random, _amount] call life_fnc_handleInv) then {
		titleText [format ["Mined %1 %2. %3/%4", _amount, ["getName", _random] call life_fnc_virtItemCfg, life_carryWeight, life_maxWeight], "PLAIN DOWN"];
		if (life_currentTalents < 10) then {life_side_exp = life_side_exp + 2;};

		private _index = _gathered findIf {(_x select 0) isEqualTo _random};

		if (_index isEqualTo -1) then {
			_gathered pushBack [_random, _amount];
		} else {
			private _currentAmount = (_gathered select _index) select 1;
			(_gathered select _index) set [1, _currentAmount + _amount];
		};

		[_random, _amount] call life_fnc_statArrUpdate;
		["gather_mine"] call life_fnc_blueprintRoll;
	} else {
		_exit = true;
	};
	if (_exit  || (player distance (getMarkerPos _zone) > 75) || !(isNull objectParent player) || !life_action_in_use) exitWith {};
};

if (_exit) then {
	titleText ["Mining done. You can't hold more minerals.", "PLAIN DOWN"];
	playSound "ziptie";
	playSound "ziptie";
	playSound "ziptie";
} else {
	titleText ["Mining cancelled.", "PLAIN DOWN"];
};

[] spawn life_fnc_handleAnim;
life_action_gathering = false;
life_action_in_use = false;

[["-GATHER-", player, profileName, format ["mined %1 at position %2.", _gathered apply {[["getName", _x select 0] call life_fnc_virtItemCfg, _x select 1]}, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
