Scriptname SIFB_SleepSystem extends Quest  

Import ShelbyExtendedMisc

Bool waitingForStandUp = False

SIFB_PlayerAlias Property PlayerAlias Auto
SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreScript Property CoreScript Auto
SIFB_MCMScript Property MCMScript Auto
SIFB_CoreMorphs Property CoreMorphs Auto

Keyword Property IsBed Auto

Function StartSleepSystem()
	UnregisterForSleep()
	RegisterForSleep()
EndFunction

Bool Function IsFurnitureABed(ObjectReference akFurniture)
    If !akFurniture
        Return False
    EndIf

    If akFurniture.HasKeyword(IsBed)
        Return True
    EndIf

    String furnName = akFurniture.GetBaseObject().GetName()
    If StringUtil.Find(furnName, "Bed") != -1 || StringUtil.Find(furnName, "Cot") != -1 || StringUtil.Find(furnName, "Hammock") != -1 || StringUtil.Find(furnName, "Coffin") != -1
        Return True
    EndIf

    Return False
EndFunction

Function PlaySleepSystem(ObjectReference akFurniture)
	CoreFunctions.DebugLog("OnGetUp fired | SleepMode: " + MCMScript.SleepMode + " | TS: " + CoreScript.TrainingScore + "/" + CoreScript.RequiredAmountTS)
	; Change "GoToBed.esp" to "Gotobed" ONLY if ShelbyExtendedMisc appends .esp automatically
	If DoesPluginExist("GoToBed") && IsFurnitureABed(akFurniture) && CoreScript.TrainingScore >= CoreScript.RequiredAmountTS
		CoreFunctions.DebugLog("[GoToBed] Player woke up from sleep and left the " + akFurniture.GetName())
		CoreMorphs.IncreaseGeneralBodyMorphs(True, True)
		CoreFunctions.NotifyScreen(CoreFunctions.GetRandomBodyUpdateNotif(True), False)
	EndIf
EndFunction

Event OnSleepStop(Bool abInterrupted)
	CoreFunctions.DebugLog("OnSleepStop fired | Interrupted: " + abInterrupted + " | SleepMode: " + MCMScript.SleepMode + " | TS: " + CoreScript.TrainingScore + "/" + CoreScript.RequiredAmountTS)
	If !DoesPluginExist("GoToBed") && CoreScript.TrainingScore >= CoreScript.RequiredAmountTS && !abInterrupted
		CoreMorphs.IncreaseGeneralBodyMorphs(True, True)
		CoreFunctions.NotifyScreen(CoreFunctions.GetRandomBodyUpdateNotif(True), False)
	EndIf
EndEvent