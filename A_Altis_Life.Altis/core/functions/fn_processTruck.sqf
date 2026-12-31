// File: fn_processTruck.sqf
// Author: Fitz
// Description: Handles the processing of items via a vehicles inventory

private _cartelCut = .85;

params [
	["_vehicle", objNull, [objNull]],
	["_type","",[""]]
];

[_vehicle, 1500] call life_fnc_setVehicleIdle;
private _zone = "";
private _resourceZones = ["illegal_marker_1_1","illegal_marker_2_1","illegal_marker_2_2","process_area_weed","illegal_marker_3_1","illegal_marker_8_1","illegal_marker_6_1","tobacco_factory","lumber_!","lumber_2","quarryproc","quarryproc_1","quarryproc_2","quarryproc_3","illegal_area_3_1","Salt","Weed_p_2","liquor","illegal_marker_4_1","honeyprocc","marker_89","marker_90","refinery_kav","refinery_pyrg","illegal_marker_7_0","factory_3","factory_3_1","cotton_6","cotton_5","cotton_2"];

private _zone = _resourceZones param [_resourceZones findIf {(player distance (getMarkerPos _x) < 290)}, ""];
if (_zone isEqualTo "") exitWith {
	["You are not near a processor.", "basic"] spawn life_fnc_handleMessage;
	life_action_in_use = false;
};

if(isEngineOn _vehicle) exitWith {["The vehicle must be turned off to power the processor.", "basic"] spawn life_fnc_handleMessage;};
if !(objNull isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["This vehicle is already processing", "basic"] spawn life_fnc_handleMessage;};

private _processArray = switch (_type) do {
	//case "agedMead": { [["mead"], "agedMead", 0, "Adding Aging Chemicals", 3]; };
	//case "bluemeth": { [["meth"], "bluemeth", 0, "Purifying Crystal Meth", 1]; };
	case "cigars": { [["canna_papers","tobaccoD","cocaine"], "cigars", 0, "Rolling Cigars", 3]; };
	//case "cigs": { [["papers","tobaccoD"], "cigs", 0, "Rolling Cigarettes", 3]; };
	case "cocaine": { [["cocaine"], "cocainep", 0, "Processing Cocaine", 1]; };
	//case "cokebrick": { [["cocainep"], "cokebrick", 0, "Forming Cocaine Bricks", 1]; };
	case "copper": { [["copperore"], "copper_r", 7, "Processing Copper", 0]; };
	case "cotton": { [["cottonR"], "cotton", 0, "Ginning the cotton", 0]; };
	case "diamond": { [["diamond"], "diamondc", 15, "Processing Diamond", 0]; };
	case "drilledoil": { [["oilu"], "oilp", 10, "Processing Oil", 0]; };
	case "heroin": { [["heroinu"], "heroinp", 0, "Processing Heroin", 1]; };
	case "iron": { [["ironore"], "iron_r", 11, "Processing Iron", 0]; };
	case "marijuana": { [["cannabis"], "marijuana", 0, "Processing Marijuana", 1]; };
	case "marijuanam": { [["cannabis"], "marijuanam", 0, "Processing Medical Marijuana", 0]; };
	case "meth": { [["methcocktail"], "meth", 0, "Cooking Meth", 1]; };
	case "methcocktail": { [["ephedra", "phos", "hydro"], "methcocktail", 0, "Mixing Ingredients", 0]; };
	case "moonshinep": { [["moonshine"], "moonshinep", 0, "Purifying Moonshine into White Lightning", 0]; };
	//case "papers": { [["plank"], "papers", 0, "Milling the planks into Paper", 0]; };
	//case "pcpp": { [["pcp"], "pcpp", 0, "Turning PCP Pills into sheets", 1]; };
	case "ppixied": { [["pixied"], "ppixied", 0, "Processing Pixie Dust", 1]; };
	//case "rcopper": { [["copper_r"], "rcopper", 0, "Rolling the Copper", 0]; };
	//case "rgold": { [["doubloon"], "rgold", 0, "Rolling the Gold", 0]; };
	//case "riron": { [["iron_r"], "riron", 0, "Rolling the Iron", 0]; };
	//case "rsilver": { [["silverpiece"], "rsilver", 0, "Rolling the silver", 0]; };
	case "salt": { [["salt"], "salt_r", 4, "Processing Salt", 0]; };
	case "salvage": { [["bombFrag"], "salvage", 0, "Breaking down the bomb", 3]; };
	case "sand": { [["sand"], "glass", 6, "Processing Sand", 0]; };
	case "sandr": { [["rock"], "sand", 0, "Crushing Rocks", 0]; };
	case "scotch": { [["water", "yeast", "barley"], "scotch_0", 0, "Distilling Spirits", 3]; };
	//case "scotch3": { [["scotch_2"], "scotch_3", 0, "Adding Aging Chemicals", 3]; };
	case "timber": { [["timber"], "plank", 0, "Processing Pine Timber", 0]; };
	case "timberh": { [["timberh"], "plankh", 0, "Processing Hardwood Timber", 0]; };
	case "timberl": { [["timberl"], "plankl", 0, "Processing Olive Timber", 0]; };
	//case "tobaccoD": { [["tobacco"], "tobaccoD", 0, "Drying Tobacco Leaves", 0]; };
	case "uraniump": { [["uraniumu"], "uraniump", 0, "Enriching Uranium Ore", 0]; };

	default { [] };
};

