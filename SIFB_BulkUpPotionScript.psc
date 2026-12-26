Scriptname SIFB_BulkUpPotionScript extends ActiveMagicEffect

SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreMorphs Property CoreMorphs Auto

Bool Property PendingBuffUp Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If CoreFunctions.isPlayerBusy() == True
		PendingBuffUp = True
		RegisterForSingleUpdate(1.0)
		Return
	EndIf
	
	CoreMorphs.ApplyGeneralBodyMorphs(100.0, 1.0)
EndEvent

Event OnUpdate()
	If PendingBuffUp
		CoreMorphs.ApplyGeneralBodyMorphs(100.0, 1.0)
		PendingBuffUp = False
	Else
		RegisterForSingleUpdate(1.0)
	EndIf
EndEvent