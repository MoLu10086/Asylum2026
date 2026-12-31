// File: fn_moneySinkBuy.sqf
// Description: Buys the next Money Sink tier from the ATM. Tiers are bought one at a time and in order, and paid from the bank.

if ([] call life_fnc_checkIntegrity) exitWith {};

if (player getVariable ["ga_restrained", false]) exitWith {};
if (player getVariable ["ga_surrendered", false]) exitWith {};

private _maxTier = ["getMaxTier"] call life_fnc_moneySinkCfg;
private _nextTier = life_moneySinkTier + 1;

if (_nextTier > _maxTier) exitWith {
	[format ["You already own every Money Sink tier (%1 of %1).", _maxTier], "basic"] spawn life_fnc_handleMessage;
};

private _name = ["getName", _nextTier] call life_fnc_moneySinkCfg;
private _cost = ["getCost", _nextTier] call life_fnc_moneySinkCfg;
private _description = ["getDescription", _nextTier] call life_fnc_moneySinkCfg;

if (_cost isEqualTo 0) exitWith {
	["That Money Sink tier is not configured correctly, let a developer know.", "basic"] spawn life_fnc_handleMessage;
};

if (life_atmcash < _cost) exitWith {
	[format ["Tier %1 (%2) costs $%3 from your bank. You are $%4 short.", _nextTier, _name, [_cost] call life_fnc_numberText, [_cost - life_atmcash] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
};

private _confirm = [
	parseText format ["Buy Money Sink tier %1, <t color='#8cff9b'>%2</t>, for <t color='#8cff9b'>$%3</t>?<br/><br/>%4<br/><br/>This comes out of your bank and cannot be refunded.", _nextTier, _name, [_cost] call life_fnc_numberText, _description],
	format ["Money Sink - Tier %1", _nextTier],
	"Buy",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_confirm) exitWith {};

// Re-check after the prompt, the player could have spent the money while it was open
if ([] call life_fnc_checkIntegrity) exitWith {};
if (life_moneySinkTier isNotEqualTo (_nextTier - 1)) exitWith {};
if (life_atmcash < _cost) exitWith {
	["You no longer have enough in the bank for that tier.", "basic"] spawn life_fnc_handleMessage;
};

life_atmcash = (round (life_atmcash - _cost)) max 0;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
life_moneySinkTier = _nextTier;

// Bank first, then the tier, so a player cannot end up holding a tier they never paid for
[1] call life_fnc_ClupdatePartial;
[26] call life_fnc_ClupdatePartial;

[["-MONEYSINK-", player, profileName, format ["bought Money Sink tier %1 (%2) for $%3. Bank is now $%4.", _nextTier, _name, _cost, life_atmcash]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

[format ["You bought Money Sink tier %1, %2. %3", _nextTier, _name, _description], "basic"] spawn life_fnc_handleMessage;
PlaySound "purchase";

// Refresh the ATM so the tier counter on the button updates
if !(isNull (findDisplay 2700)) then {
	[] call life_fnc_moneySinkRefresh;
};
