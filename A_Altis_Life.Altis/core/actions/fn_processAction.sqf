// File: fn_processAction.sqf
// Description: Master config for processing virtual items

params [
	["_vendor",objNull,[objNull]],
	"",
	"",
	["_type","",[""]]
];

// IDX 0 - ARRAY - Required item(s) to process
// IDX 1 - STRING - The item result of processing
// IDX 2 - SCALAR - Something about processing cost if you don't have a license... Don't really know tbh
// IDX 3 - STRING - Display text while processing
// IDX 4 - SCALAR - Capture index (something about reducing if it gives a cut to cartels)1-)Drg, 2-) Oil 3-) Wongs

private _processArray = switch (_type) do {
	case "sandr": { [["rock"], "sand", 0, "Crushing Rocks", 0]; };
	case "cocaine": { [["cocaine"], "cocainep", 0, "Processing Cocaine", 1]; };
	case "copper": { [["copperore"], "copper_r", 7, "Processing Copper", 0]; };
	case "crank": { [["ephedra", "phos", "hydro"], "crank", 0, "Mixing Ingredients", 0]; };
	case "crankp": { [["crank"], "crankp", 0, "Cooking Crank", 0]; };
	case "diamond": { [["diamond"], "diamondc", 15, "Processing Diamond", 0]; };
	case "drilledoil": { [["oilu"], "oilp", 10, "Processing Oil", 0]; };
	case "heroin": { [["heroinu"], "heroinp", 0, "Processing Heroin", 1]; };
	case "iron": { [["ironore"], "iron_r", 11, "Processing Iron", 0]; };
	case "marijuana": { [["cannabis"], "marijuana", 0, "Processing Marijuana", 1]; };
	case "marijuanam": { [["cannabis"], "marijuanam", 0, "Processing Medical Marijuana", 0]; };
	case "meth": { [["methcocktail"], "meth", 0, "Cooking Meth", 1]; };
	case "methcocktail": { [["ephedra", "phos", "hydro"], "methcocktail", 0, "Mixing Ingredients", 0]; };
	case "oil": { [["oilb"], "oilp", 10, "Processing Oil", 0]; };
	case "plate": { [["plateMetal"], "plate", 0, "Pressing Plate", 0]; };
	case "cottonJail": { [["cottonR"], "cotton", 0, "Giving CO the Cotton", 0]; };
	case "rock": { [["rock"], "rock", 0, "Examining Stone", 0]; };
	case "salt": { [["salt"], "salt_r", 4, "Processing Salt", 0]; };
	case "sand": { [["sand"], "glass", 6, "Processing Sand", 0]; };
	case "scotch": { [["water", "yeast", "barley"], "scotch_0", 0, "Distilling Spirits", 3]; };
	case "scotch3": { [["scotch_2"], "scotch_3", 0, "Adding Aging Chemicals", 3]; };
	case "scotchsalt": { [["saltwater", "yeast", "barley"], "scotch_0", 0, "Distilling Spirits", 3]; };
	case "timber": { [["timber"], "plank", 0, "Processing Pine Timber", 0]; };
	case "timberh": { [["timberh"], "plankh", 0, "Processing Hardwood Timber", 0]; };
	case "timberl": { [["timberl"], "plankl", 0, "Processing Olive Timber", 0]; };
	case "uraniump": { [["uraniumu"], "uraniump", 0, "Enriching Uranium Ore", 0]; };
	case "oyster": { [["oysteru"], "oysterp", 0, "Boiling Oysters", 0]; };
	case "oysterfry": { [["oysterp"], "oysterfry", 0, "Frying Oysters in Oil", 0]; };
	case "moonshinehash": { [["water", "yeast", "corn"], "moonshinehash", 0, "Making Corn Hash from Supplies", 0]; };
	case "moonshine": { [["moonshinehash"], "moonshine", 0, "Distilling Corn Hash into Homebrew Moonshine", 0]; };
	case "moonshinep": { [["moonshine"], "moonshinep", 0, "Purifying Moonshine into White Lightning", 0]; };
	case "goldnugget": { [["goldbar"], "goldnugget", 0, "Breaking Down Gold Bar", 0]; };
	case "canna_joint": { [["canna_papers"], "canna_joint", 0, "Rolling Joints With Cannabis", 0]; };
	case "ppixied": { [["pixied"], "ppixied", 0, "Processing Pixie Dust", 1]; };
	//case "riron": { [["iron_r"], "riron", 0, "Rolling the Iron", 0]; };
	//case "rcopper": { [["copper_r"], "rcopper", 0, "Rolling the Copper", 0]; };
	//case "rgold": { [["doubloon"], "rgold", 0, "Rolling the Gold", 0]; };
	//case "rsilver": { [["silverpiece"], "rsilver", 0, "Rolling the silver", 0]; };
	//case "cftjewelRolex": { [["rgold", "rsilver", "diamondc"], "cftjewelRolex", 0, "Making Rolex Watches", 0]; };
	//case "cftjewelAP": { [["rgold", "rsilver", "glass"], "cftjewelAP", 0, "Making AP Watches", 0]; };
	//case "cftjewelRing": { [["rgold","diamondf"], "cftjewelRing", 0, "Fabricating Engagement Rings", 0]; };
	//case "cftjewelBling": { [["rsilver", "diamondc", "diamondf"], "cftjewelBling", 0, "Making Cuban Necklace", 0]; };
	//case "cryptoConsole": { [["cryptoGPU", "cryptoPSU", "cryptoStorage","cryptoMotherboard","cryptoRam","cryptoCooler","cryptoCase"], "cryptoConsole", 0, "Assembling Asylum Gaming Console", 0]; };
	//case "honeyComb": { [["workerBee"], "honeyComb", 0, "Harvesting honey comb", 0]; };
	//case "mead": { [["barley","honeyComb","water"], "mead", 0, "Brewing Mead", 0]; };
	case "cotton": { [["cottonR"], "cotton", 0, "Ginning the cotton", 0]; };
	case "tobaccoD": { [["tobacco"], "tobaccoD", 0, "Drying Tobacco Leaves", 0]; };
	//case "papers": { [["plank"], "papers", 0, "Milling the planks into Paper", 0]; };
	case "cigs": { [["canna_papers","tobaccoD"], "cigs", 0, "Rolling Cigarettes", 0]; };
	case "cigar": { [["canna_papers","tobaccoD","cannabis"], "cigars", 0, "Rolling Cigars", 3]; };
	case "salvage": { [["bombFrag"], "salvage", 0, "Breaking down the bomb", 3]; };

	default { [] };
};

