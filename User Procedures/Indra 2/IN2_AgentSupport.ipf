#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3
#pragma DefaultTab={3,20,4}
#pragma IgorVersion=9.04
#pragma version=1.01
#pragma ModuleName=IN2AgentSupport

//*************************************************************************\
//* Copyright (c) 2005 - 2026, Argonne National Laboratory
//* This file is distributed subject to a Software License Agreement found
//* in the file LICENSE that is included with this distribution.
//*************************************************************************/

//version history
//1.00 2026-11-30 first version. Agent mode for driving Irena / Nika / Indra from AI agents
//     through the Igor Pro MCP server. See Planning/AGENT_CONTROL_PLAN.md.
//1.01 2026-11-30 added IN2G_AgentNote and IN2G_AgentNoDialog.

//=======================================================================================
// Agent mode — what and why
//=======================================================================================
// The packages were written for humans: DoAlert, DoPrompt, PauseForUser, Abort "message"
// and file dialogs all wait for a click. Called through the Igor Pro MCP server they block
// the agent until a human closes the dialog (verified 2026-11-30: even Abort "msg" pops a
// blocking alert, and try/catch does not prevent it).
//
// Igor cannot tell whether a call came from MCP, so the agent switches agent mode on
// explicitly:   IN2G_SetAgentMode(1)
// In agent mode the wrappers below never show a dialog. They print a line starting with
// AGENT_ to the history (the MCP call returns the history) and append it to the text wave
// root:Packages:AgentMode:Messages, which the agent reads with IN2G_AgentMessages().
//
// Public API (call IN2G_AgentHelp() for a summary an agent can read):
//   IN2G_SetAgentMode(on)              switch on/off, returns previous state
//   IN2G_AgentMode()                   1 if agent mode is on
//   IN2G_Alert(type, msg [,title, agentAnswer])   replaces DoAlert, returns 1/2/3 like V_flag
//   IN2G_Abort(msg)                    replaces Abort "msg"
//   IN2G_AgentSkipDialog(kind, title, note)       guard for DoPrompt / PauseForUser sites
//   IN2G_AgentNote(title, msg)         log something the code handles silently (agent mode only)
//   IN2G_AgentNoDialog(title)          abort in agent mode before a dialog with no safe default
//   IN2G_AgentRequireFile(pathName, fileName [,what])  guard before file opens
//   IN2G_AgentRequirePath(pathName [,what])        guard before NewPath/folder pickers
//   IN2G_AgentPresetAnswer(matchStr, answer)       pre-answer yes/no questions
//   IN2G_AgentMessages([clear]) / IN2G_AgentClearMessages() / IN2G_AgentStatus()
//
// Safety: the flag is never saved in an experiment file. BeforeExperimentSaveHook clears it
// before the save and restores it right after (Execute/P), so an experiment saved by an agent
// opens with normal dialogs for a human. Debugger settings are switched off in agent mode
// (the debugger would block the agent) and restored when agent mode is switched off, before a
// new experiment is opened, and before Igor quits.

static StrConstant ksAgentFolder = "root:Packages:AgentMode"
static Constant kMaxMessages = 1000

//=======================================================================================
// Switching agent mode
//=======================================================================================

// Returns 1 if agent mode is on. Cheap; never creates anything.
Function IN2G_AgentMode()
	NVAR/Z enabled = root:Packages:AgentMode:Enabled
	return NVAR_Exists(enabled) && enabled != 0
End

