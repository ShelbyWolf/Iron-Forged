Scriptname SIFB_AnimationLoader extends Quest  

Function LoadNemesisAnimation(Actor akActor, String asEventName, Float asSpeed, Float Delay = 0.0)
	If asEventName == ""
		Return
	EndIf
	
	akActor.SetAnimationVariableFloat("SIFB_AnimationSpeed", asSpeed)
	Debug.SendAnimationEvent(akActor, asEventName)
	
	if Delay != 0.0
		Utility.Wait(Delay)
	EndIf
EndFunction

Function ResetAnimationState(Actor akActor, Float DelayToStart = 0.0)
	if DelayToStart != 0.0
		Utility.Wait(DelayToStart)
	EndIf
	
	Debug.SendAnimationEvent(akActor, "SIFB_ResetAnim")
	akActor.SetAnimationVariableFloat("SIFB_AnimationSpeed", 1.0)
	;Debug.Notification("SIFB Animation State was Reset!")
EndFunction