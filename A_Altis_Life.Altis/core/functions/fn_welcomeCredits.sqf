//	File: fn_welcomeCredits.sqf
//	Author: GR8 & Paratus
//	Description: Displays welcome message on connection

if (isDedicated) exitWith {};

private _sizeTitle     = 0.7; // Font Size of the Title Messages
private _sizeSubText   = 0.55;  // Font Size of the SubTitle Messages
private _colorTitle    = "#CC1111"; // HTML Color Code of the Title Messages (must start with '#' )
private _colorSubText  = "#c0be94"; // HTML Color Code of the SubTitle Messages (must start with '#' )
private _alignTitle    = "right"; // Alignment of the Title Message (right or left)
private _alignSubText  = "right"; // Alignment of the SubTitle Message (right or left)
private _fontTitle     = "PuristaSemibold"; // Font Type Of Title Messages
private _fontSubText   = "PuristaLight"; // Font Type Of SubTitle Messages
private _delay         = 5; // Wait in seconds before the credits start after player IS ingame
private _fadeIn        = 3; // How long one role should stay on screen. Use value from 0 to 10 where 0 is almost instant transition to next role
private _wealthyList   = "";
private _donorList     = "";
private _titles = ["Welcome to Asylum Redux", "Most Wealthy", "Donators", "Roleplaying", "Teamspeak"];
private _shortTexts = ["The revival of the longest standing Arma 3 Life RPG community", "", "", "Asylum is an RP community. Follow RDM and VDM rules!", "Need support? Join our Teamspeak server! ts3.asylum-redux.com"];
private _posTexts = [[0.65,0.5,0.4], [0.65,0.35,0.25], [0.65,0.35,0.25], [0.65,0.5,0.25], [0.65,0.5,0.25]];

{
    _wealthyList = format ["%1%2. %3<br/>", _wealthyList, _forEachIndex + 1, _x select 0];
} forEach life_topWealth apply {_x select 0};

{
    _donorList = format ["%1%2<br/>", _donorList, _x select 0];
} forEach life_topDonor apply {_x select 0};

_shortTexts set [1, _wealthyList];
_shortTexts set [2, _donorList];
uiSleep _delay;

{
    private _title = _x;
    private _shortText = _shortTexts select _forEachIndex;
    private _posText = _posTexts select _forEachIndex;
    private _time = round (count toArray (_title + _shortText) / 6 / 2) + 3;
    private _message = format ["<t size='%1' color='%2' align='%3' font='%4'>%5<br /></t>", _sizeTitle, _colorTitle, _alignTitle, _fontTitle, _title];
    _message = _message + format ["<t size='%1' color='%2' align='%3' font='%4'>%5<br /></t>", _sizeSubText, _colorSubText, _alignSubText, _fontSubText, _shortText];

    [_message, [(_posText select 0) * safeZoneW + safeZoneX, _posText select 2], [(_posText select 1) * safezoneH + safezoneY, 1 * safezoneH + safezoneY], _time, _fadeIn] spawn BIS_fnc_dynamicText;
    uiSleep (_time + _fadeIn + 4);
} forEach _titles;
