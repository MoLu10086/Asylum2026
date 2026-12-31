// File: fn_logIt.sqf
// Used for logging player actions - if you need to log system related features use TON_fnc_diagLog.

params [
	["_identifier", "-UNDEFINED-", [""]],
	["_pObj", objNull, [objNull]],
	["_name", "", [""]],
	["_msg", "", [""]]
];

private _uid = getPlayerUID _pObj;
[format ["%1 -LOGGED(%5)- %2 (%3) %4", _identifier, _name, _uid, _msg, ASY_Server]] call A3Log;


private _identifier = switch (true) do {
	case (_identifier in ["-CRYPTOSOLD-", "-CRYPTOTAKEOUT-", "-CRYPTOUPGRADE-", "-CRYPTOADDEDCONSOLE-", "-CRYPTOREMOVEDCONSOLE-"]): {"-CRYPTO-"};
	case (_identifier in ["-EXCHANGELISTED-", "-EXCHANGEPURCHASE-", "-EXCHANGESTORAGERETRIEVE-", "-EXCHANGESTORAGERELIST-", "-EXCHANGELISTINGEXPIRED-", "-EXCHANGELISTINGSOLD-", "-EXCHANGELISTINGSELLFAILED-", "-EXCHANGEVEHSTORED-", "-MAILBOXEXCHANGE-"]): {"-EXCHANGE-"};
	default {_identifier};
};

if (_identifier in ["-CASHPICKUP2-", "-HACKEDMONEY-", "-HACKLOG-", "-MONEYWARNING-", "-ADMINACTION-", "-CRAFTING-", "-ARRESTED-", "-ADDCHARGE-", "-VEHIMPOUND-", "-VEHSEIZE-", "-TICKET-", "-SEIZE-", "-BANKRECEIVE-", "-CASHDROPPED-", "-ITEMRECEIVE-", "-CASHRECEIVE-", "-DROPCHARGE-", "-CASHGIVE-", "-PARDON-", "-SpyG-", "-VEHICLEBUY-", "-ITEMSOLD-", "-DEPOSIT-", "-BANKTRANSFER-", "-WITHDRAW-", "-GANGWITHDRAW-", "-GANGDEPOSIT-", "-VEHICLEPULL-", "-DOWNED-", "-VEHICLESOLD-", "-VEHICLEBUY-", "-KILLED-", "-LOOTCRATE-", "-FORCEDOOR-", "-ITEMPICKUP-", "-ITEMDROPPED-", "-CASINO-", "-CRYPTO-", "-EXCHANGE-", "-HOUSEINVSEIZE-", "-PROCESSEDITEMFAILED-", "-PROCESSEDITEMSUCCESS-", "-CRAFTING-", "-ROBBED-", "-DEVLOG-", "-WACLOG-", "-HOUSETAX-", "-ARSON-", "-ECACTION-", "-AGGRESSION-", "-QUESTLOOTEXPLOIT-", "-BANKTRANSFERADJUSTMON-", "-LOCKPICKED-", "-BOLTCUT-"]) then {
	[format ["CALL insertLog('%1','%2','%3','%4','%5')", _uid, [_name] call RDB_fnc_mresString, _identifier, [_msg, 1] call RDB_fnc_mresString, ASY_Server], 1] spawn RDB_fnc_asyncCall;
};

(switch (_identifier) do {
	case "-CASHPICKUP2-": {[1, "Large Money Pickup"]};
	case "-HACKEDMONEY-": {[3, "Potential Hack Detected"]};
	case "-HACKLOG-": {[3, "Potential Hack Detected"]};
	case "-REHACK-": {[3, "Potential Hack Detected"]};
	case "-MONEYWARNING-": {[1, "Money Warning"]};
	case "-NEWACCOUNT-": {[1, "New Steam Account"]};
	default {[-1, ""]};
}) params ["_embedMode", "_title"];

if !(_embedMode isEqualTo -1) then {
	[_embedMode, _pObj, _title, _msg select [0, [count _msg, 600] select (count _msg >= 600)]] call TON_fnc_discordEmbed;
};

if (_identifier in ["-HACKEDMONEY-", "-HACKLOG-", "-REHACK-", "-SpyG-", "-QUESTLOOTEXPLOIT-"]) then {
	// Notify ingame admins
	[_pObj, _msg] spawn TON_fnc_adminNotify;
};