if (_processArray isEqualTo []) exitWith {["You don't have the items necessary.", "basic"] spawn life_fnc_handleMessage;};

_processArray params ["_input", "_output", "_cost", "_text", "_capIndex"];

private _inputVals = [];
private _loggedInput = [];
{
	_inputVals pushBack (missionNamespace getVariable (format["life_inv_%1", _x]));
	_loggedInput pushBack (format ["(%2 %1)", ["getName", _x] call life_fnc_virtItemCfg, (missionNamespace getVariable (format["life_inv_%1", _x]))]);
} forEach _input;
private _inputCount = selectMin _inputVals;

if (_inputCount isEqualTo 0 || _inputVals isEqualTo []) exitWith {["You don't have the items necessary.", "basic"] spawn life_fnc_handleMessage;};
//if ((_type in ["cftjewelRolex", "cftjewelAP", "cftjewelRing", "cftjewelBling","table","chair","sofa","deskChair","bed"]) && {(_inputCount % 2) == 1}) exitWith {["Make sure you have the EXACT recipe for the items you are crafting, the employees will steal un-used supplies.", "basic"] spawn life_fnc_handleMessage;};
private _nBuilding = nearestBuilding player;
if (_output in ["crank", "crankp"] && (player distance _nBuilding <= 10)) exitWith { ["You're too close to a building to be messing with a mobile lab.", "basic"] spawn life_fnc_handleMessage; };
if (_output in ["moonshinehash", "moonshine"] && (player distance _nBuilding <= 10)) exitWith { ["You're too close to a building to be messing with a mobile distillery.", "basic"] spawn life_fnc_handleMessage; };

