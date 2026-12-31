// Author: ObiWoki
// File: fn_smirnoffJumpingClient.sqf
// Description: smirnoffJumping event clientside.

// Error check
if (SRV_adminEvent select 1) exitWith {["You cannot join the admin event in progress.", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false] || ((life_is_arrested select 0) isEqualTo 1)) exitWith {["You cannot join the admin event at this time.", "basic"] spawn life_fnc_handleMessage;};

// Add player as an event participant
[[true, player], "TON_fnc_eventParticipants", 2] spawn life_fnc_MP;

// Init variables
life_inEvent = true;

if !(isNull objectParent player) then {
    moveOut player;
};

if((player getVariable ['restrained',false])) exitWith {hint 'CANT JOIN WHILE RESTRAINED';};
if ((life_is_arrested select 0) isEqualTo 1) exitWith {titleText[format['CANT JOIN FROM JAIL'],'PLAIN DOWN', 2];};
if (player getVariable ['ga_downed',false]) exitWith {hint 'CANT JOIN WHILE DOWNED';};
playSound "racebeep1";
sleep 1;
playSound "racebeep1";
sleep 1;
playSound "racebeep2";
waituntil {!(IsNull (findDisplay 46))};

player setPos [5465.98,14997,0];
player allowdammage false;

jump_KEY = (findDisplay 46) displayAddEventHandler ['KeyUp', '
	if (_this select 1 isEqualTo 57) then {
		if ((SRV_adminEvent select 2) != 7) exitWith { (findDisplay 46) displayRemoveEventHandler ["KeyUp", _thisEventHandler]; };
		if (life_last_shank > time - 3.5) exitWith {hint text1};
		life_last_shank = time;
		_vel = velocity player;
		_dir = direction player;
		_speed = 2.4;
		vehicle player setVelocity [
			(_vel select 0) + (sin _dir * _speed),
			(_vel select 1) + (cos _dir * _speed),
			14
		];
		hint text2;
	}
'];


parkour_actions = (findDisplay 46) displayAddEventHandler ["KeyDown", "
	if (_this select 1 isEqualTo 8) then {
		remove_parkour = (findDisplay 46) displayRemoveEventHandler ['KeyDown', parkour_actions];
		playSound 'bombarm';
		player allowdammage false;
		player setDamage 0;[0] spawn life_fnc_setPain;
		life_hunger = 100;
		life_thirst = 100;
		hint '\n\n SPACE TO JUMP! \n\n 7 KEY TO LOAD CHECKPOINT \n\n YOU CAN LEAVE THE EVENT AT ANY TIME BY LEAVING THE AREA';
		if(isNil 'park_game') then {park_game = 0};
		text1 = 'ON COOLDOWN press 7 key to load checkpoint';
		text2 = '';
		text3 = 'YOU DID NOT ACTIVATE ANY CHECKPOINTS YET';
		text4 = 'TELEPORTING TO LAST CHECKPOINT';
	}
"];

checkpt_KEY = (findDisplay 46) displayAddEventHandler ['KeyUp', '
	if (_this select 1 isEqualTo 8) then {
		if ((SRV_adminEvent select 2) != 7) exitWith { (findDisplay 46) displayRemoveEventHandler ["KeyUp", _thisEventHandler]; };
		[] spawn {
			if (life_last_shank > time - 3.5) exitWith {hint text1};
			life_last_shank = time;

			hint text4;
			sleep 3;
			switch (park_game) do {
				case 0: {hint text3};
				case 1: {_spwnposNew = [([5503.64, 15030.3, 46]),random 4,0] call BIS_fnc_relPos; vehicle player setPos _spwnposNew};
				case 2: {_spwnposNew = [([5479.16, 15001.7, 60]),random 3,0] call BIS_fnc_relPos; vehicle player setPos _spwnposNew};
				case 3: {_spwnposNew = [([5473.86, 15068.5, 92]),random 4,0] call BIS_fnc_relPos; vehicle player setPos _spwnposNew};
				case 4: {_spwnposNew = [([5476.88, 14919.2, 125]),random 4,0] call BIS_fnc_relPos; vehicle player setPos _spwnposNew};
			};
		};
	};
'];

[] spawn {
	while {true} do {
		waitUntil {sleep 10; (player distance [5465.98,14997,0] > 280) || ((SRV_adminEvent select 2) != 7)};
		player allowdammage true; left_event = 1;
		if (left_event isEqualTo 1) exitWith {hint 'LEFT EVENT AREA LEFT EVENT AREA LEFT EVENT AREA'; remove_parkour = (findDisplay 46) displayRemoveEventHandler ['KeyDown', parkour_actions]; remove_jumpKEY = (findDisplay 46) displayRemoveEventHandler ['KeyUp', jump_KEY]; [[false, player], "TON_fnc_eventParticipants", 2] spawn life_fnc_MP; life_inEvent = false;};
	};
};