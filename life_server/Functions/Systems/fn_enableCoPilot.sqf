// File: fn_enableCoPilot.sqf
// Author: Mitch
// Description: enables co-pilot when pilot is downed/killed/disconnected

params [
	["_heli",objNull,[objNull]]
];

if (isNull _heli) exitWith {};

if (!isCopilotEnabled _heli) then
{
	_heli enableCopilot true;
};