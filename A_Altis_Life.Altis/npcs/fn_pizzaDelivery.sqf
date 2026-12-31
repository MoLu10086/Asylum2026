
/*
    File: fn_pizzaDelivery.sqf
    Author: Pizza Man
    Contributor: Sikorski

    Description: A pizza delivery mission for some pocket change.
*/

// ...
disableSerialization;

// ...
params [["_target", player], ["_caller", player], ["_action_id", -1], ["_arguments", []]];

// Check for fired cooldown
private _pizza_delivery_fired_cooldown = profileNamespace getVariable ["pizza_delivery_fired_cooldown", [ASY_instance_id, serverTime - 1200]];
if (((_pizza_delivery_fired_cooldown select 0) isEqualTo ASY_instance_id) && (serverTime <= (_pizza_delivery_fired_cooldown select 1))) exitWith {["Come back later, you were fired too recently!", "basic"] call life_fnc_handleMessage};

// Can't accept from vehicle
if !((vehicle player) isEqualTo player) exitWith {};

// Text message
private _incoming_message = {

	// ...
    params[["_message", ""]];
    if (_message isEqualTo "") exitWith {};

	// Send message
	private _name = "Gibbo Slavone";
	private _text = format ["<t color='#FFA30F' size='2' align='center'>New Message</t><t align='left'><br/><br/><t color='#f4d142'>To: </t>You<br/><t color='#f4d142'>From: </t>%1<br/><br/><t color='#f4d142'>Message:</t><br/>%2</t>", _name, _message];
	[_text, "playermsg"] call life_fnc_handleMessage;

	// Text notification
    playSound "sms";

};

// Find the index of the house
private _index = life_pizza_deliveries findIf {(_x select 0) isEqualTo _target};

// Complete a pizza delivery
if !(_index isEqualTo -1) exitWith {

	// Find house
	private _house = (life_pizza_deliveries select _index) select 0;

	// Remove house from pizza deliveries
	life_pizza_deliveries deleteAt _index;

	// Remove house marker on map
	private _building_object_string = str _house;
	deleteMarkerLocal format["pizza_delivery_%1", _building_object_string];

	// Remove action from house
	_target removeAction _action_id;

	// Reward player for that single delivery
	private _delivery_tip = round(random [75, 150, 500]);

	// Anti-cheat
	if ([] call life_fnc_checkIntegrity) exitWith {};

	// Calculate cash tip and update player cash
	life_cash = life_cash + _delivery_tip;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_ClupdatePartial;

	// Tell the player they got a tip
	[format["You were tipped $%1 for that delivery!", [_delivery_tip] call life_fnc_numberText], "basic"] call life_fnc_handleMessage;

	// Inform player
	if ((count life_pizza_deliveries) >= 1) then {

		// Random message
		private _phrases = ["Nice job", "Good work", "Well done"];
		private _message = format["%2 on the delivery, but you still have %1 more to go.", count life_pizza_deliveries, selectRandom _phrases];

		// Check if player is on their last delivery
		if ((count life_pizza_deliveries) isEqualTo 1) then
		{
			_message = _message + "<br/><br/>I don't want to have to fire you already!";
		};

		// Send message to the player
		[_message] call _incoming_message;

		// Update pizza delivery task
		life_pizza_delivery_task setSimpleTaskDestination (position ((life_pizza_deliveries select 0) select 0));

		// Notify player of the task
		["DeliverySucceeded", ["Pizza Delivered!"]] call BIS_fnc_showNotification;
		["DeliveryAssigned", ["Deliver the next pizza!"]] call BIS_fnc_showNotification;

	};

};

// Check if player is already in a delivery
if !(life_pizza_deliveries isEqualTo []) exitWith {};

// Init
private _houses_to_deliver_to = [];

// Find delivery locations
for "_i" from 1 to (selectRandom [2, 3, 4]) do {

	// Try 100 times to find a house
	private _found_house = for "_i" from 1 to 100 step 1 do {

		// Find starting point
		private _start_position = [[[position player, 2500]]] call BIS_fnc_randomPos;
		private _possible_locations = nearestObjects [_start_position, ["house"], 200];

		// Possible house location
		private _house = _possible_locations param [_possible_locations findIf {(str(_x) find "i_house") >= 0}, objNull];

		// Conditions
		if ((!isNull _house) && (!isObjectHidden _house) && ((count(_house nearRoads 20)) >= 1) && !(_house in _houses_to_deliver_to)) exitWith {_house};

	};

	// Add to list of deliveries
	_houses_to_deliver_to pushBack _found_house;

};