if (_processArray isEqualTo []) exitWith {["You don't have the items necessary.", "basic"] spawn life_fnc_handleMessage;};

if (life_gatheringDevice) exitWith {["You can only operate one processing/gathering device at a time.","basic"] spawn life_fnc_handleMessage;};
life_gatheringDevice = true;

_vehicle setVariable ["ga_activeTrunk", player, true];
_vehicle setVariable ["ga_mining", player, true];

private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 2000};
[[_vehicle], "life_fnc_soundDevice", _toSend, false, false] spawn life_fnc_mp;

_processArray params ["_input", "_output", "_cost", "_text", "_capIndex"];

private _vehInv = _vehicle getVariable ["ga_vinv", [[], 0]];
_vehInv params ["_items", "_weight"];

private _inputVals = [];
private _loggedInput = [];
{
    private _itemName = _x;
    private _itemData = _items findIf {(_x select 0) == _itemName};
    private _itemCount = 0;
    if (_itemData != -1) then {
        _itemCount = (_items select _itemData) select 1;
    };
    _inputVals pushBack _itemCount;
} forEach _input;

private _inputCount = selectMin _inputVals;

if  (_inputCount isEqualTo 0 ) exitWith {
	["You don't have the items necessary.", "basic"] spawn life_fnc_handleMessage;
	life_action_in_use = false;
	life_gatheringDevice = false;
	_vehicle setVariable ["ga_mining", objNull, true];
	life_is_processing = false;
};
private _time = 0.021;

// Disabled - Needs rework
// switch (true) do {
// 	//Same as backpack speed
// 	case (_vehicle isKindOf "C_Offroad_01_F"): {_time = _time}; // Offorad
// 	case (_vehicle isEqualTo "C_Hatchback_01_sport_F"): {_time = _time}; // Sport
// 	case (_vehicle isEqualTo "C_SUV_01_F"): {_time = _time}; // SUV
// 	case (_vehicle isEqualTo "B_T_LSV_01_unarmed_F"): {_time = _time}; // Prowler
// 	case (_vehicle isEqualTo "C_Van_01_transport_F"): {_time = _time}; // Flatbed
// 	//Moderately Faster
// 	case (_vehicle isEqualTo "C_Van_01_box_F"): {_time = _time * .85}; // Boxtruck
// 	case (_vehicle isEqualTo "C_Van_01_fuel_F"): {_time = _time *.85}; // Fuel Truck
// 	case (_vehicle isEqualTo "C_Van_02_transport_F"): {_time = _time * .85}; // Van Trans
// 	case (_vehicle isEqualTo "C_Van_02_vehicle_F"): {_time = _time *.85}; // Van Cargo
// 	//Cooking with steam
// 	case (_vehicle isEqualTo "C_Truck_covered_F"): {_time = _time *.75}; // Zamak Cov
// 	case (_vehicle isEqualTo "C_Truck_transport_F"): {_time = _time *.75}; // Zamak Flatbed
// 	case (_vehicle isEqualTo "C_Truck_02_box_F"): {_time = _time *.75}; // Zamak Box
// 	//Oh baby now we're getting somewhere
// 	case (_vehicle isEqualTo "B_Truck_01_fuel_F"): {_time = _time *.65}; // HMMT Fuel
// 	case (_vehicle isEqualTo "B_Truck_01_transport_F"): {_time = _time *.65}; // HMMT TRans
// 	case (_vehicle isEqualTo "B_Truck_01_box_F"): {_time = _time *.65}; // HMMT BOX
// 	//Fastest processing time
// 	case (_vehicle isEqualTo "O_Truck_03_transport_F"): {_time = _time *.55}; // Jackhammer
// 	case (_vehicle isEqualTo "O_Truck_03_fuel_F"): {_time = _time *.55}; // Goldpan
// 	case (_vehicle isEqualTo "O_Truck_03_ammo_F"): {_time = _time *.55}; // Lumber Truck
// 	case (_vehicle isEqualTo "O_Truck_03_device_F"): {_time = _time *.55}; // Tempest Device
// 	default {_time = _time};
// };

