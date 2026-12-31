// File: fn_addLottoFunds.sqf
// Description: Adds a dollar amount to the lottery jackpot, e.g. governor tax diverted during domination (see core\gov\fn_govSystem.sqf "payGovernorTax"); separate from fn_add2Lotto.sqf, which also rolls the ticket-purchase win chance. The broadcast and save are batched onto a timer, but life_lotteryVal itself updates immediately so ticket purchases and win payouts always read the true jackpot.

params [
	["_amount", 0, [0]]
];

if (_amount <= 0) exitWith {};

// Normally set up in life_server\init.sqf, but defaulted here too, since running before the init lines (or a hot-loaded build) would otherwise throw on an undefined variable and silently drop the funds.
if (isNil "SRV_lottoFlushQueued") then {SRV_lottoFlushQueued = false};
if (isNil "SRV_lottoRemainder") then {SRV_lottoRemainder = 0};

// life_lotteryVal must stay a whole number of thousands for fn_add2Lotto's milestone check, so dollars are banked here and only whole thousands handed over, carrying the (possibly briefly negative) remainder into the next contribution so nothing is lost over a run of sales.
SRV_lottoRemainder = SRV_lottoRemainder + _amount;

private _wholeThousands = round (SRV_lottoRemainder / 1000);

// Still under the rounding threshold -- it's all carry, the jackpot hasn't moved, so there's nothing to broadcast or save yet.
if (_wholeThousands isEqualTo 0) exitWith {};

life_lotteryVal = life_lotteryVal + _wholeThousands;
SRV_lottoRemainder = SRV_lottoRemainder - (_wholeThousands * 1000);

// A flush is already waiting and reads life_lotteryVal when it fires, so there's nothing more to queue.
if (SRV_lottoFlushQueued) exitWith {};
SRV_lottoFlushQueued = true;

[] spawn {
	private _startVal = life_lotteryVal;

	uiSleep 180;

	SRV_lottoFlushQueued = false;

	// A value below where this window started means fn_add2Lotto reset the pot mid-window and already broadcast/saved that itself; skip the flush rather than write over the reset.
	if (life_lotteryVal < _startVal) exitWith {};

	publicVariable "life_lotteryVal";
	profileNamespace setVariable ["asy_lotto", life_lotteryVal];
};
