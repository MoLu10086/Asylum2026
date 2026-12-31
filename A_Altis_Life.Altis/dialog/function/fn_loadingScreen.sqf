// File: fn_loadingScreen.sqf
// Author: Mr. Slick
// Description: Spawned on client init
params [
	["_welcomeUI", false, [false]]
];

disableSerialization;
"loadingScreen" cutRsc ["life_loadingScreen", "PLAIN", -1, true];
private _asy_display = uiNamespace getVariable "life_loadingScreen";

if (isNull _asy_display) exitWith {};

_asy_display displaySetEventHandler ["keyDown", "_this call life_fnc_displayHandler"];

private _loadingScreenText = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_loadingScreenText ctrlSetPosition [0.178279 * safezoneW + safezoneX, 0.368 * safezoneH + safezoneY, 0.657876 * safezoneW, 0.055 * safezoneH];
_loadingScreenText ctrlSetBackgroundColor [-1, -1, -1, -1];
_loadingScreenText ctrlCommit 0;

if (!_welcomeUI) then {
	private _loadingScreenIcon = _asy_display ctrlCreate ["Life_RscPictureKeepAspect", -1];
	_loadingScreenIcon ctrlSetPosition [0.386562 * safezoneW + safezoneX, 0.434 * safezoneH + safezoneY, 0.216563 * safezoneW, 0.286 * safezoneH];
	_loadingScreenIcon ctrlSetBackgroundColor [-1, -1, -1, -1];
	_loadingScreenIcon ctrlSetText "A3\Missions_F_Exp\data\Img\lobby\ui_campaign_lobby_background_tablet_radial_left_ca.paa";
	_loadingScreenIcon ctrlCommit 0;

	private _angle = 0;

	if (ASY_Server isEqualTo 2) then {playSound "fortressStart";};

	while {life_loadingScreenStatus isNotEqualTo "Asylum Client Loaded"} do {
		if (_angle > 359) then {_angle = 0};
		_loadingScreenIcon ctrlSetAngle [_angle, 0.5, 0.5];
		_angle = _angle + 1;
		_loadingScreenText ctrlSetStructuredText parseText (format ["<t size='1.5' align='center'>%1</t>", life_loadingScreenStatus]);
		_loadingScreenText ctrlCommit 0.00055;
		uiSleep 0.00055;
	};

	waitUntil {(life_loadingScreenStatus isEqualTo "Asylum Client Loaded")};

	_loadingScreenText ctrlSetStructuredText parseText (format ["<t size='1.5' align='center'>%1</t>", life_loadingScreenStatus]);
	_loadingScreenIcon ctrlSetAngle [0, 0, 0];
	_loadingScreenIcon ctrlSetText (format ["mpmissions\__cur_mp.%1\icons\checkmark.paa", toLower ASY_worldName]);
};