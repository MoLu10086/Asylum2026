// Author: Tonic
// Description: Verifies that the ticket was paid.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_value",5,[0]],
	["_unit",objNull,[objNull]],
	["_cop",objNull,[objNull]]
];

if (isNull _unit || {_unit != life_ticket_unit}) exitWith {}; //NO
if (isNull _cop || {_cop != player}) exitWith {}; //Double NO

life_atmcash = life_atmcash + _value;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);