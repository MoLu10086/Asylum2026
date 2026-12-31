// File: fn_radiationZone.sqf
// Author: Henry
// Description: Controls ppEffects and radiation damage in radiation zones. Protection is re-checked every tick, so pulling a hazmat suit on (or swapping it out) takes effect immediately instead of being locked in when the trigger fired.

if (!canSuspend) exitWith {_this spawn life_fnc_radiationZone;};

params [
	"_thisList",
	"_thisTrigger"
];

// Exit Checks
if (isNull _thisTrigger) exitWith {};
if !(player in _thisList || (vehicle player) in _thisList) exitWith {};

// The trigger can re-fire while we're still inside (respawn, vehicle swap), only ever run one instance per zone
if (isNil "life_radiationZonesActive") then {life_radiationZonesActive = []};
if (_thisTrigger in life_radiationZonesActive) exitWith {};
life_radiationZonesActive pushBack _thisTrigger;

// Init
private _zoneRadius = (triggerArea _thisTrigger) select 0;
private _tickTime = 0.5;
private _bloodDuration = 60; // Refreshed while exposed so it always fades on its own if anything goes wrong
private _bloodRefresh = 20;

// Hazmat suit config
private _hazmatUniforms = [
	"U_I_E_CBRN_Suit_01_EAF_F",
	"U_I_CBRN_Suit_01_AAF_F",
	"U_C_CBRN_Suit_01_Blue_F",
	"U_C_CBRN_Suit_01_White_F",
	"U_B_CBRN_Suit_01_Wdl_F",
	"U_B_CBRN_Suit_01_Tropic_F",
	"U_B_CBRN_Suit_01_MTP_F",
	"U_B_Wetsuit",
	"U_O_Wetsuit",
	"U_I_Wetsuit"
];

// Hazmat mask config
private _hazmatMasks = [
	"G_RegulatorMask_F",
	"G_AirPurifyingRespirator_01_F",
	"G_AirPurifyingRespirator_02_black_F",
	"G_AirPurifyingRespirator_02_olive_F",
	"G_AirPurifyingRespirator_02_sand_F",
	"G_Diving"
];

// Create ppEffects, magnitude is re-applied whenever the mask changes
private _PP_wetD = ppEffectCreate ["WetDistortion",300];
private _PP_colorC = ppEffectCreate ["ColorCorrections",1500];
private _PP_film = ppEffectCreate ["FilmGrain",2000];
{_x ppEffectEnable true} forEach [_PP_wetD, _PP_colorC, _PP_film];

// New vs old magnitudes with masks
private _fnc_applyMagnitude = {
	params ["_masked"];

	private _effectMagnitude = if (_masked) then {[0.033, 0.02, 0.075]} else {[0.15, 0.03, 0.29]};

	_PP_wetD ppEffectAdjust [1,(_effectMagnitude select 0),0.15,1,1,1,1,0.05,0.01,0.05,0.01,0.1,0.1,0.2,0.2];
	_PP_wetD ppEffectCommit 0;
	_PP_colorC ppEffectAdjust [1,1,0,[2,2,-2,(_effectMagnitude select 1)],[1,1,1,1],[0.33,0.33,0.33,0],[0,0,0,0,0,0,4]];
	_PP_colorC ppEffectCommit 10;
	_PP_film ppEffectAdjust [(_effectMagnitude select 2),1,1,0.5,0.5,true];
	_PP_film ppEffectCommit 5;
};

private _fnc_clearBlood = {
	[0.1] call BIS_fnc_bloodEffect;
	("BIS_fnc_bloodEffect" call BIS_fnc_rscLayer) cutText ["","PLAIN"];
};

// Strings so the first pass never matches and always counts as a state change
private _lastProtected = "";
private _lastMasked = "";
private _nextBlood = -1;
private _graceUntil = time + 3; // Only on entry, no free grace for swapping gear later

while {true} do {
	if (isNull _thisTrigger || {!alive player} || {(player distance2D _thisTrigger) > _zoneRadius}) exitWith {};

	private _isProtected = (uniform player) in _hazmatUniforms;
	private _isMasked = (goggles player) in _hazmatMasks;

	// Mask changed, re-tune the visuals
	if !(_isMasked isEqualTo _lastMasked) then {
		[_isMasked] call _fnc_applyMagnitude;
		_lastMasked = _isMasked;
	};

	// Suit changed, start or stop the poisoning
	if !(_isProtected isEqualTo _lastProtected) then {
		_lastProtected = _isProtected;

		if (_isProtected) then {
			titleText ["<img size='3' image='icons\warningico.paa' /><t color='#ff0000' size='5'>CAUTION!</t><img size='3' image='icons\warningico.paa' /><br/> <t size='1.5'>You are in a radiation zone!<br/> Your protective gear is shielding you from Radiation Poisoning.</t>", "PLAIN DOWN", -1, true, true];
			call _fnc_clearBlood;
			_nextBlood = -1;
		} else {
			titleText ["<img size='3' image='icons\warningico.paa' /><t color='#ff0000' size='5'>CAUTION!</t><img size='3' image='icons\warningico.paa' /><br/> <t size='1.5'>You are in a radiation zone!<br/> You will get Critical Radiation Poisoning from not wearing protective gear!</t>", "PLAIN DOWN", -1, true, true];
		};
	};

	if (!_isProtected && {time > _graceUntil}) then {
		if (time > _nextBlood) then {
			[_bloodDuration] call BIS_fnc_bloodEffect;
			_nextBlood = time + _bloodRefresh;
		};

		// Damage player faster closer to center
		if ((damage player) < 0.5) then {
			private _effectPercent = (1 - ((player distance2D _thisTrigger) / _zoneRadius)) max 0;
			private _radDamage = (0.5 * _effectPercent) / 6.66;
			player setDamage (((damage player) + _radDamage) min 0.5);
		};
	};

	uiSleep _tickTime;
};

// Destroy ppEffects
ppEffectDestroy [_PP_wetD, _PP_colorC, _PP_film];
call _fnc_clearBlood;
life_radiationZonesActive = life_radiationZonesActive - [_thisTrigger, objNull];
