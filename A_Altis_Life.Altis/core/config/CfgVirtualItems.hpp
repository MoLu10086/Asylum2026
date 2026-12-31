/*
    Asylum -- virtual item definitions.

    Read by core\config\fn_virtItemCfg.sqf, which caches a lookup table from it. Go through life_fnc_virtItemCfg.

    ADDING AN ITEM
        Add a class here, then add it to fn_virt_shops.sqf if it should be sold. The class name IS the
        item's short name (life_inv_<class>), so it must be a legal config identifier and unique ignoring case.

    ORDER MATTERS
        DECLARATION ORDER IS THE ORDER PLAYERS SEE IN THEIR INVENTORY. Adding to the end is always safe;
        reordering visibly reshuffles every inventory listing.

    PROPERTIES  (every one is optional except displayName, weight and icon)
        displayName      Shown on menus and in shops.
        description      One line on what the item is for, shown in shops and as the inventory tooltip. No double quotes.
        weight           Inventory weight per unit. 0 = weightless, and keeps the item out of the inventory monitor.
        icon             Path to the .paa, relative to the mission root.
        buyPrice         Shop buy price. Default -1 = cannot be bought. Keep ~30% above sellPrice or players print money.
        sellPrice        Shop sell price, and the floor a market price can fall to. Default -1 = falls back to buyPrice.
        maxPrice         Ceiling a market price can climb to. OMIT to mean "same as buyPrice"; present-but--1 is stored as -1, which differs.
        illegalValue     Seizure value if contraband. Default -1 = legal; anything else lets cops find and seize it.
        marketReduction  1 = this item's price responds to market saturation.  Default off.

    Disabled items are kept in place as a single commented line so their position in the inventory list survives.
*/

class CfgVirtualItems {