// Make sounds based on input - Array: String name, sleep delay, repeat
private _processSoundArray = switch (_output) do {
 case ("moonshinehash"): {["moonshineBoil", 12, 5]};
 case ("moonshine"): {["moonshineDrip", 12, 5]};
 default {["", -1, -1]};
};
_processSoundArray params ["_soundString", "_soundDelay", "_soundRepeat"];

if !(_soundString isEqualTo "") then {
	[_soundString, _soundDelay, _soundRepeat] spawn{
		params ["_soundString", "_soundDelay", "_soundRepeat"];
		for "_i" from 0 to _soundRepeat do {
			if (!(life_is_processing) || !(life_action_in_use)) exitWith {};
			if ((player getVariable ["ga_restrained", false]) || !(alive player)) exitWith {};
			playSound _soundString;
			uiSleep _soundDelay;
		};
	};
};

private _illegalPrice = ["getIllegalPrice", _output] call life_fnc_virtItemCfg;
private _isIllegalOutputItem = _illegalPrice > 0;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_is_processing = true;
life_action_in_use = true;
private _success = false;
private _vehicle = cursorObject;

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
	if ((_output in ["crank", "crankp", "moonshinehash", "moonshine"]) && ((isNil "_vehicle") || (player distance _vehicle > 8) || (isNull _vehicle) || !(alive _vehicle))) exitWith {};
	if (player distance _vendor > 8) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_is_processing = false;
