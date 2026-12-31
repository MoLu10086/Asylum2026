// File: fn_add2Lotto.sqf
// Author: Paratus

params [
	["_unit", objNull, [objNull]]
];

if (isNull _unit) exitWith {};

if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _lottoVal = (life_lotteryVal * 1000);
if (floor(random 1000) isEqualTo 0) then {
	// 1 in 1000 chance to win
	[2, _lottoVal] remoteExecCall ["life_fnc_lottoTix", _unit];
	[format ["<t color='#00BFFF'><t size='1'>  Lottery Won!</t></t><br/>The $%2 lottery has been won by %1!", name _unit, [_lottoVal] call life_fnc_numberText], "lottoinfo"] remoteExec ["life_fnc_handleMessage", -2];
	["-LOTTOWIN-", _unit, name _unit, format ["won $%1 from the lottery.", [_lottoVal] call life_fnc_numberText]] spawn TON_fnc_logIt;
	life_lotteryVal = 25;
} else {
	life_lotteryVal = life_lotteryVal + 1;
	[format ["<t color='#00BFFF'><t size='1'>  Not a Winner!</t></t><br/>Sorry, try again. New Lottery Jackpot: $%1", [(life_lotteryVal * 1000)] call life_fnc_numberText], "lottoinfo"] remoteExec ["life_fnc_handleMessage", _unit];
	["-LOTTOLOST-", _unit, name _unit, format ["bought a lotto ticket. Lottery Value: $%1", [(life_lotteryVal * 1000)] call life_fnc_numberText]] spawn TON_fnc_logIt;

	if (life_lotteryVal in [250, 500, 680, 750, 820, 990, 1100, 1250, 1500, 1750, 1850, 2000, 2250, 2500, 2800, 3000, 3150]) then {
		[format ["<t color='#00BFFF'><t size='1'><t align='center'>Asylum Lottery</t></t></t><br/>The Asylum lottery is currently at $%1! Other citizens are currently trying to win the jackpot, play now at any Altis Gas Station for your chance to win big!", [(life_lotteryVal * 1000)] call life_fnc_numberText], "lottoinfo"] remoteExec ["life_fnc_handleMessage", -2];
	};

	if (life_lotteryVal > 3250) then {
		if (random(100) > 96) then {
			[format ["<t color='#00BFFF'><t size='1'><t align='center'>Asylum Lottery</t></t></t><br/>The Asylum lottery is currently at $%1! Other citizens are currently trying to win the jackpot, play now at any Altis Gas Station for your chance to win big!", [(life_lotteryVal * 1000)] call life_fnc_numberText], "lottoinfo"] remoteExec ["life_fnc_handleMessage", -2];
		};
	};
};

publicVariable "life_lotteryVal";
profileNamespace setVariable ["asy_lotto", life_lotteryVal];
