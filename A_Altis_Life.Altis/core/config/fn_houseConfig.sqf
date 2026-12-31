// File: fn_houseConfig.sqf
// Author: Jesse "tkcjesse"

params [
	["_mode", "", [""]],
	["_houseClassName", "", [""]]
];

if (_mode isEqualTo "") exitWith {nil};

private _houseConfig = missionConfigFile >> "CfgHouses";

switch (_mode) do {
	case "getHouses": {
		private _houseConfigurations = ("getNumber (_x >> 'buyPrice') > 0" configClasses _houseConfig);

		_houseConfigurations apply {configName _x};
	};

	case "getBuyPrice": {
		private _configPrice = getNumber (_houseConfig >> _houseClassName >> "buyPrice");

		[999999, _configPrice] select (_configPrice > 0)
	};

	case "getSellPrice": {
		private _configPrice = getNumber (_houseConfig >> _houseClassName >> "sellPrice");

		[1, _configPrice] select (_configPrice > 0);
	};

	case "getPhysicalUpgrades": {
		private _physicalStorage = getArray (_houseConfig >> _houseClassName >> "physicalStorage");
		private _physicalCost = getArray (_houseConfig >> _houseClassName >> "physicalCost");
		private _upgradeArray = [];

		for "_i" from 0 to (count _physicalStorage - 1) do {
			_upgradeArray pushBack [_physicalStorage select _i, _physicalCost select _i];
		};

		_upgradeArray;
	};

	case "getVirtualUpgrades": {
		private _virtualStorage = getArray (_houseConfig >> _houseClassName >> "virtualStorage");
		private _virtualCost = getArray (_houseConfig >> _houseClassName >> "virtualCost");
		private _upgradeArray = [];

		for "_i" from 0 to (count _virtualStorage - 1) do {
			_upgradeArray pushBack [_virtualStorage select _i, _virtualCost select _i];
		};

		_upgradeArray;
	};

	case "getUpkeep": {
		getNumber (_houseConfig >> _houseClassName >> "taxUpkeep");
	};

	case "getLargeFirePositions": {
		getArray (_houseConfig >> _houseClassName >> "largeFirePositions");
	};

	case "getSmallFirePositions": {
		getArray (_houseConfig >> _houseClassName >> "smallFirePositions");
	};

	default {nil};
};

