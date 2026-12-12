if (!isServer) exitWith {};

// Enable Dynamic Simulation globally so distant AI doesn't bottleneck CPU
enableDynamicSimulationSystem true;
"Group" setDynamicSimulationDistance 1000;
"Vehicle" setDynamicSimulationDistance 1500;

[] spawn {
    while {true} do {
        sleep 6;
        {
            if (side _x == TAG_EnemySide && {!isPlayer leader _x}) then {
                // Ensure every enemy group uses Dynamic Simulation
                if !(dynamicSimulationEnabled _x) then {
                    _x enableDynamicSimulation true;
                };

                // Keep units crouched/mobile in close-quarters combat instead of lying blind in grass
                if (behaviour leader _x == "COMBAT") then {
                    {
                        if (alive _x && {stance _x == "PRONE"}) then {
                            private _nearestEnemy = _x findNearestEnemy _x;
                            if (!isNull _nearestEnemy && {(_x distance _nearestEnemy) < 80}) then {
                                _x setUnitPos "MIDDLE";
                            };
                        };
                    } forEach (units _x);
                };
            };
        } forEach allGroups;
    };
};