// Error check, very rare!
if (_houses_to_deliver_to isEqualTo []) exitWith {

	// Inform player of the error
	["No deliveries could be found in this area!", "basic"] call life_fnc_handleMessage;

};

// Init
private _current_position = position player;
private _remaining_houses = +_houses_to_deliver_to;
private _delivery_sorted = [];

// Sort the pizza deliveries by most efficient route
for "_i" from 1 to (count _houses_to_deliver_to) do {

	// Init
	private _closest_house = objNull;
	private _closest_distance = 9999999;

	{

		// Init
		private _house = _x;

		// Find the closest house
		// private _distance = ([_current_position, position _house] call life_fnc_getRoadPath) select 1;
		private _distance = _current_position distance position _house;

		// Conditions
		if (_distance < _closest_distance) then
		{
			_closest_house = _house;
			_closest_distance = _distance;
		};

	} forEach _remaining_houses;

	// ...
    if (!isNull _closest_house) then {

		// Update the current position
        _current_position = position _closest_house;

		// Add to sorted list and remove from remaining houses
        _delivery_sorted pushBack [_closest_house, _closest_distance];
        _remaining_houses deleteAt (_remaining_houses find _closest_house);

    };

};

// Update global variables
life_pizza_deliveries = +_delivery_sorted;

// Init/reset variables
private _all_house_actions = [];
private _total_distance = 0;

{

	// Init
	_x params ["_house", "_distance"];

	// Create marker for delivery locations
	private _building_object_string = str _house;
	private _marker = createMarkerLocal [format["pizza_delivery_%1", _building_object_string], _house];
	_marker setMarkerShapeLocal "ICON";
	_marker setMarkerTypeLocal "mil_pickup";
	_marker setMarkerColorLocal "ColorOrange";
	_marker setMarkerTextLocal format["Delivery #%1", _forEachIndex + 1];

	// Add action to house
	private _action_id = _house addAction ["<t color='#FFA30F'>Deliver Pizza</t>", NPC_fnc_pizzaDelivery, [], 6, true, true, "", "vehicle player isEqualTo player", 10];
	_all_house_actions pushBack [_house, _action_id];

	// Update total distance
	_total_distance = _total_distance + _distance;

} forEach life_pizza_deliveries;

// Create progress bar
private _control_group = [] call life_fnc_createProgressBar;

// Define and reset controls
private _progress_bar = _control_group controlsGroupCtrl 100;
private _progress_text = _control_group controlsGroupCtrl 200;
_progress_text ctrlSetText "Deliver the pizza!";
_progress_bar progressSetPosition 1;

// Calculate expected finish time [1 min per km + 45 seconds] [MAX 8 minutes]
private _total_time = ((floor ((_total_distance * (1.00 / 1000)) * 60)) + 45) min (60 * 8);
private _end_time = if ((time + _total_time) < (time + 120)) then [{time + 120}, {time + _total_time}];
private _start_time = time;

// Inform player
["<t size='0.90'><t color='#FFA30F'>Don't be late or the pizza's free!</t><br/><br/>The orders have been organized in the most efficient route possible for you, but deliver them in any order as long as they are on time.</t>", "basic"] call life_fnc_handleMessage;

// Find the nearest "city"
private _nearest_city = toLower(text (nearestLocation [position player, "NameCity", 1000]));
private _nearest_city_capital = toLower(text (nearestLocation [position player, "NameCityCapital", 1000]));
private _task_location = if !(_nearest_city_capital isEqualTo "") then {_nearest_city_capital} else {_nearest_city};

// Start pizza delivery task
life_pizza_delivery_task = player createSimpleTask [format ["pizza_delivery_%1", _task_location]];
life_pizza_delivery_task setSimpleTaskDescription ["Deliver the pizza to our customer!", "Deliver the pizza!", ""];
life_pizza_delivery_task setSimpleTaskDestination (position ((life_pizza_deliveries select 0) select 0));
life_pizza_delivery_task setTaskState "Assigned";
player setCurrentTask life_pizza_delivery_task;

// Notify player of the task
["DeliveryAssigned", ["Deliver the pizza!"]] call BIS_fnc_showNotification;

