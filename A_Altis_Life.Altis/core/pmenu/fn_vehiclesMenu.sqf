// File: fn_vehiclesMenu.sqf

if !(playerSide isEqualTo civilian) exitWith {["Only civilians can access this menu.", "basic"] spawn life_fnc_handleMessage;};

disableSerialization;

// Create display
createDialog "Life_vehicles_menu";
waitUntil {!isNull (findDisplay 31900)};
private _display = findDisplay 31900;

// Controls
private _list = _display displayCtrl 31901;
private _title = _display displayCtrl 31902;
private _priceDisplay = _display displayCtrl 31903;

// Update title text
_title ctrlSetStructuredText parseText "<t size='0.90' align='center'>Pocket and Care Package Vehicles</t>";

// Store vehicle data (virtItemName, display name, buy price, prestige talent ID)
private _vehicles = [
	["pparachute", "Parachute", 1500, -1],
	["quad", "Quadbike", 210, -1],
	["hatchback2", "Hatchback", 788, 43],
	["hatchback", "Hatchback Sport", 7875, 44],
	["offroad", "Offroad", 2625, 45],
	["boxtruck", "Box Truck", 6825, 46],
	["qilin", "Qilin", 21000, 47],
	["ifrit", "Ifrit", 50000, 50],
	["hummingbird", "Hummingbird", 50000, 48],
	["orca", "Orca", 50000, 49]
];

// Populate list
{
	_x params ["_virtItemName", "_displayName", "_price", "_talentID"];
	private _hasTalent = ((_talentID in life_infamy_talents) || (_talentID in life_honor_talents));

	if (_hasTalent || _talentID == -1) then {
		private _index = _list lbAdd _displayName;
		_list lbSetData [_index, _virtItemName];
		_list lbSetValue [_index, _price];
	} else {
		private _index = _list lbAdd format ["%1 (Prestige Locked)", _displayName];
		_list lbSetData [_index, ""];
		_list lbSetValue [_index, _price];
	};
} forEach _vehicles;

// Set initial price display
if ((lbSize _list) > 0) then {
	_list lbSetCurSel 0;
	private _price = _list lbValue 0;
	_priceDisplay ctrlSetText format ["$%1", [_price] call life_fnc_numberText];
};
