// File: fn_isDominationActive.sqf
// Author: Mr. Slick
// Desc: Checks if domination is active

!isNil "SRV_dominationData" && {(SRV_dominationData isNotEqualTo []) && (ASY_Server isEqualTo 2)}
