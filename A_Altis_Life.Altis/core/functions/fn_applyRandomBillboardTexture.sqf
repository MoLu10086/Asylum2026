// File: fn_applyRandomBillboardTexture.sqf
// Author: Patato
// Randomly selects an image to apply on a billboard
params ["_obj_main","_selectionNumber"];

private _Imagepath = selectRandom ["images\billboarddomination.jpg","images\billboardgangfort.jpg","images\billboardapd.jpg","images\billboardmedic.jpg","images\billboardplus.jpg","images\billboardWiki.jpg"];
_obj_main setObjectTexture [_selectionNumber,_Imagepath];