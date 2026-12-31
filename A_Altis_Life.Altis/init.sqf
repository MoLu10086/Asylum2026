enableSaving [false, false];

life_subscribed = {false};
life_achievements = [];
life_nextFrameBufferA = [];
life_nextFrameBufferB = [];
life_nextFrameNo = diag_frameNo;
life_eachFrameHandles = [];
life_eachFrameHandlerArray = [];
life_waitAndExecArray = [];
life_waitUntilAndExecArray = [];

// Prevent errors
A_stats_dominationStats = [0, 0, 0, 0]; // Domination kills, deaths, captures, wins
A_stats_dominationStatsSRT = [0, 0, 0]; // Dom SRT kills, deaths, uncaps

diag_log "init first" + str(allDisplays);
MISSION_ROOT = str missionConfigFile select [0, count str missionConfigFile - 15];

[] execVM "briefing.sqf";
[] call life_fnc_KRON_Strings;

player setVariable ["BIS_noCoreConversations", true];
0 fadeRadio 0;
enableRadio false;
enableSentences false;

private _fedWalls = [[15931.1,16988.5],[15935.9,16988.4],[15953.6,16941.6],[15982.6,16902.3],[15985.7,16860.3],[15994.5,16828.9],[16108.9,16823.3],[16116.7,16835],[16122.1,16834.1],[16126.9,16841.7],[16122.8,16845.4],[16142.3,16882.1],[16179,16948.4],[16206.4,16996.2],[16210.9,16997.4],[16215.1,17007.6],[16213.9,17010.4],[16242.7,17061.5],[16222.2,17097.9],[16197.3,17100.5],[16117.3,17125.7],[16117.8,17141.9],[16041.7,17147],[15906.6,17061.7],[15930.8,17000.8],[15926.9,16999]];
fedWalls = _fedWalls apply {[_x select 0, _x select 1, 0]};
