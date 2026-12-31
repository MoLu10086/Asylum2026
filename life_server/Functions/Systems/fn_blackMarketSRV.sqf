// File: fn_blackMarketSRV.sqf
// Description: Server side of the black market drug zones. The server owns who holds each zone and what is in its stash; clients ask, the server decides, exactly like the cartels and turfs.
//
//   Taking the flag doesn't hand the zone over: the first grab opens a contest window, every grab after that moves the flag, and whoever holds it when the window closes keeps the zone for the lockout.
//
//   Per zone the flag carries:
//     ga_bmData  [ownerID, ownerName, ownedAt, contestEnd, leaderID, leaderName]
//                - public, everyone reads it. contestEnd is -1 when no window is
//                  running; while one is, leaderID is whoever has the flag and
//                  stands to keep the zone when it closes. Owner does not change
//                  until then, but the stash is shut to everybody for the whole
//                  window - the point of winning one is what is waiting inside.
//   and the stash crate carries:
//     ga_vinv    [[[item, count]], weight]        - public, the standard shape
//
//   Nothing is written to the database. A restart puts every zone back to uncontrolled with an empty stash.

params [
	["_mode", "", [""]],
	["_arg", objNull, [objNull, "", []]]
];

if (_mode isEqualTo "") exitWith {};

private _cap = ["stashCap"] call life_fnc_blackMarketCfg;
private _range = ["useRange"] call life_fnc_blackMarketCfg;
private _lockout = ["lockoutSeconds"] call life_fnc_blackMarketCfg;
private _contest = ["contestSeconds"] call life_fnc_blackMarketCfg;
private _radius = ["zoneRadius"] call life_fnc_blackMarketCfg;

