-- mod-human-ud-hunters: trainers, the Diseased Black Bear template, and spawns.

DELETE FROM `creature_default_trainer` WHERE `CreatureId` BETWEEN 900000 AND 900005 OR `CreatureId` = 36224;
DELETE FROM `creature_equip_template` WHERE `CreatureID` BETWEEN 900000 AND 900005;
DELETE FROM `creature_template_model` WHERE `CreatureID` BETWEEN 900000 AND 900008;
DELETE FROM `creature` WHERE `guid` BETWEEN 9000000 AND 9000010 OR `guid` = 9000016;
DELETE FROM `creature_template` WHERE `entry` BETWEEN 900000 AND 900008;

INSERT INTO `creature_template`
    (`entry`, `name`, `subname`, `gossip_menu_id`, `minlevel`, `maxlevel`, `exp`, `faction`, `npcflag`,
     `speed_walk`, `speed_run`, `speed_swim`, `speed_flight`, `detection_range`, `rank`, `dmgschool`,
     `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `BaseVariance`, `RangeVariance`, `unit_class`,
     `unit_flags`, `unit_flags2`, `dynamicflags`, `family`, `type`, `type_flags`, `lootid`, `pickpocketloot`,
     `skinloot`, `PetSpellDataId`, `VehicleId`, `mingold`, `maxgold`, `AIName`, `MovementType`, `HoverHeight`,
     `HealthModifier`, `ManaModifier`, `ArmorModifier`, `ExperienceModifier`, `RacialLeader`, `movementId`,
     `RegenHealth`, `CreatureImmunitiesId`, `flags_extra`, `ScriptName`, `VerifiedBuild`)
VALUES
    (900000, 'Fealora Featherwind', 'Hunter Trainer', 0, 5, 5, 0, 55, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900001, 'Robert Rarrford', 'Hunter Trainer', 0, 10, 10, 0, 55, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900002, 'Sida Woolfred', 'Hunter Trainer', 0, 60, 60, 0, 55, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900003, 'Albert Camus', 'Hunter Trainer', 0, 5, 5, 0, 68, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900004, 'Ariel Gamblor', 'Hunter Trainer', 0, 14, 14, 0, 68, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900005, 'William Zagort', 'Pet Trainer', 0, 40, 40, 0, 68, 51,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900006, 'Diseased Black Bear', NULL, 0, 9, 9, 0, 44, 0,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 4, 1, 1, 0, 0, 0, 0, 0, 0, 0, '', 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900007, 'Decrepit Darkhound', NULL, 0, 5, 6, 0, 38, 0,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, '', 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0),
    (900008, 'Cursed Darkhound', NULL, 0, 7, 8, 0, 38, 0,
     1, 1.14286, 1, 1, 20, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, '', 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, '', 0);

INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES
    (900000, 0, 3364, 1.0, 1.0, 0),
    (900001, 0, 3264, 1.0, 1.0, 0),
    (900002, 0, 12609, 1.0, 1.0, 0),
    (900003, 0, 2855, 1.0, 1.0, 0),
    (900004, 0, 3270, 1.0, 1.0, 0),
    (900005, 0, 1646, 1.0, 1.0, 0),
    (900006, 0, 1082, 1.0, 1.0, 0),
    (900007, 0, 9021, 1.0, 1.0, 0),
    (900008, 0, 9020, 1.0, 1.0, 0);

INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES
    (900003, 1, 0, 0, 23347, 0);

INSERT INTO `creature`
    (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `equipment_id`,
     `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`,
     `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `dynamicflags`,
     `ScriptName`, `VerifiedBuild`, `CreateObject`, `Comment`)
VALUES
    (9000000, 900000, 0, 12,   9,    1, 1, 0, -8842.636,  -175.01231, 80.328835, 1.3139796, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000001, 900001, 0, 12,   87,   1, 1, 0, -9457.527,   19.074121, 63.80483,  3.1149728, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000002, 900002, 0, 1519, 1519, 1, 4294967295, 0, -8425.586, 574.8405, 93.976326, 4.22116, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000003, 900003, 0, 85,   154,  1, 1, 1, 1874.3721,   1566.6969, 94.31354,  2.7217185, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000004, 900004, 0, 85,   159,  1, 4294967295, 0, 2215.8098, 300.43542, 35.089306, 5.6754575, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000005, 900005, 0, 1497, 1497, 1, 1, 0, 1645.2822,   218.70895, -43.10265, 2.8749993, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000006, 900006, 0, 85,   85,   1, 1, 0, 1778.3013,  -314.25116, 38.621296, 5.6483746, 10,  5, 0, 1, 0, 1, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000007, 900006, 0, 85,   165,  1, 1, 0, 1869.039,   -358.93826, 40.395267, 2.5774627, 10,  5, 0, 1, 0, 1, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000008, 900007, 0, 85,   85,   1, 1, 0, 2250.88,    1194.67,    34.3002,   0.0,       30,  5, 0, 1, 0, 1, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000009, 900008, 0, 85,   85,   1, 1, 0, 2342.73,    1165.76,    35.577,    0.0,       30,  5, 0, 1, 0, 1, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000010, 900008, 0, 85,   85,   1, 1, 0, 2411.07,    774.032,    42.7019,   0.0,       30,  5, 0, 1, 0, 1, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters'),
    (9000016, 36224, 0, 1497, 1497, 1, 131073, 0, 1394.6428, 97.827545, -62.279175, 0.65636355, 300, 0, 0, 1, 0, 0, 0, 0, 0, '', 0, 0, 'mod-human-ud-hunters');

INSERT INTO `creature_default_trainer` (`CreatureId`, `TrainerId`) VALUES
    (900000, 8),
    (900001, 7),
    (900002, 7),
    (900003, 8),
    (900004, 7),
    (900005, 125),
    (36224, 7);

UPDATE `creature_template` SET `npcflag` = 51, `minlevel` = 60, `maxlevel` = 60 WHERE `entry` = 36224;
UPDATE `creature_template` SET `npcflag` = 51 WHERE `entry` = 2879;
