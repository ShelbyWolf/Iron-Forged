Scriptname SIFB_BulkDownPotionScript extends ActiveMagicEffect

SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreMorphs Property CoreMorphs Auto

Bool Property PendingBuffDown Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If CoreFunctions.isPlayerBusy() == True
		PendingBuffDown = True
		RegisterForSingleUpdate(1.0)
		Return
	EndIf
	
	CoreMorphs.ApplyGeneralBodyMorphs(0.0, 0.0)
EndEvent

Event OnUpdate()
	If PendingBuffDown == True
		CoreMorphs.ApplyGeneralBodyMorphs(0.0, 0.0)
		PendingBuffDown = False
		UnregisterForUpdate()
	EndIf
	RegisterForSingleUpdate(1.0)
EndEvent