// Switch agent mode on (1) or off (0). Returns the previous state.
// On: dialogs are replaced by AGENT_ messages, the debugger is switched off.
// Off: debugger settings are restored. Messages are kept until cleared.
Function IN2G_SetAgentMode(on)
	Variable on

	Variable wasOn = IN2G_AgentMode()
	DFREF dfr = IN2AgentSupport#AgentDFR()
	NVAR enabled = dfr:Enabled
	if(on && !wasOn)
		IN2AgentSupport#SaveAndDisableDebugger()
		enabled = 1
		Printf "AGENT_MODE on: Irena/Nika/Indra dialogs are suppressed and logged. Read them with IN2G_AgentMessages().\r"
	elseif(!on && wasOn)
		enabled = 0
		IN2AgentSupport#RestoreDebugger()
		Printf "AGENT_MODE off: normal dialogs restored.\r"
	endif
	return wasOn
End

//=======================================================================================
// Dialog wrappers
//=======================================================================================

// Replacement for DoAlert. Returns what DoAlert puts in V_flag: 1 = OK/Yes, 2 = No, 3 = Cancel.
//   alertType   0 = OK, 1 = Yes/No, 2 = Yes/No/Cancel (same as DoAlert)
//   msg         alert text
//   title       optional, same as DoAlert/T
//   agentAnswer optional, answer used in agent mode for alertType 1/2 when no preset matches.
//               Each call site chooses the SAFE answer (e.g. "Overwrite?" -> 2 = No).
// Agent mode: no dialog. Type 0 is logged and returns 1. Type 1/2 uses, in this order, a preset
// from IN2G_AgentPresetAnswer, then agentAnswer; with neither it aborts with an explanation
// instead of guessing.
// Call sites: info alerts as a statement, IN2G_Alert(0, "msg"); questions as
// V_flag = IN2G_Alert(1, "msg", title="...", agentAnswer=2) so the code after keeps working.
Function IN2G_Alert(alertType, msg, [title, agentAnswer])
	Variable alertType
	String msg, title
	Variable agentAnswer

	if(ParamIsDefault(title))
		title = ""
	endif
	if(!IN2G_AgentMode())
		if(strlen(title) > 0)
			DoAlert/T=title alertType, msg
		else
			DoAlert alertType, msg
		endif
		return V_flag
	endif

	String where = IN2AgentSupport#CallerLocation()
	if(alertType == 0)
		IN2AgentSupport#AddMessage("ALERT", where, title, msg, "")
		return 1
	endif

	Variable maxAnswer = (alertType == 1) ? 2 : 3
	String source = "preset"
	Variable answer = IN2AgentSupport#PresetAnswerFor(title, msg)
	if(numtype(answer) != 0)
		if(ParamIsDefault(agentAnswer))
			IN2AgentSupport#AddMessage("QUESTION", where, title, msg, "unanswered")
			IN2AgentSupport#AddMessage("ABORT", where, "", "Question needs an answer in agent mode. Pre-answer it with IN2G_AgentPresetAnswer(\"*<part of the question>*\", 1 for Yes, 2 for No, 3 for Cancel) and call again.", "")
			Abort
		endif
		answer = agentAnswer
		source = "default"
	endif
	if(answer < 1 || answer > maxAnswer || answer != round(answer))
		IN2AgentSupport#AddMessage("ABORT", where, title, "Invalid agent answer " + num2str(answer) + " for: " + msg, "")
		Abort
	endif
	IN2AgentSupport#AddMessage("QUESTION", where, title, msg, IN2AgentSupport#AnswerName(answer) + " (" + source + ")")
	return answer
End

// Replacement for Abort "message". Normal mode: Abort msg (same alert as before).
// Agent mode: logs AGENT_ABORT with the message and calling location, then aborts silently.
// Note for agents: a silent Abort comes back from MCP call_function as value NaN, NOT as an
// error. The AGENT_ABORT line in the returned history is the signal.
Function IN2G_Abort(msg)
	String msg

	if(IN2G_AgentMode())
		IN2AgentSupport#AddMessage("ABORT", IN2AgentSupport#CallerLocation(), "", msg, "")
		Abort
	endif
	if(strlen(msg) > 0)
		Abort msg
	endif
	Abort
End

