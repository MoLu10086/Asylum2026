// File: fn_showRecipes.sqf
// Author: WitZ
// Description: Displays information for different recipes.
params [
	["_type", -1, [0]]
];

if (_type isEqualTo -1) exitWith {};

private _recipes = [
	"<t align='center'>
		<t color='#FF0000'>Scotch</t><br/>Water, yeast, and barley - Aging in-house barrel is essential.<br/>
		<t color='#FF0000'>Homebrew Moonshine</t><br/>Water, yeast, and corn - Made in a Mobile Distillery.<br/>
		<t color='#FF0000'>White Lightning</t><br/>Moonshine - Processed at the Spirit Distillery.
	</t>",

	"<t align='center'>
		<t color='#FF0000'>Rolex Watch</t><br/>2 rolled gold, 2 rolled silver, 2 cut diamonds.<br/>
		<t color='#FF0000'>AP Watch</t><br/>2 rolled gold, 2 rolled silver, 2 glass.<br/>
		<t color='#FF0000'>Engagement Ring</t><br/>2 rolled gold, 2 flawless diamonds.<br/>
		<t color='#FF0000'>Cuban Link</t><br/>2 rolled silver, 2 flawless diamonds, 2 cut diamonds
	</t>",

	"<t align='center'>
		<t color='#FF0000'>Picnic Table</t><br/>2 Pine Planks, 2 Olive Planks<br/>
		<t color='#FF0000'>Dinner Chair</t><br/>2 Olive Planks, 2 Hardwood Planks<br/>
		<t color='#FF0000'>Sofa</t><br/>2 Hardwood Planks, 2 Dried Wool
	</t>"
];

[(_recipes select _type), "basic"] spawn life_fnc_handleMessage;
