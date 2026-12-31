params [["_activeTabID", 13001]];

disableSerialization;

private _display = findDisplay 12900;
if (isNull _display) exitWith {};

private _tabIDs = [13001, 13003, 13004, 13005];
private _panelIDs = [13100, 13102, 13103, 13104];
private _inactiveColor = [0.15, 0.15, 0.15, 0.7];
private _activeColor = [0.5, 0, 0, 0.7];

private _playerList = _display displayCtrl 12901;

{
	private _tab = _display displayCtrl _x;
	private _panel = _display displayCtrl (_panelIDs select _forEachIndex);

	if (_x isEqualTo _activeTabID) then {
		_tab ctrlSetBackgroundColor _activeColor;
		_panel ctrlShow true;
		// Hide player list on Vehicles tab
		if (_x isEqualTo 13005) then {
			_playerList ctrlShow false;
		} else {
			_playerList ctrlShow true;
		};
	} else {
		_tab ctrlSetBackgroundColor _inactiveColor;
		_panel ctrlShow false;
	};
} forEach _tabIDs;
