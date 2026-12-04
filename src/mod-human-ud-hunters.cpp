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
};

// Each custom rod spell is a copy of the classic Taming Rod aura. The aura is
// removed after the tame channel completes; the matching final spell completes
// the module quest. Existing core-race taming rods are not touched.
constexpr TamingRodQuest TamingRodQuests[] =
{
    { 900100, 900004, 900200 }, // Stonetusk Boar
    { 900101, 900005, 900201 }, // Mangy Wolf
    { 900102, 900006, 900202 }, // Young Forest Bear
    { 900103, 900007, 900203 }, // Decrepit Darkhound (tameable module copy)
    { 900104, 900008, 900204 }, // Cursed Darkhound (tameable module copy)
    { 900105, 900009, 900205 }  // Diseased Black Bear
};

class spell_hun_taming_rod_aura : public AuraScript
{
    PrepareAuraScript(spell_hun_taming_rod_aura);

    void HandleAfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || !GetTarget())
            return;

        AuraApplication const* application = GetTargetApplication();
        if (application && application->GetRemoveMode() == AURA_REMOVE_BY_CANCEL)
            return;

        uint32 const spellId = GetId();
        for (TamingRodQuest const& rod : TamingRodQuests)
        {
            if (rod.AuraSpell != spellId)
                continue;

            if (player->GetQuestStatus(rod.QuestId) != QUEST_STATUS_INCOMPLETE)
                return;

            player->CastSpell(player, rod.FinalSpell, true);
            if (player->GetQuestStatus(rod.QuestId) == QUEST_STATUS_INCOMPLETE)
                player->CompleteQuest(rod.QuestId);
            return;
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(
            spell_hun_taming_rod_aura::HandleAfterRemove,
            EFFECT_1, SPELL_AURA_MOD_CHARM, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_aura);
}
