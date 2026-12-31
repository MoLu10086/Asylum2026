params [
	["_fromUnit", objNull, [objNull]],
	["_toUnit", objNull, [objNull]],
	["_infamyAmount", 0, [0]],
	["_showText", false, [false]]
];

_infamyAmount = floor _infamyAmount;

if (isNull _fromUnit || isNull _toUnit || _infamyAmount isEqualTo 0) exitWith {};

if ([_fromUnit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if (_fromUnit isEqualTo _toUnit) exitWith {
	[_fromUnit, [120, _infamyAmount]] spawn TON_fnc_wacServer;
};

private _fromUnitPlayerId = getPlayerUID _fromUnit;

if (_fromUnitPlayerId isEqualTo "") exitWith {};

private _currentSessionInfamy = localNamespace getVariable ["ga_sessionInfamyRewarded", []];
private _currentSessionInfamyMap = createHashMapFromArray _currentSessionInfamy;
private _rewardedThisSession = _currentSessionInfamyMap getOrDefault [_fromUnitPlayerId, 0];

private _sessionLimit = 1000;

if ((_rewardedThisSession + _infamyAmount) > _sessionLimit) exitWith {
	[_fromUnit, [121, _infamyAmount, name _toUnit, getPlayerUID _toUnit, _sessionLimit]] spawn TON_fnc_wacServer;
};

_currentSessionInfamyMap set [_fromUnitPlayerId, _rewardedThisSession + _infamyAmount];
localNamespace setVariable ["ga_sessionInfamyRewarded", _currentSessionInfamyMap toArray false];

[_infamyAmount, _showText] remoteExec ["life_fnc_addInfamy", _toUnit];