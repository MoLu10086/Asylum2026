// File: fn_wacClient.sqf
// Author: WitZ
// Description: Log config.

private _detectionConfig = [
    // IDX 0: Log ID - Must be unique
    // IDX 1: Log text
    // IDX 2: Send to discord API (discord embed) (true/false)
    // IDX 3: Ban player using API (true/false)

    // Reserved 0-9
    [1, "has filepatching enabled. Game has been running for %1 seconds.", true, true],
    [2, "has killed SpyGlass. Variable value: %1. See logs (-HACKINFO-) for thread contents. Amount of threads running: %2.", true, true],
    [3, "did inventory modification: Expected item count: %1, Actual item count: %2, Item array: %3", true, false],

    // fn_initSpy.sqf
    [10, "Modified MPInterrupt: %1", true, true],
    [11, "Modified Display Method %1 (Memory Edit) Value: %2", true, true],
    [12, "Modified Functions Init %1", true, true],

    // Reserved 13-19

    // fn_menuCheck
    [20, "has a potentially bad menu open: %1. Controls: %2", true, true],
    [21, "was detected with a blacklisted variable in %1. Variable detected: %2 - value: %3.", true, false],
    [22, "was detected with dynamic text display (BIS_dynamicText). Detected string: %1 - full text: %2.", true, false],
    [23, "was detected with bad controls for a display with no ID. Detected strings: %1. See logs (-HACKINFO-) for all ctrlTexts.", true, true],
    [24, "was detected with a potentially bad control for a display with no ID. Detected string: %1. See logs (-HACKINFO-) for all ctrlTexts.", true, true],
    [25, "was detected with bad controls for Display 6 (RscDisplayOptionsAudio). Detected string: %1 - full text: %2. Expected control count: 30 - actual: %3.", true, true],
    [26, "was detected with bad controls for Display 12 (Map display). Detected string: %1 - full text: %2. Expected control count: 113 - actual: %3.", true, true],
    [27, "has too many controls for Display 24 (RscDisplayChat) - amount: %1. All ctrlTexts: %2", true, true],
    [28, "was detected with a potential TreeView cheat menu for Display 46 (Mission display). TreeView texts: %1.", true, true],
    [29, "was detected with modified display (RscDisplayInterrupt). Control: %1 - text: %2.", true, true],
    [30, "doesn't have the right control amount for Display 54 (RscDisplayInsertMarker) - amount: %1 (expected 9). All ctrlTexts: %2.", true, true],
    [31, "DisplayInsertMarker Hack", true, true],
    [32, "DisplayConfigureAction Hack", true, true],
    [33, "MenuBasedHack_RscDisplayConfigureControllers", true, true],
    [34, "has too many controls for Display 151 (RscDisplayGameOptions) - amount: %1. ctrlTexts: %2.", true, true],
    [35, "ControlSchemes Hack", true, true],
    [36, "has too many controls for Display 602 (RscDisplayInventory) - amount: %1. All ctrlTexts: %2.", true, true],
    [37, "Possible no-recoil hack: RecoilCoef: %1", true, true],
    [38, "Possible no-sway hack: Aim coefficient: %1", true, true],
    [39, "Possible speed hack: AnimSpeed: %1", true, true],
    [40, "has modified one or more of the variables: %1 - values: %2", true, true],
    [41, "moved %1m in %2 seconds (max: %3m). POS1: %4 to POS2: %5 (Vehicle Type: %6)", true, false],

    // Reserved 41-49

    // fn_initPlayerLocal.sqf
    [50, "has a potentially bad profileNamespace variable: %1 - value: %2.", true, false],
    [51, "changed admin level from %1 to %2 (Memory Edit)", true, true],
    [52, "has a bad scroll wheel action: %1 - code: %2.", true, true],
    [53, "is using noclip. Admin level: %1, hidden player object: %2, admin invis variable: %3.", true, true],
    [54, "is using godmode. Admin level: %1, isDamageAllowed playerObj: %2, HP: %3, life_adminMode: %4", true, true],
    [55, "has modified one or more of the variables: %1 - values: %2", true, true],
    [56, "has the admin menu opened without being an admin. Adminlevel %1", true, true],
    [57, "has not right amount of event handlers for %1. Amount: %2 - should be: %3. Check the account's legitimacy before banning", true, false],
    [58, "changed cop level from %1 to %2 (Memory Edit)", true, true],

    // fn_handleMessage.sqf
    [60, "attempted to send a rogue message with the message system.", true, false],

    // fn_weaponShopMenu.sqf
    [61, "attempted to open a shop menu from a null source. Shop: %1.", true, false],
    [62, "attempted to open a shop menu from a self added menu attached to themselves. Shop: %1.", true, true],

    // fn_netSetVar.sqf
    [63, "attempted to set an unsettable variable on themselves: '%1'. REOwner: %2 ClientOwner: %3", true, true],
    [64, "had an unsettable variable attempted to be set on them: '%1'. REOwner: %2 ClientOwner: %3", true, false],
    [65, "had an unsettable server variable attempted to be set on them: '%1'. REOwner: %2 ClientOwner: %3", true, false],

    // fn_adjustMoney.sqf
    //[66, "attempted to use the file adjustMoney (not remote executed)", true, true],
    [67, "attempted to use the file adjustMoney on themselves. REOwner: %1 ClientOwner: %2", true, true],

    // fn_setupEVH.sqf
    [68, "created explosion - %1. Explosion position: %2, player position: %3, distance between player and explosion: %4m.", true, false],
    [69, "created explosion - %1. Explosion position: %2, player position: %3, distance between player and explosion: %4m.", true, true],

    // fn_ticketPay.sqf
    [70, "tried to pay a ticket with a negative value (life_ticket_val): %1", true, true],

    // fn_initStats.sqf
    // Report-only until the rate check has been observed clean in production.
    [71, "has modified civ playtime variable. Previous tick: %1 minutes, Current playtime: %2 minutes.", true, false],

    // fn_checkIntegrity.sqf
    [72, "File: %1 - money tampering attempted! Cash: %2 - Expected cash: %3 | Bank: %4 - Expected bank: %5.", true, true],
    [73, "File: %1 - bloodmoney tampering attempted! Bloodmoney: %2 - Expected Bloodmoney: %3.", true, true],
    [74, "File: %1 - cache money tampering attempted, should be 0: Cash Cache: %2 - Bank Cache: %3.", true, true],

    // fn_receiveMoney.sqf
    [75, "tried to give $%1 to themselves at position %2.", true, true],
    [76, "was attempted to be given $%1 by %2 (%3), %4 meters away. Given at %5, at position %6.", true, false],
    [77, "was attempted to be given $%1 from someone who did not pass their player object at position %2.", true, false],
    [78, "was attempted to be given $%1 from %2 (%3), over the allowed limit, at position %4.", true, false],

    // fn_requestReceived.sqf
    [79, "Variable(s) was set before init - life_adminLevel: %1, life_copLevel: %2, life_donorLevel: %3", true, false],

    // fn_checkSender.sqf
    [80, "Tried calling a function: %1 (not remote executed) isRemoteExecuted %2, remoteExecutedOwner: %3.", true, true],

    // Reserved 72-99

    // Server

    // fn_checkOwner.sqf
    [100, "tried to pass another player's object of %1 (%2). File: %3 | remoteExecutedOwner: %4 | owner: %5.", true, true],
    [101, "is using an admin function without being an admin. File: %1.", true, true],

    // Reserved 102-109

    // fn_handleWireTransfer.sqf
    [110, "tried to wiretransfer $%1 to themselves at position %2.", true, true],
    [111, "tried to wiretransfer $%1 to %2 (%3) while minimum send fund is $100 at position %4.", true, true],
    [112, "tried to wiretransfer $%1 to %2 (%3) without having enough funds at position %4.", true, true],
    [113, "tried to wiretransfer $%1 to %2 (%3), over the allowed limit, at position %4.", true, true],
    [114, "tried to wiretransfer $%1 to %2 (%3) without an ATM nearby at position %4.", true, false],
    [115, "tried to wiretransfer $%1 to %2 (%3), pretending to have %4 in bank account while only having %5 at position %6.", true, false],
    [116, "tried to wiretransfer $%1 to %2 (%3), value is higher than available account value (%4) at position %5", true, true],
    [117, "tried to wiretransfer in quick succession, possible script execution! tried to wiretransfer $%1 to %2 (%3)", true, false],
    [118, "tried to wiretransfer with the admin flag while not being an admin. tried to wiretransfer $%1 to %2 (%3)", true, true],

    // fn_rewardInfamy.sqf
    [120, "tried to reward %1 infamy to themselves", true, false],
    [121, "tried to reward %1 infamy to %2 (%3). The server restart limit of %4 was exceeded", true, false],

    // fn_copValidationCheck.sqf
    [130, "Detected playing as a cop whilst not being whitelisted | file:%1", true, true],

    // fn_validateRemoteExecutedAdmin.sqf
    [140, "tried to pass a admin function onto player %1 (%2) whilst not being a admin himself. File: %3 | remoteExecutedOwner: %4", true, true],

    // fn_wantedAdd.sqf
    [150, "tried to add a wantedlevel (%6) to player's object of %1 (%2) over a distance of %3 | remoteExecutedOwner: %4 | owner: %5.", true, false],
    [151, "tried to jail %1 (%2) over a distance of %3", true, false],

    // distance checks
    [151, "tried to jail %1 (%2) over a distance of %3", true, false],
    [152, "was restrained by %1 (%2) over a distance of %3", true, false],
    [153, "tried to ignition bomb a %1 (%2) over a distance of %3", true, false],

    [300, "Game Info - Branch: %1, Version: %2, isModded: %3, Platform: %4 (%5), Resolution: %6, fovTop: %7, fovLeft: %8", false, false],
    [301, "tried using TacticalView (exploit) POS: %1", true, false],
    [302, "WARNING | File: %1 | Message: %2", true, false],
    [303, "profileNamespace data type mismatch: variable: %1, index: %2, content: %3", true, false]
];

_detectionConfig;