life_action_in_use = false;
if !(_success) exitWith {
	[["-PROCESSEDITEMFAILED-", player, (profileName), format ["failed to process %1 into %2 %3 at POS: %4", _loggedInput, _inputCount, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};
if ((player getVariable ["ga_restrained", false]) || !(alive player)) exitWith {
	["You didn't complete the processing successfully.", "basic"] spawn life_fnc_handleMessage;
	[["-PROCESSEDITEMFAILED-", player, (profileName), format ["failed to process %1 into %2 %3 at POS: %4", _loggedInput, _inputCount, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

// Check if the processing amount has changed
private _inputValsCheck = [];
{
	_inputValsCheck pushBack (missionNamespace getVariable (format ["life_inv_%1", _x]));
} forEach _input;
if !(_inputVals isEqualTo _inputValsCheck) exitWith {};

// Take input items
private _loggedInput = [];
{
	[false, _x, _inputCount] call life_fnc_handleInv;
	_loggedInput pushBack (format ["(%2 %1)", ["getName", _x] call life_fnc_virtItemCfg, _inputCount]);
} forEach _input;

if (((_input select 0) isEqualTo "plateMetal") || (((_input select 0) isEqualTo "cottonR") && (player inPolygon life_jailPoly))) exitWith {
	if ((life_is_arrested select 0) isEqualTo 0) then {
		["You shouldn't be pressing license plates while not in jail...", "basic"] spawn life_fnc_handleMessage;
	} else {
		private _adminJailCharges = ["admin_jailed"] call life_fnc_getChargeCount;

		if (_adminJailCharges >= 1) then {
			["You cannot reduce your sentence while admin jailed.", "basic"] spawn life_fnc_handleMessage;
		} else {
			private _secondsPerPlate = 10;

			if (494 in life_completedLifetimeQuests) then {
				_secondsPerPlate = _secondsPerPlate * 1.2;
			};

			private _infamyModifier = switch (true) do {
				case (!license_civ_rebel): {0};
				case (33 in life_infamy_talents): {0.1};
				case (32 in life_infamy_talents): {0.05};
				default {0};
			};

			private _infamyReduction = _secondsPerPlate * _infamyModifier;
			_secondsPerPlate = _secondsPerPlate + _infamyReduction;

			private _secondsToReduce = _inputCount * _secondsPerPlate;

			life_jailReleaseTime = life_jailReleaseTime - _secondsToReduce;
			life_is_arrested set [2, life_jailReleaseTime];
			[format ["Your jail time was reduced by %1 seconds.", _secondsToReduce], "basic"] spawn life_fnc_handleMessage;
			["platespressed", _inputCount] call life_fnc_statArrUpdate;
			// HandleQuestActions (Search me to find all handlers)
			["process", "plates", _inputCount] call life_fnc_handleQuest;
		};
	};
};

life_side_exp = life_side_exp + (ceil (_inputCount * (count _input)));

// Reduce amount if not talented
private _reduce = false;
private _reduceroll = false;
private _reducejewel = false;
if (_type in ["timberl","timberh"]) then { _reduce = true; };
if (_reduce) then {_inputCount = floor(_inputCount * 0.85);};
if (_reduceroll) then {_inputCount = floor(_inputCount * .33);};
if (_reducejewel) then {_inputCount = floor(_inputCount *.50);};


// Reduce if cartel controlled
private _capture = if (_capIndex > 0) then {true} else {false};
// if (_capIndex isEqualTo 3) then {_capture = false}; // A cut for Wongs is already being taken on sales, so idk. Have to see how it plays out.
private _reductionAmt = 0;

private _flag = switch (_capIndex) do {
	case 1: {[drug_flag, ", you retain %1 after the owners of Drug Cartel took a cut of %2 %3", 0.85, "Drug Cartel"]};
	case 2: {[oil_flag, ", you retain %1 after the owners of Oil Cartel took a cut of %2 %3", 0.85, "Oil Cartel"]};
	case 3: {[wongs_flag, ", you retain %1 after the owners of Wongs Triad took a cut of %2 %3", 0.85, "Wongs Triad"]};
	default {[objNull, "", 0.85, ""]};
};

_flag params ["_flagObj", "_extra", "_tax", "_cartelName"];
private _gangId = if !(life_gang_data isEqualTo []) then {life_gang_data select 0} else {-1};

if (_capture) then {
	if !(isNull _flagObj) then {
		if !([_gangId, _flagObj] call life_fnc_doesGangGetCartelBenefits) then {
			_reductionAmt = abs ((floor (_inputCount * _tax)) - _inputCount);
			_inputCount = floor (_inputCount * _tax);
			private _value = _reductionAmt * (["getLowestPrice", _output] call life_fnc_virtItemCfg);
			[[0, _capIndex, _value], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
		} else {
			_extra = "owner";
		};
	};
};

// Give output items
if ([true, _output, _inputCount] call life_fnc_handleInv) then {
	if (_capture) then {
		if (_extra isEqualTo "owner") then {
			titleText [format ["You have processed your goods into %1 %2. As the owner of %3, you retain the entire amount", _inputCount, (["getName", _output] call life_fnc_virtItemCfg), _cartelName],"PLAIN DOWN"];
		} else {
			titleText [format["You have processed your goods into %1%2", (["getName", _output] call life_fnc_virtItemCfg), format [_extra, _inputCount, _reductionAmt]],"PLAIN DOWN"];
		};
	} else {
		titleText [format ["You have processed your goods into %1 %2", _inputCount, (["getName", _output] call life_fnc_virtItemCfg)],"PLAIN DOWN"];
	};

	[["-PROCESSEDITEMSUCCESS-", player, (profileName), format ["processed %1 into %2 %3 at POS: %4", _loggedInput, _inputCount, (["getName", _output] call life_fnc_virtItemCfg), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	if (_type isEqualTo "oil") then {
		private _rubbers = ceil (random 8);
		[true, "rubber", _rubbers] call life_fnc_handleInv;
		systemChat format ["You've received %1 units of rubber while processing oil.", _rubbers];
	};

	[format ["%1%2", _output, "_proc"], _inputCount] call life_fnc_statArrUpdate; // Ex: bluemeth_proc

	// Infamy
	if (_isIllegalOutputItem) then {

		// if processing new make scotch then give correct infamy
		if (_output == "scotch_0") then {_output = "scotch_3"};

		private _itemSellPrice = ["getLowestPrice", _output] call life_fnc_virtItemCfg;
		private _infamyRewardPerItem = _itemSellPrice * 0.0015;
		private _infamyReward = _infamyRewardPerItem * _inputCount;

		[_infamyReward, true] call life_fnc_addInfamy;
	};

	playSound "ziptie";
	playSound "ziptie";
	playSound "ziptie";
};