private _illegalPrice = ["getIllegalPrice", _output] call life_fnc_virtItemCfg;
private _isIllegalOutputItem = false;
if (_output in ["cocainep","heroinep","methcocktail","meth","marijuana","scotch_0","salvage","moonshinep"]) then {_isIllegalOutputItem = true;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;


life_is_processing = true;
life_action_in_use = true;
private _success = false;

[_vehicle, 1500] call life_fnc_setVehicleIdle;

private _getProcessingSleep = {
	params ["_inputCount", "_isIllegalOutputItem", "_type"];

	private _sleep = _inputCount * 0.021;

	private _infamyModifier = switch (true) do {
		case (!license_civ_rebel || !(_isIllegalOutputItem)): {0};
		case (26 in life_infamy_talents): {0.10};
		case (25 in life_infamy_talents): {0.05};
		default {0};
	};

	private _ownedTurfs = [] call life_fnc_getOwnedTurfs;
	private _illegalDrugs = ["cocaine", "crankp", "heroin", "marijuana", "meth"];

	private _turfModifier = switch (true) do {
		case ((_type in _illegalDrugs) && ("rodo" in _ownedTurfs)): {0.50};
		default {0};
	};

	private _infamyReduction = _infamyModifier * _sleep;
	private _turfReduction = _turfModifier * _sleep;

	_sleep = _sleep - (_infamyReduction + _turfReduction);

	_sleep;
};

private _sleep = [_inputCount, _isIllegalOutputItem, _type] call _getProcessingSleep;

for "_i" from 0 to 1 step 0 do {
	uiSleep _sleep;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (((isNil "_vehicle") || (player distance _vehicle > 8) || (isNull _vehicle) || !(alive _vehicle))) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
	if (!alive _vehicle || isNull _vehicle) exitWith {};
	if (player distance _vehicle > 10) exitWith {["You must stay near the vehicle.","basic"] spawn life_fnc_handleMessage;};
	if (isEngineOn _vehicle) exitWith {titleText ["The vehicle must be turned off to power the processor","PLAIN DOWN"];};
	if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["You can only have one device running at a time", "basic"] spawn life_fnc_handleMessage;};
	if (player getVariable ["ga_downed",false]) exitWith {};
	if (player getVariable ["ga_restrained",false]) exitWith {};
	if (player getVariable ["ga_surrendered",false]) exitWith {};
	[_vehicle, 1500] call life_fnc_setVehicleIdle;
};
// Reduce if cartel controlled
private _capture = if (_capIndex > 0) then {true} else {false};
private _reductionAmt = 0;

private _flag = switch (_capIndex) do {
	case 1: {[drug_flag, ", you retain %1 after the owners of Drug Cartel took a cut of %2 %3", _cartelCut, "Drug Cartel"]};
	case 2: {[oil_flag, ", you retain %1 after the owners of Oil Cartel took a cut of %2 %3", _cartelCut, "Oil Cartel"]};
	case 3: {[wongs_flag, ", you retain %1 after the owners of Wongs Triad took a cut of %2 %3", _cartelCut, "Wongs Triad"]};
	default {[objNull, "", 0.85, ""]};
};

_flag params ["_flagObj", "_extra", "_tax", "_cartelName"];
private _gangId = if !(life_gang_data isEqualTo []) then {life_gang_data select 0} else {-1};

private _percentToKeep = 1.0;
if (_type in ["methcocktail", "scotch"]) then { _percentToKeep = 1/3; };
if (_type in ["copper", "diamond","drilledoil","iron","timber","timberh","timberl","salt"]) then { _percentToKeep = 1.0; };

