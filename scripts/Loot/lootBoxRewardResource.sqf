// reward pool for loot box found in a resource base ***************************


if (!isServer) exitWith {};

params ["_box"];

clearWeaponCargoGlobal _box;
clearMagazineCargoGlobal _box;
clearItemCargoGlobal _box;
clearBackpackCargoGlobal _box;

private _categoryRoll = random 1;
private _subRoll = random 1;

switch (true) do {
    // 60% weapons: 40% of that branch (24% overall) -> HK416
    case (_categoryRoll < 0.60 && {_subRoll < 0.40}): {
        _box addWeaponWithAttachmentsCargoGlobal [
            [
                "rhs_weap_hk416d145_m320",
                "CUP_muzzle_snds_FAMAS",
                "acc_pointer_IR",
                "rhsusf_acc_RM05_fwd",
                ["rhs_mag_30Rnd_556x45_M855A1_Stanag", 30],
                ["rhs_mag_M441_HE", 1],
                ""
            ],
            1
        ];
        _box addMagazineCargoGlobal ["rhs_mag_30Rnd_556x45_M855A1_Stanag", 5];
        _box addMagazineCargoGlobal ["rhs_mag_M441_HE", 4];
    };

    // 60% weapons: remaining 60% of that branch (36% overall) -> M2010 sniper
    case (_categoryRoll < 0.60): {
        _box addWeaponWithAttachmentsCargoGlobal [
            [
                "CUP_srifle_M2010_ctrgt",
                "",
                "acc_pointer_IR",
                "optic_DMS",
                ["CUP_5Rnd_762x67_M2010_M", 5],
                [],
                "CUP_bipod_VLTOR_Modpod_black"
            ],
            1
        ];
        _box addMagazineCargoGlobal ["CUP_5Rnd_762x67_M2010_M", 5];
    };

    // 40% launchers: equal 1/3 split using _subRoll
    case (_subRoll < (1 / 3)): {
        _box addWeaponCargoGlobal ["launch_RPG7_F", 1];
        _box addMagazineCargoGlobal ["RPG7_F", 2];
    };

    case (_subRoll < (2 / 3)): {
        _box addWeaponCargoGlobal ["CUP_launch_NLAW", 1];
        _box addMagazineCargoGlobal ["CUP_NLAW_M", 2];
    };

    default {
        _box addWeaponCargoGlobal ["CUP_launch_HCPF3", 1];
        _box addMagazineCargoGlobal ["CUP_HCPF3_M", 2];
    };
};