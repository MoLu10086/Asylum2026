// Author: Pizza Man
// File: fn_handleMessage.sqf
// Description: Handle the creation of new messages

// Error checks
if (isDedicated) exitWith {};
if ((isNil "_thisScript") || !(canSuspend)) exitWith {_this spawn life_fnc_handleMessage};
if !(call life_fnc_initMessageHUD) exitWith {};

// Parameters
params [
	["_text", ""],
	["_type" ,""],
	["_condition", {true}]
];

if (_text isEqualTo "") exitWith {};

// Defaults
private _duration = 7;
private _priority = 5;
private _color = [1, 1, 1];
private _textCount = 0;
_type = toLower (_type);

// Prevent rogue messages from scriptkiddies
if (isRemoteExecuted && {_type in ["playermsg", "copmsg", "emsmsg", "adminall", "toadmin", "fromadmin", "eventall"]} && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {
	//[[3, player, remoteExecutedOwner], "TON_fnc_hackDetection", 2] call life_fnc_MP;
	[player, [60, remoteExecutedOwner]] remoteExec ["TON_fnc_wacClient", 2];
};

switch (_type) do {
	case "basic": {
		_textCount = (((count (str (_text))) - 256) / 4);
		_duration = if (_textCount < 7) then {7} else {round (_textCount)};
		_priority = 5;
		_color = [1,1,1];
	};

	case "spikestrip": {
		_duration = 3;
		_priority = 5;
		_color = [1,1,1];
	};

	case "copalert": {
		_duration = 30;
		_priority = 9;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='0.8' image='icons\badgeico.paa' />  %1", _text];
	};

	case "medicalert": {
		_duration = 30;
		_priority = 9;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='0.8' image='icons\med_emt.paa' />  %1", _text];
	};

	case "federaleventcop": {
		_duration = 15;
		_priority = 13;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='0.8' image='icons\badgeico.paa' /><t align='center'><t color='#FF0000'><t size='1.5'>Federal Event</t></t><br/><br/>All APD officers are being requested for assistance in quelling the %1.", _text];
	};

	case "federaleventmedic": {
		_duration = 15;
		_priority = 13;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='0.8' image='icons\med_emt.paa' /><t align='center'><t color='#FF0000'><t size='1.5'>AFD Dispatch</t></t><br/><br/>The alarm at the %1 has been activated!", _text];
	};

	case "swat": {
		_duration = 30;
		_priority = 12;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='0.8' image='icons\badgeico.paa' /><t align='center'><t color='#FF0000'><t size='1.5'>Requesting SWAT</t></t><br/><br/>Active duty SWAT members are being requested for assistance in quelling the %1. Please report to the nearest APD HQ or Checkpoint to gear up!", _text];
	};

	case "warning": {
		_duration = 30;
		_priority = 9;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='0.8' image='icons\warningico.paa' />  %1", _text];
	};

	case "tutorialnotice": {
		_duration = 99999999999;
		_priority = 1;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='0.8' image='icons\warningico.paa' />  %1", _text];
	};

	case "servernotice": {
		_duration = 30;
		_priority = 15;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='0.8' image='icons\warningico.paa' />  %1", _text];
	};

	case "shortwarning": {
		_duration = 10;
		_priority = 9;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='0.8' image='icons\warningico.paa' />  %1", _text];
	};

	case "tutorial": {
		_duration = 30;
		_priority = 9;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='0.8' image='icons\tutorial.paa' />  %1", _text];
	};

	case "civ_restraints": {
		_duration = (60 * 10);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "bank_robbery": {
		_duration = (60 * 10);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "prison_break": {
		_duration = (60 * 10);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "evidence_lockup": {
		_duration = (60 * 15);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "evidence_lockup_ext": {
		_duration = (60 * 25);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "civ_lockup": {
		_duration = (60 * 15);
		_priority = 10;
		_color = [0.85, 0.85, 0];
	};

	case "civ_lockup_ext": {
		_duration = (60 * 25);
		_priority = 10;
		_color = [0.85, 0.85, 0];
	};

	case "policerecruit": {
		_duration = 30;
		_priority = 5;
		_color = [0.50, 0, 0];
	};

	case "playermsg": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 10;
		_color = [0.4, 0, 0.5];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#9342f5' />  %1", _text];
	};

	case "copmsg": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 11;
		_color = [0, 0.3, 0.6];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#0035f5' />  %1", _text];
	};

	case "adminall": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 10;
		_color = [0.9, 0, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#ff1100' />  %1", _text];
	};

	case "eventall": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 10;
		_color = [0.9, 0, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#fffb00' />  %1", _text];
	};

	case "emsmsg": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 11;
		_color = [0, 0.5, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#0b9401' />  %1", _text];
	};

	case "toadmin": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 12;
		_color = [0.9, 0, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#ff1100' />  %1", _text];
	};

	case "fromadmin": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 12;
		_color = [0.9, 0, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#ff1100' />  %1", _text];
	};

	case "cartelcapture": {
		_duration = 15;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='\A3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff1100' /><t align='center'><t color='#FF0000'><t size='1.5'>Attention</t></t><br/><br/><t color='#ffffff'>Your territory zone, <t color='#00ff00'>%1</t>, is being captured by another gang!", _text];
	};

	case "weppurchase": {
		_duration = 10;
		_priority = 10;
		_color = [0.6, 0, 0];
	};

	case "lottoinfo": {
		_duration = 15;
		_priority = 5;
		_color = [0, 0.5, 0];
		_text = format ["<img size='0.8' image='icons\dollarsign.paa' />  %1", _text];
	};

	case "event": {
		_duration = 30;
		_priority = 5;
		_color = [1, 1, 1];
	};

	case "timetrialevent": {
		_duration = 15;
		_priority = 5;
		_color = [1, 1, 1];
	};

	case "turf": {
		_duration = 15;
		_priority = 5;
		_color = [1, 1, 1];
	};

	case "speedingticket": {
		_duration = 8;
	};

	case "domination": {
		_duration = 20;
		_priority = 10;
		_color = [0.831, 0.1294, 0.05098];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#d4210d' /><t ><t color='#d4210d'><t size='1.5'>Asylum Domination</t></t><br/><t >%1</t>", _text];
	};

	case "gang_fortress_long": {
		_duration = 25;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff7d15' /><t ><t color='#ff7d15'><t size='1.5'>Gang Fortress</t></t><br/><t >%1</t>", _text];
	};

	case "dom_event_short": {
		_duration = 10;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff7d15' /><t ><t color='#ff7d15'><t size='1.5'>Domination Event</t></t><br/><t >%1</t>", _text];
	};

	case "dom_event_long": {
		_duration = 25;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff7d15' /><t ><t color='#ff7d15'><t size='1.5'>Domination Event</t></t><br/><t >%1</t>", _text];
	};

	case "gang_fortress_short": {
		_duration = 15;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff7d15' /><t ><t color='#ff7d15'><t size='1.5'>Gang Fortress</t></t><br/><t >%1</t>", _text];
	};

    case "cartel_event": {
		_duration = 20;
		_priority = 10;
		_color = [0.85, 0.85, 0];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#ff7d15' /><t ><t color='#ff7d15'><t size='1.5'>Cartel Event</t></t><br/><t >%1</t>", _text];
	};

	case "srt": {
		_duration = 20;
		_priority = 10;
		_color = [0.831, 0.1294, 0.05098];
		_text = format ["<img size='1.5' image='a3\Ui_f\data\GUI\Cfg\CommunicationMenu\attack_ca.paa' color='#d4210d' /><t ><t color='#d4210d'><t size='1.5'>SRT Capture</t></t><br/><t >%1</t>", _text];
	};

	case "mentalrob_first": {
		_duration = (60 * 5);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "mentalrob_second": {
		_duration = (60 * 10);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "jewelrob_first": {
		_duration = (60 * 5);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "jewelrob_second": {
		_duration = (60 * 13);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "jewelrob_bonus": {
		_duration = (60 * 10);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "jewelrob_safe": {
		_duration = (60 * 1.5);
		_priority = 9;
		_color = [0.50, 0, 0];
	};

		case "jewelrob_loadsafe": {
		_duration = (60 * 5);
		_priority = 10;
		_color = [0.50, 0, 0];
	};

	case "exchange": {
		_duration = 20;
		_priority = 5;
		_color = [1,1,1];
		_text = format ["<img size='1' image='icons\dollarsign.paa' /><t ><t color='#00ff00'><t size='1'>Asylum Exchange</t></t><br/><t >%1</t>", _text];
	};

	case "giveaway": {
		_duration = 13;
		_priority = 5;
		_color = [1,1,1];
		_text = format ["<img size='1' image='icons\asylumpartystreamer.paa' /><t ><t color='#18e3f3'><t size='1'>Asylum Giveaway</t></t><br/><t >%1</t>", _text];
	};

	case "login_bonus": {
		_duration = 13;
		_priority = 5;
		_color = [1,1,1];
		_text = format ["<img size='1' image='icons\asylumpartystreamer.paa' /><t ><t color='#fbe296'><t size='1'>Login Bonus</t></t><br/><t >%1</t>", _text];
	};

	case "christmas_present": {
		_duration = 13;
		_priority = 5;
		_color = [1,1,1];
		_text = format ["<img size='1' image='icons\asylumpartystreamer.paa' /><t ><t color='#E40010'><t size='1'>C<t color='#1FD537'>h</t>r<t color='#1FD537'>i</t>s<t color='#1FD537'>t</t>m<t color='#1FD537'>a</t>s <t color='#1FD537'>g</t>i<t color='#1FD537'>f</t>t</t></t><br/><t >%1</t>", _text];
	};

	case "phone_call": {
		_duration = 15;
		_priority = 5;
		_color = [1,1,1];
		_text = format ["<img size='1' image='icons\phone_phone.paa' /><t ><t color='#6bf017'><t size='1'>Phone Call</t></t><br/><t >%1</t>", _text];
	};

	case "govall": {
		_textCount = (((count _text) - 256) / 4);
		_duration = if (_textCount < 10) then {10} else {round (_textCount)};
		_priority = 10;
		_color = [0, 1, 0];
		_text = format ["<img size='1.5' image='\A3\ui_f\data\GUI\Cfg\Hints\Chat_ca.paa' color='#00FF00' />  %1", _text];
	};

	case "owngas_robbery": {
		_duration = 12;
		_priority = 5;
		_color = [0.50, 0, 0];
	};

	default {
		_textCount = (((count (str (_text))) - 256) / 4);
		_duration = if (_textCount < 7) then {7} else {round (_textCount)};
		_priority = 5;
		_color = [1,1,1];
	};

};

// Queue message handling
for "_i" from 0 to 1 step 0 do {

	// Check to exit message queue
	if (life_message_active isEqualTo _thisScript) exitWith {};
	waitUntil {uiSleep 0.1; scriptDone life_message_active};
	life_message_active = _thisScript;
};

// Clean message list of any bad controls
life_message_list = life_message_list select {!isNull (_x select 1)};

// Init
private _insertIndex = 0;
private _currentMessages = +life_message_list;
reverse _currentMessages;

// Find target index
private _foundPriorities = {(_x select 0) isEqualTo _priority} count _currentMessages;
{
	if ((_x select 0) >= _priority) exitWith {
		_insertIndex = ((count _currentMessages) - (_forEachIndex + _foundPriorities))
	};
} forEach _currentMessages;

// Create message
[_insertIndex, _text, _duration, _priority, _color, _condition] call life_fnc_createMessage;