// Guard for DoPrompt and PauseForUser sites. Returns 1 (and logs) in agent mode, 0 otherwise.
//   kind  short label, e.g. "PROMPT" or "PAUSE"
//   title dialog title, so the agent can recognize it
//   note  what the code does instead, e.g. "kept current values: Qmin=0.001"
// Use:
//   if(!IN2G_AgentSkipDialog("PROMPT", "New folder name", "using " + newName))
//       Prompt ... ; DoPrompt ...
//   endif
Function IN2G_AgentSkipDialog(kind, title, note)
	String kind, title, note

	if(!IN2G_AgentMode())
		return 0
	endif
	IN2AgentSupport#AddMessage("SKIPPED_" + UpperStr(kind), IN2AgentSupport#CallerLocation(), title, note, "")
	return 1
End

// Guard before a DoPrompt / PauseForUser that has no safe automatic answer. Normal mode: does
// nothing. Agent mode: aborts and names the dialog, so the agent knows which step needs a human
// (or which globals to set and which agent-safe call to use instead).
Function IN2G_AgentNoDialog(title)
	String title

	if(IN2G_AgentMode())
		IN2AgentSupport#AddMessage("ABORT", IN2AgentSupport#CallerLocation(), title, "This step needs a dialog that is not available in agent mode. Set the needed globals and use an agent-safe call (see the skill), or ask the user to do this step in Igor.", "")
		Abort
	endif
End

// Tells the agent about something the code handles silently (e.g. a sample skipped because
// its file is missing). Agent mode: logs AGENT_NOTE. Normal mode: does nothing, so humans
// see exactly what they saw before.
Function IN2G_AgentNote(title, msg)
	String title, msg

	if(IN2G_AgentMode())
		IN2AgentSupport#AddMessage("NOTE", IN2AgentSupport#CallerLocation(), title, msg, "")
	endif
End

// Guard before HDF5OpenFile / LoadWave / ImageLoad / Open when the file name came from a
// user setting. Those operations show an Open File dialog when the file is missing (even
// HDF5OpenFile/Z), which blocks an agent. Normal mode: does nothing and returns 1, so a human
// still gets the dialog. Agent mode: aborts with a clear message when the file is missing.
//   pathName symbolic path name, or "" when fileName is a full path
Function IN2G_AgentRequireFile(pathName, fileName, [what])
	String pathName, fileName, what

	if(!IN2G_AgentMode())
		return 1
	endif
	if(ParamIsDefault(what))
		what = "file"
	endif
	String where = IN2AgentSupport#CallerLocation()
	if(strlen(pathName) > 0)
		PathInfo $pathName
		if(V_flag == 0)
			IN2AgentSupport#AddMessage("ABORT", where, "", "Symbolic path '" + pathName + "' for " + what + " does not exist. Create it with NewPath/O " + pathName + ", \"<folder>\" and call again.", "")
			Abort
		endif
		if(strlen(fileName) == 0)
			IN2AgentSupport#AddMessage("ABORT", where, "", "No file name given for " + what + " (path " + pathName + ").", "")
			Abort
		endif
		GetFileFolderInfo/P=$pathName/Q/Z=1 fileName
	else
		if(strlen(fileName) == 0)
			IN2AgentSupport#AddMessage("ABORT", where, "", "No file name given for " + what + ".", "")
			Abort
		endif
		GetFileFolderInfo/Q/Z=1 fileName
	endif
	if(V_flag != 0 || V_isFile == 0)
		IN2AgentSupport#AddMessage("ABORT", where, "", "File for " + what + " not found: " + fileName + SelectString(strlen(pathName) > 0, "", " in path " + pathName), "")
		Abort
	endif
	return 1
End

