
/*
    File: fn_getRoadPath.sqf
    Author: Pizza Man

    Description: A function to return the path of roads needed to get from one object/position to another.
	Average run-time: ~18-20 ms
*/

// Define the starting and ending objects
if !(params [["_start", []], ["_end", []]]) exitWith {[]};

// Constants
private _INITIAL_DISTANCE_TO_ROAD = 50;
private _ROAD_TYPES = ["MAIN ROAD", "ROAD", "TRACK"];

// Find a road near the starting and ending objects
private _starting_nearest_roads = (nearestTerrainObjects [_start, _ROAD_TYPES, _INITIAL_DISTANCE_TO_ROAD, true, true]);
private _ending_nearest_roads = (nearestTerrainObjects [_end, _ROAD_TYPES, _INITIAL_DISTANCE_TO_ROAD, true, true]);

// If a road could not be found near the starting or ending objects, exit the script
if (((count _starting_nearest_roads) isEqualTo 0) || ((count _ending_nearest_roads) isEqualTo 0)) exitWith {[]};

// Get the nearest road to the starting and ending objects
private _starting_nearest_road = _starting_nearest_roads select 0;
private _ending_nearest_road = _ending_nearest_roads select 0;

/*

	Greedy back-tracking algorithm to find which road to follow to get from the starting object/position to the ending object/position

	1. Iterate through all the connected roads to the current road
	2. If the only connected road is a road already visited, mark the road as a dead end, return to the previous road, and continue at step 1
	3. For each connected road thats not a dead end, calculate the distance to the ending road
	4. If the distance is less than the current shortest distance, update the shortest distance and the road to follow
	5. Repeat until all connected roads have been checked
	6. Follow the road with the shortest distance to the ending road
	7. Repeat until the ending road is reached

	Note: This algorithm will not always find the shortest path, but it will find a path

*/

// Initialize the variables
private _visited_roads = [];
private _dead_end_roads = [];
private _current_road = _starting_nearest_road;

// While the current road is not the ending road
while {!(_current_road isEqualTo _ending_nearest_road)} do
{

	// Get the connected and near roads to the current road
	private _connected_roads = roadsConnectedTo _current_road;

	// Get start and end positions of the current road
	private _road_info = getRoadInfo _current_road;
	private _road_start_pos = _road_info select 6;
	private _road_end_pos = _road_info select 7;

	// Find roads near the start and end positions of the current road
	private _near_roads_middle = _current_road nearRoads 25;
	private _near_roads_start = _road_start_pos nearRoads 25;
	private _near_roads_end = _road_end_pos nearRoads 25;

	// Combine all roads: connected, near start, and near end
	{_connected_roads pushBackUnique _x} forEach (_near_roads_start + _near_roads_middle + _near_roads_end);

	// Initialize the variables
	private _shortest_distance = 999999999;
	private _road_to_follow = objNull;

	// Iterate through all the connected roads
	{

		// Get the connected road
		private _connected_road = _x;

		// If the connected road is a dead end or visited road, skip it
		if (!(_connected_road in _dead_end_roads) && !(_connected_road in _visited_roads)) then
		{

			// Calculate the distance to the ending road
			private _distance_to_ending_road = _connected_road distance _ending_nearest_road;

			// If the distance is less than the current shortest distance, update the shortest distance and the road to follow
			if (_distance_to_ending_road < _shortest_distance) then
			{
				_shortest_distance = _distance_to_ending_road;
				_road_to_follow = _connected_road;
			};

		};

	} forEach _connected_roads;

	// If the road to follow is not null, follow it
	if (!isNull _road_to_follow) then
	{
		_visited_roads pushBack _current_road;
		_current_road = _road_to_follow;
	}
	else
	{
		_dead_end_roads pushBack _current_road;
		_current_road = _visited_roads select ((count _visited_roads) - 1);
		_visited_roads deleteAt ((count _visited_roads) - 1);
	};

};

// Calculate the distance of the path
private _total_distance = 0;

{

	// Get start and end positions of the current road
	private _road_info = getRoadInfo _x;
	private _road_start_pos = _road_info select 6;
	private _road_end_pos = _road_info select 7;

	// Calculate the distance between the start and end positions
	_total_distance = _total_distance + (_road_start_pos distance _road_end_pos);

} forEach _visited_roads;

// Return [path, distance]
[_visited_roads, _total_distance];
