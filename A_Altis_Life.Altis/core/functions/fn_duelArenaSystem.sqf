// File: fn_duelArenaSystem.sqf
// Author: ObiWoki
// Description: The duel arena system client side

params [
	["_mode", "", [""]],
	["_extra", [], [[]]]
];

// just a check to make sure no-one playing ball here
if ([] call life_fnc_checkIntegrity) exitWith {};

if (_mode == "") exitWith {};
if (side player != civilian) exitWith {};

private _eventLoadout = [
	["arifle_MX_Black_F","","acc_flashlight","optic_Arco_blk_F",["30Rnd_65x39_caseless_black_mag",30],[],""],
	[],
	[],
	["U_O_Wetsuit",[["30Rnd_65x39_caseless_black_mag",5,30]]],
	["V_TacVest_blk",[["30Rnd_65x39_caseless_black_mag",10,30]]],
	[],
	"",
	"G_Aviator",
	[],
	["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]
];

switch (_mode) do {
	//	function: promptMenu
	//  Desc: opening the menu (visual part of the dual arena)
	//
	case "promptMenu": {
		// check on invite times and arena in use
		if ((SRV_duelArenaData select 1) != -1800 && (time - (SRV_duelArenaData select 1)) < 70) exitWith {["Someone has already sent an invite to duel someone in the past 70 seconds.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if (SRV_duelArenaData select 0) exitWith {["The arena is already in use, wait your turn!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

		// Init the arena menu
		disableSerialization;
		["life_duel_arena_menu"] call life_fnc_createDialog;
		private _display = findDisplay 4400;

		// Controls
		private _playerList = _display displayCtrl 4402;
		private _button1 = _display displayCtrl 4408;

		// setup all civilians invitable in the menu
		{
			private _index = _playerList lbAdd format["%1", [name _x] call life_fnc_cleanName];
			_playerList lbSetData [_index, getPlayerUID _x];
			_playerList lbSetColor [_index, [1,1,1,1]];
			_playerList lbSetSelectColor [_index, [1,1,1,0.70]];
		} forEach (allPlayers select {!(isNull _x) && side _x == civilian && alive _x && !(_x getVariable ["ga_arrested", false]) && !(_x getVariable ["ga_restrained", false])}) - [player];

		// setup the button to invite and disable it till selection is done
		_button1 ctrlSetText "Invite";
		_button1 ctrlSetEventHandler ["ButtonClick", "['promptInviteDueler'] spawn life_fnc_duelArenaSystem;"];
		_button1 ctrlShow true;
		_button1 ctrlEnable false;

		// set event handler for selection to enable the invite button
		_playerList ctrlSetEventHandler ["LBSelChanged", "['playerSelection', _this] call life_fnc_duelArenaSystem;"];
		_playerList lbSetCurSel -1;
	};

	//	function: playerSelection
	//  Desc: eventhandler when a player is selected in the menu this enables the invite button
	//
	case "playerSelection": {
		_extra params ["_ctrlObject", "_selectedIndex"];

		disableSerialization;

		// lookup the menu
		private _display = ctrlParent _ctrlObject;
		if (isNull _display) exitWith {};

		// button variable
		private _button1 = _display displayCtrl 4408;

		// find cursor selection
		if (lbCurSel _ctrlObject == -1) exitWith {};

		// enable if cursor selection is an actual value
		_button1 ctrlEnable true;
	};

	//	function: promptInviteDueler
	//  Desc: the function that runs when the invite button is pressed by the inviting party
	//
	case "promptInviteDueler": {
		// find display and data
		private _display = findDisplay 4400;
		private _playerList = _display displayCtrl 4402;
		private _duelPrice = _display displayCtrl 4404;

		// retrieve value for duel
		private _val = parseNumber (ctrlText _duelPrice);

		// safety checks for the $$$
		if !([str _val] call life_fnc_isNumber) exitWith {["Invalid number try a number between $50.000 and $999.999", "basic"] spawn life_fnc_handleMessage;};
		if (_val <= 49999) exitWith {["You must enter a number greater than $49.999", "basic"] spawn life_fnc_handleMessage;};
		if (_val >= 1000000) exitWith {["You must enter a number less than $1.000.000", "basic"] spawn life_fnc_handleMessage;};
		if (life_atmcash < (_val / 2)) exitWith {["You do not have enough funds to do this invite.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

		// selection safety check
		if ((lbCurSel 4402) isEqualTo -1) exitWith {["You didn't select anyone to invite for a duel", "basic"] spawn life_fnc_handleMessage; false};

		private _civilian = (allPlayers select {side _x == civilian});
		private _unit = _civilian param [_civilian findIf {(getPlayerUID _x) isEqualTo (lbData [4402, lbCurSel 4402])}, objNull];
		if ((isNull _unit) || (_unit isEqualTo player)) exitWith {["You can not select yourself as a dueler...", "basic"] spawn life_fnc_handleMessage; false};

		// close menu
		closeDialog 0;
		waitUntil {!(isNull (findDisplay 4400))};

		// safety check before prompt
		if ((SRV_duelArenaData select 1) != -1800 && (time - (SRV_duelArenaData select 1)) < 70) exitWith {["Someone has already sent an invite to duel someone in the past 70 seconds.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if (SRV_duelArenaData select 0) exitWith {["The arena is already in use, wait your turn!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

		private _action = [
			format ["Are you sure you want to invite %1 for a duel with a total of $%2?", name _unit, _val],
			"Invite for duel?",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		// safety check after prompt
		if ((SRV_duelArenaData select 1) != -1800 && (time - (SRV_duelArenaData select 1)) < 70) exitWith {["Someone has already sent an invite to duel someone in the past 70 seconds.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if (SRV_duelArenaData select 0) exitWith {["The arena is already in use, wait your turn!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if (life_atmcash < (_val / 2)) exitWith {["You do not have enough funds to do this invite.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

		// the arena is yours if your dueler accepts
		SRV_duelArenaData set [1, time];
		SRV_duelArenaData set [2, getPlayerUID player];
		SRV_duelArenaData set [3, getPlayerUID _unit];
		SRV_duelArenaData set [4, _val];
		SRV_duelArenaData set [5, [0,0]];
		SRV_duelArenaData set [6, false];
		publicVariable "SRV_duelArenaData";

		// remote exec a message for the person who is being invited to duel
		[format ["You have been invited for a duel by %1 for a total of %2.<br/><br/>You can accept this duel by going to the courthouse and interacting with the NPC (you have one minute). All your gear will be given back once the duel has been accepted (Y inventory will not be restored)", format["%1", [name player] call life_fnc_cleanName], _val], "basic"] remoteExec ["life_fnc_handleMessage", _unit];

		// message to player to tell them they sent an invite
		["Your invite has been sent and you will now be awaiting acceptance before you get teleported! All your gear will be given back once the duel has been accepted (Y inventory will not be restored)", "basic"] spawn life_fnc_handleMessage;

		// wait till invite expires or has been accepted
		private _inviteSent = SRV_duelArenaData select 1;
		waitUntil {uiSleep 1; time - _inviteSent > 65 || SRV_duelArenaData select 0};

		// invite acception logic
		if (SRV_duelArenaData select 0 && SRV_duelArenaData select 2 == getPlayerUID player) then {
			// retrieve the mula
			life_atmcash = life_atmcash - ((SRV_duelArenaData select 4) / 2);
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			[1] call life_fnc_ClUpdatePartial;

			[["-BANKTRANSFER-", player, profileName, format ["the duel arena has taken %1 due to the start of their duel", ((SRV_duelArenaData select 4) / 2)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

			// set in event zone
			life_inEvent = true;

			// send message
			[format ["Your invite has been accepted you will now be transferred to the arena and $%1 will be subtracted from your account until the end of the fight!", (_val / 2)], "basic"] spawn life_fnc_handleMessage;
			[[],"TON_fnc_duelArenaSystemSRV", 2] call life_fnc_MP;
		} else {
			// expired yikes
			["Your invite has expired!", "basic"] spawn life_fnc_handleMessage;
		};
	};

	//	function: acceptInvite
	//  Desc: run when a player accepts a invite from a duel arena
	//
	case "acceptInvite": {
		// some safety checks
		if (SRV_duelArenaData select 0) exitWith {["The arena is already in use, wait your turn!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if ((SRV_duelArenaData select 1) == -1800 || (time - (SRV_duelArenaData select 1)) > 61) exitWith {["The invite expired.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		private _civilian = (allPlayers select {side _x == civilian});
		private _duelPartner = _civilian param [_civilian findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 2)}, objNull];
		if (isNull _duelPartner) exitWith {["Something went wrong~! Your duel partner seems to be lost in space.", "basic"] spawn life_fnc_handleMessage;};
		if !((SRV_duelArenaData select 3) == getPlayerUID player) exitWith {["You are not invited for this duel maybe next time kid.", "basic"] spawn life_fnc_handleMessage;};

		// prompt player if they want to join the arena
		private _action = [
			format ["Are you sure you want to fight %1 for a duel with a total of $%2?", name _duelPartner, SRV_duelArenaData select 4],
			"Invite for duel?",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		// safety checks after the invite prompt
		if (life_atmcash < ((SRV_duelArenaData select 4) / 2)) exitWith {["You do not have enough funds to take on this invite.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		if ((SRV_duelArenaData select 1) == -1800 || (time - (SRV_duelArenaData select 1)) > 61) exitWith {["The invite expired.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
		private _civilian = (allPlayers select {side _x == civilian});
		if (isNull (_civilian param [_civilian findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 2)}, objNull])) exitWith {["Something went wrong~! Your duel partner seems to be lost in space.", "basic"] spawn life_fnc_handleMessage;};

		// set arena active
		SRV_duelArenaData set [0, true];
		publicVariable "SRV_duelArenaData";

		// set in event zone
		life_inEvent = true;

		// take money from the participant
		life_atmcash = life_atmcash - ((SRV_duelArenaData select 4) / 2);
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClUpdatePartial;

		[["-BANKTRANSFER-", player, profileName, format ["the duel arena has taken %1 due to the start of their duel", ((SRV_duelArenaData select 4) / 2)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

		// sent message for courtesy
		[format ["You accepted the invite, you will now be transferred to the arena and $%1 will be subtracted from your account until the end of the fight!", ((SRV_duelArenaData select 4) / 2)], "basic"] spawn life_fnc_handleMessage;
	};

	//	function: joinArena
	//  Desc: the script that runs on both parties when the arena starts (init the fight)
	//
	case "joinArena": {
		_extra params ["_position"];

		// disable users input whilst we deck them out for the fight
		disableUserInput true;

		// move them from a vehicle if they are in one
		if !(isNull objectParent player) then {
			moveOut player;
		};

		// get some data pre arena
		private _preArenaLoadout = getUnitLoadout player;
		private _preArenaSkins = life_uniformBackpack_skins;
		private _preArenaPos = if (surfaceIsWater (getPosATL player)) then {getPosASL player} else {getPosATL player};

		life_old_group = group player;
		[player] join grpNull;

		// move player in arena and do some loadout stuff
		player setPos _position;
		player setDamage 0;
		player setUnitLoadout _eventLoadout;
		player action ["SwitchWeapon", player, player, 100];

		// count down from 5 to 1
		for "_i" from 5 to 1 step -1 do {
			[format ["%1", _i], "basic"] spawn life_fnc_handleMessage;
			uiSleep 1;
		};

		// first round
		disableUserInput false;
		["Fight!", "basic"] spawn life_fnc_handleMessage;

		private _uidToLookFor = (SRV_duelArenaData select 2);
		if ((getPlayerUID player) == (SRV_duelArenaData select 2)) then {
			_uidToLookFor = (SRV_duelArenaData select 3);
		};

		// wait untill the fight is over
		waitUntil {uiSleep 1; !(SRV_duelArenaData select 0) || (isNull ((allPlayers select {side _x == civilian}) param [(allPlayers select {side _x == civilian}) findIf {(getPlayerUID _x) isEqualTo _uidToLookFor}, objNull]))};

		if !(SRV_duelArenaData select 6) then {
			private _amountWon = (SRV_duelArenaData select 4) / 2;
			life_atmcash = life_atmcash + _amountWon;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			[1] call life_fnc_ClUpdatePartial;
			[["-BANKTRANSFER-", player, profileName, format ["has been given back $%1 due to the fact that their duel arena failed.", _amountWon]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			SRV_duelArenaData set [0, false];
			SRV_duelArenaData set [6, true];
			publicVariable "SRV_duelArenaData";
		};

		// set back all the stuff they had
		disableUserInput false;

		// set in event zone
		life_inEvent = false;

		player setUnitLoadout _preArenaLoadout;
		life_uniformBackpack_skins = _preArenaSkins;
		if (surfaceIsWater _preArenaPos) then {player setPosASL _preArenaPos} else {player setPosATL _preArenaPos};
		player setDamage 0;
		[player] joinSilent life_old_group;
		titleText ["You have been given back your previous loadout", "PLAIN DOWN"];
		[] call life_fnc_hudUpdate;

		[] spawn {
			uiSleep 0.5;
			[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
			[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
			[] call life_fnc_hudUpdate;
		};
	};

	//	function: nextRound
	//  Desc: the script that runs on both parties when the arena is running and there is no conclusion within the current score
	//
	case "nextRound": {
		_extra params ["_position", "_doRespawn", "_deadData"];

		// disable user input
		[format ["Next round is commencing the current score is %1 - %2", ((SRV_duelArenaData select 5) select 0), ((SRV_duelArenaData select 5) select 1)], "basic"] spawn life_fnc_handleMessage;

		disableUserInput true;

		// respawn the player that died
		if (_doRespawn) then {
			["respawn", _deadData] call life_fnc_duelArenaSystem;
		};

		// set them to the position and give them gear
		player setPos _position;
		player setDamage 0;
		player setUnitLoadout _eventLoadout;
		player action ["SwitchWeapon", player, player, 100];

		// countdown again from 5 to 1
		for "_i" from 5 to 1 step -1 do {
			[format ["%1", _i], "basic"] spawn life_fnc_handleMessage;
			uiSleep 1;
		};

		// start the fight
		disableUserInput false;
		["Fight!", "basic"] spawn life_fnc_handleMessage;
	};

	//	function: endArena
	//  Desc: the script that runs on both parties when the arena is running and there is a conclusion within the current score
	//	pays off the winner and sets the arena to offline
	case "endArena": {
		_extra params ["_position", "_doRespawn", "_deadData"];

		disableUserInput true;

		if (SRV_duelArenaData select 6) exitWith {};

		// respawn the player that died
		if (_doRespawn) then {
			["respawn", _deadData] call life_fnc_duelArenaSystem;
		};

		// set player back in the arena
		player setPos _position;
		player setDamage 0;

		// conclude the score and get the value that would be won
		private _score = SRV_duelArenaData select 5;
		private _winnerObject = objNull;
		private _amountWon = (SRV_duelArenaData select 4) * 0.90;

		private _civilians = (allPlayers select {side _x == civilian});
		if ((_score select 0) >= 2) then {
			_winnerObject = _civilians param [_civilians findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 2)}, objNull];
		};
		if ((_score select 1) >= 2) then {
			_winnerObject = _civilians param [_civilians findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 3)}, objNull];
		};

		if !(isNull _winnerObject) then {
			// give the winner the money and send both a message
			[format ["The winner of the arena is %1, congratulations for taking the W you will be walking away with a total of $%2 after a 10%3 tax taken by judges", name _winnerObject, _amountWon, "%"], "basic"] spawn life_fnc_handleMessage;
			if (player == _winnerObject) then {
				life_atmcash = life_atmcash + _amountWon;
				life_uatmcashCacheC = ((life_atmcash / 2) + 8);
				[1] call life_fnc_ClUpdatePartial;
				[["-BANKTRANSFER-", player, profileName, format ["has been given $%1 due to the fact that they won the duel arena.", _amountWon]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			};
		} else {
			// No winner send the money back because the winner left
			["Something went wrong during the arena and no winner could be concluded! Your money will be returned to your account.", "basic"] spawn life_fnc_handleMessage;
			_amountWon = (SRV_duelArenaData select 4) / 2;
			life_atmcash = life_atmcash + _amountWon;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			[1] call life_fnc_ClUpdatePartial;
			[["-BANKTRANSFER-", player, profileName, format ["has been given back $%1 due to the fact that the duel arena failed.", _amountWon]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};

		SRV_duelArenaData set [6, true];
		publicVariable "SRV_duelArenaData";

		// run this a single time not 2 times on both clients
		if (_doRespawn) then {
			uiSleep 3;
			SRV_duelArenaData set [0, false];
			publicVariable "SRV_duelArenaData";
		};
	};

	//	function: endArenaInterferance
	//  Desc: the script that runs on both parties when the arena is running and there is no conclusion within the current score
	//	pays off both parties with their input and sets the arena to offline
	case "endArenaInterferance": {
		_extra params ["_position", "_doRespawn", "_deadData"];

		disableUserInput true;

		if (SRV_duelArenaData select 6) exitWith {};

		// respawn the player that died
		if (_doRespawn) then {
			["respawn", _deadData] call life_fnc_duelArenaSystem;
		};

		// set player back in arena
		player setPos _position;
		player setDamage 0;

		// give both parties the losing amount back
		private _amountWon = (SRV_duelArenaData select 4) / 2;
		life_atmcash = life_atmcash + _amountWon;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClUpdatePartial;

		SRV_duelArenaData set [6, true];
		publicVariable "SRV_duelArenaData";

		// send a message
		["Something went wrong during the arena and no winner could be concluded! Your money will be returned to your account.", "basic"] spawn life_fnc_handleMessage;
		[["-BANKTRANSFER-", player, profileName, format ["has been given back $%1 due to the fact that the duel arena failed.", _amountWon]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

		// run this a single time not 2 times on both clients
		if (_doRespawn) then {
			uiSleep 3;
			SRV_duelArenaData set [0, false];
			publicVariable "SRV_duelArenaData";
		};
	};

	//	function: respawn
	//  Desc: respawns the player quickly skipping all other systems
	case "respawn": {
		_extra params ["_target", "_deadBody"];

		life_isDead = false;
		life_corpse = _deadBody;
		if !(isNull life_corpse) then {
			private _containers = nearestObjects [life_corpse, ["WeaponHolderSimulated"], 5];
			{deleteVehicle _x} forEach _containers;
			hideBody life_corpse;
		};
		if !(playerSide isEqualTo west) then {
			life_cash = 0;
			life_ucashCacheC = ((life_cash / 2) + 5);
		};

		// Reset red names
		{_x setVariable ["ga_aggressive", nil];} forEach allPlayers;

		waitUntil {alive player};

		[life_sidechat] call life_fnc_manageSidechat;
	};

};