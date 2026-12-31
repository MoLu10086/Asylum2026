// File: fn_handleChatMessage.sqf
// Author: Henry
// Description: Fired before chat message is received

// channel: Number - See radio channel indexes (16 for system chat message for example)
// owner: Number - owner id of the sender:
// 	In SP: 0
// 	In MP with no sender: clientOwner
// 	In MP with sender: sender's clientOwner, or if AI - creator id part of netId of the AI
// from: String - sender's formatted name as appeared on the chat
// text: String - the chat message
// person: Object - sender's object
// name: String - sender's name, could be different from from
// strID: String - sender's network player ID (marker id):
// 	"-1": means not available
// 	"0": means isPlayer in SP
// 	"1": means AI in SP or MP
// 	>1: getPlayerID in MP
// forcedDisplay: Boolean - if the message should be displayed when the chat list is disabled (when enableRadio is set to false radio protocol messages won't display)
// isPlayerMessage: Boolean - if the message is addressed to player
// sentenceType: Number - 0: Normal type, 1: Protocol type
// chatMessageType: Number - 0: Generic type, 1: SimpleMove type, 2: KillConfirmation type

// Debug
//addMissionEventHandler ["HandleChatMessage", { params ["_channel", "_owner", "_from", "_text", "_person", "_name", "_strID", "_forcedDisplay", "_isPlayerMessage", "_sentenceType", "_chatMessageType"];	[str (_this), "basic"] spawn life_fnc_handleMessage;}];

params ["_channel", "_owner", "_from", "_text", "_person", "_name", "_strID", "_forcedDisplay", "_isPlayerMessage", "_sentenceType", "_chatMessageType", "_params"];

private _hideMsg = false;
private _newChatMessage = "";

if (true) then {

	// Player commands
	// TODO - Replace filter chat here

	// Bad word filter
	// TODO - Regex
	private _badList = ["nigg", "niglet", "gook", "coon", "chink", "porch monkey", "spook ", "spic ", "wigger"];
	private _badWord = _badList param [_badList findIf {_x in toLower (_text)}, ""];
	if !(_badWord isEqualTo "") exitWith {
		if (_person isEqualTo player) then {
			["Asylum Admin: Your message is not allowed. Repeated offenses will result in a ban.", "fromadmin"] spawn life_fnc_handleMessage;
			_hideMsg = true;
		} else {
			_hideMsg = true;
		};
	};

	// Hide various system messages
	if (_channel isEqualTo 16) exitWith {
		private _lowerText = toLower _text;

		// ["Player %s is losing connection","%s uses modified data file","Player %s connected","Player %s connecting","Player %s disconnected"]
		private _stringNamesToHide = ["$STR_MP_CONNECTION_LOOSING", "$STR_MP_VALIDERROR_2", "$STR_MP_CONNECT", "$STR_MP_CONNECTING", "$STR_MP_DISCONNECT"] apply {toLower _x};

		// _this example: [16,216,"""",""Player WaTeRLaW23 connecting"",<NULL-object>,"""",""-1"",true,false,1,0,[""$STR_MP_CONNECTING"",""WaTeRLaW23""]]
		private _firstParam = toLower (_params param [0, ""]);

		if (_firstParam in _stringNamesToHide) then {
			_hideMsg = true;
		};

		private _modifiedDataFilePattern = "^.* uses modified data file$";

		// _params doesn't actually include $STR_MP_VALIDERROR_2, so we use a different check
		if (_lowerText regexMatch _modifiedDataFilePattern) then {
			_hideMsg = true;
		};

		if ("AsylumServer" in _from) then {
			private _kickPattern = "^(Player) (.*) (kicked off by BattlEye\: Admin Kick.*\(Remaining\:.*)";
			private _matchFound = _lowerText regexMatch _kickPattern;

			if (_matchFound) then {
				// _newChatMessage = _text regexReplace [_kickPattern, "$1 $3"];
				// could also alter the message with the above ^ but it can still be annoying if someone spam connects
				_hideMsg = true;
			};
		};
	};

	// Disable group callouts
	if (_channel isEqualTo 3 && (("Regroup" in _text) || ("Grid:" in _text) || ("Contact -" in _text))) exitWith {_hideMsg = true;};

	// Battlemetrics
	// Use "- " infront of scheduled messages to stop spam
	if (_channel isEqualTo 17) exitWith {
		if ("- " in _text) then {
			if (A_stats_civTime < 300 && !(call life_fnc_isDominationActive)) then {
				[_text, "fromadmin"] spawn life_fnc_handleMessage;
			};
		} else {
			if !("VIP" in _text) then {
				[_text, "fromadmin"] spawn life_fnc_handleMessage;
			};
		};
	};
};

// Return String to replace the chat message content but not the sender name.
if (_newChatMessage isNotEqualTo "") exitWith {
	_newChatMessage;
};

// Return true to hide message
_hideMsg;
