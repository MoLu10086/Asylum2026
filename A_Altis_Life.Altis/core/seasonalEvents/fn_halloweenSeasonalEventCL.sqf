// File: fn_halloweenSeasonalEventCL.sqf
// Author: ObiWoki & WitZ
// Description: Its an cl event handler my guy

params [
	["_mode", "", [""]],
	["_parameterArray", [], [[]]]
];

if (_mode == "") exitWith {};
if !(life_seasonalEvent select 0) exitWith {};

switch (_mode) do {
	case "pickupPumpkin": {
		_parameterArray params [
			["_pumpkinObject", objNull, [objNull]]
		];

		if (_pumpkinObject == objNull) exitWith {};
		if !(playerSide isEqualTo civilian) exitWith {};
		if (life_carryWeight > 10) exitWith {["You are too heavy to pickup this Jack-o'-lantern. You need your weight to be 10 or below!", "basic"] spawn life_fnc_handleMessage;};

		_pumpkinObject setVariable ["hwPumpkinActive", false, true];

		[["pickupPumpkin", _pumpkinObject, player], "TON_fnc_halloweenSeasonalEvent", 2] spawn life_fnc_MP;
	};

	case "giveVirtualItemReward": {
		_parameterArray params [
			["_type",  0, [0]],
			["_item", "", [""]],
			["_qty", 0, [0]]
		];

		if (_type == 0 || _item == "" || _qty == 0) exitWith {};

		[true, _item, _qty] call life_fnc_handleInv;
		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>You have picked up one of Jack-o'-lanterns and gained a virtual item reward!<br/><br/>Quickly check your inventory to see what you have gained from the Jack-o'-lantern!", "event"] spawn life_fnc_handleMessage;
	};

	case "giveMoneyReward": {
		_parameterArray params [
			["_type", 0, [0]],
			["_item", "", [""]],
			["_qty", 0, [0]]
		];

		if (_type == 0 || _item == "" || _qty == 0) exitWith {};

		life_cash = life_cash + _qty;
		life_ucashCacheC = ((life_cash / 2) + 5);

		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>You have picked up one of the Jack-o'-lanterns and gained a monetary reward!<br/><br/>Quickly rush to the ATM to store it!", "event"] spawn life_fnc_handleMessage;
	};

	case "halloweenCLmessage": {
		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>A Halloween event has started!<br/><br/>Jack-o'-lanterns have been distributed over Athira go ahead and find them all, but make sure you have enough inventory space for the rewards!", "event"] spawn life_fnc_handleMessage;
	};
};
