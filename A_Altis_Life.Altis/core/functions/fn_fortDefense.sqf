// File: fn_fortDefense.sqf
// Author: Henry/Fitz
// Description: Controls Electric fence on fort/boat in 6 hrs leading up to the fight

// Trigger cannot suspect on its own
if !(canSuspend) exitWith {_this spawn life_fnc_fortDefense;};

// Exit check
if !(playerSide isEqualTo civilian) exitWith {};
private _location = [0,0,0];
// Define fence perimiter
if (SRV_fortBoatLocked select 0) then {_location = [12478.3,15186.7,0]} else {_location = [10493.9,10377.6,0]};

while {((vehicle player) distance _location < 150) && (alive player)} do {

			// Notification
			titleText ["You are about to be electrocuted by the electric fence! Leave now!", "PLAIN DOWN"];

			uiSleep 3;

			// Loop taser effect while player is inside fence area
			while {((player distance _location < 150) && (alive player))} do {

				// Simulate taser effect
				if (!(player getVariable ["ga_downed", false]) && !(player getVariable ["ga_restrained", false])) then {
					PlaySound "electricity_loop";

					// Disable users inputs
					player setUnconscious true;
					[] spawn{ uiSleep 2; if (userInputDisabled) then {disableUserInput false; uiSleep 0.1; disableUserInput true;};};

					// Create blurred effects
					private _hndlBlur = ppEffectCreate ["DynamicBlur", 250];
					_hndlBlur ppEffectEnable true;
					_hndlBlur ppEffectAdjust [1];
					_hndlBlur ppEffectCommit 0;

					private _hndlBlack = ppEffectCreate ["colorCorrections", 1000];
					_hndlBlack ppEffectEnable true;
					_hndlBlack ppEffectAdjust [1.0, 1.0, 0.0, [0, 0, 0, 0.9], [1.0, 1.0, 1.0, 1.0],[1.0, 1.0, 1.0, 0.0]];
					_hndlBlack ppEffectCommit 0;
					private _effects = true;
					private _eff1 = 5;
					private _eff2 = 0.9;

					uiSleep 5;

					// Wait until no longer downed
					waitUntil {!(player getVariable ["ga_downed", false])};

					// The below kills pre-downed user input, which would resume on its own if only re-enabled once. ~Gnash
					disableUserInput false;
					disableUserInput true;
					disableUserInput false;

					// Fade effect out
					while {_effects} do {
						_eff1 = _eff1 - 0.025;
						_eff2 = _eff2 - 0.0045;

						_hndlBlur ppEffectAdjust [_eff1];
						_hndlBlur ppEffectCommit 0;

						_hndlBlack ppEffectAdjust [1.0, 1.0, 0.0, [0, 0, 0, _eff2], [1.0, 1.0, 1.0, 1.0],[1.0, 1.0, 1.0, 0.0]];
						_hndlBlack ppEffectCommit 0;

						uiSleep 0.01;

						_effects = !(_eff2 <= 0);
					};

					// Destroy ppeffects
					ppEffectDestroy _hndlBlur;
					ppEffectDestroy _hndlBlack;

					// Reset player inputs
					player setUnconscious false;
					disableUserInput false;
					private _stance = if (stance player isEqualTo "STAND") then {"AidlPercMstpSnonWnonDnon_G01"} else {"AmovPpneMstpSnonWnonDnon"};
					player playMoveNow _stance;
				};
				uiSleep 5;
			};

	};