	class adrenalineShot {
		displayName = "Adrenaline Shot";
		description = "Brings a downed player back to their feet. Sold at hospitals, rebel outposts and turf shops.";
		weight      = 1;
		icon        = "icons\adrenalineShot.paa";
		buyPrice    = 1000;
		sellPrice   = 700;
		maxPrice    = 1425;
	};
	class airalarm {
		displayName = "Helicopter Alarm";
		description = "Anti-theft alarm installed in a helicopter or plane. Sounds off when someone tries to lockpick it.";
		weight      = 6;
		icon        = "icons\airalarm.paa";
		buyPrice    = 2000;
		sellPrice   = 1000;
		maxPrice    = 2137;
	};
	class medDrop {
		displayName = "Medical Supply Drop";
		description = "Calls in a medical supply drop. Use it from your inventory.";
		weight      = 20;
		icon        = "icons\airdrop.paa";
		buyPrice    = 1000;
		sellPrice   = 500;
		maxPrice    = 5100;
	};
	class apple {
		displayName = "Apple";
		description = "Light snack worth 10 food. Cheap and stocked almost everywhere.";
		weight      = 1;
		icon        = "icons\apple.paa";
		buyPrice    = 10;
		sellPrice   = 7;
	};
	class bagwalllong {
		displayName = "Long Bag Wall";
		description = "Deployable long sandbag wall. Cover for a roadblock or a firefight.";
		weight      = 6;
		icon        = "icons\bagwalllong.paa";
		buyPrice    = 1500;
		sellPrice   = 1000;
		maxPrice    = 1602;
	};
	class bagwallround {
		displayName = "Round Bag Wall";
		description = "Deployable round sandbag emplacement. Cover for a roadblock or a firefight.";
		weight      = 4;
		icon        = "icons\bagwallround.paa";
		buyPrice    = 1000;
		sellPrice   = 700;
		maxPrice    = 1068;
	};
	class bagwallshort {
		displayName = "Short Bag Wall";
		description = "Deployable short sandbag wall. Cover for a roadblock or a firefight.";
		weight      = 4;
		icon        = "icons\bagwallshort.paa";
		buyPrice    = 1000;
		sellPrice   = 700;
		maxPrice    = 1068;
	};
	class bank_money {
		displayName  = "Banded Bank Notes";
		description  = "Banded notes taken in a bank robbery. Contraband, and cops can seize it.";
		weight       = 0;
		icon         = "icons\bank_money.paa";
		illegalValue = 0.1;
	};
	class barGate {
		displayName = "Bar Gate";
		description = "Deployable bar gate for controlling a road. APD equipment.";
		weight      = 2;
		icon        = "icons\barGate.paa";
		buyPrice    = 150;
		sellPrice   = 50;
		maxPrice    = 180;
	};
	class barley {
		displayName  = "Barley";
		description  = "Grain for the still. Distils with water and yeast into New Make Scotch. Illegal to carry.";
		weight       = 1;
		icon         = "icons\barley.paa";
		illegalValue = 200;
	};
	class beer {
		displayName = "Pint of Beer";
		description = "A pint. Sold at the pizzeria, the burger joint and the hunting lodge.";
		weight      = 1;
		icon        = "icons\beer.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class berry {
		displayName = "Wild Berry";
		description = "Wild berry picked out in the bush. A small bite of food.";
		weight      = 1;
		icon        = "icons\berry.paa";
		buyPrice    = 14;
		sellPrice   = 10;
	};
	class blindfold {
		displayName = "Blindfold";
		description = "Goes over a restrained player's eyes so they cannot see where they are being taken.";
		weight      = 1;
		icon        = "icons\blindfold.paa";
		buyPrice    = 1000;
		sellPrice   = 500;
		maxPrice    = 1068;
	};
	class bloodbag {
		displayName = "Blood Bag";
		description = "Medical supply for treating a badly wounded player. Standard EMS kit.";
		weight      = 3;
		icon        = "icons\bloodbag.paa";
		buyPrice    = 150;
		sellPrice   = 75;
		maxPrice    = 159;
	};
	class boltCutter {
		displayName  = "Bolt Cutter";
		description  = "Cuts through fences and gates. Illegal to carry.";
		weight       = 4;
		icon         = "icons\boltCutter.paa";
		buyPrice     = 1000;
		sellPrice    = 500;
		maxPrice     = 1068;
		illegalValue = 500;
	};
	class campfire {
		displayName = "Campfire Kit";
		description = "Deployable campfire. Lets you cook raw meat out in the field.";
		weight      = 2;
		icon        = "icons\campfire.paa";
		buyPrice    = 500;
		sellPrice   = 250;
		maxPrice    = 534;
	};
	class caralarm {
		displayName = "Vehicle Alarm";
		description = "Anti-theft alarm installed in a car or truck. Sounds off when someone tries to lockpick it.";
		weight      = 6;
		icon        = "icons\caralarm.paa";
		buyPrice    = 500;
		sellPrice   = 250;
		maxPrice    = 534;
	};
	class catshark {
		displayName = "Cat Shark Meat";
		description = "Cat shark fillet worth 100 food, one of the best meals you can catch.";
		weight      = 6;
		icon        = "icons\catshark.paa";
		buyPrice    = 130;
		sellPrice   = 91;
		maxPrice    = 138;
	};
	class chicken {
		displayName = "Raw Chicken Meat";
		description = "Raw chicken. Cook it on a campfire before it is worth eating.";
		weight      = 4;
		icon        = "icons\chicken.paa";
		buyPrice    = 300;
		sellPrice   = 210;
		maxPrice    = 319;
	};
	class chickenp {
		displayName = "Cooked Chicken Meat";
		description = "Cooked chicken, worth 20 food.";
		weight      = 2;
		icon        = "icons\chickenp.paa";
		buyPrice    = 700;
		sellPrice   = 540;
		maxPrice    = 747;
	};
	class cncBarrier {
		displayName = "Concrete Barrier";
		description = "Deployable concrete barrier. APD roadblock equipment.";
		weight      = 3;
		icon        = "icons\cncBarrier.paa";
		buyPrice    = 150;
		sellPrice   = 50;
		maxPrice    = 180;
	};
	class cncBarrierL {
		displayName = "Concrete Barrier Long";
		description = "Long concrete barrier for sealing a road. APD roadblock equipment.";
		weight      = 3;
		icon        = "icons\cncBarrierL.paa";
		buyPrice    = 200;
		sellPrice   = 75;
		maxPrice    = 240;
	};
	class coffee {
		displayName = "Coffee";
		description = "Hot coffee. Sold at the station, the medical shop and the burger joint.";
		weight      = 1;
		icon        = "icons\coffee.paa";
		buyPrice    = 6;
		sellPrice   = 3;
	};
	class cocaine {
		displayName  = "Unprocessed Cocaine";
		description  = "Raw coca harvested in the field. Process it into Cocaine. Illegal.";
		weight       = 3;
		icon         = "icons\cocaine.paa";
		buyPrice     = 280;
		sellPrice    = 250;
		maxPrice     = 320;
		illegalValue = 200;
	};
	class cocainep {
		displayName     = "Cocaine";
		description     = "Processed cocaine, sold at the drug dealer. Illegal and heavily policed.";
		weight          = 3;
		icon            = "icons\cocainep.paa";
		buyPrice        = 1400;
		sellPrice       = 1085;
		maxPrice        = 1300;
		illegalValue    = 543;
		marketReduction = 1;
	};
	//class cokebrick { displayName = "Cocaine Brick"; weight = 2; icon = "icons\cokebrick.paa"; buyPrice = 1100; sellPrice = 1150; maxPrice = 1618; illegalValue = 585; marketReduction = 1; };
	class oysteru {
		displayName = "Fresh Oysters";
		description = "Fresh oysters pulled from the oyster field. Boil them into Cooked Oysters.";
		weight      = 3;
		icon        = "icons\oysteru.paa";
		buyPrice    = 300;
		sellPrice   = 225;
	};
	class oysterp {
		displayName = "Cooked Oysters";
		description = "Boiled oysters. Fry them for more, or sell them to Wongs.";
		weight      = 3;
		icon        = "icons\oysteru.paa";
		buyPrice    = 400;
		sellPrice   = 550;
		maxPrice    = 570;
	};
	class oysterfry {
		displayName = "Fried Oysters";
		description = "Fried oysters, the finished dish. Sold to Wongs.";
		weight      = 2;
		icon        = "icons\oysteru.paa";
		buyPrice    = 700;
		sellPrice   = 400;
		maxPrice    = 782;
	};
	class phonebomb {
		displayName  = "Remote Explosive";
		description  = "Remote detonated explosive. Very illegal, and a heavy charge if you are caught with it.";
		weight       = 10;
		icon         = "icons\phonebomb.paa";
		buyPrice     = 100000;
		sellPrice    = 50000;
		illegalValue = 25000;
	};
	class remotekillswitch {
		displayName  = "Remote Engine Kill Switch";
		description  = "Planted on a vehicle so you can kill its engine remotely. Illegal.";
		weight       = 10;
		icon         = "icons\phonebomb.paa";
		buyPrice     = 10000;
		sellPrice    = 5000;
		illegalValue = 2500;
	};
	class arsonistkit {
		displayName  = "Arson Kit";
		description  = "Sets a house alight. Very illegal.";
		weight       = 8;
		icon         = "icons\arsonistkit.paa";
		buyPrice     = 25000;
		sellPrice    = 10000;
		maxPrice     = -1;
		illegalValue = 5000;
	};
	class copperore {
		displayName = "Copper Ore";
		description = "Raw copper dug out of a mine. Process it into a Copper Ingot.";
		weight      = 3;
		icon        = "icons\copperore.paa";
	};
	class copper_r {
		displayName = "Copper Ingot";
		description = "Refined copper. A crafting material for weapons and vehicles.";
		weight      = 3;
		icon        = "icons\copper_r.paa";
		buyPrice    = 306;
		sellPrice   = 235;
		maxPrice    = 352;
	};
	class corn {
		displayName = "Corn";
		description = "Field corn. Mash it with water and yeast to start a batch of moonshine.";
		weight      = 1;
		icon        = "icons\corn.paa";
	};
	class crank {
		displayName  = "Crank Cocktail";
		description  = "Half-mixed crank cocktail. Cook it into finished Crank. Illegal.";
		weight       = 2;
		icon         = "icons\crank.paa";
		illegalValue = 430;
	};
	class crankp {
		displayName     = "Crank";
		description     = "Finished crank, sold at the drug dealer. Illegal.";
		weight          = 2;
		icon            = "icons\crankp.paa";
		buyPrice        = 1900;
		sellPrice       = 1250;
		maxPrice        = 2180;
		illegalValue    = 625;
		marketReduction = 1;
	};
	class debitcard {
		displayName = "Debit Card";
		description = "Lets you pay from your bank balance instead of cash. Always carried, and cannot be dropped.";
		weight      = 0;
		icon        = "icons\debitcard.paa";
		buyPrice    = 250;
		sellPrice   = 175;
		maxPrice    = 267;
	};
	class defib {
		displayName = "Defibrillator";
		description = "Revives a dead player who is still revivable. Standard EMS kit.";
		weight      = 20;
		icon        = "icons\defib.paa";
		buyPrice    = 900;
		sellPrice   = 450;
		maxPrice    = 961;
	};
	class demoCharge {
		displayName  = "Demo Charge";
		description  = "Breaching charge for blowing open a secure door. Illegal for civilians.";
		weight       = 2;
		icon         = "icons\demoCharge.paa";
		buyPrice     = 1500;
		sellPrice    = 1100;
		maxPrice     = 1602;
		illegalValue = 550;
	};
	class diamond {
		displayName     = "Diamond Uncut";
		description     = "Uncut diamond from the mine. Cut it at the processor to raise its value.";
		weight          = 4;
		icon            = "icons\diamond.paa";
		buyPrice        = 200;
		sellPrice       = 140;
		maxPrice        = 285;
		marketReduction = 1;
	};
	class diamondc {
		displayName     = "Diamond Cut";
		description     = "Cut diamond. A crafting material for helicopters and high-end vehicles.";
		weight          = 2;
		icon            = "icons\diamondc.paa";
		buyPrice        = 1475;
		sellPrice       = 1134;
		maxPrice        = 1696;
		marketReduction = 1;
	};
	class diamondf {
		displayName     = "Flawless Diamond";
		description     = "Flawless diamond, the rarest cut. Needed for the best aircraft and armoured vehicles.";
		weight          = 2;
		icon            = "icons\diamondf.paa";
		buyPrice        = 2000;
		sellPrice       = 1750;
		marketReduction = 1;
	};
	class dog {
		displayName     = "Raw Dog Meat";
		description     = "Raw dog meat. Wongs will buy it. Illegal.";
		weight          = 4;
		icon            = "icons\dog.paa";
		buyPrice        = 1200;
		sellPrice       = 840;
		maxPrice        = 1710;
		illegalValue    = 420;
		marketReduction = 1;
	};
	class dogp {
		displayName     = "Cooked Dog Meat";
		description     = "Cooked dog meat, worth 30 food. Illegal.";
		weight          = 2;
		icon            = "icons\dogp.paa";
		buyPrice        = 2100;
		sellPrice       = 1470;
		maxPrice        = 2992;
		illegalValue    = 735;
		marketReduction = 1;
	};
	class donerkebab {
		displayName = "Doner Kebab";
		description = "Street kebab worth 15 food.";
		weight      = 2;
		icon        = "icons\donerkebab.paa";
		buyPrice    = 81;
		sellPrice   = 57;
		maxPrice    = 85;
	};
	class donuts {
		displayName = "Donuts";
		description = "Worth 30 food. A station staple.";
		weight      = 1;
		icon        = "icons\donuts.paa";
		buyPrice    = 13;
		sellPrice   = 10;
	};
	class doubloon {
		displayName = "Gold doubloon";
		description = "Gold doubloon recovered from a wreck. Sold at the jeweller.";
		weight      = 2;
		icon        = "icons\doubloon.paa";
		buyPrice    = 175;
		sellPrice   = 122;
		maxPrice    = 186;
	};
	class drill {
		displayName  = "Diamond Tip Drill";
		description  = "Diamond tipped drill for cracking a safe. Illegal.";
		weight       = 2;
		icon         = "icons\drill.paa";
		buyPrice     = 1500;
		sellPrice    = 1000;
		maxPrice     = 1602;
		illegalValue = 530;
	};
	class ducttape {
		displayName = "Duct Tape";
		description = "Combines with a Metal Sheet to patch up a damaged vehicle. Use it from your inventory.";
		weight      = 1;
		icon        = "icons\ducttape.paa";
	};
	class methcocktail {
		displayName  = "Meth Cocktail";
		description  = "Ephedra, phosphorus and hydrogen sulfate mixed. Cook it into Crystal Meth. Illegal.";
		weight       = 2;
		icon         = "icons\ephedra.paa";
		sellPrice    = 375;
		illegalValue = 240;
	};
	class ephedra {
		displayName  = "Ephedra plant";
		description  = "Ephedra plant, the base of both meth and crank. Illegal.";
		weight       = 2;
		icon         = "icons\ephedrau.paa";
		illegalValue = 320;
	};
	class excavator {
		displayName = "Wreck Excavator";
		description = "Lets you search underwater wrecks for salvage.";
		weight      = 1;
		icon        = "icons\excavator.paa";
		buyPrice    = 300;
		sellPrice   = 200;
		maxPrice    = 319;
	};
	class fuelE {
		displayName = "Empty Fuel Can";
		description = "Empty jerry can. Fill it at a fuel station.";
		weight      = 2;
		icon        = "icons\fuelE.paa";
	};
	class fuelF {
		displayName = "Full Fuel Can";
		description = "Full jerry can. Refuels a vehicle anywhere. Stocked at almost every shop.";
		weight      = 4;
		icon        = "icons\fuelF.paa";
		buyPrice    = 750;
		sellPrice   = 100;
		maxPrice    = 760;
	};
	class firstAidKit {
		displayName = "First Aid Kit";
		description = "Patches you up in the field. Sold at hospitals, gas stations and the hunting lodge.";
		weight      = 1;
		icon        = "icons\firstaid.paa";
		buyPrice    = 50;
		sellPrice   = 25;
		maxPrice    = 75;
	};
	class giftAdmin {
		displayName = "Admin Gift";
		description = "An admin gift. Open it from your inventory to see what is inside.";
		weight      = 0;
		icon        = "icons\bluegift.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class giftHallo {
		displayName = "Halloween Gift";
		description = "A Halloween gift. Open it from your inventory to see what is inside.";
		weight      = 0;
		icon        = "icons\halloweengift.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class giftXmas {
		displayName = "Christmas Gift";
		description = "A Christmas gift. Open it from your inventory to see what is inside.";
		weight      = 0;
		icon        = "icons\xmasgift.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class glass {
		displayName = "Glass";
		description = "Made by processing sand. A crafting material for vehicles and aircraft.";
		weight      = 1;
		icon        = "icons\glass.paa";
		buyPrice    = 230;
		sellPrice   = 200;
		maxPrice    = 250;
	};
	class goat {
		displayName     = "Raw Goat Meat";
		description     = "Raw goat meat. Cook it on a campfire before it is worth eating.";
		weight          = 4;
		icon            = "icons\goat.paa";
		buyPrice        = 400;
		sellPrice       = 569;
		maxPrice        = 570;
		marketReduction = 1;
	};
	class goatp {
		displayName     = "Cooked Goat Meat";
		description     = "Cooked goat meat.";
		weight          = 2;
		icon            = "icons\goatp.paa";
		buyPrice        = 1300;
		sellPrice       = 2000;
		maxPrice        = 1852;
		marketReduction = 1;
	};
	class goldbar {
		displayName     = "Gold Bar";
		description     = "Bar of gold from a vault. Break it into nuggets, or sell it to rebels. Very illegal.";
		weight          = 64;
		icon            = "icons\goldbar.paa";
		buyPrice        = 75000;
		sellPrice       = 50000;
		illegalValue    = 12500;
		marketReduction = 1;
	};
	class goldnugget {
		displayName = "Gold Nugget";
		description = "Broken down from a gold bar. Sold at the jeweller and to commodity traders.";
		weight      = 2;
		icon        = "icons\goldnugget.paa";
		buyPrice    = 35000;
		sellPrice   = 30000;
		maxPrice    = 58375;
	};
	class heroinp {
		displayName     = "Heroin";
		description     = "Processed heroin, sold at the drug dealer. Illegal.";
		weight          = 3;
		icon            = "icons\heroinp.paa";
		buyPrice        = 1234;
		sellPrice       = 819;
		illegalValue    = 410;
		marketReduction = 1;
	};
	class heroinu {
		displayName     = "Opium";
		description     = "Raw opium from the poppy field. Process it into Heroin. Illegal.";
		weight          = 3;
		icon            = "icons\heroinu.paa";
		buyPrice        = 350;
		sellPrice       = 312;
		illegalValue    = 160;
		marketReduction = 1;
	};
	class hydro {
		displayName = "Hydrogen Sulfate";
		description = "Hydrogen sulfate. One of the three ingredients for meth and crank.";
		weight      = 2;
		icon        = "icons\hydro.paa";
		buyPrice    = 275;
		sellPrice   = 115;
	};
	class ironore {
		displayName = "Iron Ore";
		description = "Raw iron dug out of a mine. Process it into an Iron Ingot.";
		weight      = 3;
		icon        = "icons\ironore.paa";
	};
	class iron_r {
		displayName     = "Iron Ingot";
		description     = "Refined iron. The most widely used crafting material for vehicles.";
		weight          = 1;
		icon            = "icons\iron_r.paa";
		buyPrice        = 769;
		sellPrice       = 592;
		maxPrice        = 884;
		marketReduction = 1;
	};
	class jewelLaser {
		displayName     = "Plasma Cutter";
		description     = "Plasma cutter for opening display cases in the jewellery store. Illegal.";
		weight          = 5;
		icon            = "icons\jewellaser.paa";
		buyPrice        = 1000;
		sellPrice       = 500;
		maxPrice        = 1200;
		illegalValue    = 530;
		marketReduction = 1;
	};
	class jewelCrowbar {
		displayName     = "Crowbar";
		description     = "Prises open a jewellery display case. Illegal.";
		weight          = 5;
		icon            = "icons\jewelcrowbar.paa";
		buyPrice        = 375;
		sellPrice       = 100;
		maxPrice        = 500;
		illegalValue    = 110;
		marketReduction = 1;
	};
	class jewelHope {
		displayName     = "Hope Diamond";
		description     = "The Hope Diamond, the biggest single score in the jewellery store. Fenced at the warlord.";
		weight          = 10;
		icon            = "icons\jewelhope.paa";
		sellPrice       = 316000;
		illegalValue    = 50000;
		marketReduction = 1;
	};
	class jewelRolex {
		displayName     = "Rolex Watch";
		description     = "Stolen Rolex. Fenced at the warlord.";
		weight          = 3;
		icon            = "icons\jewelrolex.paa";
		sellPrice       = 10284;
		illegalValue    = 5142;
		marketReduction = 1;
	};
	class jewelAP {
		displayName     = "AP Watch";
		description     = "Stolen AP watch. Fenced at the warlord.";
		weight          = 3;
		icon            = "icons\jewelap.paa";
		sellPrice       = 4840;
		illegalValue    = 2420;
		marketReduction = 1;
	};
	class jewelDiamonds {
		displayName     = "Blood Diamond";
		description     = "Blood diamonds taken in a jewellery heist. Fenced at the warlord.";
		weight          = 8;
		icon            = "icons\jeweldiamonds.paa";
		sellPrice       = 6765;
		illegalValue    = 3383;
		marketReduction = 1;
	};
	class jewelGoldBag {
		displayName     = "Sack of Gold Nuggets";
		description     = "Sack of gold nuggets from a jewellery heist. Fenced at the warlord.";
		weight          = 8;
		icon            = "icons\jewelgoldbag.paa";
		sellPrice       = 9999;
		illegalValue    = 5000;
		marketReduction = 1;
	};
	class jewelExoJewels {
		displayName     = "Bag Of Exotic Jewels";
		description     = "Bag of exotic jewels from a jewellery heist. Fenced at the warlord.";
		weight          = 5;
		icon            = "icons\jewelexobag.paa";
		sellPrice       = 4000;
		illegalValue    = 2000;
		marketReduction = 1;
	};
	class jewelRing {
		displayName     = "Engagement Ring";
		description     = "Stolen engagement ring. Fenced at the warlord.";
		weight          = 2;
		icon            = "icons\jewelring.paa";
		sellPrice       = 6420;
		illegalValue    = 3210;
		marketReduction = 1;
	};
	class jewelBling {
		displayName     = "Diamond Cuban Link";
		description     = "Stolen diamond cuban link. Fenced at the warlord.";
		weight          = 8;
		icon            = "icons\jewelcuban.paa";
		sellPrice       = 7690;
		illegalValue    = 3845;
		marketReduction = 1;
	};
	class jewelBag {
		displayName     = "Bag Of Jewelry";
		description     = "A full bag of stolen jewellery, the best haul in the store. Fenced at the warlord.";
		weight          = 9;
		icon            = "icons\jewelbag.paa";
		sellPrice       = 17500;
		illegalValue    = 8750;
		marketReduction = 1;
	};
	//class kebab { displayName = "Kebab"; weight = 2; icon = "icons\kebab.paa"; buyPrice = 75; sellPrice = 25; maxPrice = 100; };
	class money {
		displayName = "Dollars";
		description = "Your cash on hand.";
		weight      = 0;
		icon        = "icons\money.paa";
	};
	//class bloodmoney { displayName = "Blood Money"; weight = 0; icon = "icons\bloodmoney.paa"; };
	//class fungi { displayName = "Dark Fungi"; weight = 3; icon = "icons\darkmushroom.paa"; buyPrice = 500; sellPrice = 350; maxPrice = 750; illegalValue = 160; };
	//class lsd_0 { displayName = "LSD Pill"; weight = 2; icon = "icons\lsdpill.paa"; buyPrice = 1700; sellPrice = 550; maxPrice = 2000; illegalValue = 185; };
	//class lsd_1 { displayName = "Purified LSD Sheet"; weight = 2; icon = "icons\lsdpurify.paa"; buyPrice = 2500; sellPrice = 900; maxPrice = 2000; illegalValue = 485; };
	class lockpick {
		displayName  = "Lockpick";
		description  = "Pops the lock on a vehicle. Sets off the alarm if one is installed. Illegal.";
		weight       = 1;
		icon         = "icons\lockpick.paa";
		buyPrice     = 25;
		sellPrice    = 10;
		illegalValue = 10;
	};
	class lootcrate1 {
		displayName = "Legacy Clothing Skins";
		description = "Legacy crate of clothing skins. Open it from your inventory.";
		weight      = 0;
		icon        = "icons\lootcrate1.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class lootcrate2 {
		displayName = "Legacy Vehicle Horns";
		description = "Legacy crate of vehicle horns. Open it from your inventory.";
		weight      = 0;
		icon        = "icons\lootcrate6.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class lootcrate3 {
		displayName = "Legacy Vehicle Skins";
		description = "Legacy crate of vehicle skins. Open it from your inventory.";
		weight      = 0;
		icon        = "icons\lootcrate3.paa";
		buyPrice    = 1;
		sellPrice   = 1;
	};
	class mackerel {
		displayName = "Mackerel Meat";
		description = "Mackerel fillet, worth 30 food.";
		weight      = 4;
		icon        = "icons\mackerel.paa";
		buyPrice    = 70;
		sellPrice   = 70;
		maxPrice    = 73;
	};
	class cannabis {
		displayName     = "Cannabis";
		description     = "Harvested cannabis. Process it into Marijuana, or roll it into cigars. Illegal.";
		weight          = 2;
		icon            = "icons\marijuana.paa";
		illegalValue    = 220;
		marketReduction = 1;
	};
	class marijuana {
		displayName     = "Marijuana";
		description     = "Processed marijuana, sold at the drug dealer. Illegal.";
		weight          = 2;
		icon            = "icons\marijuana.paa";
		buyPrice        = 974;
		sellPrice       = 735;
		illegalValue    = 368;
		marketReduction = 1;
	};
	class marijuanam {
		displayName     = "Medicinal Cannabis";
		description     = "Medicinal grade cannabis. Only sellable at the dispensary while the governor allows it.";
		weight          = 2;
		icon            = "icons\cannabismedical.paa";
		buyPrice        = 909;
		sellPrice       = 546;
		illegalValue    = 273;
		marketReduction = 1;
	};
	class canna_bong {
		displayName = "Glass Bong";
		description = "Glass bong from the dispensary.";
		weight      = 1;
		icon        = "icons\canna_bong.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class canna_rig {
		displayName = "Glass Rig";
		description = "Glass dab rig from the dispensary.";
		weight      = 1;
		icon        = "icons\canna_rig.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class canna_prejoint {
		displayName = "Pre-Roll Joint";
		description = "Pre-rolled joint from the dispensary.";
		weight      = 1;
		icon        = "icons\canna_preroll.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class canna_vape {
		displayName = "Dab Vape";
		description = "Dab vape from the dispensary.";
		weight      = 1;
		icon        = "icons\canna_vape.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class canna_papers {
		displayName = "RAW Papers";
		description = "Rolling papers. Turns cannabis into joints and dried tobacco into cigarettes.";
		weight      = 1;
		icon        = "icons\canna_rawpapers.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	class canna_joint {
		displayName = "Rolled Joint";
		description = "Rolled joint, made from papers and cannabis.";
		weight      = 1;
		icon        = "icons\canna_joint.paa";
		buyPrice    = 10;
		sellPrice   = 7;
		maxPrice    = 12;
	};
	//class cryptoConsole { displayName = "Gaming Asylum Console"; weight = 5; icon = "icons\cryptoConsole.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; };
	//class cryptoCPU { displayName = "Ryzen 5950X"; weight = 3; icon = "icons\cryptoCPU.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoGPU { displayName = "RTX 3090 Ti"; weight = 3; icon = "icons\cryptoGPU.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoPSU { displayName = "3000W PSU"; weight = 3; icon = "icons\cryptoPSU.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoStorage { displayName = "10TB M.2 SSD"; weight = 3; icon = "icons\cryptoStorage.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoMotherboard { displayName = "ASUS Dark Hero Mobo"; weight = 3; icon = "icons\cryptoMotherboard.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoRam { displayName = "64GB DDR4 Ram"; weight = 3; icon = "icons\cryptoRam.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoCooler { displayName = "NZXT Water Cooler"; weight = 3; icon = "icons\cryptoCooler.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	//class cryptoCase { displayName = "Console Frame"; weight = 5; icon = "icons\cryptoCase.paa"; buyPrice = 10; sellPrice = 7; maxPrice = 12; illegalValue = 8100; };
	class manflesh {
		displayName  = "Human Organs";
		description  = "Harvested human organs. Sold on the black market. Very illegal.";
		weight       = 15;
		icon         = "icons\manflesh.paa";
		buyPrice     = 3500;
		sellPrice    = 3300;
		illegalValue = 3250;
	};
	class manfleshp {
		displayName  = "Cooked Human Organs";
		description  = "Cooked human organs, worth 100 food. Wongs will buy them. Very illegal.";
		weight       = 13;
		icon         = "icons\manfleshp.paa";
		buyPrice     = 8000;
		sellPrice    = 8000;
		maxPrice     = 8550;
		illegalValue = 5375;
	};
	class humanscalp {
		displayName  = "Human Scalp";
		description  = "Scalp taken from a player you killed. Sold at the drug dealer, and cannot be dropped.";
		weight       = 13;
		icon         = "icons\skull.paa";
		buyPrice     = 6000;
		sellPrice    = 6000;
		illegalValue = 5375;
	};
	class meth {
		displayName     = "Crystal Meth";
		description     = "Finished crystal meth, sold at the drug dealer. Very illegal.";
		weight          = 2;
		icon            = "icons\meth.paa";
		buyPrice        = 3500;
		sellPrice       = 2500;
		maxPrice        = 4500;
		illegalValue    = 1250;
		marketReduction = 1;
	};
	class metaldetector {
		displayName = "Metal Detector";
		description = "Lets you scan for buried metal around the mines.";
		weight      = 1;
		icon        = "icons\metaldetector.paa";
		buyPrice    = 100;
		sellPrice   = 50;
	};
	//class bluemeth { displayName = "Heisenberg Meth"; weight = 2; icon = "icons\bluemeth.paa"; buyPrice = 3200; sellPrice = 2700; maxPrice = 3880; illegalValue = 965; marketReduction = 1; };
	class mullet {
		displayName = "Mullet Meat";
		description = "Mullet fillet, worth 80 food.";
		weight      = 4;
		icon        = "icons\mullet.paa";
		buyPrice    = 110;
		sellPrice   = 100;
		maxPrice    = 117;
	};
	class nitro {
		displayName = "Nitrous Injector";
		description = "One-shot nitrous boost for a vehicle. Use it from your inventory.";
		weight      = 5;
		icon        = "icons\nitro.paa";
		buyPrice    = 1500;
		sellPrice   = 1000;
		maxPrice    = 1602;
	};
	class oilb {
		displayName = "Oil Barrel";
		description = "Barrel of crude pumped from a rig. Process it into Processed Oil.";
		weight      = 1;
		icon        = "icons\oilp.paa";
	};
	class oilp {
		displayName     = "Processed Oil";
		description     = "Refined oil. Used in nearly every vehicle crafting recipe.";
		weight          = 2;
		icon            = "icons\oilp.paa";
		buyPrice        = 738;
		sellPrice       = 568;
		maxPrice        = 848;
		marketReduction = 1;
	};
	class oilu {
		displayName = "Unprocessed Oil";
		description = "Crude oil straight from the ground. Process it into Processed Oil.";
		weight      = 4;
		icon        = "icons\oilu.paa";
	};
	class ornate {
		displayName = "Ornate Meat";
		description = "Ornate fillet, worth 25 food.";
		weight      = 1;
		icon        = "icons\ornate.paa";
		buyPrice    = 42;
		sellPrice   = 55;
		maxPrice    = 43;
	};
	class painkillers {
		displayName = "Pain Killers";
		description = "Takes the edge off an injury. Sold at hospitals and medical shops.";
		weight      = 1;
		icon        = "icons\painkillers.paa";
		buyPrice    = 15;
		sellPrice   = 11;
	};
	class patientbag {
		displayName  = "Mental Patient Remains";
		description  = "Remains recovered from the mental asylum. Rebels pay well for them. Very illegal.";
		weight       = 15;
		icon         = "icons\skull.paa";
		buyPrice     = 80000;
		sellPrice    = 80000;
		illegalValue = 20000;
	};
	//class pcpu { displayName = "PCP Powder"; weight = 2; icon = "icons\pcpu.paa"; illegalValue = 190; };
	//class pcp { displayName = "PCP Pill"; weight = 2; icon = "icons\pcp.paa"; buyPrice = 1750; sellPrice = 1000; maxPrice = 2000; illegalValue = 325; };
	//class pcpp { displayName = "Purified PCP Sheet"; weight = 2; icon = "icons\pcpp.paa"; buyPrice = 2500; sellPrice = 1350; maxPrice = 2000; illegalValue = 485; };
	class peach {
		displayName = "Peach";
		description = "Small snack worth 10 food.";
		weight      = 1;
		icon        = "icons\peach.paa";
		buyPrice    = 10;
		sellPrice   = 7;
	};
	class pearl {
		displayName     = "Pearl";
		description     = "Pearl found while diving. Sold at the jeweller.";
		weight          = 1;
		icon            = "icons\pearl.paa";
		buyPrice        = 400;
		sellPrice       = 290;
		maxPrice        = 570;
		marketReduction = 1;
	};
	class phos {
		displayName     = "Phosphorus";
		description     = "Phosphorus. One of the three ingredients for meth and crank.";
		weight          = 2;
		icon            = "icons\phos.paa";
		buyPrice        = 170;
		sellPrice       = 115;
		marketReduction = 1;
	};
	class pickaxe {
		displayName = "Pickaxe";
		description = "Needed to mine ore and gems. Sold at commodity traders and at the mine.";
		weight      = 1;
		icon        = "icons\pickaxe.paa";
		buyPrice    = 50;
		sellPrice   = 35;
		maxPrice    = 52;
	};
	class plank {
		displayName     = "Pine Plank";
		description     = "Milled pine plank. Sold to commodity traders.";
		weight          = 3;
		icon            = "icons\plank.paa";
		buyPrice        = 368;
		sellPrice       = 283;
		maxPrice        = 424;
		marketReduction = 1;
	};
	class plankh {
		displayName     = "Hardwood Plank";
		description     = "Milled hardwood plank, the most valuable of the three. Sold to commodity traders.";
		weight          = 3;
		icon            = "icons\plankh.paa";
		buyPrice        = 685;
		sellPrice       = 527;
		maxPrice        = 788;
		marketReduction = 1;
	};
	class plankl {
		displayName     = "Olive Plank";
		description     = "Milled olive plank. Sold to commodity traders.";
		weight          = 3;
		icon            = "icons\plankl.paa";
		buyPrice        = 432;
		sellPrice       = 332;
		maxPrice        = 497;
		marketReduction = 1;
	};
	class protest {
		displayName = "Protest Sign";
		description = "Deployable protest sign. Use it from your inventory.";
		weight      = 5;
		icon        = "icons\protest.paa";
		buyPrice    = 100;
		sellPrice   = 50;
		maxPrice    = 200;
	};
	class plateMetal {
		displayName = "Metal Sheet";
		description = "Sheet metal. Combines with duct tape to patch up a damaged vehicle.";
		weight      = 8;
		icon        = "icons\plateMetal.paa";
	};
	class rabbit {
		displayName = "Raw Rabbit Meat";
		description = "Raw rabbit. Cook it on a campfire before it is worth eating.";
		weight      = 2;
		icon        = "icons\rabbit.paa";
		buyPrice    = 180;
		sellPrice   = 126;
		maxPrice    = 192;
	};
	class rabbitp {
		displayName = "Cooked Rabbit Meat";
		description = "Cooked rabbit, worth 20 food.";
		weight      = 1;
		icon        = "icons\rabbitp.paa";
		buyPrice    = 200;
		sellPrice   = 140;
		maxPrice    = 213;
	};
	class razorwire {
		displayName = "Razorwire";
		description = "Deployable razorwire for denying a route.";
		weight      = 3;
		icon        = "icons\razorwire.paa";
		buyPrice    = 2000;
		sellPrice   = 1000;
		maxPrice    = 2137;
	};
	class redburger {
		displayName = "Red Burger";
		description = "The house burger.";
		weight      = 1;
		icon        = "icons\redburger.paa";
		buyPrice    = 5;
		sellPrice   = 5;
	};
	class redgull {
		displayName = "RedGull";
		description = "Energy drink. Restores your stamina so you can keep sprinting.";
		weight      = 1;
		icon        = "icons\redgull.paa";
		buyPrice    = 150;
		sellPrice   = 75;
		maxPrice    = 160;
	};
	class roadBarrier {
		displayName = "Road Barrier";
		description = "Deployable road barrier. APD and EMS roadblock equipment.";
		weight      = 1;
		icon        = "icons\roadBarrier.paa";
		buyPrice    = 150;
		sellPrice   = 75;
		maxPrice    = 200;
	};
	class roadBarrierSmall {
		displayName = "Road Barrier Small";
		description = "Small deployable road barrier. APD and EMS roadblock equipment.";
		weight      = 1;
		icon        = "icons\roadBarrier.paa";
		buyPrice    = 100;
		sellPrice   = 50;
		maxPrice    = 200;
	};
	class roadCone {
		displayName = "Road Cone";
		description = "Deployable traffic cone.";
		weight      = 1;
		icon        = "icons\roadCone.paa";
		buyPrice    = 100;
		sellPrice   = 50;
		maxPrice    = 200;
	};
	class roadConelight {
		displayName = "Road Cone Light";
		description = "Deployable lit traffic cone for night work.";
		weight      = 1;
		icon        = "icons\roadCone.paa";
		buyPrice    = 150;
		sellPrice   = 75;
		maxPrice    = 200;
	};
	class rock {
		displayName = "Rock";
		description = "Rough stone. Crush it into sand.";
		weight      = 3;
		icon        = "icons\rock.paa";
	};
	class rubber {
		displayName     = "Rubber";
		description     = "Rubber. The crafting material for tyres on most vehicles.";
		weight          = 2;
		icon            = "icons\rubber.paa";
		buyPrice        = 1050;
		sellPrice       = 1250;
		maxPrice        = 1500;
		marketReduction = 1;
	};
	class ruby {
		displayName = "Ruby";
		description = "Ruby from the mine. Sold at the jeweller.";
		weight      = 2;
		icon        = "icons\ruby.paa";
		buyPrice    = 450;
		sellPrice   = 290;
		maxPrice    = 480;
	};
	class rye {
		displayName = "Rye";
		description = "Rye grain.";
		weight      = 1;
		icon        = "icons\rye.paa";
	};
	class salema {
		displayName = "Salema Meat";
		description = "Salema fillet, worth 30 food.";
		weight      = 1;
		icon        = "icons\salema.paa";
		buyPrice    = 40;
		sellPrice   = 28;
		maxPrice    = 42;
	};
	class salt {
		displayName = "Salt";
		description = "Raw salt off the flats. Process it into Refined Salt.";
		weight      = 3;
		icon        = "icons\salt.paa";
	};
	class salt_r {
		displayName     = "Refined Salt";
		description     = "Refined salt. Sold at the salt works and used in weapon crafting.";
		weight          = 1;
		icon            = "icons\salt_r.paa";
		buyPrice        = 578;
		sellPrice       = 445;
		maxPrice        = 665;
		marketReduction = 1;
	};
	class saltwater {
		displayName = "Salt Water";
		description = "Sea water. Distils with yeast and barley into New Make Scotch.";
		weight      = 1;
		icon        = "icons\saltwater.paa";
	};
	class sand {
		displayName = "Sand";
		description = "Made by crushing rock. Process it into Glass.";
		weight      = 3;
		icon        = "icons\sand.paa";
	};
	class scotch_0 {
		displayName  = "New Make Scotch";
		description  = "Fresh spirit off the still. Age it into Scotch. Illegal.";
		weight       = 3;
		icon         = "icons\scotch_0.paa";
		buyPrice     = 50;
		sellPrice    = 35;
		maxPrice     = 52;
		illegalValue = 215;
	};
	class scotch_1 {
		displayName  = "Scotch";
		description  = "Aged scotch. Sold to Wongs. Illegal.";
		weight       = 3;
		icon         = "icons\scotch_1.paa";
		buyPrice     = 250;
		sellPrice    = 375;
		maxPrice     = 355;
		illegalValue = 215;
	};
	class scotch_2 {
		displayName     = "15 Year Scotch";
		description     = "Fifteen year scotch. Add aging chemicals to push it to twenty five. Illegal.";
		weight          = 3;
		icon            = "icons\scotch_2.paa";
		buyPrice        = 900;
		sellPrice       = 700;
		maxPrice        = 1282;
		illegalValue    = 350;
		marketReduction = 1;
	};
	class scotch_3 {
		displayName     = "25 Year Scotch";
		description     = "Twenty five year scotch, the top of the line. Sold to Wongs. Illegal.";
		weight          = 3;
		icon            = "icons\scotch_3.paa";
		buyPrice        = 1429;
		sellPrice       = 1350;
		maxPrice        = 2035;
		illegalValue    = 675;
		marketReduction = 1;
	};
	class shank {
		displayName = "Prison Shank";
		description = "Improvised prison blade. Use it to break yourself out of a cell.";
		weight      = 3;
		icon        = "icons\shank.paa";
	};
	class sheep {
		displayName     = "Raw Sheep Meat";
		description     = "Raw sheep meat. Cook it on a campfire before it is worth eating.";
		weight          = 4;
		icon            = "icons\sheep.paa";
		buyPrice        = 300;
		sellPrice       = 210;
		maxPrice        = 427;
		marketReduction = 1;
	};
	class sheepp {
		displayName     = "Cooked Sheep Meat";
		description     = "Cooked sheep meat.";
		weight          = 2;
		icon            = "icons\sheepp.paa";
		buyPrice        = 1200;
		sellPrice       = 840;
		maxPrice        = 1710;
		marketReduction = 1;
	};
	class sickle {
		displayName  = "Sickle";
		description  = "Speeds up gathering crops out in the field. Illegal.";
		weight       = 3;
		icon         = "icons\sickle.paa";
		buyPrice     = 5000;
		sellPrice    = 2500;
		illegalValue = 2150;
	};
	class silverpiece {
		displayName = "Silver Piece";
		description = "Silver piece recovered from a wreck. Sold at the jeweller.";
		weight      = 2;
		icon        = "icons\silverpiece.paa";
		buyPrice    = 150;
		sellPrice   = 105;
		maxPrice    = 159;
	};
	class skinningknife {
		displayName = "Skinning Knife";
		description = "Needed to skin an animal you have killed.";
		weight      = 1;
		icon        = "icons\skinningknife.paa";
		buyPrice    = 150;
		sellPrice   = 70;
		maxPrice    = 200;
	};
	class snake {
		displayName = "Raw Snake Meat";
		description = "Raw snake meat. Cook it on a campfire before it is worth eating.";
		weight      = 2;
		icon        = "icons\snake.paa";
		buyPrice    = 185;
		sellPrice   = 129;
		maxPrice    = 196;
	};
	class snakep {
		displayName = "Cooked Snake Meat";
		description = "Cooked snake meat.";
		weight      = 1;
		icon        = "icons\snakep.paa";
		buyPrice    = 200;
		sellPrice   = 140;
		maxPrice    = 213;
	};
	class soda {
		displayName = "Asylum Soda";
		description = "Cold soda. Sold at the pizzeria and the burger joint.";
		weight      = 1;
		icon        = "icons\soda.paa";
		buyPrice    = 7;
		sellPrice   = 5;
	};
	class speedbomb {
		displayName  = "Speed Bomb";
		description  = "Bomb that arms once the vehicle passes a set speed. Extremely illegal.";
		weight       = 10;
		icon         = "icons\speedbomb.paa";
		buyPrice     = 125000;
		sellPrice    = 35000;
		maxPrice     = 75000;
		illegalValue = 17500;
	};
	class ignitionbomb {
		displayName  = "Ignition Explosive";
		description  = "Bomb wired to a vehicle ignition. Extremely illegal.";
		weight       = 10;
		icon         = "icons\ignitionbomb.paa";
		buyPrice     = 75000;
		sellPrice    = 50000;
		maxPrice     = 300000;
		illegalValue = 25000;
	};
	class spikeStrip {
		displayName = "Spike Strip";
		description = "Deployable spike strip for stopping a runner. APD equipment.";
		weight      = 12;
		icon        = "icons\spikeStrip.paa";
		buyPrice    = 1000;
		sellPrice   = 750;
		maxPrice    = 1335;
	};
	class spraycan {
		displayName = "Spray Can";
		description = "Spray paint for tagging a wall or a vehicle.";
		weight      = 1;
		icon        = "icons\spraycan.paa";
		buyPrice    = 500;
		sellPrice   = 200;
	};
	class tbacon {
		displayName = "Tactical Bacon";
		description = "Tactical bacon, worth 40 food. Stocked nearly everywhere.";
		weight      = 1;
		icon        = "icons\tbacon.paa";
		buyPrice    = 8;
		sellPrice   = 5;
	};
	class tent1 {
		displayName = "Tent (A-shape)";
		description = "Deployable A-frame tent for stashing gear out in the field.";
		weight      = 15;
		icon        = "icons\tent1.paa";
		buyPrice    = 1000;
		sellPrice   = 500;
		maxPrice    = 1068;
	};
	class tent2 {
		displayName = "Tent (Dome-shape)";
		description = "Deployable dome tent, with more room than the A-frame.";
		weight      = 15;
		icon        = "icons\tent2.paa";
		buyPrice    = 1500;
		sellPrice   = 750;
		maxPrice    = 1602;
	};
	class timber {
		displayName     = "Pine Timber";
		description     = "Felled pine. Mill it into a Pine Plank.";
		weight          = 4;
		icon            = "icons\timber.paa";
		buyPrice        = 80;
		sellPrice       = 50;
		maxPrice        = 114;
		marketReduction = 1;
	};
	class timberh {
		displayName     = "Hardwood Timber";
		description     = "Felled hardwood. Mill it into a Hardwood Plank, the most valuable of the three.";
		weight          = 4;
		icon            = "icons\timberh.paa";
		buyPrice        = 200;
		sellPrice       = 120;
		maxPrice        = 285;
		marketReduction = 1;
	};
	class timberl {
		displayName     = "Olive Timber";
		description     = "Felled olive wood. Mill it into an Olive Plank.";
		weight          = 4;
		icon            = "icons\timberl.paa";
		buyPrice        = 120;
		sellPrice       = 75;
		maxPrice        = 171;
		marketReduction = 1;
	};
	class tracker {
		displayName = "Tracking Device";
		description = "Attaches to a vehicle so you can follow it on your map.";
		weight      = 3;
		icon        = "icons\tracker.paa";
		buyPrice    = 1250;
		sellPrice   = 500;
		maxPrice    = 1300;
	};
	class treasure {
		displayName = "Treasure";
		description = "Buried treasure dug up with a map. Sold at the jeweller.";
		weight      = 20;
		icon        = "icons\treasure.paa";
		buyPrice    = 35000;
		sellPrice   = 30000;
		maxPrice    = 40000;
	};
	class treasuremap {
		displayName = "Treasure Map";
		description = "Rare find from mining and oyster diving. Leads you to buried treasure.";
		weight      = 20;
		icon        = "icons\treasuremap.paa";
	};
	class tuna {
		displayName = "Tuna Meat";
		description = "Tuna fillet worth 100 food, one of the best meals you can catch.";
		weight      = 8;
		icon        = "icons\tuna.paa";
		buyPrice    = 250;
		sellPrice   = 175;
		maxPrice    = 267;
	};
	class turtle {
		displayName     = "Turtle Meat";
		description     = "Turtle meat, worth 100 food. Wongs will buy it. Illegal to harvest.";
		weight          = 5;
		icon            = "icons\turtle.paa";
		buyPrice        = 1700;
		sellPrice       = 1500;
		maxPrice        = 2422;
		illegalValue    = 750;
		marketReduction = 1;
	};
	class thermite {
		displayName     = "Thermite";
		description     = "Burns through a reinforced door, and is what breaches the mental asylum. Illegal.";
		weight          = 5;
		icon            = "icons\thermite.paa";
		buyPrice        = 1700;
		sellPrice       = 1000;
		maxPrice        = 1430;
		illegalValue    = 540;
		marketReduction = 1;
	};
	class usb {
		displayName  = "Trojan Virus USB";
		description  = "Trojan USB for disabling laptops and security systems. Illegal.";
		weight       = 2;
		icon         = "icons\usbstick.paa";
		buyPrice     = 1250;
		sellPrice    = 1000;
		illegalValue = 540;
	};
	class uraniumu {
		displayName  = "Uranium Ore";
		description  = "Raw uranium ore. Enrich it into weapons grade. Illegal.";
		weight       = 3;
		icon         = "icons\uraniumu.paa";
		illegalValue = 450;
	};
	class uraniump {
		displayName     = "Uranium (Weapon Grade)";
		description     = "Weapons grade uranium. Sold to Wongs and used in heavy weapon crafting. Very illegal.";
		weight          = 2;
		icon            = "icons\uraniump.paa";
		buyPrice        = 3200;
		sellPrice       = 1600;
		maxPrice        = 4000;
		illegalValue    = 800;
		marketReduction = 1;
	};
	class element115 {
		displayName     = "Element 115";
		description     = "Exotic element out of the asylum. The single most valuable thing Wongs will buy.";
		weight          = 2;
		icon            = "icons\element115.paa";
		buyPrice        = 100000;
		sellPrice       = 36700;
		maxPrice        = -1;
		illegalValue    = 11350;
		marketReduction = 1;
	};
	class turtlesoup {
		displayName  = "Turtle Soup";
		description  = "Turtle soup, worth 100 food. Sold to Wongs. Illegal.";
		weight       = 2;
		icon         = "icons\turtlesoup.paa";
		buyPrice     = 360;
		sellPrice    = 300;
		maxPrice     = 420;
		illegalValue = 225;
	};
	class vammo {
		displayName = "Vehicle Ammo";
		description = "Ammunition for a vehicle mounted weapon.";
		weight      = 5;
		icon        = "icons\vammo.paa";
		buyPrice    = 3500;
		sellPrice   = 2450;
		maxPrice    = 3739;
	};
	class water {
		displayName = "Water Bottle";
		description = "Water bottle. Quenches thirst, and distils into both scotch and moonshine.";
		weight      = 1;
		icon        = "icons\water.paa";
		buyPrice    = 7;
		sellPrice   = 5;
	};
	class woodaxe {
		displayName = "Wood Axe";
		description = "Needed to chop down trees for timber.";
		weight      = 2;
		icon        = "icons\woodaxe.paa";
		buyPrice    = 75;
		sellPrice   = 35;
		maxPrice    = 100;
	};
	class yeast {
		displayName = "Yeast";
		description = "Brewing yeast. Needed for both scotch and moonshine.";
		weight      = 1;
		icon        = "icons\yeast.paa";
		buyPrice    = 20;
		sellPrice   = 11;
	};
	class ziptie {
		displayName = "Ziptie";
		description = "Restrains a player so they cannot run. Standard for cops, rebels and bounty hunters.";
		weight      = 1;
		icon        = "icons\ziptie.paa";
		buyPrice    = 20;
		sellPrice   = 15;
		maxPrice    = 24;
	};
	class moonshinehash {
		displayName  = "Moonshine Hash";
		description  = "Corn mashed with water and yeast. Distil it into Homebrew Moonshine. Illegal.";
		weight       = 3;
		icon         = "icons\agingbarrel.paa";
		buyPrice     = 380;
		sellPrice    = 125;
		maxPrice     = 45;
		illegalValue = 110;
	};
	class moonshine {
		displayName  = "Homebrew Moonshine";
		description  = "Homebrew moonshine. Purify it into White Lightning, or sell it to Wongs. Illegal.";
		weight       = 3;
		icon         = "icons\moonshine.paa";
		buyPrice     = 1300;
		sellPrice    = 700;
		illegalValue = 350;
	};
	class moonshinep {
		displayName  = "White Lightning";
		description  = "White lightning, the purified run. Sold to Wongs. Illegal.";
		weight       = 3;
		icon         = "icons\moonshine.paa";
		buyPrice     = 1500;
		sellPrice    = 1000;
		illegalValue = 500;
	};
	class pixied {
		displayName  = "Impure Pixie Dust";
		description  = "Impure pixie dust. Purify it at the factory. Illegal.";
		weight       = 2;
		icon         = "icons\uppdust.paa";
		buyPrice     = 1000;
		sellPrice    = 790;
		illegalValue = 540;
	};
	class ppixied {
		displayName  = "Pixie Dust";
		description  = "Purified pixie dust, sold at the drug dealer. Illegal.";
		weight       = 2;
		icon         = "icons\pdust.paa";
		buyPrice     = 1500;
		sellPrice    = 1500;
		illegalValue = 750;
	};
	//class riron { displayName = "Rolled Iron"; weight = 3; icon = "icons\iron_rolled.paa"; buyPrice = 1100; sellPrice = 1075; maxPrice = 900; };
	//class rcopper { displayName = "Rolled Copper"; weight = 9; icon = "icons\copper_rolled.paa"; buyPrice = 900; sellPrice = 340; maxPrice = 650; };
	//class rgold { displayName = "Rolled Gold"; weight = 6; icon = "icons\gold_rolled.paa"; buyPrice = 900; sellPrice = 520; maxPrice = 950; illegalValue = 270; };
	//class rsilver { displayName = "Rolled Silver"; weight = 6; icon = "icons\silver_rolled.paa"; buyPrice = 1050; sellPrice = 450; maxPrice = 850; illegalValue = 270; };
	//class queenBee { displayName = "Queen Bee"; weight = 5; icon = "icons\queenBee.paa"; buyPrice = 250; sellPrice = 1; maxPrice = 1; };
	//class workerBee { displayName = "Worker Bee"; weight = 2; icon = "icons\workerBee.paa"; buyPrice = 1; sellPrice = 1; };
	//class honeyComb { displayName = "Honey Comb"; weight = 2; icon = "icons\honeyComb.paa"; buyPrice = 250; sellPrice = 450; };
	//class mead { displayName = "Sweet Mead"; weight = 4; icon = "icons\sweetMead.paa"; buyPrice = 400; sellPrice = 770; illegalValue = 270; };
	//class agedMead { displayName = "Aged Mead"; weight = 4; icon = "icons\sweetMead.paa"; buyPrice = 750; sellPrice = 1260; maxPrice = 1200; illegalValue = 270; };
	//class table { displayName = "Picnic Table"; weight = 12; icon = "icons\table.paa"; buyPrice = 400; sellPrice = 645; maxPrice = 750; };
	//class chair { displayName = "Dinner Chair"; weight = 12; icon = "icons\dinChair.paa"; buyPrice = 600; sellPrice = 1320; maxPrice = 1200; };
	//class sofa { displayName = "Sofa"; weight = 10; icon = "icons\sofa.paa"; buyPrice = 400; sellPrice = 1790; maxPrice = 1500; };
	//class deskChair { displayName = "Villains Chair"; weight = 10; icon = "icons\dskChair.paa"; buyPrice = 400; sellPrice = 3065; maxPrice = 3000; illegalValue = 270; };
	//class bed { displayName = "Cruella's Bed"; weight = 10; icon = "icons\bed.paa"; buyPrice = 1350; sellPrice = 4620; maxPrice = 4000; illegalValue = 270; };
	//class shepard { displayName = "Dried Shepard Hide"; weight = 2; icon = "icons\dogWool.paa"; buyPrice = 900; sellPrice = 1370; maxPrice = 1500; };
	//class wool { displayName = "Dried Wool"; weight = 2; icon = "icons\wool.paa"; buyPrice = 250; sellPrice = 350; maxPrice = 400; };
	//class gwool { displayName = "Dried Goat Wool"; weight = 2; icon = "icons\goatWool.paa"; buyPrice = 600; sellPrice = 940; maxPrice = 900; };
	//class apdIntel { displayName = "Stolen APD Intelligence"; weight = 10; icon = "icons\cryptoStorage.paa"; buyPrice = 25000; sellPrice = 45000; maxPrice = 50000; illegalValue = 10750; };
	//class cftjewelRing { displayName = "Counterfeit Engagement Ring"; weight = 2; icon = "icons\jewelring.paa"; sellPrice = 7045; illegalValue = 1720; marketReduction = 1; };
	//class cftjewelBling { displayName = "Counterfeit Diamond Cuban Link"; weight = 8; icon = "icons\jewelcuban.paa"; sellPrice = 8295; illegalValue = 2045; marketReduction = 1; };
	//class cftjewelRolex { displayName = "Counterfeit Rolex Watch"; weight = 3; icon = "icons\jewelrolex.paa"; sellPrice = 10865; illegalValue = 2685; marketReduction = 1; };
	//class cftjewelAP { displayName = "Counterfeit AP Watch"; weight = 3; icon = "icons\jewelap.paa"; sellPrice = 4730; illegalValue = 1290; marketReduction = 1; };
	class tobacco {
		displayName = "Tobacco";
		description = "Fresh tobacco leaf. Dry it before it is worth anything.";
		weight      = 2;
		icon        = "icons\tob.paa";
		buyPrice    = 750;
		sellPrice   = 250;
		maxPrice    = 1200;
	};
	class tobaccoD {
		displayName = "Dried Tobacco";
		description = "Dried tobacco. Rolls into cigarettes with papers, or cigars with papers and cannabis.";
		weight      = 2;
		icon        = "icons\driedTob.paa";
		buyPrice    = 750;
		sellPrice   = 295;
		maxPrice    = 1200;
	};
	class cigs {
		displayName = "Cigarettes";
		description = "Cigarettes rolled from dried tobacco and papers. Sold to commodity traders.";
		weight      = 2;
		icon        = "icons\ciggarettes.paa";
		buyPrice    = 750;
		sellPrice   = 525;
		maxPrice    = 1250;
	};
	class cigars {
		displayName  = "Cigars";
		description  = "Premium cigars rolled with cannabis. Sold to Wongs and the warlord. Illegal.";
		weight       = 4;
		icon         = "icons\cigarbox.paa";
		buyPrice     = 750;
		sellPrice    = 950;
		maxPrice     = 2250;
		illegalValue = 350;
	};
	//class papers { displayName = "Rolling Papers"; weight = 2; icon = "icons\papers.paa"; buyPrice = 750; sellPrice = 1050; maxPrice = 1200; illegalValue = 115; };
	class pparachute {
		displayName = "Pocket Parachute";
		description = "Pocket parachute. Lets you jump from a helicopter without one on your back.";
		weight      = 10;
		icon        = "icons\pparachute.paa";
		buyPrice    = 2500;
		sellPrice   = 1750;
	};
	class pizza_cheese {
		displayName = "Cheese Pizza";
		description = "Cheese pizza, worth 40 food.";
		weight      = 4;
		icon        = "icons\pizza_cheese.paa";
		buyPrice    = 75;
		sellPrice   = 50;
		maxPrice    = 100;
	};
	class pizza_pepperoni {
		displayName = "Pepperoni Pizza";
		description = "Pepperoni pizza, worth 40 food.";
		weight      = 4;
		icon        = "icons\pizza_pepperoni.paa";
		buyPrice    = 75;
		sellPrice   = 50;
		maxPrice    = 100;
	};
	class pizza_hawaiian {
		displayName = "Hawaiian Pizza";
		description = "Hawaiian pizza, worth 40 food.";
		weight      = 4;
		icon        = "icons\pizza_hawaiian.paa";
		buyPrice    = 75;
		sellPrice   = 50;
		maxPrice    = 100;
	};
	class pizza_supreme {
		displayName = "Supreme Pizza";
		description = "Supreme pizza, worth 40 food.";
		weight      = 4;
		icon        = "icons\pizza_supreme.paa";
		buyPrice    = 75;
		sellPrice   = 50;
		maxPrice    = 100;
	};
	class ied {
		displayName  = "Jerry-rigged IED";
		description  = "Jerry-rigged roadside bomb. Extremely illegal.";
		weight       = 10;
		icon         = "icons\ignitionbomb.paa";
		buyPrice     = 75000;
		sellPrice    = 50000;
		maxPrice     = 300000;
		illegalValue = 25000;
	};
	class iedD {
		displayName  = "Disabled IED";
		description  = "An IED you successfully defused. The APD will pay you for it.";
		weight       = 10;
		icon         = "icons\ignitionbomb.paa";
		buyPrice     = 75000;
		sellPrice    = 30000;
		maxPrice     = 300000;
		illegalValue = 15000;
	};
	class bombFrag {
		displayName  = "Bomb Fragment";
		description  = "Fragment left over from a bomb. Break it down into Bomblets. Illegal.";
		weight       = 3;
		icon         = "icons\ignitionbomb.paa";
		buyPrice     = 600;
		sellPrice    = 125;
		maxPrice     = 900;
		illegalValue = 250;
	};
	class salvage {
		displayName  = "Bomblets";
		description  = "Bomblets salvaged from a bomb fragment. Sold to Wongs and used in explosive crafting. Illegal.";
		weight       = 2;
		icon         = "icons\ignitionbomb.paa";
		buyPrice     = 750;
		sellPrice    = 775;
		maxPrice     = 900;
		illegalValue = 450;
	};
	class cottonR {
		displayName = "Raw Cotton";
		description = "Raw cotton picked in the field. Gin it into Cotton.";
		weight      = 1;
		icon        = "images\g_cotton.paa";
		buyPrice    = 250;
		sellPrice   = 350;
	};
	class cotton {
		displayName = "Cotton";
		description = "Ginned cotton. Sold to commodity traders.";
		weight      = 1;
		icon        = "images\g_cotton.paa";
		buyPrice    = 400;
		sellPrice   = 475;
		maxPrice    = 250;
	};

