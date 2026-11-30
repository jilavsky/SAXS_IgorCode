#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3
#pragma IgorVersion=9.04

Function AgT_Info()
	IN2G_Alert(0, "Info message\rsecond line", title="Info title")
	return 11
End

Function AgT_Question()
	DoWindow AgT_NoSuchWindow		// creates V_flag like many real sites have other ops
	V_flag = IN2G_Alert(1, "Data folder Foo exists, overwrite?", title="Folder exists", agentAnswer=2)
	return V_flag
End

Function AgT_QuestionNoOtherOp()
	Variable V_flag = IN2G_Alert(2, "Save changes before closing?", agentAnswer=3)
	return V_flag
End

Function AgT_Unanswered()
	Variable answer = IN2G_Alert(1, "Proceed with something risky?")
	print "AgT_Unanswered continued - SHOULD NOT PRINT"
	return answer
End

Function AgT_Abort()
	IN2G_Abort("Level 2 B limits set incorrectly, fix the limits before fitting")
	print "AgT_Abort continued - SHOULD NOT PRINT"
	return 1
End

Function AgT_MissingFile()
	NewPath/O/Q AgT_TmpPath, "Z:private:tmp:igor_agent_tests:"
	IN2G_AgentRequireFile("AgT_TmpPath", "AgentSupportTests.ipf", what="existing test file")
	print "existing file passed"
	IN2G_AgentRequireFile("AgT_TmpPath", "Blank_does_not_exist.h5", what="blank file")
	print "AgT_MissingFile continued - SHOULD NOT PRINT"
	return 1
End

Function AgT_MissingPath()
	KillPath/Z AgT_NoSuchPath
	IN2G_AgentRequirePath("AgT_NoSuchPath", what="USAXS data folder")
	print "AgT_MissingPath continued - SHOULD NOT PRINT"
	return 1
End

Function AgT_Skip()
	Variable qmin = 0.001
	if(!IN2G_AgentSkipDialog("PROMPT", "Set Qmin", "kept current value Qmin=" + num2str(qmin)))
		Prompt qmin, "Qmin"
		DoPrompt "Set Qmin", qmin
	endif
	return qmin
End
