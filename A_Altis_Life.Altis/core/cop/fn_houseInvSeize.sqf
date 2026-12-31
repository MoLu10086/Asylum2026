// File: fn_houseInvSeize.sqf
// Author: Tonic & Gnashes
// Description: Moves Illegal Items, Weapons, and Magazines into a nearby police vehicle.

params [
	["_houseObj", objNull, [objNull]]
];

if (isNull _houseObj || !(alive _houseObj) || !(typeOf _houseObj in life_houseTypes)) exitWith {};

private _action = [
	format ["WARNING: This will immediatly seize all contents from the house into a nearby cop vehicle <br/> Are you sure you want to seize the contents from this house?"],
	"Seize house content",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

private _ownerUID = _houseObj getVariable ["ga_homeOwner", ""];
private _keyHolders = [_houseObj, "", "getKeyHolders"] call life_fnc_keyHolderStatus;

private _allCivilianPids = (allPlayers select {side _x isEqualTo civilian}) apply {getPlayerUID _x};
private _onlineOwner = _ownerUID in _allCivilianPids;
private _onlineKeys = _keyHolders arrayIntersect _allCivilianPids;

if (!(_onlineOwner) && _onlineKeys isEqualTo []) exitWith {["You cannot seize the contents of this house right now. Try again later.", "basic"] spawn life_fnc_handleMessage};

// Get the virtual and physical inventories
private _houseVInv = _houseObj getVariable ["ga_vinv", [[], 0]];
private _housePInv = _houseObj getVariable ["ga_pinv", [[], 0]];

if (_houseVInv isEqualTo [[], 0] && _housePInv isEqualTo [[], 0]) exitWith {["There is nothing in this house.", "basic"] spawn life_fnc_handleMessage};

_houseVInv params ["_Vitems", "_Vweight"];
_housePInv params ["_Pitems", "_Pweight"];

private _nearestVehicles = nearestObjects [_houseObj, ["Car","Air","Ship"], 30];
private _nearestVehicle = _nearestVehicles param [_nearestVehicles findIf {_x getVariable ["ga_side", ""] isEqualTo "cop"}, objNull];

if (isNull _nearestVehicle) exitWith {["There aren't any nearby Police vehicles to seize this house's illegal items into!", "basic"] spawn life_fnc_handleMessage;};
if !(alive _nearestVehicle) exitWith {["You cannot seize items into a vehicle which has been destroyed!", "basic"] spawn life_fnc_handleMessage;};

(_nearestVehicle getVariable ["ga_vinv", [[],0]]) params [
	"_nearVitems", "_nearVweight"
];

private _illegalItems = ["getIllegalItems"] call life_fnc_virtItemCfg;
private _illegalValue = 0;
private _index = -1;
private _itemWeight = 0;
private _preWeight = _Pweight;
private _illegalExempt = if (SRV_governorData param [3, false]) then {life_governorLegalisableItems} else {[]};

{
	_x params ["_var", "_val"];
	_index = _illegalItems findIf {_var in _x};
	// Illegal item found
	if (!(_index isEqualTo -1) && !(_var in _illegalExempt)) then {

		// Deal w/ weight
		_itemWeight = ["getItemWeight", _var] call life_fnc_virtItemCfg;
		_Vweight = _Vweight - (_val * _itemWeight);
		_Vitems = _Vitems - [_x];
		_nearVweight = _nearVweight + (_val * _itemWeight);

		// Add item(s) to cop car
		private _idx = _nearVitems findIf {(_x select 0) isEqualTo _var};
		if (_idx isEqualTo -1) then {
			_nearVitems pushBack [_var, _val];
		} else {
			private _oldVal = (_nearVitems select _idx) select 1;
			(_nearVitems select _idx) set [1, _oldVal + _val];
		};

		// Seize value
    	_illegalValue = _illegalValue + (_val * ((_illegalItems select _index) select 1));
	};
} forEach (_houseVInv select 0);

// Logs
private _illegalVirtualSeized = +_nearVitems;
private _illegalPhysicalSeized = [];

// Loop through all physical inventory
{
	_x params ["_var", "_val"];
  if ((getNumber (missionConfigFile >> "CfgWeights" >> _var  >> "illegal")) isEqualTo 1) then {
    _Pweight = _Pweight - getNumber (missionConfigFile >> "CfgWeights" >> _var  >> "weight");
		_index = _Pitems findIf {(_x select 0) isEqualTo _var};
		if !(_index isEqualTo -1) then {_Pitems = _Pitems - [_x]};
		_nearestVehicle addItemCargoGlobal [_var, _val];
		_illegalPhysicalSeized pushBack [_var, _val];
  };
} forEach (_housePInv select 0);

if (_illegalValue > 0 || _preWeight != _Pweight) then {
	_houseObj setVariable ["ga_vinv", [_Vitems, _Vweight], true];
	_houseObj setVariable ["ga_pinv", [_Pitems, _Pweight], true];
	_nearestVehicle setVariable ["ga_vinv", [_nearVitems, _nearVweight], true];

	private _rank = [west, player] call life_fnc_getRankString;

	[[0, format ["A house was searched by %1%2 and $%3 worth of drugs / contraband were taken into police custody.", _rank, profileName, [_illegalValue] call life_fnc_numberText]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	titleText ["The illegal items from this house have been seized into the nearest police vehicle. The items can be placed into evidence from any Police HQ.","PLAIN DOWN"];

	[["-HOUSEINVSEIZE-", player, (profileName), format ["seized house contents (ID: %1 | Owner: %2 | Position: %3), House Virtual Seized: %4, House Physical Seized: %5, Total Illegal Value: $%6, Online key holders: %7",
	_houseObj getVariable ["ga_houseID", -1], _houseObj getVariable ["ga_homeOwner", "NoPidVar"], getPosATL _houseObj, _illegalVirtualSeized, _illegalPhysicalSeized, _illegalValue, _onlineKeys]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

} else {
	["Nothing illegal to seize in this house.", "basic"] spawn life_fnc_handleMessage;
};
