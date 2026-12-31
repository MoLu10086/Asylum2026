// File: fn_netSetVar.sqf
// Author: Tonic
// Description: Set a variable on a client over RE.

if ([] call life_fnc_checkIntegrity) exitWith {};

disableSerialization;
params [
  ["_varName", "", [""]],
  ["_value", -9999, [sideUnknown,"",[],{},false,0,objNull,GrpNull,displayNull,createHashMap]],
  ["_namespace", missionNamespace, [missionNamespace]]
];

private _approvedVars = [
	"life_action_in_use","life_didServerRespond","life_gangfund_ready","life_gang_funds","life_cash","life_ucashCacheC","life_gangHistory_Ready","life_gang_talents","life_gangBank_History","life_gang_data","life_houseTxn","life_lootReturn","life_lootKeys","life_garageCount","life_atmcash","life_honor_exp","life_loadoutHolder","life_loadoutRequested","life_loadoutExtraSlots","asyv_statTotals","life_gfunds_active","life_exchangeRequested","life_exchangeStorageRequested","life_exchangePlayerOwnedListings","life_exchangeAllListings","life_exchangeFailedListings","life_exchangeStorage", "life_exchangeSpecificedListing", "life_exchangeMaxListings", "life_exchangeStorageMaxListings", "life_loginBonusData", "life_christmasTreeGiftData", "life_gangMembersList_ready", "life_gangMembersList", "life_govCandidates", "life_govCandidatesRequested", "life_phoneCallID", "life_phoneCallStatus", "life_phoneCallData", "life_gangGarageCount", "life_domLoadoutHolder", "life_domLoadoutRequested", "life_suspectInfo"
];

if (_varName isEqualTo "") exitWith {};

if ((remoteExecutedOwner isEqualTo clientOwner) && !(isServer)) exitWith {
	//[["-HACKLOG-", player, (profileName), format["attempted to set an unsettable variable on themselves: '%1'. REOwner: %2 ClientOwner: %3", _varName, remoteExecutedOwner, clientOwner]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
 	[player, [63, _varName, remoteExecutedOwner, clientOwner]] remoteExec ["TON_fnc_wacClient", 2];
	//[[6, player],"TON_fnc_hackDetection",false,false] call life_fnc_MP;

	[] spawn{
		uiSleep 5;
		["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";
	};
};

if !(_varName in _approvedVars) exitWith {
	//[["-HACKLOG-", player, (profileName), format ["had an unsettable variable attempted to be set on them: '%1'. REOwner: %2 ClientOwner: %3", _varName, remoteExecutedOwner, clientOwner]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [64, _varName, remoteExecutedOwner, clientOwner]] remoteExec ["TON_fnc_wacClient", 2];
};

if (!(remoteExecutedOwner isEqualTo 2) && !(_varName in ["life_gang_talents","life_honor_exp"]) && !(isServer)) exitWith {
	//[["-HACKLOG-", player, (profileName), format ["had an unsettable server variable attempted to be set on them: '%1'. REOwner: %2 ClientOwner: %3", _varName, remoteExecutedOwner, clientOwner]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [65, _varName, remoteExecutedOwner, clientOwner]] remoteExec ["TON_fnc_wacClient", 2];
};

if (_varName != "life_honor_exp") then {
	_namespace setVariable [_varName, _value];
};

if (_varName isEqualTo "life_cash") then {life_ucashCacheC = ((life_cash / 2) + 5);};
if (_varName isEqualTo "life_atmcash") then {life_uatmcashCacheC = ((life_atmcash / 2) + 8);};
if (_varName isEqualTo "life_honor_exp") exitWith {
	if (life_honor_talents isEqualTo [] || !(license_civ_bounty) || !life_session_completed) exitWith {};

	private _multiplier = switch (true) do {
		case (10 in life_honor_talents): {0.15};
		case (9 in life_honor_talents): {0.10};
		case (8 in life_honor_talents): {0.05};
		default {0};
	};
	private _moneyEarned = round (_multiplier * (_value * 100));
	private _honorEarned = floor _value;

	life_atmcash = life_atmcash + _moneyEarned;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);

	life_honor_exp = life_honor_exp + _honorEarned;
	[14] call life_fnc_ClupdatePartial;

	systemChat format ["You have received %1 honor and $%2 for an arrest made by your group member.", [_honorEarned] call life_fnc_numberText, [_moneyEarned] call life_fnc_numberText];
	[format ["You have received %1 honor and $%2 for an arrest made by your group member.", [_honorEarned] call life_fnc_numberText, [_moneyEarned] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	if (_moneyEarned > 1000) then {[1] call life_fnc_ClupdatePartial};
};
