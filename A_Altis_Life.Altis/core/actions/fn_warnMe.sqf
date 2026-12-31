//fn_warnMeDaddy tell me how much of a bad boy ive been
//handles the client receiving the warning
//Fitz
params ["_type","_admin", "_player", "_severity","_violation"];

if (_type isEqualTo 1) then {
titleText ["<img size='3' image='icons\warningico.paa' /><t color='#ff0000' size='5'>WARNING!</t><img size='3' image='icons\warningico.paa' /><br/> <t size='1.5'>You have been admin jailed for continued violations by an online admin!<br/> Check your phone messages to see what you have been warned for, if you do not adjust your attitude it may result in a ban!</t>", "PLAIN DOWN", -1, true, true];
[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>Admin Warning<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You have been warned for a server violation, by %1.  Message them if you have questions, else if this conduct continues you may be banned.",_admin, _violation, 0,0,"Admin",0], "playermsg"] spawn life_fnc_handleMessage;

[["admin_jailed", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;
[[_admin, player, [true]], "TON_fnc_handlePrison", 2] spawn life_fnc_MP;


} else {
playSound "tspoke";
playSound "tspoke";
playSound "tspoke";
playSound "tspoke";

titleText ["<img size='3' image='icons\warningico.paa' /><t color='#ff0000' size='5'>WARNING!</t><img size='3' image='icons\warningico.paa' /><br/> <t size='1.5'>You have been warned by an online admin!<br/> Check your phone messages to see what you have been warned for, if you do not adjust your attitude it may result in a ban!</t>", "PLAIN DOWN", -1, true, true];
uiSleep 3;

[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>Admin Warning<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You have been warned for a server violation, by %1.  Message them if you have questions, else if this conduct continues you may be banned.",_admin, _violation, 0,0,"Admin",0], "playermsg"] spawn life_fnc_handleMessage;
};

