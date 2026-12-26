Scriptname SIFB_DBJournal extends ObjectReference  

Import ShelbyExtendedActor
Import DynamicBook

SIFB_CoreScript Property CoreScript Auto

String Function CreateParagraph(String asText)
	return asText + "\n"
EndFunction

Event OnRead()
	Actor Player = Game.GetPlayer()
	ActorBase playerBase = player.GetLeveledActorBase()

    SIFB_StatsUpgrade liveStats = (CoreScript as Quest) as SIFB_StatsUpgrade
	SIFB_CoreMorphs liveMorphs = (CoreScript as Quest) as SIFB_CoreMorphs
	SIFB_CoreFunctions liveFunctions = (CoreScript as Quest) as SIFB_CoreFunctions
	SIFB_MCMScript liveMCM = (CoreScript as Quest) as SIFB_MCMScript
	
	Float stamBonus = 0.0
    Float carryBonus = 0.0
	
    If liveStats
	    stamBonus = liveStats.StaminaBonusGlobal.GetValue()
		carryBonus = liveStats.CarryWeightBonusGlobal.GetValue()
    EndIf

	String BodyTypeUsed

	; Paragraphs Text (Each lines is a P[Number])
	String P1 = "Condition & Stature:"
	String P2 = "Weight: " + liveFunctions.ConvertFloatToString(3, playerBase.GetWeight())
	String P3 = "Training Score: " + liveFunctions.ConvertFloatToString(3, CoreScript.TrainingScore)
	String P4 = "Distance Traveled: " + liveFunctions.GetKilometerUnitInString(CoreScript.DistanceRan, 3) + " (" + liveFunctions.GetMilesUnitInString(CoreScript.DistanceRan, 3) + ")"
	String P5 = "Stamina Bonus: " + liveFunctions.ConvertFloatToString(3, stamBonus, "", "%")
	String P6 = "Carrying Bonus: " + liveFunctions.ConvertFloatToString(3, carryBonus, "", "%") 
	
	; Aligns the paragraphs with each new lines
	String pageText = \
	CreateParagraph(P1) + \
	CreateParagraph(P2) + \
	CreateParagraph(P3) + \
	CreateParagraph(P4) + \
	CreateParagraph(P5) + \
	CreateParagraph(P6)
	
	If IsActorFemale(Player) && liveMorphs && liveMorphs.IsPlayerUsingUBE()
		BodyTypeUsed = "UBE"
	ElseIf IsActorFemale(Player) && liveFunctions.IsModDependencyInstalled("CBBE.esp")
		BodyTypeUsed = "CBBE"
	ElseIf !IsActorFemale(Player) && liveFunctions.IsModDependencyInstalled("HIMBO.esp")
		BodyTypeUsed = "HIMBO"
	Else
		BodyTypeUsed = ""
	EndIf
	
	if liveMCM.HasCompatibleMuscleModInstalled
		String P7 = "Build: (" + BodyTypeUsed + ") " + liveFunctions.GetMuscleTierName()
		pageText = pageText + CreateParagraph(P7)
	EndIf
	
	;Debug.Notification("Book read!")
    DynamicBook.GetMenu().LoadText(pageText, bIsBook = True)
EndEvent
