// File: fn_changeGangFlag.sqf
// Author: WitZ
// Description: Applies flag skin to cartel flags for gang subs
params [
	["_gangID", -1, [0]],
	["_flagObject", objNull, [objNull]]
];

if (_gangID isEqualTo -1 || isNull _flagObject) exitWith {};

if (!isNil "SRV_gangSkinsMap") then {
	if ((SRV_gangSkinsMap getOrDefault [_gangID, false]) isNotEqualTo false) then {

		private _gangFlag = switch (_gangID) do {
			//case 32: {"images\gangskins\q19_flag.paa"};
			//case 53624: {"images\gangskins\crimson_flag.paa"};
			case 55639: {"images\gangskins\bbnb\bbnb_flag.jpg"};
			case 55433: {"images\gangskins\msk\msk_flag.jpg"};
			case 50408: {"images\gangskins\menace\menaceflag.jpg"};

			default {"icons\asylum_logo.paa"};
		};

		_flagObject setFlagTexture format ["%1", _gangFlag];
	} else {
		_flagObject setFlagTexture "icons\asylum_logo.paa";
	};
} else {
	_flagObject setFlagTexture "icons\asylum_logo.paa";
};