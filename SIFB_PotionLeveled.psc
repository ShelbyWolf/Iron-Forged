Scriptname SIFB_PotionLeveled extends Quest  

SIFB_CoreFunctions Property CoreFunctions Auto

LeveledItem Property AllPotions Auto
LeveledItem Property ApothecaryPotionMagic75 Auto

LeveledItem Property SIFBPotions Auto

Event OnInit()
	EnsurePotionsInjected()
EndEvent

Function CleanRemovePotionsLeveled()
	SIFBPotions.Revert()
EndFunction

Function EnsurePotionsInjected()
	If !AllPotions || !ApothecaryPotionMagic75 || !SIFBPotions
		Return
	EndIf

	SIFBPotions.Revert()
	
	; Check if SIFBPotions is already inside AllPotions
	If !GetFormInLeveledList(AllPotions, SIFBPotions)
		AllPotions.AddForm(SIFBPotions, 1, 1)
	EndIf

	; Check ApothecaryPotionMagic75 independently so neither list ever desyncs
	If !GetFormInLeveledList(ApothecaryPotionMagic75, SIFBPotions)
		ApothecaryPotionMagic75.AddForm(SIFBPotions, 1, 1)
	EndIf
EndFunction

Bool Function GetFormInLeveledList(LeveledItem akList, Form akTarget)
	Int i = akList.GetNumForms()
	While i > 0
		i -= 1
		If akList.GetNthForm(i) == akTarget
			Return True
		EndIf
	EndWhile
	Return False
EndFunction