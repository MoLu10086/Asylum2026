// File: fn_handleHouse.sqf
// Author: Jesse "tkcjesse"

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_mode", -1, [0]],
	["_building", objNull, [objNull]],
	["_pid", "", [""]],
	"_marketPrice",
	"_gangid"
];

if (isNull _building || _mode isEqualTo -1) exitWith {};
if !(_pid isEqualTo (getPlayerUID player)) exitWith {};

life_houseTxn = false;
life_action_in_use = false;

private _position = (getPosATL _building);
if ((count (nearestObjects [_position, ["House_F"],10])) > 0) then {
	if ((typeof ((nearestObjects [_position, ["House_F"],10]) select 0)) == (typeof _building)) then {
		_building = ((nearestObjects [_position, ["House_F"],10]) select 0);
	};
};

if !((typeOf _building) in life_houseTypes) exitWith {};

private _buyPrice = ["getBuyPrice", typeof _building] call life_fnc_houseConfig;
private _sellPrice = ["getSellPrice", typeof _building] call life_fnc_houseConfig;
private _pStorage = ["getPhysicalUpgrades", typeof _building] call life_fnc_houseConfig;
private _vStorage = ["getVirtualUpgrades", typeof _building] call life_fnc_houseConfig;

switch (_mode) do {
	//bought building
	case 1: {
		_building setVariable ["ga_homeOwner", (getPlayerUID player), true];
		_building setVariable ["ga_locked", true, true];
		_building setVariable ["ga_vinv", [[], 0], true];
		_building setVariable ["ga_pinv", [[], 0], true];
		_building setVariable ["ga_activeTrunk", nil, true];

		life_vehicles pushBack _building;
		life_houses pushBack [(str(getPosATL _building)),[]];

		private _marker = createMarkerLocal [format["phouse_%1",(_building getVariable "ga_houseID")],getPosATL _building];
		_marker setMarkerTextLocal getText(configFile >> "CfgVehicles" >> (typeOf _building) >> "displayName");
		_marker setMarkerShapeLocal "ICON";
		_marker setMarkerColorLocal "ColorBlue";
		_marker setMarkerTypeLocal "mil_end";

		private _tax = round (_buyPrice * (call life_fnc_getGovTax));
		[format ["Your purchase offer for the home has been accepted! The keys have been added to your keychain. You paid a total of $%1, including a tax of $%2", [_buyPrice  + _tax] call life_fnc_numberText, [_tax] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

		["payGovernor", [_tax]] spawn life_fnc_govSystem;

		_building setVariable ["ga_activeTrunk", nil, true];
	};
	//sold building to bank
	case 2: {
		private _gangbldg = _building getVariable ["ga_house_gang", -1];
		if !(_gangbldg isEqualTo -1) then {
			private _onlineMembers = [(life_gang_data select 0)] call life_fnc_getOnlineMembers;
			deleteMarkerLocal life_gangBldgMark;
			life_gangBldgMark = "";
			[[_building,(life_gang_data select 0), _building getVariable "ga_homeOwner"], "life_fnc_removeGangHouse", _onlineMembers] call life_fnc_MP;
		} else {
			deleteMarkerLocal format ["phouse_%1",_building getVariable "ga_houseID"];
		};

		_building setVariable ["ga_houseID", nil, true];
		_building setVariable ["ga_homeOwner", nil, true];

		//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)

		if (ASY_Server isEqualTo 2) then {
			life_atmcash = life_atmcash + _buyPrice;
		} else {
			life_atmcash = life_atmcash + _sellPrice;
		};
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[6] call life_fnc_ClupdatePartial;

		private _index = life_vehicles find _building;
		if !(_index isEqualTo -1) then {
			life_vehicles set [_index, -1];
			life_vehicles = life_vehicles - [-1];
		};

		_index = [str(getPosATL _building), life_houses] call life_fnc_index;
		if !(_index isEqualTo -1) then {
			life_houses set [_index, -1];
			life_houses = life_houses - [-1];
		};

		[format ["The bank has purchased your house for $%1. The money has been added to your bank account.", [_sellPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};
	//purchase failed
	case 3: {
		private _tax = round (_buyPrice * (call life_fnc_getGovTax));

		[format ["The realtor group has denied your purchase as this home is already owned. The $%1 used to purchase the home has been added back to your bank balance.", [_buyPrice + _tax] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
		life_atmcash = life_atmcash + (_buyPrice + _tax);
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[6] call life_fnc_ClupdatePartial;
	};
	//live purchase on server
	case 4: {
		[format ["Your house on the market has sold to another player for $%1. Ownership is now transferring and the money has been deposited into your account." ,[_marketPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

		life_atmcash = life_atmcash + _marketPrice;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[6] call life_fnc_ClupdatePartial;

		if !(_gangid isEqualTo -1) then {
			deleteMarkerLocal life_gangBldgMark;
			life_gangBldgMark = "";
		} else {
			deleteMarkerLocal format["phouse_%1",_building getVariable "ga_houseID"];
		};

		private _index = life_vehicles find _building;
		if !(_index isEqualTo -1) then {
			life_vehicles set [_index, -1];
			life_vehicles = life_vehicles - [-1];
		};

		_index = [str(getPosATL _building), life_houses] call life_fnc_index;
		if !(_index isEqualTo -1) then {
			life_houses set [_index, -1];
			life_houses = life_houses - [-1];
		};
	};
	//bought building via market
	case 5: {
		life_vehicles pushBack _building;
		life_houses pushBack [(str(getPosATL _building)), []];

		private _marker = createMarkerLocal [format ["phouse_%1", (_building getVariable "ga_houseID")], getPosATL _building];
		_marker setMarkerTextLocal getText (configFile >> "CfgVehicles" >> (typeOf _building) >> "displayName");
		_marker setMarkerShapeLocal "ICON";
		_marker setMarkerColorLocal "ColorBlue";
		_marker setMarkerTypeLocal "mil_end";

		// private _tax = round (_buyPrice * (call life_fnc_getGovTax));
		[format ["Your house purchase has finished! The keys have been added to your keychain. You paid a total of $%1.", [_marketPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
		// ["payGovernor", [_tax]] spawn life_fnc_govSystem;
	};
};
