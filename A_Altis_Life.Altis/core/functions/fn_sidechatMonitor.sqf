#include "..\..\macro.h"
// Author: Jesse
// Description: Tries to prevent players from using VON in side.

while {true} do {
	waitUntil {uiSleep 0.1; (!isNull (findDisplay 55))};
	_selectedChannel = currentChannel;

	if (ctrlText ((findDisplay 55) displayCtrl 101) == "\A3\ui_f\data\igui\rscingameui\rscdisplayvoicechat\microphone_ca.paa") then {
		if (currentChannel isEqualTo 1 || currentChannel isEqualTo 0 || currentChannel isEqualTo 7) then {
			life_sideChatKickCount = life_sideChatKickCount + 1;
			[] spawn{uiSleep 60; life_sideChatKickCount = life_sideChatKickCount - 1;};

			systemChat "Do not use voice in side chat. Your side chat will be re-enabled shortly.";

			[] spawn{
				private _timer = time + 5;
				while {_timer > time} do {
					setCurrentChannel 3;
					uiSleep 0.1;
				};
			};

			//if (life_sideChatKickCount >= 3 && life_sidechat) then {
			// life_sidechat = false;
			// [[player,life_sidechat,playerSide],"TON_fnc_managesc",false,false] spawn life_fnc_MP;
			// systemChat "Your side chat was removed for using VON.";
			//};
		};
	};
	waitUntil{isNull (findDisplay 55) || !(currentChannel isEqualTo _selectedChannel)};
};