// Start pizza delivery
while {(_end_time - time) >= 0} do {

	// Create time remaining string
	private _time_remaining = toArray([_end_time - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_time_remaining select 0) in [48]) then {_time_remaining deleteAt 0};
	private _is_seconds = ((_time_remaining select 0) in [48]);
	private _time_remaining = toString(_time_remaining);

	// Conditions
	if (!alive player) exitWith {};
	if (life_pizza_deliveries isEqualTo []) exitWith {};

	// Update progress bar
	_progress_text ctrlSetText format["Deliver the pizza! %1 %2", _time_remaining, if (_is_seconds) then [{"seconds"}, {"minutes"}]];
	_progress_bar progressSetPosition (1 - ((time - _start_time) / (_end_time - _start_time)));

};

// Close progress bar
if (!isNull _control_group) then {[_control_group] call life_fnc_deleteProgressBar};

{

	// ...
	_x params["_house", "_distance"];

	// Remove house marker on map
	private _building_object_string = str _house;
	deleteMarkerLocal format["pizza_delivery_%1", _building_object_string];

	// Remove action from house
	private _index = _all_house_actions findIf {(_x select 0) isEqualTo _house};
	_house removeAction ((_all_house_actions select _index) select 1);

	// Adjust total distance by the distance of the remaining deliveries
	_total_distance = _total_distance - _distance;

} forEach life_pizza_deliveries;

// Figure reward
private _reward = floor (_total_distance * 0.50);
private _bonus = if (life_pizza_deliveries isEqualTo []) then [{(_end_time - time) * 2.00}, {0}];

// Inform player
switch (count life_pizza_deliveries) do {

	case (count _delivery_sorted): {

		// Notify player of the mission failure
		["You literally did not deliver a single pizza, You're fired!<br/><br/>Don't come back for at least 10 minutes"] call _incoming_message;

		// YOUR FIRED!
		private _cooldown = serverTime + 600;
		profileNamespace setVariable ["pizza_delivery_fired_cooldown", [ASY_instance_id, _cooldown]];

		// Notify player of the task
		["DeliveryFailed", ["The pizzas didn't make it!"]] call BIS_fnc_showNotification;

		// Update pizza delivery task
		life_pizza_delivery_task setTaskState "Failed";
		player removeSimpleTask life_pizza_delivery_task;

	};

	case 0: {

		// Notify player of the mission success
		[format["I have wired <t color='#8CFF9B'>$%1</t> plus an additional <t color='#8CFF9B'>$%2</t> (for a hasty delivery) to your bank for completing the entire order!", [_reward] call life_fnc_numberText, [_bonus] call life_fnc_numberText]] call _incoming_message;

		// YOUR FIRED!
		private _cooldown = serverTime + 0;
		profileNamespace setVariable ["pizza_delivery_fired_cooldown", [ASY_instance_id, _cooldown]];

		// Notify player of the task
		["DeliverySucceeded", ["Pizzas Delivered!"]] call BIS_fnc_showNotification;

		// Update pizza delivery task
		life_pizza_delivery_task setTaskState "Succeeded";
		player removeSimpleTask life_pizza_delivery_task;

		// Anti-cheat
		if ([] call life_fnc_checkIntegrity) exitWith {};

		// Wire money to the player
		life_atmcash = life_atmcash + (_reward + _bonus);
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClupdatePartial;

	};

	default {

		// Notify player of the mission success
		[format["I have wired <t color='#8CFF9B'>$%1</t> to your bank for part of the order, but you're still fired!<br/><br/>Don't come back for at least 5 minutes", [_reward] call life_fnc_numberText]] call _incoming_message;

		// YOUR FIRED!
		private _cooldown = serverTime + 300;
		profileNamespace setVariable ["pizza_delivery_fired_cooldown", [ASY_instance_id, _cooldown]];

		// Notify player of the task
		["DeliveryFailed", ["A pizza didn't make it!"]] call BIS_fnc_showNotification;

		// Update pizza delivery task
		life_pizza_delivery_task setTaskState "Failed";
		player removeSimpleTask life_pizza_delivery_task;

		// Anti-cheat
		if ([] call life_fnc_checkIntegrity) exitWith {};

		// Wire money to the player
		life_atmcash = life_atmcash + (_reward + _bonus);
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClupdatePartial;

	};

};

// Reset global variables
life_pizza_deliveries = [];
life_pizza_delivery_task = taskNull;
