-- mod-human-ud-hunters: custom pet family for the Diseased Black Bear.
-- Family 100 has no skill lines, so no level-up abilities (Claw/Swipe) are
-- auto-learned. It keeps the Bear pet talent type and a fixed 1.0 model scale.

DELETE FROM creaturefamily_dbc WHERE ID = 100;
INSERT INTO creaturefamily_dbc
    (ID, MinScale, MinScaleLevel, MaxScale, MaxScaleLevel,
     SkillLine_1, SkillLine_2, PetFoodMask, PetTalentType,
     CategoryEnumID, Name_Lang_enUS)
VALUES
    (100, 1.0, 1, 1.0, 60, 0, 0, 63, 1, 1, 'Diseased Bear');