// Guard before code that would show a folder picker (NewPath without a folder, Open/D ...).
// Normal mode: returns 1 when the path exists, 0 when it does not (the caller then shows its
// dialog as before). Agent mode: aborts with instructions when the path does not exist.
Function IN2G_AgentRequirePath(pathName, [what])
	String pathName, what

	if(ParamIsDefault(what))
		what = "data folder"
	endif
	PathInfo $pathName
	if(V_flag != 0)
		return 1
	endif
	if(!IN2G_AgentMode())
		return 0
	endif
	IN2AgentSupport#AddMessage("ABORT", IN2AgentSupport#CallerLocation(), "", "Symbolic path '" + pathName + "' (" + what + ") is not set. Create it with NewPath/O " + pathName + ", \"<folder>\" and call again.", "")
	Abort
End

//=======================================================================================
// Agent-facing helpers: presets, messages, status, help
//=======================================================================================

// Pre-answer yes/no questions asked through IN2G_Alert in agent mode.
//   matchStr  wildcard pattern (stringmatch, case-insensitive) tested against "title: message"
//   answer    1 = Yes, 2 = No, 3 = Cancel; 0 removes the pattern
// Presets stay until removed or IN2G_AgentClearPresets() is called. Returns number of presets.
Function IN2G_AgentPresetAnswer(matchStr, answer)
	String matchStr
	Variable answer

	DFREF dfr = IN2AgentSupport#AgentDFR()
	WAVE/T patterns = dfr:PresetPatterns
	WAVE answers = dfr:PresetAnswers
	Variable i
	for(i = numpnts(patterns) - 1; i >= 0; i -= 1)
		if(cmpstr(patterns[i], matchStr) == 0)
			DeletePoints i, 1, patterns, answers
		endif
	endfor
	if(answer >= 1 && answer <= 3)
		Variable n = numpnts(patterns)
		Redimension/N=(n + 1) patterns, answers
		patterns[n] = matchStr
		answers[n] = answer
	endif
	return numpnts(patterns)
End

Function IN2G_AgentClearPresets()
	DFREF dfr = IN2AgentSupport#AgentDFR()
	WAVE/T patterns = dfr:PresetPatterns
	WAVE answers = dfr:PresetAnswers
	Redimension/N=0 patterns, answers
End

// Returns the collected AGENT_ messages, one per line ("\n" separated), oldest first.
// clear=1 empties the log after reading.
Function/S IN2G_AgentMessages([clear])
	Variable clear

	DFREF dfr = IN2AgentSupport#AgentDFR()
	WAVE/T messages = dfr:Messages
	String result = ""
	Variable i
	for(i = 0; i < numpnts(messages); i += 1)
		result += messages[i] + "\n"
	endfor
	if(!ParamIsDefault(clear) && clear)
		Redimension/N=0 messages
	endif
	return result
End

Function IN2G_AgentClearMessages()
	DFREF dfr = IN2AgentSupport#AgentDFR()
	WAVE/T messages = dfr:Messages
	Redimension/N=0 messages
End

// Keyword list, e.g. "AgentMode:1;Messages:3;Aborts:1;Presets:0;"
Function/S IN2G_AgentStatus()
	DFREF dfr = IN2AgentSupport#AgentDFR()
	WAVE/T messages = dfr:Messages
	WAVE/T patterns = dfr:PresetPatterns
	Variable i, aborts = 0
	for(i = 0; i < numpnts(messages); i += 1)
		aborts += StringMatch(messages[i], "* AGENT_ABORT *")		// lines start with a time stamp
	endfor
	String status = ""
	status = ReplaceNumberByKey("AgentMode", status, IN2G_AgentMode())
	status = ReplaceNumberByKey("Messages", status, numpnts(messages))
	status = ReplaceNumberByKey("Aborts", status, aborts)
	status = ReplaceNumberByKey("Presets", status, numpnts(patterns))
	return status
End

