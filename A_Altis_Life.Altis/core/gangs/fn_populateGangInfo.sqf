// File: fn_populateGangInfo

private _members = _this;

disableSerialization;

if (isNil "_members") exitWith {closeDialog 0;};
if (_members isEqualType "") exitWith {closeDialog 0;};
if (_members isEqualTo []) exitWith {closeDialog 0;};
if (isNull (findDisplay 9620)) exitWith {};

private _dialog = findDisplay 9620;
private _list = _dialog displayCtrl 9621;

// Disable buttons while fetching data
ctrlEnable [9622, false]; // Invite
ctrlEnable [9624, false]; // Kick
ctrlEnable [9625, false]; // Promote
ctrlEnable [9630, false]; // Demote
ctrlEnable [1337, false]; // Disband
ctrlEnable [9635, false]; // Gang wars
ctrlEnable [9637, false]; // Set tag
ctrlEnable [9636, false]; // Transfer ownership

lbClear _list;
{
	private _index = _list lbAdd format ["%1 [%2]", _x select 1, _x select 2];
	_list lbSetData [_index, str _x];
	_list lbSetTooltip [_index, _x select 0];
} forEach _members;

private _rank = life_gang_data select 2;

ctrlEnable [9635, true];

if (_rank isEqualTo 1) then {
	ctrlEnable [1337, true];
	ctrlEnable [9636, true];
};

if (_rank <= 2) then {
	ctrlEnable [9625, true];
	ctrlEnable [9630, true];
	ctrlEnable [9637, true];
};

if (_rank <= 3) then {
	ctrlEnable [9622, true];
	ctrlEnable [9624, true];
};
