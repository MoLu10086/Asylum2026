//	File: fn_registerSwat
//	Author: Jesse "tkcjesse"

params [
	["_player", objNull, [objNull]],
	["_realSWAT", true, [true]]
];
if (isNull _player) exitWith {};

switch (_realSWAT) do
{
	case true: {
		if (!SRV_SWATrequested || ((SRV_activeSWAT select 1) >= (SRV_activeSWAT select 0))) exitWith {
			["All available SWAT slots have been filled. Remaining non SWAT officers are to respond normally.", "copalert"] remoteExec ["life_fnc_handleMessage", west];
			if !(remoteExecutedOwner isEqualTo 0) then {
				["Sorry, all slots for SWAT have been filled or the need for SWAT is no more.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
			};
		};

		SRV_activeSWAT set [1, (SRV_activeSWAT select 1) + 1];
		publicVariable "SRV_activeSWAT";

		private _avail = (SRV_activeSWAT select 0) - (SRV_activeSWAT select 1);
		[format ["There are %1 SWAT slots remaining to be filled.", _avail], "copalert"] remoteExec ["life_fnc_handleMessage", west];

		if !(remoteExecutedOwner isEqualTo 0) then {
			["You have successfully registered for the SWAT deployment! Stand by...", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
			[SRV_SWATEvent, true] remoteExec ["life_fnc_handleSwat", remoteExecutedOwner];
		};
	};
	case false: {
		if (!SRV_EnhancedResponseRequested || ((SRV_activeEnhancedResponse select 1) >= (SRV_activeEnhancedResponse select 0))) exitWith {
			["All available Enhanced Response slots have been filled. Remaining officers are to respond normally.", "copalert"] remoteExec ["life_fnc_handleMessage", west];
			if !(remoteExecutedOwner isEqualTo 0) then {
				["Sorry, all slots for Enhanced Response have been filled or the need for Enhanced Response is no more.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
			};
		};

		SRV_activeEnhancedResponse set [1, (SRV_activeEnhancedResponse select 1) + 1];
		publicVariable "SRV_activeEnhancedResponse";

		private _avail = (SRV_activeEnhancedResponse select 0) - (SRV_activeEnhancedResponse select 1);
		[format ["There is enough gear left for %1 Enhanced Response loadouts.", _avail], "copalert"] remoteExec ["life_fnc_handleMessage", west];

		if !(remoteExecutedOwner isEqualTo 0) then {
			["Collecting Enhanced Response gear! Stand by...", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
			[SRV_SWATEvent, false] remoteExec ["life_fnc_handleSwat", remoteExecutedOwner];
		};
	};
};
