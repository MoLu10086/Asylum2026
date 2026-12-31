/*
    Asylum -- what each virtual shop buys and sells.

    Read by core\config\fn_virt_shops.sqf, which returns [title, buy, sell]. Nothing reads these classes directly.

    The class name IS the shop id, matched case-insensitively, so ids must be unique ignoring case.

    PROPERTIES
        title   Shown at the top of the shop.
        buy[]   Item short names the shop SELLS TO the player.
        sell[]  Item short names the shop BUYS FROM the player.

    Names in buy[] and sell[] must be classes from CfgVirtualItems.hpp, or a blueprint from
    CfgBlueprints.hpp that sets buyPrice; an unmatched name draws a blank row.

    An item in BOTH lists is drawn once, by the buy loop in fn_virtualShopPopulate.

    Order here is display order before the player's chosen column sort.
*/

class CfgVirtualShops {
	class rebel {
		title  = "Rebel Market";
		buy[]  = {
			"water", "apple", "redgull", "adrenalineShot", "fuelF", "tbacon", "lockpick", "ziptie",
			"blindfold", "phonebomb", "remotekillswitch", "arsonistkit", "ied", "vammo", "spraycan",
			"boltCutter", "demoCharge", "thermite", "usb", "jewelCrowbar", "drill", "speedbomb",
			"ignitionbomb", "skinningknife", "nitro", "razorwire", "bagwallshort", "bagwalllong",
			"bagwallround", "pparachute", "quad", "ammo", "weapDrop", "fireextinguisher"
		};
		sell[] = {
			"water", "apple", "redgull", "adrenalineShot", "fuelF", "tbacon", "patientbag", "lockpick",
			"ziptie", "blindfold", "goldbar", "goldnugget", "jewelBag"
		};
	};

	class turf {
		title  = "Turf Market";
		buy[]  = {
			"water", "apple", "redgull", "adrenalineShot", "fuelF", "tbacon", "lockpick", "ziptie",
			"blindfold", "spraycan", "boltCutter", "drill", "razorwire", "bagwallshort", "bagwalllong",
			"bagwallround", "pparachute", "quad", "fireextinguisher"
		};
		sell[] = {
			"water", "apple", "redgull", "adrenalineShot", "fuelF", "tbacon", "lockpick", "ziptie",
			"blindfold", "goldbar", "goldnugget"
		};
	};

	class gas {
		title  = "Gas Station Market";
		buy[]  = {
			"water", "apple", "redgull", "tbacon", "firstAidKit", "donerkebab", "spraycan", "fuelF",
			"nitro", "tracker", "caralarm", "airalarm", "campfire", "pparachute", "quad",
			"fireextinguisher"
		};
		sell[] = {
			"water", "apple", "redgull", "tbacon", "fuelF", "nitro", "tracker", "caralarm", "airalarm",
			"campfire"
		};
	};

	class market {
		title  = "Altis Market";
		buy[]  = {
			"water", "apple", "peach", "beer", "redgull", "tbacon", "donerkebab", "yeast", "woodaxe",
			"firstAidKit", "skinningknife", "metaldetector", "campfire", "tent1", "tent2", "spraycan",
			"fuelF", "pickaxe", "protest", "excavator", "caralarm", "painkillers", "pparachute", "quad",
			"fireextinguisher"
		};
		sell[] = {
			"water", "rabbit", "apple", "peach", "chicken", "chickenp", "snake", "snakep", "rabbitp",
			"goat", "goatp", "sheep", "sheepp", "redgull", "tbacon", "yeast", "skinningknife", "timber",
			"timberl", "timberh", "campfire", "tent1", "tent2", "fuelF", "pickaxe", "protest",
			"excavator", "caralarm", "berry", "hydro", "phos"
		};
	};

	class redburger {
		title  = "Red Burger";
		buy[]  = {
			"redburger", "soda", "water", "coffee", "beer"
		};
		sell[] = {};
	};

	class hospital {
		title  = "Asylum Hospital";
		buy[]  = {
			"adrenalineShot", "defib", "bloodbag", "canna_papers", "marijuanam", "firstAidKit",
			"painkillers"
		};
		sell[] = {
			"marijuanam"
		};
	};

	class wongs {
		title  = "Wong's Food & Liquor";
		buy[]  = {};
		sell[] = {
			"turtlesoup", "turtle", "dog", "dogp", "moonshine", "moonshinep", "scotch_0", "scotch_1",
			"scotch_2", "scotch_3", "manfleshp", "uraniump", "oysterp", "oysterfry", "element115",
			"cigars", "salvage"
		};
	};

	class heroin {
		title  = "Drug Dealer";
		buy[]  = {
			"cocainep", "heroinp", "marijuana", "marijuanam", "meth", "crankp"
		};
		sell[] = {
			"cocainep", "heroinp", "marijuana", "marijuanam", "meth", "crankp", "humanscalp", "ppixied"
		};
	};

	class oil {
		title  = "Oil Trader";
		buy[]  = {
			"oilp", "pickaxe", "fuelF", "rubber"
		};
		sell[] = {
			"oilp", "pickaxe", "fuelF", "rubber"
		};
	};

	class fishmarket {
		title  = "Altis Fish Market";
		buy[]  = {
			"salema", "ornate", "mackerel", "mullet", "tuna", "catshark"
		};
		sell[] = {
			"salema", "ornate", "mackerel", "mullet", "tuna", "catshark"
		};
	};

	class glass {
		title  = "Glass Dealer";
		buy[]  = {
			"glass"
		};
		sell[] = {
			"glass"
		};
	};

