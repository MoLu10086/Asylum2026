
params [["_flag", objNull, [objNull]]];

_flag setVariable ["turfActive", true, true];

_flag getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] params [
	["_gangID", -1, [0]],
	["_gangName", "Unknown", [""]],
	["_active", false, [false]],
	["_playerCapturer", "Unknown", [""]]
];

private _originalOwner = _gangID;

(switch (str _flag) do {
	case "rodo_flag": { ["Rodopoli", "increased gather speed of ephedra, increased sell price to the Drug Dealer and Wong's Triad, increased processing speed of illegal drugs", "rodo"] };
	case "syrta_flag": { ["Syrta", "chance of double barley/berry/corn when gathering, increased sell price and reduced tax on alcohol", "syrta"] };
	case "panagia_flag": { ["Panagia", "discounted weapons at the gun store, discounted crafting and factory recipes, increased gather speed at legal resource zones, increased pay from robbing the bank", "panagia"] };
	case "zaros_flag": { ["Zaros", "Turf Chop Shop, discounted vehicle claiming, increased chop shop sell price, increased lockpick success chance", "zaros"] };
	//case "pstash_flag": { ["Pyrgos Stash House", "full rebel outpost with drug dealer, 5% of all drugs sold in Pyrgos", "pyrgos stash house"] };
	//case "kstash_flag": { ["Kavala Stash House", "full rebel outpost with drug dealer, 5% of all drugs, and commodoties sold in Kavala,", "kavala stash house"] };
	//case "astash_flag": { ["Athira Stash House", "full rebel outpost with wongs triad, 5% of all illegal meats and liquor sold in Athira", "athira stash house"] };
}) params ["_turfName", "_benefits", "_dbName"];

_flag setVariable ["ga_turf_data", [-1, "Uncontrolled", true, "Unknown"], true];

private _turfFlags = ["rodo_flag", "syrta_flag", "panagia_flag", "zaros_flag"];
//private _stashHouseFlags = ["pstash_flag", "kstash_flag", "astash_flag"];

(switch (true) do {
	case ((str _flag) in _turfFlags): { ["The gang turf of", "Gang turf", 750] };
	// case ((str _flag) in _stashHouseFlags): { ["", "", 250] };
}) params ["_title", "_header", "_maxDistanceRadius"];

[format ["<t color='#ff0000'><t size='1.3'><t align='center'>%1 %3<br/><br/><t size='0.8'><t color='#ffffff'> %2 <t color='#ff0000'>%1</t> is now up for capture for the next 15 minutes! Any gang member can capture it by using the flag at the location.", _turfName,_title,_header], "turf"] remoteExec ["life_fnc_handleMessage", civilian];

//randomly give gifts
if (random 100 <= 25) then {
	SRV_Config params ["_halloween", "_xmas"];
	if (_halloween isEqualTo 1) then {[1] remoteExec ["life_fnc_giveGift", civilian]};
	if (_xmas isEqualTo 1) then {[2] remoteExec ["life_fnc_giveGift", civilian]};
};

private _marker = format ["turf_label_%1", _flag];
_marker setMarkerColor "ColorRed";
(format ["turf_area_%1", _flag]) setMarkerColor "ColorRed";

private _started = time;
waitUntil { uiSleep 5; (((time - _started) > 900)) && !((_flag getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] select 0) isEqualTo -1)};

// Get turf data after turf timer is up or first capture
_flag getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] params [
	["_gangID", -1, [0]],
	["_gangName", "Unknown", [""]],
	["_active", false, [false]],
	["_playerCapturer", "Unknown", [""]]
];

// Make turf uncapturable
_flag setVariable ["ga_turf_data", [_gangID, _gangName, false, _playerCapturer], true];

_marker setMarkerColor "ColorUNKNOWN";
(format ["turf_area_%1", _flag]) setMarkerColor "ColorUNKNOWN";

// If turf was captured by another gang, check if member count exceeds 5. If not, make them turf owner
if !(_originalOwner isEqualTo _gangID) then {
	private _friendlyInArea = allPlayers select {
		private _distanceToFlag = (getMarkerPos _marker) distance _x;
		private _playerGangId = (_x getVariable ["gang_data", []]) param [0, -51];

		(_distanceToFlag < _maxDistanceRadius) && (_playerGangId isEqualTo _gangID)
	};

	if (count _friendlyInArea > 5) exitWith {
		[format ["<t color='#ff0000'><t size='1.3'><t align='center'>%3<br/><br/><t size='0.8'><t color='#ffffff'>%2 <t color='#ff0000'>%1</t> failed to be taken by your gang due to too many gang members in the region!", _turfName,_title,_header], "turf"] remoteExec ["life_fnc_handleMessage", _friendlyInArea];
	};

	private _ownedTurfCount = 0;
	{
		private _xGangID = _x getVariable ["ga_turf_data", [-1, "Unknown", false]] select 0;
		if (_gangID isEqualTo _xGangID) then {_ownedTurfCount = _ownedTurfCount + 1;};
	} forEach [rodo_flag, syrta_flag, panagia_flag, zaros_flag];

	if (_ownedTurfCount > 1) then {
		_benefits = _benefits + " as well as reduced weapon prices for holding multiple turf areas";
	};

	[format ["<t color='#ff0000'><t size='1.3'><t align='center'>%6<br/><br/><t size='0.8'><t color='#ffffff'>%5 <t color='#ff0000'>%1</t> was captured by %2 for <t color='#ff0000'>%3</t>! Gang benefits are %4.", _turfName, _playerCapturer, _gangName, _benefits,_title,_turfName], "turf"] remoteExec ["life_fnc_handleMessage", civilian];
	private _query = format ["UPDATE turfs SET gang_id='%1', gang_name='%2' WHERE server='%3' AND name='%4'", _gangID, _gangName, ASY_Server, _dbName];
	[_query, 1] call RDB_fnc_asyncCall;
	_flag setVariable ["ga_turf_data", [_gangID, _gangName, false, _playerCapturer], true];

	[90, true] remoteExec ["life_fnc_addInfamy", _friendlyInArea];
	[2, 5] remoteExec ["life_fnc_updateRemoteStat", _friendlyInArea];
	["turfscaptured", 1] remoteExec ["life_fnc_statArrUpdate", _friendlyInArea];
};

_flag setVariable ["captureCooldownEnd", serverTime, true];
_flag setVariable ["turfActive", false, true];