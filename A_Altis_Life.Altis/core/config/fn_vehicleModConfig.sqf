// File: fn_vehicleModConfig.sqf
// Author: WitZ
// Description: Config for vehicle mods.

params [
	["_mode", "", [""]],
	["_dataArray", [], [[]]]
];

private _return = [];

private _vehModConfig = [
	// 0 - Index based on ga_mods array, keep it in the same order!
	// 1 - Used to show in chop shop, etc...
	// 2 - Options Array
	//		1 - Text
	//		2 - Value to set
	// 		3 - Price

	[0, "Alarm", [["No Alarm System - $0", 0, 0], ["Alarm System - $2,500", 1, 2500]]],
	[1, "Trunk", [["Base Storage - $0", 0, 0], ["+40 Storage - $2,500", 1, 2500], ["+70 Storage - $5,000", 2, 5000], ["+100 Storage - $10,000", 3, 10000]]],
	[2, "Handling", [["Stock Handling - $0", 0, 0], ["Suspension Mod - $3,500", 1, 3500], ["Brakes and Suspension - $7,500", 2, 7500], ["Watertight Hull - $25,000", 3, 25000]]],
	[3, "Horn", []],
	[4, "Nitrous", [["No Nitrous - $0", 0, 0], ["1x Nitrous - $6,500", 1, 6500], ["2x Nitrous - $13,500", 2, 13500], ["3x Nitrous - $27,500", 3, 27500]]],
	[5, "Tracker", [["No Tracker - $0", 0, 0], ["Tracker - $7,500", 1, 7500]]],
	[6, "Proccessor", [["No Attachment -$0", 0, 0], ["Proccessor Attachment - $35,000", 1, 35000]]], //Repurposed for processor truck
	[7, "Hardened Locks", [["Stock Locks - $0", 0, 0], ["Basic Locks - $3,500", 1, 3500], ["Medium Locks - $8,500", 2, 8500], ["Advanced Locks - $20,000", 3, 20000]]],
	[8, "Doors", [["No doors - $0", 0, 0], ["Doors - $7,500", 1, 7500]]]
];

switch (_mode) do {
	case "getConfig": {
		_dataArray params [
			["_type", "", [""]]
		];

		// Change text/price/values for specific vehicles
		if (_type isKindOf "Helicopter") then {
			_vehModConfig set [2, [2, "Handling", [["Stock Handling - $0", 0, 0], ["Aero upgrade - $3,500", 1, 3500], ["Engine tuning and Aero - $7,500", 2, 7500], ["Watertight Cockpit - $25,000", 3, 25000]]]];
		};

		if (_type isEqualTo "B_G_Offroad_01_armed_F") then {
			_vehModConfig set [8, [8, "Gunner", [["Basic Gunner - $0", 0, 0], ["Shield Upgrade - $1,000", 1, 1000], ["Shield & Scope Upgrade - $15,000", 2, 15000]]]];
		};

		_return = _vehModConfig;
	};

	case "getVirtualStorage": {
		_dataArray params [
			["_type", 0, [0]]
		];

		private _storageWeights = [0, 40, 70, 100];

		_return = _storageWeights param [_type, 0];
	};

	default {};
};

_return;