// Short usage summary for an agent.
Function/S IN2G_AgentHelp()
	String s = ""
	s += "Irena/Nika/Indra agent mode (IN2_AgentSupport.ipf).\n"
	s += "1. IN2G_SetAgentMode(1) before anything else. Dialogs are then suppressed and logged.\n"
	s += "2. After each call read the history for lines starting with AGENT_. AGENT_ABORT means the operation stopped; "
	s += "a silent abort returns NaN from call_function, not an error.\n"
	s += "3. IN2G_AgentMessages(clear=1) returns and clears the log. IN2G_AgentStatus() gives counts.\n"
	s += "4. Yes/No questions use a safe default chosen by the code, or abort when there is none. "
	s += "To give a different answer, IN2G_AgentPresetAnswer(\"*words from question*\", 1=Yes/2=No/3=Cancel), then call again.\n"
	s += "5. AGENT_SKIPPED_PROMPT means a DoPrompt was skipped and current values were used; set the package globals first. "
	s += "AGENT_NOTE reports something handled silently, e.g. a sample skipped because its file is missing.\n"
	s += "6. IN2G_SetAgentMode(0) at the end restores dialogs and debugger settings. Agent mode is never saved in the experiment file.\n"
	return s
End

//=======================================================================================
// Internals
//=======================================================================================

// Creates (if needed) and returns root:Packages:AgentMode with all its globals.
static Function/DF AgentDFR()
	NewDataFolder/O root:Packages
	NewDataFolder/O root:Packages:AgentMode
	DFREF dfr = root:Packages:AgentMode
	NVAR/Z enabled = dfr:Enabled
	if(!NVAR_Exists(enabled))
		Variable/G dfr:Enabled = 0
	endif
	NVAR/Z savedDbg = dfr:DebuggerSaved
	if(!NVAR_Exists(savedDbg))
		Variable/G dfr:DebuggerSaved = 0
		Variable/G dfr:DbgEnable = 0
		Variable/G dfr:DbgOnError = 0
		Variable/G dfr:DbgOnAbort = 0
		Variable/G dfr:DbgNVARChecking = 0
	endif
	WAVE/T/Z messages = dfr:Messages
	if(!WaveExists(messages))
		Make/O/T/N=0 dfr:Messages
	endif
	WAVE/T/Z patterns = dfr:PresetPatterns
	if(!WaveExists(patterns))
		Make/O/T/N=0 dfr:PresetPatterns
		Make/O/N=0 dfr:PresetAnswers
	endif
	return dfr
End

// Logs one message: prints it to history and appends it to the Messages wave.
static Function AddMessage(kind, where, title, msg, answer)
	String kind, where, title, msg, answer

	DFREF dfr = AgentDFR()
	WAVE/T messages = dfr:Messages
	String line = "AGENT_" + kind + " "
	if(strlen(title) > 0)
		line += "[" + OneLine(title) + "] "
	endif
	line += OneLine(msg)
	if(strlen(answer) > 0)
		line += " -> " + answer
	endif
	if(strlen(where) > 0)
		line += "  {" + where + "}"
	endif
	Printf "%s\r", line
	Variable n = numpnts(messages)
	if(n >= kMaxMessages)
		DeletePoints 0, n - kMaxMessages + 1, messages
		n = numpnts(messages)
	endif
	Redimension/N=(n + 1) messages
	messages[n] = Secs2Time(DateTime, 3) + " " + line
End

static Function/S OneLine(str)
	String str
	str = ReplaceString("\r\n", str, " | ")
	str = ReplaceString("\r", str, " | ")
	str = ReplaceString("\n", str, " | ")
	return str
End

// "Function, File.ipf:line" of the package code that called the public wrapper.
// Stack (last items): ...;<package function>;<public wrapper>;CallerLocation
static Function/S CallerLocation()
	String stack = GetRTStackInfo(3)
	Variable n = ItemsInList(stack)
	if(n < 3)
		return "command line"
	endif
	String entry = StringFromList(n - 3, stack)
	String routine = StringFromList(0, entry, ",")
	String file = StringFromList(1, entry, ",")
	Variable line = str2num(StringFromList(2, entry, ","))
	if(numtype(line) == 0)
		return routine + ", " + file + ":" + num2istr(line + 1)
	endif
	return routine
