// File: fn_urlFetchData.sqf
// Author: Killzone Kid edited by Mr. Slick
// Description: Recieves requested api data based on url given

params [
	["_urlString", "", [""]]
];

private _whitelistedTagLinks = ["https://api.lunarcrush.com"];
private _notWhitelisted = ((_whitelistedTagLinks findIf {_urlString find _x isNotEqualTo -1}) isEqualTo -1);

if (_notWhitelisted) exitWith {};

private "_result";

waitUntil {
	uiSleep 0.5;
    if ("url_fetch" callExtension format ["%1", _urlString] isEqualTo "OK") exitWith {true};
    false
};

waitUntil {
	uiSleep 0.5;
    _result = "url_fetch" callExtension "OK";
    if (_result isNotEqualTo "WAIT") exitWith {true};
    false
};

SRV_urlRequestData = _result;
