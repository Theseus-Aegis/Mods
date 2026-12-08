#include "..\script_component.hpp"
/*
 * Author: Mike
 * Garrisons groups into nearby buildings
 * Handles spacing of unit positions, no position occupied can have another position within the spacing radius.
 *
 * Call from initServer.sqf
 *
 * Arguments
 * 0: Groups <ARRAY>
 * 1: Radius <NUMBER> (default: 50)
 * 2: Spacing <NUMBER> (default: 1)
 *
 * Return Value:
 * None
 *
 * Example:
 * [[Group_1, Group_2]] call FUNC(garrison)
 */

params ["_groups", ["_radius", 50], ["_spacing", 1]];

// Handle locality in the simplest way.
[_groups] call MFUNC(blacklistHeadless);

// Disable AI
[_groups, "PATH"] call MFUNC(disableAI);

// Don't overwrite if someone calls this multiple times.
if (isNil QGVAR(usedGarrisonPositions)) then {
    GVAR(usedGarrisonPositions) = [];
};

{
    private _group = _x;
    private _position = getPosATL (leader _x);
    private _nearbyBuildings = nearestObjects [_position, ["House", "Building"], _radius];
    private _buildingPositions = [];

    // Grab nearby building positions
    {
        private _allBuildingPositions = _x buildingPos -1;
        {_buildingPositions pushBack _x} forEach _allBuildingPositions;
    } forEach _nearbyBuildings;

    _buildingPositions = _buildingPositions call BIS_fnc_arrayShuffle; // More randomly placed positions.

    // Teleport Units to positions
    {
        private _unit = _x;

        // First remaining position that isn't taken or within _spacing of a taken one
        private _index = _buildingPositions findIf {
            private _candidate = _x;
            GVAR(usedGarrisonPositions) findIf {_x distance _candidate < _spacing} == -1
        };

        if (_index == -1) then {
            if (is3DENPreview) then {
                ERROR_MSG_1("No more room for units in group %1, no viable positions left in radius.",_group);
            };
        } else {
            private _selectedPosition = _buildingPositions deleteAt _index;
            GVAR(usedGarrisonPositions) pushBack _selectedPosition;

            _unit setPosATL _selectedPosition;
        };
    } forEach (units _group);
} forEach _groups;
