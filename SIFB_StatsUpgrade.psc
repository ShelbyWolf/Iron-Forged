Scriptname SIFB_StatsUpgrade extends Quest  

; Script & Actor Properties (must be filled in Creation Kit)
SIFB_MCMScript Property MCMScript Auto
SIFB_CoreFunctions Property CoreFunctions Auto

Float currentCarryBonus
Float Property CarryBonusTracker Auto
Float Property CarryMultiplier = 2.0 Auto ; +1% per 2.0 Player Weight (100 weight = 50% bonus)
GlobalVariable Property CarryWeightBonusGlobal Auto

Float currentStaminaBonus
Float Property StaminaBonusTracker Auto
Float Property StaminaMultiplier = 2.0 Auto ; +1% per 2.0 Player Weight (100 weight = 50% bonus)
GlobalVariable Property StaminaBonusGlobal Auto

Bool isUpdating = False
Actor Player

Function UpdatePlayerStatByWeight(String stateType)
	Player = Game.GetPlayer()

    If !Player || !MCMScript
        Return
    EndIf

    If stateType != "Stamina" && stateType != "CarryWeight"
        Return
    EndIf

    If stateType == "Stamina" && !MCMScript.UseStaminaToggle
        Return
    ElseIf stateType == "CarryWeight" && !MCMScript.UseCarryToggle
        Return
    EndIf

    While isUpdating
        Utility.Wait(0.1)
    EndWhile
    isUpdating = True

    Float currentWeight = Player.GetLeveledActorBase().GetWeight()
    Float baseStat = Player.GetBaseActorValue(stateType)

    If baseStat > 0.0
        Float multiplier = StaminaMultiplier
        Float oldBonus = currentStaminaBonus
        If stateType == "CarryWeight"
            multiplier = CarryMultiplier
            oldBonus = currentCarryBonus
        EndIf

        If multiplier > 0.0
            Float percentBonus = currentWeight / multiplier
            If percentBonus > 50.0
                percentBonus = 50.0
            ElseIf percentBonus < 0.0
                percentBonus = 0.0
            EndIf

            Float targetBonus = baseStat * (percentBonus / 100.0)
            Float netChange = targetBonus - oldBonus

            If netChange != 0.0
                Player.ModAV(stateType, netChange)
            EndIf

            If stateType == "Stamina"
                currentStaminaBonus = targetBonus
                StaminaBonusTracker = targetBonus
                If StaminaBonusGlobal
                    StaminaBonusGlobal.SetValue(percentBonus)
                EndIf
            ElseIf stateType == "CarryWeight"
                currentCarryBonus = targetBonus
                CarryBonusTracker = targetBonus
                If CarryWeightBonusGlobal
                    CarryWeightBonusGlobal.SetValue(percentBonus)
                EndIf
            EndIf
        EndIf
    EndIf

    isUpdating = False
EndFunction

Function ClearAllModdedStats()
    Player = Game.GetPlayer()
    If !Player
        Return
    EndIf

    If currentStaminaBonus != 0.0 && !MCMScript.UseStaminaToggle
        Player.ModAV("Stamina", -currentStaminaBonus)
        currentStaminaBonus = 0.0
        StaminaBonusTracker = 0.0
        If StaminaBonusGlobal
            StaminaBonusGlobal.SetValue(0.0)
        EndIf
    EndIf

    If currentCarryBonus != 0.0 && !MCMScript.UseCarryToggle
        Player.ModAV("CarryWeight", -currentCarryBonus)
        currentCarryBonus = 0.0
        CarryBonusTracker = 0.0
        If CarryWeightBonusGlobal
            CarryWeightBonusGlobal.SetValue(0.0)
        EndIf
    EndIf
EndFunction