	class weapDrop {
		displayName  = "Weapon Care Package";
		description  = "Calls in a weapon care package. Very illegal.";
		weight       = 10;
		icon         = "icons\crate.paa";
		buyPrice     = 30000;
		sellPrice    = 55000;
		maxPrice     = 300000;
		illegalValue = 15000;
	};
	class ammo {
		displayName  = "Ammo Care Package";
		description  = "Calls in an ammunition care package. Very illegal.";
		weight       = 10;
		icon         = "icons\crate.paa";
		buyPrice     = 10000;
		sellPrice    = 50000;
		maxPrice     = 300000;
		illegalValue = 15000;
	};

	class hummingbird {
		displayName = "Hummingbird Care Package";
		description = "Calls in a Hummingbird helicopter.";
		weight      = 10;
		icon        = "icons\helicopter.paa";
		buyPrice    = 20000;
		sellPrice   = 15000;
		maxPrice    = 40000;
	};
	class orca {
		displayName = "Orca Care Package";
		description = "Calls in an Orca helicopter.";
		weight      = 10;
		icon        = "icons\helicopter.paa";
		buyPrice    = 20000;
		sellPrice   = 15000;
		maxPrice    = 40000;
	};
	class ifrit {
		displayName  = "IFRIT Care Package";
		description  = "Calls in an Ifrit. Illegal.";
		weight       = 10;
		icon         = "icons\ifrit.paa";
		buyPrice     = 25000;
		sellPrice    = 15000;
		maxPrice     = 35000;
		illegalValue = 7500;
	};
	class qilin {
		displayName = "Qilin Care Package";
		description = "Calls in a Qilin.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 15000;
		sellPrice   = 10000;
		maxPrice    = 20000;
	};
	class boxtruck {
		displayName = "Box Truck Care Package";
		description = "Calls in a box truck.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 2500;
		sellPrice   = 2500;
		maxPrice    = 3000;
	};

