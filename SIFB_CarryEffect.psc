Scriptname SIFB_CarryEffect extends ActiveMagicEffect  

SIFB_CoreScript Property CoreScript Auto
SIFB_CoreFunctions Property CoreFunctions Auto  
SIFB_MCMScript Property MCMScript Auto
SIFB_StatsUpgrade Property StatsUpgrade Auto

GlobalVariable Property CarryWeightBonusGlobal Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
    RegisterForMenu("RaceSex Menu")
    RegisterForMenu("Console")

    ; Wait for MCM initialization and Alternate Start setup to settle
    Utility.Wait(1.5)

    If akTarget && StatsUpgrade
        StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
    EndIf
EndEvent

Event OnMenuClose(String menuName)
    If menuName == "RaceSex Menu" || menuName == "Console"
        Actor target = GetTargetActor()
        If target && StatsUpgrade
            StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
        EndIf
    EndIf
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
    UnregisterForAllMenus()
    StatsUpgrade.ClearAllModdedStats()
EndEvent
