params [
  ["_class", "", [""]]
];

// Error checks
if (_class isEqualTo "") exitWith {[]};
private _config = configFile >> "CfgVehicles" >> _class;
if (!isClass _config) exitWith {[]};

// IDX 0: Classname
// IDX 1: Scope
// IDX 2: Picture
// IDX 3: Displayname
// IDX 4: Kind of Vehicle
// IDX 5: Side
// IDX 6: Faction
// IDX 7: Parent Class
// IDX 8: Max Speed
// IDX 9: Armor
// IDX 10: Number of Seats
// IDX 11: Engine Power
// IDX 12: Fuel Cap

private _info = [];

private _info = [
  _class,
  getNumber (_config >> "scope"),
  getText (_config >> "picture"),
  getText (_config >> "displayName"),
  getText (_config >> "vehicleClass"),
  getNumber (_config >> "side"),
  getText (_config >> "faction"),
  inheritsFrom _config,
  getNumber (_config >> "maxSpeed"),
  getNumber (_config >> "armor"),
  getNumber (_config >> "transportSoldier") + count ("true" configClasses (_config >> "Turrets")),
  getNumber (_config >> "enginePower"),
  getNumber (_config >> "fuelCapacity")
];

_info
