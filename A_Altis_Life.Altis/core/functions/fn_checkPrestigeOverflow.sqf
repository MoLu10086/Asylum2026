// File: checkPrestigeOverflow.sqf
// Author: ObiWoki
// Description: checks the overflow of prestige

if (life_moneyprestige <= 100) exitWith {};

private _preBalanceAtm = life_atmcash;
private _preBalancePrestige = life_moneyprestige;

private _packet = [player, playerSide, getPlayerUID player, 25];

	life_atmcash = life_atmcash + life_moneyprestige;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);

    // Add the overflow to the player's prestige
    life_moneyprestige = 0;
	life_umoneyprestigeCacheC= ((life_moneyprestige / 4) + 12);

    if ([] call life_fnc_checkIntegrity) exitWith {};


[format["Congratulations you just cashed in your prestige! Your bank account is now %1",[life_atmcash] call life_fnc_numberText], "basic"] call life_fnc_handleMessage;

_packet pushback life_moneyprestige;
[_packet, "RDB_fnc_updatePartial", false, false] call life_fnc_MP;

[["-MONEYPRESTIGE-", player, (profileName), format ["had their atm and prestige changed ATM: (PRE: $%1 - POST: $%2), moneyprestige: (PRE: $%3 - POST: $%4) by checkPrestigeOverflow", _preBalanceAtm, life_atmcash, _preBalancePrestige, life_moneyprestige]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;










/*
private _capNumber = 10000000;
private _capIncrease = 1000000;

private _moneyCap = _capNumber + (_capIncrease * (floor (life_moneyprestige / _capNumber)));
if (life_atmcash <= _moneyCap) exitWith {};

private _preBalanceAtm = life_atmcash;
private _preBalancePrestige = life_moneyprestige;
private _initialLevel = floor (life_moneyprestige / _capNumber);

private _packet = [player, playerSide, getPlayerUID player, 25];

while {life_atmcash > _moneyCap} do {
    // Calculate how much overflow money is above the cap
    private _overflow = life_atmcash - _moneyCap;

    // Limit the overflow to only 10 million per cycle (to increment prestige properly)
    if (_overflow > _capNumber) then {
        _overflow = _capNumber;
    };

	life_atmcash = life_atmcash - _overflow;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);

    // Add the overflow to the player's prestige
    life_moneyprestige = life_moneyprestige + _overflow;
	life_umoneyprestigeCacheC= ((life_moneyprestige / 4) + 12);

	// Update the money cap based on new prestige (1 million increase for each 10 million prestige)
    private _newMoneyCap = _capNumber + (_capIncrease * (floor (life_moneyprestige / _capNumber)));
	if (_moneyCap != _newMoneyCap) then {
        _moneyCap = _newMoneyCap;
    } else {
        [format["The contribution of $%1 in your bank account has gone to your money prestige pile!<br />You still need $%2 more money prestige for the next level.", [_overflow] call life_fnc_numberText, [(_capNumber - (life_moneyprestige mod _capNumber))] call life_fnc_numberText], "basic"] call life_fnc_handleMessage;
    };

    if ([] call life_fnc_checkIntegrity) exitWith {};
};

if (_initialLevel != floor (life_moneyprestige / _capNumber)) then {
    [format["Congratulations you just prestiged into the next level! You have gone up from level %1 to level %2, your moneycap has been increased with %3", _initialLevel, floor (life_moneyprestige / _capNumber), [_capIncrease] call life_fnc_numberText], "basic"] call life_fnc_handleMessage;
};

_packet pushback life_moneyprestige;
[_packet, "RDB_fnc_updatePartial", false, false] call life_fnc_MP;

[["-MONEYPRESTIGE-", player, (profileName), format ["had their atm and prestige changed ATM: (PRE: $%1 - POST: $%2), moneyprestige: (PRE: $%3 - POST: $%4) by checkPrestigeOverflow", _preBalanceAtm, life_atmcash, _preBalancePrestige, life_moneyprestige]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
*/