if (_capture) then {
	if !(isNull _flagObj) then {
		if !([_gangId, _flagObj] call life_fnc_doesGangGetCartelBenefits) then {
			//Cartel Cut Calc for payment
			private _divide = (_inputCount * _percentToKeep);

			//Send cartel cut to truck for proper #s of items
			_percentToKeep = (_percentToKeep * _cartelCut);
			private _count = _inputCount;
			_inputCount = floor (_inputCount * _percentToKeep);
			_reductionAmt = round (_count * (1 - _percentToKeep));

			private _value = _reductionAmt * (["getLowestPrice", _output] call life_fnc_virtItemCfg);
			[[0, _capIndex, _value], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
		} else {
			_extra = "owner";
			_percentToKeep = _percentToKeep;
		};
	};
};

private _totalOutputItems = 0;
private _totalOutputWeight = 0;
if (_success) then {
    private _nonInputItems = _items select { !((_x select 0) in _input) };
	private _nonInputItemsWeight = 0;
	{
		_nonInputItemsWeight = _nonInputItemsWeight + ((_x select 1) * (["getItemWeight", (_x select 0)] call life_fnc_virtItemCfg));
	} forEach _nonInputItems;
    {
			private _itemName = _x;
			private _itemData = _items findIf {(_x select 0) == _itemName};
			private _itemCount = 0;
			if (_itemData != -1) then {
				_itemCount = (_items select _itemData) select 1;
			};
			_inputVals pushBack _itemCount;
			private _inputCount = selectMin _inputVals;


            private _outputIndex = _nonInputItems findIf {(_x select 0) == _output};
            private _newItemCount = floor(_inputCount * _percentToKeep);
            _totalOutputItems = _totalOutputItems + _newItemCount;

            private _itemWeight = ((["getItemWeight", _output] call life_fnc_virtItemCfg) * _newItemCount);
            _totalOutputWeight = _totalOutputWeight + _itemWeight;

            if (_outputIndex != -1) then {
                (_nonInputItems select _outputIndex) set [1, ((_nonInputItems select _outputIndex) select 1) + _newItemCount];
            } else {
                _nonInputItems pushBack [_output, _newItemCount];
            };

			private _excessCount = _itemCount - _inputCount;
			if (_excessCount > 0) then {
            private _excessIndex = _nonInputItems findIf {(_x select 0) == _itemName};
            if (_excessIndex != -1) then {
                (_nonInputItems select _excessIndex) set [1, ((_nonInputItems select _excessIndex) select 1) + _excessCount];
            } else {
                _nonInputItems pushBack [_itemName, _excessCount];
            };
        };
    } forEach _input;

	_weight = _totalOutputWeight + _nonInputItemsWeight;
    _vehicle setVariable ["ga_vinv", [_nonInputItems, _weight], true];
	_vehicle setVariable ["ga_activeTrunk", nil, true];
	life_is_processing = false;
	life_action_in_use = false;
	life_gatheringDevice = false;
	_vehicle setVariable ["ga_mining", objNull, true];
	player setVariable ["ga_inAnim", false];
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_is_processing = false;
life_action_in_use = false;
life_gatheringDevice = false;

private _vehName = typeOf _vehicle;

if !(_success) exitWith {
	[["-PROCESSEDITEMFAILED-", player, (profileName), format ["failed to process %1 into %2 %3 at POS: %4 with a %5", _loggedInput, _totalOutputItems, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player,_vehName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	life_is_processing = false;
	life_action_in_use = false;
	life_gatheringDevice = false;
	_vehicle setVariable ["ga_mining", objNull, true];
	player setVariable ["ga_inAnim", false];
	_vehicle setVariable ["ga_activeTrunk", nil, true];
};
if ((player getVariable ["ga_restrained", false]) || !(alive player)) exitWith {
	["You didn't complete the processing successfully.", "basic"] spawn life_fnc_handleMessage;
	[["-PROCESSEDITEMFAILED-", player, (profileName), format ["failed to process %1 into %2 %3 at POS: %4 with a %5", _loggedInput, _totalOutputItems, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player,_vehName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

if (_capture) then {
	if (_extra isEqualTo "owner") then {
		titleText [format ["You have processed your goods into %1 %2. As the owner of %3, you retain the entire amount", _totalOutputItems, (["getName", _output] call life_fnc_virtItemCfg), _cartelName],"PLAIN DOWN"];
	} else {
		titleText [format["You have processed your goods into %1%2", (["getName", _output] call life_fnc_virtItemCfg), format [_extra, _totalOutputItems, _reductionAmt]],"PLAIN DOWN"];
	};
} else {
	titleText [format ["You have processed your goods into %1 %2", _totalOutputItems, (["getName", _output] call life_fnc_virtItemCfg)],"PLAIN DOWN"];
};

// Infamy
if (_illegalPrice > 0) then {
	// if processing new make scotch then give correct infamy
	private _infamyOutput = if (_output == "scotch_0") then {"scotch_3"} else {_output};

	private _itemSellPrice = ["getLowestPrice", _infamyOutput] call life_fnc_virtItemCfg;
	private _infamyRewardPerItem = _itemSellPrice * 0.001;
	private _infamyReward = _infamyRewardPerItem * _totalOutputItems;

	[_infamyReward, true] call life_fnc_addInfamy;
};

[["-PROCESSEDITEMSUCCESS-", player, (profileName), format ["processed %1 into %2 %3 at POS: %4 with a %5", _loggedInput, _totalOutputItems, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player, _vehName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {};
_vehicle setVariable ["ga_mining", objNull, true];


[format ["%1%2", _output, "_proc"], _totalOutputItems] call life_fnc_statArrUpdate; // Ex: bluemeth_proc


playSound "ziptie";
playSound "ziptie";
playSound "ziptie";

[_vehicle, 1500] call life_fnc_setVehicleIdle;

life_is_processing = false;
life_action_in_use = false;
life_gatheringDevice = false;
_vehicle setVariable ["ga_mining", objNull, true];
player setVariable ["ga_inAnim", false]