// File: fn_setWallpaper.sqf

params[["_button", controlNull]];

// Find display
private _display = findDisplay 315000;

// Find wallpaper id
private _wallpaperID = if (!isNull _display) then {

  // Controls
  private _list = _display displayCtrl 315001;
  private _details = _display displayCtrl 315002;
  private _button = _display displayCtrl 315003;

  // Disable button
  if (!isNull _button) then {_button ctrlEnable false};

  _list lbValue (lbCurSel _list)
} else {(profileNamespace getVariable "AsylumClientSettings") select 0};

// Update wallpaper
life_wallpaper = _wallpaperID;
(profileNamespace getVariable "AsylumClientSettings") set [0, life_wallpaper];

// Find wallpaper
private _index = life_wallpapers findIf {(_x select 0) isEqualTo life_wallpaper};
private _wallpaperImage = (life_wallpapers select _index) select 1;

// Refresh phone
{(_x displayCtrl 90300) ctrlSetText format["images\wallpapers\%1", _wallpaperImage]} forEach [findDisplay 90000, findDisplay 315000];
