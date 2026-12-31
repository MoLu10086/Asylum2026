// File: fn_getDominationTaxRate.sqf
// Description: The domination split as [_govRate, _lottoRate, _potRate], fractions of the sale price while the event runs. Normal shops in the polygon charge _govRate + _lottoRate as tax (see fn_getGovTax.sqf); rebel safezone shops hand over the whole price instead, split governor/jackpot/pot with the remaining 25% destroyed as a money sink (see fn_govSystem.sqf "payDominationPot").
// The governor is capped at 2% of a purchase here regardless of what they set on the law menu
// slider, and takes less than that only if they have set themselves below it.

private _govRate = 0.02 min ((SRV_governorData param [2, 0]) / 100);

[_govRate, 0.03, 0.70]
