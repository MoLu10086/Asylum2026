// File: fn_achievementSel.sqf

params ["_control", "_selectedIndex"];
disableSerialization;

// Find display
private _display = findDisplay 3100;
if (isNull _display) exitWith {};

// Controls
private _list = _display displayCtrl 3101;
private _infoText = _display displayCtrl 3102;
private _titleText = _display displayCtrl 3103;
private _titleButton = _display displayCtrl 3104;

// Find id (not same as _selectedIndex)
private _id = _list lbValue _selectedIndex;

// Check if removing title
if (_id isEqualTo -1) exitWith {

  // Update text and button
  _titleText ctrlSetText "Achievement has no title";
  _titleButton ctrlEnable (!isNil {player getVariable "ga_prefix"});
  _infoText ctrlSetStructuredText parseText "<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>Remove your current title</t>";
};

// Find achievement
private _achievement = life_achievementInfo param [life_achievementInfo findIf {_id isEqualTo (_x select 0)}, []];

// Init
_achievement params ["_id", "_sides", "_name", "_condition", "_desc", "_rewards", "_title", "_isHidden"];

// Update text
private _text = if (_title isEqualTo "") then {"<t size='0.90' color='#%2' align='center'>Achievement has no title</t>"} else {format ["<t size='0.90' color='#%2' align='center'>%1</t>", format [_title, profileName], [_title] call life_fnc_getTitleColor]};
_titleText ctrlSetStructuredText parseText _text;

// Toggle button
_titleButton ctrlEnable (!(_title isEqualTo "") && (_id in life_achievements) && !((player getVariable ["ga_prefix", ""]) isEqualTo _title));

// Init rewards text
private _rewardText = "";
{_rewardText = _rewardText + format["- %1<br/>", _x]} forEach _rewards;
private _rewardText = if (_rewardText isEqualTo "") then [{"None"}, {_rewardText}];

// Update info text
private _text = parseText format ["<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>%1</t><br/><t size='0.50  '>&#160;</t><br/><t align='center' size='0.65'>Rewards</t><br/><t align='center' size='0.65'>%2</t>", _desc, _rewardText];
_infoText ctrlSetStructuredText _text;