	class quad {
		displayName = "Pocket Quadbike";
		description = "Pocket quadbike. Deploy it wherever you are standing.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 750;
		sellPrice   = 750;
		maxPrice    = 300000;
	};
	class hatchback2 {
		displayName = "Pocket Hatchback";
		description = "Pocket hatchback. Deploy it wherever you are standing.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 2500;
		sellPrice   = 2500;
		maxPrice    = 300000;
	};
	class hatchback {
		displayName = "Pocket Hatchback (Sport)";
		description = "Pocket sport hatchback. Deploy it wherever you are standing.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 2500;
		sellPrice   = 2500;
		maxPrice    = 300000;
	};
	class offroad {
		displayName = "Pocket Offroad";
		description = "Pocket offroad. Deploy it wherever you are standing.";
		weight      = 10;
		icon        = "icons\crate.paa";
		buyPrice    = 2500;
		sellPrice   = 2500;
		maxPrice    = 300000;
	};

	class fireextinguisher {
		displayName = "Fire Extinguisher";
		description = "Puts out a vehicle or house fire.";
		weight      = 3;
		icon        = "icons\fireextinguisher.paa";
		buyPrice    = 15000;
		sellPrice   = 50;
		maxPrice    = 25000;
	};
	//class distressBeacon { displayName = "Distress Beacon"; weight = 10; icon = "icons\rasberryPi.paa"; buyPrice = 750; sellPrice = 750; maxPrice = 300000; illegalValue = 2700; };

};
