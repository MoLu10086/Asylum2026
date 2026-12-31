// File: fn_handleInv.sqf
// Author: Tonic
// Description:
// Do I really need one?

params [
	["_math",false,[false]],
	["_item","",[""]],
	["_num",0,[0]]
];

if (_item isEqualTo "" || _num isEqualTo 0) exitWith {false};

private _var = format ["life_inv_%1", _item];

if (_math) then {
	private _diff = [_item, _num, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
	_num = _diff;
	if (_num <= 0) exitWith {false};
};

private _weight = (["getItemWeight",_item] call life_fnc_virtItemCfg) * _num;
private _value = missionNamespace getVariable _var;

private _totalItemsActual = 0;
{
	_totalItemsActual = _totalItemsActual + (missionNameSpace getVariable _x);
} forEach life_invMonVars;
private _hackExit = false;

if (_totalItemsActual > (life_invMonitor - life_invRVar) || _totalItemsActual >= 130) then {
	_hackExit = true;
	private _hackedItemArray = [];
	private _count = 0;

	{
		if ((missionNameSpace getVariable _x) > 0) then {
			_hackedItemArray pushBack [_x, (missionNameSpace getVariable _x)];
			_count = _count + (missionNamespace getVariable _x);
		};
	} forEach life_invMonVars;

	if (_count <= (life_invMonitor - life_invRVar)) exitWith {
		_hackExit = false;
	};

	[player, [3, (life_invMonitor - life_invRVar), _totalItemsActual, str _hackedItemArray]] remoteExec ["TON_fnc_wacClient", 2];

	//[[5, player, (life_invMonitor - life_invRVar), _totalItemsActual, _hackedItemArray], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
	//[[5, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
	[] spawn {uiSleep 2; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};
};

if (_hackExit) exitWith {false};

private "_return";

if (_math) then {
	// Lets add!
	if ((life_carryWeight + _weight) <= life_maxWeight) then {
		life_invMonitor = life_invMonitor + _num;
		missionNamespace setVariable [_var,(_value + _num)];

		if ((missionNamespace getVariable _var) > _value) then {
			life_carryWeight = life_carryWeight + _weight;
			_return = true;
		} else {
			_return = false;
		};
	} else {
		_return = false;
	};
} else {
	// Lets subtract!
	if ((_value - _num) < 0) then {
		_return = false;
	} else {
		missionNamespace setVariable [_var,(_value - _num)];
		life_invMonitor = life_invMonitor - _num;

		if ((missionNamespace getVariable _var) < _value) then {
			life_carryWeight = life_carryWeight - _weight;
			_return = true;
		} else {
			_return = false;
		};
	};
};

_return;
