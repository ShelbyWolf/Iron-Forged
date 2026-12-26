Scriptname SIFB_PushUpPower extends activemagiceffect  

GlobalVariable Property PushUp Auto  

Float Property EnterAnimLenght = 2.0 Auto
Float Property LeaveAnimLength = 1.5 Auto

SIFB_CoreScript Property CoreScript Auto
SIFB_AnimationLoader Property AnimLoader Auto

Float Property PointsPerTick = 1.0 Auto
Float Property DefaultPushUpSpeed = 1.0 Auto
Float Property DefaultGainTS = 0.25 Auto

Int KeyboardJump
Int GamepadJump

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If PushUp.GetValue() == 0.0
		PushUp.SetValue(1.0)
		
		Float CurrentWeight = akCaster.GetActorBase().GetWeight()
		Float FinalSpeed = DefaultPushUpSpeed
		
		akCaster.UnequipItemSlot(39)
		
		akCaster.SetDontMove(false)
		
		Game.DisablePlayerControls(true, true, false, false, true, true, true, true) ; only jumping
		
		Game.ForceThirdPerson()
		
		KeyboardJump = Input.GetMappedKey("Jump", 0)
		GamepadJump = Input.GetMappedKey("Jump", 2)
		
		AnimLoader.LoadNemesisAnimation(akCaster, "SIFB_PushUpEnter", 1.0, EnterAnimLenght)
		
        If CurrentWeight > 5.0
            FinalSpeed = DefaultPushUpSpeed + ((CurrentWeight - 5.0) / 50)
        EndIf
		
		AnimLoader.LoadNemesisAnimation(akCaster, "SIFB_PushUpIdle", FinalSpeed)
		
		If KeyboardJump > -1
			RegisterForKey(KeyboardJump)
		EndIf
		If GamepadJump > -1
			RegisterForKey(GamepadJump)
		EndIf

		RegisterForSingleUpdate(PointsPerTick)
	EndIf
EndEvent

Event OnKeyDown(Int keyCode)
	If PushUp.GetValue() == 1.0
		If (keyCode == KeyboardJump) || (keyCode == GamepadJump)
			Self.Dispel()
		EndIf
	EndIf
EndEvent

Event OnUpdate()
	If PushUp.GetValue() == 1.0
		Float CurrentWeight = Game.GetPlayer().GetActorBase().GetWeight() 
		if CurrentWeight >= 10.0
			CoreScript.TrainingScore += DefaultGainTS * ((CurrentWeight - 0.25) / 0.25)
		Else
			CoreScript.TrainingScore += DefaultGainTS / 5.0
		EndIf
		;Debug.Notification("Points: " + CoreScript.TrainingScore)
		RegisterForSingleUpdate(PointsPerTick)
	EndIf
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	;Debug.Notification("OnEffectFinish fired")
	If PushUp.GetValue() == 1.0

		If KeyboardJump > -1
			UnregisterForKey(KeyboardJump)
		EndIf
		If GamepadJump > -1
			UnregisterForKey(GamepadJump)
		EndIf
		
		UnregisterForUpdate()

		akCaster.SetDontMove(false)
		
		AnimLoader.LoadNemesisAnimation(akCaster, "SIFB_PushUpExit", 1.0, LeaveAnimLength)
		
		;the EnablePlayerControls is only used to force a jump allowed state
		Game.EnablePlayerControls(True, True, True, True, True, True, True, True) ; re-enable jumping

		AnimLoader.ResetAnimationState(akCaster)
		PushUp.SetValue(0.0)
	EndIf
EndEvent