switch (_mode) do {

	// --- init
	// Puts the flags, crates and markers on the map, then runs production.
	case "init": {
		if !(remoteExecutedOwner isEqualTo 0) exitWith {}; // server only
		if !(ASY_Server isEqualTo 1) exitWith {};

		SRV_blackMarketZones = [];

		{
			_x params ["_id", "_name", "_pos", "_drug"];

			private _flag = createVehicle ["Flag_Red_F", _pos, [], 0, "CAN_COLLIDE"];
			_flag setPosATL _pos;
			_flag allowDamage false;
			_flag setVariable ["ga_bmId", _id, true];
			_flag setVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1, -1, "None"], true];

			// The stash sits beside the flag, using the same ga_vinv shape as houses and vehicle trunks, so seizing it is the same job as seizing either.
			private _crate = createVehicle ["Land_MetalCase_01_large_F", _pos, [], 0, "CAN_COLLIDE"];
			_crate setPosATL (_pos vectorAdd [2, 0, 0]);
			_crate allowDamage false;
			_crate enableSimulationGlobal false;
			_crate setVariable ["ga_vinv", [[], 0], true];

			// Deliberately not given ga_bmId -- the scroll actions key off that, and with it on the crate too you could look at the box and be offered the capture again.
			_flag setVariable ["ga_bmCrate", _crate, true];
			_flag setVariable ["ga_bmLastTick", serverTime];

			// The compound, laid out around the flag in fn_blackMarketCfg; classnames are checked before building since createVehicle on a nonexistent class would throw and take the rest of the compound with it.
			{
				_x params ["_class", "_offset", "_dir"];

				if (isClass (configFile >> "CfgVehicles" >> _class)) then {
					private _prop = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];

					_prop setDir _dir;
					_prop setPosATL (_pos vectorAdd _offset);
					_prop allowDamage false;

					// Simulation off for everything that just sits there. Lamps are the exception - a light with its simulation stopped is an unlit prop.
					if (((toLower _class) find "light") isEqualTo -1) then {
						_prop enableSimulationGlobal false;
					};
				} else {
					diag_log format ["[BLACKMARKET] %1 is not a real class - skipped at %2", _class, _id];
				};
			} forEach (["props"] call life_fnc_blackMarketCfg);

			private _marker = createMarker [format ["%1_marker", _id], _pos];
			// A plain dot, the same one the rest of the map uses for a point of interest; the label underneath says which house it is.
			_marker setMarkerType "mil_dot";
			_marker setMarkerColor "ColorEAST"; // same red the cartel markers use

			// Arma has no bold for marker text, so upper case is what makes these stand out against the Title Case markers elsewhere, with the icon enlarged to match.
			_marker setMarkerText (toUpper _name);
			_marker setMarkerSize [1.25, 1.25];

			private _area = createMarker [format ["%1_area", _id], _pos];
			_area setMarkerShape "ELLIPSE";
			_area setMarkerSize [_radius, _radius];
			_area setMarkerBrush "Grid";
			_area setMarkerColor "ColorEAST";

			SRV_blackMarketZones pushBack _flag;
		} forEach (["zones"] call life_fnc_blackMarketCfg);

		publicVariable "SRV_blackMarketZones";

		// Closing a contest: whoever holds the flag when the window runs out keeps the zone, and the lockout is measured from that moment, not from their last touch.
		private _fnc_settleContest = {
			params ["_flag"];

			(_flag getVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1, -1, "None"]]) params ["_owner", "_ownerName", "_ownedAt", "_contestEnd", "_leaderID", "_leaderName"];

			if (_contestEnd < 0) exitWith {};
			if (serverTime < _contestEnd) exitWith {};

			private _id = _flag getVariable ["ga_bmId", ""];
			private _zoneName = (["zone", _id] call life_fnc_blackMarketCfg) param [1, "A black market"];

			// A window only ever opens on a capture, so there's always somebody leading it; guarded anyway, since an empty window just closes.
			if (_leaderID < 0) exitWith {
				_flag setVariable ["ga_bmData", [_owner, _ownerName, _ownedAt, -1, -1, "None"], true];
			};

			_flag setVariable ["ga_bmData", [_leaderID, _leaderName, serverTime, -1, -1, "None"], true];

			// Production only restarts when the zone actually changes hands -- a gang that held on through the window keeps what it had built up.
			if !(_leaderID isEqualTo _owner) then {
				_flag setVariable ["ga_bmLastTick", serverTime];
			};

			(format ["%1_marker", _id]) setMarkerText (toUpper (format ["%1 - %2", _zoneName, _leaderName]));
			(format ["%1_marker", _id]) setMarkerColor "ColorEAST";
			(format ["%1_area", _id]) setMarkerColor "ColorEAST";

			// Civilians only, here and everywhere else in this file -- nothing about these houses is announced to the APD.
			[format ["<t color='#ff0000'><t size='1.3'><t align='center'>%1<br/><br/><t size='0.8'><t color='#ffffff'>is now held by <t color='#ff0000'>%2</t>. It is theirs for the next %3 minutes.", _zoneName, _leaderName, round (_lockout / 60)], "turf"] remoteExec ["life_fnc_handleMessage", civilian];

			["-BLACKMARKET-", objNull, "SERVER", format ["%1 settled - %2 holds it", _zoneName, _leaderName]] spawn TON_fnc_logIt;
		};

		// Production: every zone pays whether anybody holds it or not, so an uncontrolled one builds up a stash worth taking; the per-zone clock lives on the flag so a change of hands restarts it. This same pass also settles any contest whose time is up.
		for "_i" from 0 to 1 step 0 do {
			uiSleep 10;

			private _interval = ["tickSeconds"] call life_fnc_blackMarketCfg;

			{
				private _flag = _x;

				if !(isNull _flag) then {
					// A window that has run its time is settled here rather than in a spawn of its own, since this loop already walks every zone every ten seconds.
					[_flag] call _fnc_settleContest;

					if ((serverTime - (_flag getVariable ["ga_bmLastTick", serverTime])) >= _interval) then {
						_flag setVariable ["ga_bmLastTick", serverTime];

						private _crate = _flag getVariable ["ga_bmCrate", objNull];
						private _zone = ["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg;

						if (!isNull _crate && {!(_zone isEqualTo [])}) then {
							private _drug = _zone select 3;
							(_crate getVariable ["ga_vinv", [[], 0]]) params ["_items", "_weight"];

							private _held = (_items param [_items findIf {(_x select 0) isEqualTo _drug}, [_drug, 0]]) select 1;

							// The cap is weight, not a count, so a heavy drug fills the stash with fewer of them - 166 cocaine at 3 each.
							private _unitWeight = ["getItemWeight", _drug] call life_fnc_virtItemCfg;

							if ((_weight + _unitWeight) <= _cap) then {
								private _at = _items findIf {(_x select 0) isEqualTo _drug};

								if (_at isEqualTo -1) then {
									_items pushBack [_drug, 1];
								} else {
									(_items select _at) set [1, _held + 1];
								};

								_crate setVariable ["ga_vinv", [_items, _weight + _unitWeight], true];
							};
						};
					};
				};
			} forEach SRV_blackMarketZones;
		};
	};

	// ---------------------------------------------------------------- capture
	// Taking the flag doesn't hand the zone over: the first grab opens a window, every grab after moves the flag, and the window is settled in the production loop above.
	case "capture": {
		private _unit = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _unit) exitWith {};
		if !(side _unit isEqualTo civilian) exitWith {};

		private _flag = _arg;
		if !(_flag isEqualType objNull) exitWith {};
		if (isNull _flag) exitWith {};
		if !(_flag in SRV_blackMarketZones) exitWith {};
		if ((_unit distance _flag) > _range) exitWith {};

		(_unit getVariable ["gang_data", [-1, "None"]]) params [["_gangID", -1], ["_gangName", "None"]];
		if (_gangID isEqualTo -1) exitWith {};

		(_flag getVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1, -1, "None"]]) params ["_owner", "_ownerName", "_ownedAt", "_contestEnd", "_leaderID", "_leaderName"];

		private _id = _flag getVariable ["ga_bmId", ""];
		private _zoneName = (["zone", _id] call life_fnc_blackMarketCfg) param [1, "A black market"];

		// Already the one to beat, or already the holder with no window open -- either way there's nothing here for them to take.
		if (_contestEnd > -1 && {_leaderID isEqualTo _gangID}) exitWith {
			[format ["Your gang already has the flag at %1. Hold it until the timer runs out.", _zoneName], "basic"] remoteExec ["life_fnc_handleMessage", _unit];
		};

		if (_contestEnd < 0 && {_owner isEqualTo _gangID}) exitWith {
			[format ["Your gang already holds %1.", _zoneName], "basic"] remoteExec ["life_fnc_handleMessage", _unit];
		};

		// A settled zone is off limits for the lockout, so no new window opens the moment a gang wins one; they're told how long is left rather than just that it's shut.
		if (_contestEnd < 0 && {_owner > -1} && {(serverTime - _ownedAt) < _lockout}) exitWith {
			private _left = ceil (_lockout - (serverTime - _ownedAt));
			private _mins = floor (_left / 60);
			private _secs = _left - (_mins * 60);

			// Minutes alone would read "0m" for the last stretch of the lockout, which looks open when it is not.
			private _wait = if (_mins > 0) then {format ["%1m %2s", _mins, _secs]} else {format ["%1s", _secs]};

			[format ["%1 can be contested again in %2.", _zoneName, _wait], "basic"] remoteExec ["life_fnc_handleMessage", _unit];
		};

		// First grab opens the window; every grab inside it leaves the clock alone, otherwise a gang could hold a zone forever by taking the flag on a loop.
		private _opening = (_contestEnd < 0);
		if (_opening) then {_contestEnd = serverTime + _contest};

		// Ownership is untouched until the window closes, so whoever holds the zone goes on collecting from it while it's being fought over.
		_flag setVariable ["ga_bmData", [_owner, _ownerName, _ownedAt, _contestEnd, _gangID, _gangName], true];

		// For as long as the window is open the map shows who is winning it rather than who owns it, since ownership is the thing being decided.
		(format ["%1_marker", _id]) setMarkerText (toUpper (format ["%1 - %2 LEADING", _zoneName, _gangName]));
		(format ["%1_marker", _id]) setMarkerColor "ColorOrange";
		(format ["%1_area", _id]) setMarkerColor "ColorOrange";

		private _minsLeft = ceil ((_contestEnd - serverTime) / 60);

		// Civilians only -- the APD are told when it settles, not while gangs are still fighting over it.
		[format ["<t color='#ff0000'><t size='1.3'><t align='center'>%1<br/><br/><t size='0.8'><t color='#ffffff'><t color='#ff0000'>%2</t> is attempting to capture the <t color='#ff0000'>%1</t>. Whoever holds the flag in %3 minutes keeps it.", _zoneName, _gangName, _minsLeft], "turf"] remoteExec ["life_fnc_handleMessage", civilian];

		["-BLACKMARKET-", _unit, name _unit, format ["took the flag at %1 for %2 (%3)", _zoneName, _gangName, if (_opening) then {"opened the window"} else {"contested it"}]] spawn TON_fnc_logIt;
	};

	// --- collect
	// _arg is [flag, how many they managed to fit in their inventory]
	case "collect": {
		private _unit = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _unit) exitWith {};

		_arg params [["_flag", objNull, [objNull]], ["_taken", 0, [0]]];

		if (isNull _flag || {!(_flag in SRV_blackMarketZones)}) exitWith {};
		if ((_unit distance _flag) > _range) exitWith {};
		if (_taken < 1) exitWith {};

		private _gangID = (_unit getVariable ["gang_data", [-1]]) param [0, -1];
		(_flag getVariable ["ga_bmData", [-1, "", -99999, -1]]) params ["_owner", "", "", "_contestEnd"];

		if (_gangID isEqualTo -1 || {!(_gangID isEqualTo _owner)}) exitWith {};

		// Shut for the whole window -- whoever wins it wins what's inside, so the holder can't empty it on their way out.
		if (_contestEnd > -1) exitWith {};

		private _crate = _flag getVariable ["ga_bmCrate", objNull];
		if (isNull _crate) exitWith {};

		private _zone = ["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg;
		if (_zone isEqualTo []) exitWith {};

		private _drug = _zone select 3;
		(_crate getVariable ["ga_vinv", [[], 0]]) params ["_items", "_weight"];

		private _at = _items findIf {(_x select 0) isEqualTo _drug};
		if (_at isEqualTo -1) exitWith {};

		private _held = (_items select _at) select 1;
		_taken = _taken min _held;
		if (_taken < 1) exitWith {};

		if ((_held - _taken) <= 0) then {
			_items deleteAt _at;
		} else {
			(_items select _at) set [1, _held - _taken];
		};

		private _unitWeight = ["getItemWeight", _drug] call life_fnc_virtItemCfg;
		_crate setVariable ["ga_vinv", [_items, (_weight - (_taken * _unitWeight)) max 0], true];

		["-BLACKMARKET-", _unit, name _unit, format ["collected %1 %2 from %3", _taken, _drug, _zone param [1, ""]]] spawn TON_fnc_logIt;
	};

	// --- seize
	// Cops empty the stash into a nearby police vehicle, the same as a house.
	case "seize": {
		private _cop = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _cop) exitWith {};
		if !(side _cop isEqualTo west) exitWith {};

		private _flag = _arg;
		if !(_flag isEqualType objNull) exitWith {};
		if (isNull _flag || {!(_flag in SRV_blackMarketZones)}) exitWith {};
		if ((_cop distance _flag) > _range) exitWith {};

		// Nobody gets into it while it is being fought over, the APD included.
		if (((_flag getVariable ["ga_bmData", [-1, "", -99999, -1]]) param [3, -1]) > -1) exitWith {
			["That stash is sealed while the place is being fought over.", "basic"] remoteExec ["life_fnc_handleMessage", _cop];
		};

		private _crate = _flag getVariable ["ga_bmCrate", objNull];
		if (isNull _crate) exitWith {};

		(_crate getVariable ["ga_vinv", [[], 0]]) params ["_items", "_weight"];
		if (_items isEqualTo []) exitWith {
			["There is nothing stashed here.", "basic"] remoteExec ["life_fnc_handleMessage", _cop];
		};

		private _nearby = nearestObjects [_flag, ["Car", "Air", "Ship"], 30];
		private _vehicle = _nearby param [_nearby findIf {(_x getVariable ["ga_side", ""]) isEqualTo "cop"}, objNull];

		if (isNull _vehicle) exitWith {
			["Bring a police vehicle within 30m to load the seizure into.", "basic"] remoteExec ["life_fnc_handleMessage", _cop];
		};

		(_vehicle getVariable ["ga_vinv", [[], 0]]) params ["_vItems", "_vWeight"];
		private _capacity = (_vehicle getVariable ["ga_vcap", 100]) - _vWeight;
		private _seized = 0;

		{
			_x params ["_item", "_count"];
			private _unitWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
			private _fits = if (_unitWeight > 0) then {floor (_capacity / _unitWeight)} else {_count};
			private _move = _count min _fits;

			if (_move > 0) then {
				private _at = _vItems findIf {(_x select 0) isEqualTo _item};

				if (_at isEqualTo -1) then {
					_vItems pushBack [_item, _move];
				} else {
					(_vItems select _at) set [1, ((_vItems select _at) select 1) + _move];
				};

				_capacity = _capacity - (_move * _unitWeight);
				_vWeight = _vWeight + (_move * _unitWeight);
				_seized = _seized + _move;
				_x set [1, _count - _move];
			};
		} forEach _items;

		_items = _items select {(_x select 1) > 0};

		// Weigh what is left from the rows themselves rather than assuming which drug this zone makes.
		private _leftWeight = 0;
		{
			_leftWeight = _leftWeight + ((_x select 1) * (["getItemWeight", _x select 0] call life_fnc_virtItemCfg));
		} forEach _items;

		_vehicle setVariable ["ga_vinv", [_vItems, _vWeight], true];
		_crate setVariable ["ga_vinv", [_items, _leftWeight], true];

		if (_seized isEqualTo 0) exitWith {
			["That vehicle has no room for any of it.", "basic"] remoteExec ["life_fnc_handleMessage", _cop];
		};

		private _zoneName = (["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg) param [1, "a black market"];

		// The cop who did it is told what they got, since that's the result of the button they pressed; nothing goes out to the rest of the APD.
		[format ["You seized %1 units from %2.", _seized, _zoneName], "basic"] remoteExec ["life_fnc_handleMessage", _cop];

		private _ownerName = (_flag getVariable ["ga_bmData", [-1, "Uncontrolled"]]) param [1, "Uncontrolled"];
		[format ["The APD have raided %1 and taken %2 units of your stash!", _zoneName, _seized], "warning"] remoteExec ["life_fnc_handleMessage", civilian];

		["-BLACKMARKET-", _cop, name _cop, format ["seized %1 units from %2 (held by %3)", _seized, _zoneName, _ownerName]] spawn TON_fnc_logIt;
	};
};
