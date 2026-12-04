/*
 * Copyright (C) 2016+ AzerothCore <www.azerothcore.org>, released under GNU AGPL v3 license:
 * https://github.com/azerothcore/azerothcore-wotlk/blob/master/LICENSE-AGPL3
 */

#include "Item.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptMgr.h"
#include "SpellScript.h"
#include "SpellScriptLoader.h"

namespace
{
struct TamingRodQuest
{
    uint32 ItemEntry;
    uint32 QuestId;
    uint32 CreatureEntry;
};

// The six new rods all use the generic Taming Rod spell 19688. The item itself
// identifies which Taming the Beast quest the player is on, and the target must
// match the creature named in that quest.
constexpr TamingRodQuest TamingRodQuests[] =
{
    { 900000, 900004, 113   }, // Stonetusk Boar
    { 900001, 900005, 525   }, // Mangy Wolf
    { 900002, 900006, 822   }, // Young Forest Bear
    { 900003, 900007, 900007 }, // Decrepit Darkhound (tameable module copy)
    { 900004, 900008, 900008 }, // Cursed Darkhound (tameable module copy)
    { 900005, 900009, 900006 } // Diseased Black Bear
};

class spell_hun_taming_rod_quest : public SpellScript
{
    PrepareSpellScript(spell_hun_taming_rod_quest);

    void HandleAfterHit()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetHitUnit();
        Item* castItem = GetCastItem();
        if (!player || !target || !castItem)
            return;

        uint32 const itemEntry = castItem->GetEntry();
        uint32 const creatureEntry = target->GetEntry();

        for (TamingRodQuest const& rod : TamingRodQuests)
        {
            if (rod.ItemEntry != itemEntry || rod.CreatureEntry != creatureEntry)
                continue;

            if (player->GetQuestStatus(rod.QuestId) == QUEST_STATUS_INCOMPLETE)
                player->CompleteQuest(rod.QuestId);
            return;
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_hun_taming_rod_quest::HandleAfterHit);
    }
};
}

void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_quest);
}
