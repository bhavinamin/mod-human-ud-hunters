-- mod-human-ud-hunters: Human and Undead Hunter character creation.
-- Apply after mod-individual-progression, which rewrites playercreateinfo_action.

-- raceMask/classMask are bitmasks: Human = 1, Undead = 16, Hunter = 4.
-- Also remove rows from older module builds that wrote raw race/class IDs into
-- the mask columns and therefore never matched race/class pair 5/3 at runtime.
DELETE FROM `playercreateinfo`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) = (1, 3) AND `map` = 0 AND `zone` = 12)
   OR ((`raceMask`, `classMask`) = (5, 3) AND `map` = 0 AND `zone` = 85);
INSERT INTO `playercreateinfo`
    (`raceMask`, `classMask`, `map`, `zone`, `position_x`, `position_y`, `position_z`, `orientation`)
VALUES
    (1,  4, 0, 12, -8949.95, -132.493, 83.5312, 0.0),
    (16, 4, 0, 85, 1676.71, 1678.31, 121.67, 2.70526);

DELETE FROM `playercreateinfo_action`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) IN ((1, 3), (5, 3))
       AND `button` IN (0, 1, 2, 3)
       AND `action` IN (6603, 2973, 75, 59752, 20577));
INSERT INTO `playercreateinfo_action` (`raceMask`, `classMask`, `button`, `action`, `type`) VALUES
    (1,  4, 0, 6603,  0), -- Attack
    (1,  4, 1, 2973,  0), -- Throw
    (1,  4, 2, 75,    0), -- Auto Shot
    (1,  4, 3, 59752, 0), -- Every Man for Himself
    (16, 4, 0, 6603,  0), -- Attack
    (16, 4, 1, 2973,  0), -- Throw
    (16, 4, 2, 75,    0), -- Auto Shot
    (16, 4, 3, 20577, 0); -- Cannibalize

DELETE FROM `playercreateinfo_skills`
WHERE `classMask` = 4
  AND `skill` IN (45, 46, 55, 173, 226)
  AND `raceMask` IN (1, 16, 17);
INSERT INTO `playercreateinfo_skills` (`raceMask`, `classMask`, `skill`, `rank`, `comment`) VALUES
    (17, 4, 45,  0, 'Human/Undead Hunter - Bows'),
    (16, 4, 173, 0, 'Undead Hunter - Daggers'),
    (1,  4, 55,  0, 'Human Hunter - Two-Handed Swords'),
    (1,  4, 46,  0, 'Human Hunter - Guns'),
    (16, 4, 226, 0, 'Undead Hunter - Crossbows');

DELETE FROM `playercreateinfo_item`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) IN ((1, 3), (5, 3)) AND `Note` = 'mod-human-ud-hunters');
INSERT INTO `playercreateinfo_item` (`raceMask`, `classMask`, `itemid`, `amount`, `Note`) VALUES
    (1,  4, 148,   1,   'mod-human-ud-hunters'),
    (1,  4, 147,   1,   'mod-human-ud-hunters'),
    (1,  4, 129,   1,   'mod-human-ud-hunters'),
    (1,  4, 23346, 1,   'mod-human-ud-hunters'),
    (1,  4, 2102,  1,   'mod-human-ud-hunters'),
    (1,  4, 2508,  1,   'mod-human-ud-hunters'),
    (1,  4, 2516,  200, 'mod-human-ud-hunters'),
    (1,  4, 6948,  1,   'mod-human-ud-hunters'),
    (16, 4, 127,   1,   'mod-human-ud-hunters'),
    (16, 4, 6126,  1,   'mod-human-ud-hunters'),
    (16, 4, 6127,  1,   'mod-human-ud-hunters'),
    (16, 4, 2092,  1,   'mod-human-ud-hunters'),
    (16, 4, 5439,  1,   'mod-human-ud-hunters'),
    (16, 4, 23347, 1,   'mod-human-ud-hunters'),
    (16, 4, 2512,  200, 'mod-human-ud-hunters'),
    (16, 4, 6948,  1,   'mod-human-ud-hunters');