	class diamond {
		title  = "Jewelry Store";
		buy[]  = {
			"diamondc", "diamondf", "ruby", "pearl", "doubloon", "silverpiece", "pickaxe"
		};
		sell[] = {
			"diamond", "diamondc", "diamondf", "ruby", "pearl", "doubloon", "silverpiece", "pickaxe",
			"treasure", "goldnugget"
		};
	};

	class salt {
		title  = "Salt Dealer";
		buy[]  = {
			"salt_r"
		};
		sell[] = {
			"salt_r"
		};
	};

	class cop {
		title  = "Cop Item Shop";
		buy[]  = {
			"donuts", "coffee", "water", "apple", "redgull", "fuelF", "vammo", "spikeStrip", "quad",
			"roadCone", "roadConelight", "roadBarrier", "roadBarrierSmall", "demoCharge", "jewelCrowbar",
			"cncBarrier", "cncBarrierL", "barGate", "tracker", "caralarm", "airalarm", "pparachute"
		};
		sell[] = {
			"donuts", "coffee", "water", "apple", "fuelF", "roadCone", "roadConelight", "roadBarrier",
			"roadBarrierSmall", "cncBarrier", "cncBarrierL", "barGate", "tracker", "caralarm",
			"airalarm", "iedD", "jewelBag"
		};
	};

	class commod {
		title  = "Commodities Trader";
		buy[]  = {
			"diamondc", "iron_r", "copper_r", "woodaxe", "pickaxe", "glass", "rubber", "oilp"
		};
		sell[] = {
			"diamond", "diamondc", "iron_r", "copper_r", "pickaxe", "glass", "rubber", "oilp", "timber",
			"timberl", "timberh", "plank", "plankl", "plankh", "goldnugget", "cotton", "tobaccoD", "cigs"
		};
	};

	class vig {
		title  = "Bounty Hunter Shop";
		buy[]  = {
			"water", "apple", "redgull", "fuelF", "tbacon", "ziptie"
		};
		sell[] = {
			"water", "apple", "redgull", "fuelF", "tbacon", "ziptie"
		};
	};

	class skiptracer {
		title  = "Skiptracer Shop";
		buy[]  = {
			"water", "apple", "redgull", "fuelF", "tbacon", "firstAidKit", "ziptie", "lockpick",
			"blindfold", "adrenalineShot", "boltCutter", "pparachute", "quad"
		};
		sell[] = {
			"water", "apple", "redgull", "fuelF", "tbacon", "ziptie"
		};
	};

	class blackmarket {
		title  = "Blackmarket";
		buy[]  = {
			"oilp"
		};
		sell[] = {
			"manflesh"
		};
	};

	class delivery {
		title  = "Delivery Market";
		buy[]  = {
			"water", "tbacon", "fuelF", "redgull", "painkillers"
		};
		sell[] = {
			"water", "tbacon", "fuelF", "redgull", "painkillers"
		};
	};

	class meditemshop {
		title  = "AFD Item Shop";
		buy[]  = {
			"donuts", "coffee", "water", "redgull", "adrenalineShot", "defib", "bloodbag", "firstAidKit",
			"nitro", "fuelF", "roadCone", "roadConelight", "roadBarrier", "roadBarrierSmall", "medDrop",
			"painkillers"
		};
		sell[] = {
			"roadCone", "roadConelight", "roadBarrier", "roadBarrierSmall"
		};
	};

	class hunting {
		title  = "Hunting Item Shop";
		buy[]  = {
			"skinningknife", "sickle", "woodaxe", "campfire", "tent1", "tent2", "tbacon", "water",
			"redgull", "beer", "firstAidKit"
		};
		sell[] = {};
	};

	class medicaldispensary {
		title  = "Medicinal Dispensary";
		buy[]  = {
			"marijuanam", "canna_bong", "canna_rig", "canna_prejoint", "canna_vape", "canna_papers"
		};
		sell[] = {};
	};

	class pizza {
		title  = "Gibbo Slavone's Pizza Joint";
		buy[]  = {
			"pizza_cheese", "pizza_pepperoni", "pizza_hawaiian", "pizza_supreme", "water", "soda",
			"beer", "canna_joint"
		};
		sell[] = {};
	};

	class medicairdrop {
		title  = "Asylum Hospital";
		buy[]  = {
			"adrenalineShot", "defib", "bloodbag", "firstAidKit", "painkillers"
		};
		sell[] = {};
	};

	class union {
		title  = "Unionized Dock Trader";
		buy[]  = {
			"diamondc", "iron_r", "copper_r", "woodaxe", "pickaxe", "glass", "rubber", "oilp", "quad",
			"distressBeacon", "pparachute"
		};
		sell[] = {
			"diamond", "diamondc", "iron_r", "copper_r", "pickaxe", "glass", "rubber", "oilp", "timber",
			"timberl", "timberh", "plank", "plankl", "plankh", "goldnugget", "cotton", "tobaccoD", "cigs"
		};
	};

	class africanwarlord {
		title  = "African Warlord";
		buy[]  = {};
		sell[] = {
			"jewelHope", "jewelRolex", "jewelAP", "jewelDiamonds", "jewelGoldBag", "jewelExoJewels",
			"jewelRing", "jewelBling", "jewelBag"
		};
		/* Disabled: "cftjewelRing", "cftjewelRolex", "cftjewelAP", "cftjewelBling", "deskChair", "bed", "cigars" */
	};

	// sell[] is filled at runtime by fn_virt_shops from every other shop's sell list: the pawn
	// shop fences anything that already has a buyer somewhere, at 75% (see fn_getDiscount).
	class pawn {
		title  = "Pawn Shop";
		buy[]  = {};
		sell[] = {};
	};

	// Buys nothing back -- blueprints have no sell price, so they cannot be cashed out.
	class blueprint {
		title  = "Blueprint Workshop";
		buy[]  = {"bp_huronF1"};
		sell[] = {};
	};
};