End

static Function PresetAnswerFor(title, msg)
	String title, msg

	DFREF dfr = AgentDFR()
	WAVE/T patterns = dfr:PresetPatterns
	WAVE answers = dfr:PresetAnswers
	String text = title + ": " + msg
	Variable i
	for(i = 0; i < numpnts(patterns); i += 1)
		if(StringMatch(text, patterns[i]))
			return answers[i]
		endif
	endfor
	return NaN
End

static Function/S AnswerName(answer)
	Variable answer
	switch(answer)
		case 1:
			return "Yes"
		case 2:
			return "No"
		case 3:
			return "Cancel"
	endswitch
	return num2str(answer)
End

static Function SaveAndDisableDebugger()
	DFREF dfr = AgentDFR()
	NVAR saved = dfr:DebuggerSaved
	NVAR dbgEnable = dfr:DbgEnable
	NVAR dbgOnError = dfr:DbgOnError
	NVAR dbgOnAbort = dfr:DbgOnAbort
	NVAR dbgNVAR = dfr:DbgNVARChecking
	DebuggerOptions
	dbgEnable = V_enable
	dbgOnError = V_debugOnError
	dbgOnAbort = V_debugOnAbort
	dbgNVAR = V_NVAR_SVAR_WAVE_Checking
	saved = 1
	DebuggerOptions enable=0
End

static Function RestoreDebugger()
	NVAR/Z saved = root:Packages:AgentMode:DebuggerSaved
	if(!NVAR_Exists(saved) || !saved)
		return 0
	endif
	DFREF dfr = root:Packages:AgentMode
	NVAR dbgEnable = dfr:DbgEnable
	NVAR dbgOnError = dfr:DbgOnError
	NVAR dbgOnAbort = dfr:DbgOnAbort
	NVAR dbgNVAR = dfr:DbgNVARChecking
	if(dbgEnable)
		DebuggerOptions enable=1, debugOnError=dbgOnError, debugOnAbort=dbgOnAbort, NVAR_SVAR_WAVE_Checking=dbgNVAR
	else
		DebuggerOptions enable=0
	endif
	saved = 0
	return 1
End

// Called through Execute/P after a save that cleared the flag. Keeps the experiment's
// "unmodified" state if setting the flag back is the only change.
static Function RestoreAgentModeAfterSave()
	NVAR/Z enabled = root:Packages:AgentMode:Enabled
	if(!NVAR_Exists(enabled))
		return 0
	endif
	ExperimentModified
	Variable wasModified = V_flag
	enabled = 1
	if(!wasModified)
		ExperimentModified 0
	endif
	return 1
End

//=======================================================================================
// Hooks: never save agent mode in an experiment, restore the debugger
//=======================================================================================

static Function BeforeExperimentSaveHook(refNum, fileNameStr, pathNameStr, fileTypeStr, fileCreatorStr, fileKind)
	Variable refNum, fileKind
	String fileNameStr, pathNameStr, fileTypeStr, fileCreatorStr

	if(IN2G_AgentMode())
		NVAR enabled = root:Packages:AgentMode:Enabled
		enabled = 0
		Execute/P/Q "IN2AgentSupport#RestoreAgentModeAfterSave()"
	endif
	return 0
End

static Function IgorBeforeNewHook(igorApplicationNameStr)
	String igorApplicationNameStr

	if(IN2G_AgentMode())
		RestoreDebugger()
	endif
	return 0
End

static Function IgorBeforeQuitHook(unsavedExp, unsavedNotebooks, unsavedProcedures)
	Variable unsavedExp, unsavedNotebooks, unsavedProcedures

	if(IN2G_AgentMode())
		RestoreDebugger()
	endif
	return 0
End
