-- mod-human-ud-hunters: server-side DBC rows.
-- These override tables are loaded on top of the client DBC files, so the server
-- does not need replacement DBC files.

DELETE FROM `item_dbc` WHERE `ID` BETWEEN 900000 AND 900011;
INSERT INTO `item_dbc`
    (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`)
VALUES
    (900000, 12, 0, -1, -1, 26595, 0, 0),
    (900001, 12, 0, -1, -1, 26595, 0, 0),
    (900002, 12, 0, -1, -1, 26595, 0, 0),
    (900003, 12, 0, -1, -1, 26595, 0, 0),
    (900004, 12, 0, -1, -1, 26595, 0, 0),
    (900005, 12, 0, -1, -1, 26595, 0, 0),
    (900010, 12, 0, -1, -1, 3093,  0, 0),
    (900011, 12, 0, -1, -1, 7798,  0, 0);

DELETE FROM `skillraceclassinfo_dbc` WHERE `ID` BETWEEN 900000 AND 900004;
INSERT INTO `skillraceclassinfo_dbc`
    (`ID`, `SkillID`, `RaceMask`, `ClassMask`, `Flags`, `MinLevel`, `SkillTierID`, `SkillCostIndex`)
VALUES
    (900000, 45,  17, 4, 128, 0, 0, 0), -- Bows, Human + Undead Hunter
    (900001, 173, 17, 4, 128, 0, 0, 0), -- Daggers, Human + Undead Hunter
    (900002, 46,  17, 4, 128, 0, 0, 0), -- Guns, Human + Undead Hunter
    (900003, 55,  1,  4, 128, 0, 0, 0), -- Two-Handed Swords, Human Hunter
    (900004, 44,  17, 4, 128, 0, 0, 0); -- Axes, Human + Undead Hunter
