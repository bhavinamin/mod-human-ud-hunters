/*
 * Copyright (C) 2016+ AzerothCore <www.azerothcore.org>, released under GNU AGPL v3 license:
 * https://github.com/azerothcore/azerothcore-wotlk/blob/master/LICENSE-AGPL3
 */

#include "Player.h"
#include "QuestDef.h"
#include "ScriptMgr.h"
#include "SpellScript.h"
#include "SpellScriptLoader.h"

namespace
{
struct TamingRodQuest
{
    uint32 AuraSpell;
    uint32 QuestId;
    uint32 FinalSpell;
    uint32 CreatureEntry;
};

// Each custom rod spell is a copy of the classic Taming Rod aura. The aura is
// removed after the tame channel completes; the matching final spell completes
// the module quest. Existing core-race taming rods are not touched.
constexpr TamingRodQuest TamingRodQuests[] =
{
    { 900100, 900004, 900200, 113   }, // Stonetusk Boar
    { 900101, 900005, 900201, 525   }, // Mangy Wolf
    { 900102, 900006, 900202, 822   }, // Young Forest Bear
    { 900103, 900007, 900203, 1547  }, // Decrepit Darkhound
    { 900104, 900008, 900204, 1548  }, // Cursed Darkhound
    { 900105, 900009, 900205, 900006 }  // Diseased Black Bear
};

class player_human_ud_hunter_training : public PlayerScript
{
public:
    player_human_ud_hunter_training() : PlayerScript("player_human_ud_hunter_training") { }

    void OnPlayerCompleteQuest(Player* player, Quest const* quest) override
    {
        if (!player || !quest)
            return;

        uint32 const questId = quest->GetQuestId();
        if (questId == 900010 || questId == 900011)
            player->learnSpell(5149, false); // Beast Training (pet training UI)
    }
};

class spell_hun_taming_rod_aura : public AuraScript
{
    PrepareAuraScript(spell_hun_taming_rod_aura);

    void HandleAfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetTarget();
        if (!player || !target)
            return;

        AuraApplication const* application = GetTargetApplication();
        if (application && application->GetRemoveMode() == AURA_REMOVE_BY_CANCEL)
            return;

        uint32 const spellId = GetId();
        for (TamingRodQuest const& rod : TamingRodQuests)
        {
            if (rod.AuraSpell != spellId || rod.CreatureEntry != target->GetEntry())
                continue;

            if (player->GetQuestStatus(rod.QuestId) != QUEST_STATUS_INCOMPLETE)
                return;

            player->CastSpell(target, rod.FinalSpell, true);
            player->SendSystemMessage("You have tamed " + target->GetName() + ".");
            player->SendSystemMessage("The Taming the Beast objective is complete. Return to your trainer.");
            if (player->GetQuestStatus(rod.QuestId) == QUEST_STATUS_INCOMPLETE)
                player->CompleteQuest(rod.QuestId);
            return;
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(
            spell_hun_taming_rod_aura::HandleAfterRemove,
            EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_aura);
    new player_human_ud_hunter_training();
}
