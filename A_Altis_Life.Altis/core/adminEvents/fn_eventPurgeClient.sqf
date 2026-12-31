// File: fn_eventPurgeClient.sqf
// Author: ObiWoki
// Description: Setup purge client sided

// if (!canSuspend) exitWith {_this spawn life_fnc_eventPurgeClient;};

params [
	["_thisList", [], []],
	["_mode", "", [""]],
	["_jip", false, [false]]
];

if (_mode == "") exitWith {};
if (SRV_adminEvent select 2 != 5) exitWith {};

switch (_mode) do {
	case ("initClient"): {

		private _locationData = (["getLocationByID", SRV_adminEvent select 3] call life_fnc_eventCfg);

		if !(_jip) then{
			[
				format [
					"<t size='1.5' color='#FF0000'>The PURGE</t>
					<br/><br/>The government of altis has announced that the annual purge will be held in %1.
					<br/><br/>Please stay seated for a message from the government",
					_locationData select 1
				],
				"event"
			] spawn life_fnc_handleMessage;

			[objNull, "purgeMessage", true] spawn life_fnc_playSound;
			uiSleep 31.3;
		};

		if (_jip) then {
			[_locationData] spawn {
				params["_locationData"];
				uiSleep 10;
				private _marker = createMarkerLocal ["MissingPurgeRedzone", _locationData select 2];
				_marker setMarkerShapeLocal "ELLIPSE";
				_marker setMarkerSizeLocal [500, 500];
				_marker setMarkerTypeLocal "mil_dot";
				_marker setMarkerBrushLocal "SolidBorder";
				_marker setMarkerColorLocal "ColorOPFOR";
				_marker setMarkerTextLocal "Purge Event zone";
			};
		};

		[
			format [
				"<t size='1.5' color='#FF0000'>The PURGE</t>
				<br/><br/>The government of altis has announced that the annual purge will be held in %1.
				<br/><br/>Weapons of class 4 and lower are allowed within the purge district marked on the map.
				<br/><br/>All crimes including MURDER are allowed within the purge district marked on the map.
				<br/><br/>(RDM Rules do not apply)",
				_locationData select 1
			],
			"event"
		] spawn life_fnc_handleMessage;

		for "_i" from 0 to 4 step 1 do {
			[objNull, "purgeSiren", true] spawn life_fnc_playSound;
			uiSleep 3;
		};

		[_this, 'setupTrigger'] spawn life_fnc_eventPurgeClient;
	};


	case ("setupTrigger"): {
		private _zone = createTrigger ["EmptyDetector", getMarkerPos "PurgeDot", false];
		_zone setTriggerArea [450, 450, 0, false];
		_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_zone setTriggerInterval 3;
		_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, 'triggerAction'] call life_fnc_eventPurgeClient", ""];
	};
	case ("triggerAction"): {
		if !(player in _thisList || (vehicle player) in _thisList) exitWith {};

		private _inPurgeArea = (player inArea "PurgeRedzone");
		if !(_inPurgeArea) exitWith {};

		["<t color='#FF0000'>YOU'VE ENTERED THE PURGE AREA!</t><br/> This is a temporary area where crimes are allowed for the duration of the event.<t color='#FF0000'>RDM rules do NOT APPLY.</t>", "turf"] spawn life_fnc_handleMessage;
		[[0, 2], "YOU'VE ENTERED THE PURGE AREA!! RDM rules do NOT APPLY in this area."] spawn life_fnc_broadcast;
	};
};