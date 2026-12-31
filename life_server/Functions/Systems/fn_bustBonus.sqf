//	File: fn_bustBonus.sqf
[["<t color='#20B2AA'><t size='1.5'><t align='center'>Bust Bonus<br/><br/></t></t></t>A player just busted on a loot crate. The server now has 5% increased sales on majority of sellable commodities and illegal drugs! This will last for 5 minutes or if a bust bonus is currently active the duration will be extended by another 5 minutes!", "servernotice"], "life_fnc_handleMessage", civilian] spawn life_fnc_MP;

if (SRV_bustBonusActive) exitWith {SRV_bustTimer = SRV_bustTimer + 300; SRV_bustBonusActive = true;};

SRV_bustBonusActive = true;
publicVariable "SRV_bustBonusActive";
SRV_bustTimer = serverTime + 300;

0 spawn {
	waitUntil {uiSleep 1; (!(SRV_bustBonusActive) || SRV_bustTimer < serverTime)};
	SRV_bustBonusActive = false;
	publicVariable "SRV_bustBonusActive";
	[["<t color='#20B2AA'><t size='1.5'><t align='center'>Bust Bonus Expired<br/><br/></t></t></t>The previously active bust bonus has expired.", "servernotice"], "life_fnc_handleMessage", civilian] spawn life_fnc_MP;
};
