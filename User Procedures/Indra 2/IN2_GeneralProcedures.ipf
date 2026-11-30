#pragma rtGlobals=2		// Use modern global access method.
#pragma version = 2.38
#pragma IgorVersion = 9.04

#include "IN2_AgentSupport", version>=1.00		//agent mode: dialog/abort wrappers for AI agents (IN2G_Alert, IN2G_Abort, ...)

//control constants
constant IrenaDebugLevel=1
//1 for little debug
//5 to get name of each function entered. For now in general Procedures. using ////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
constant RequiredMinScreenHeight=790
constant RequiredMinScreenWidth = 1200 
constant MaxGraphWidthAllowed = 1920
constant MaxGraphHeightAllowed = 1050
constant FillGraphVerticalRatio = 0.9
constant FillGraphHorizontalRatio = 0.8
Constant TypicalPanelHorizontalSize = 350

   //For releases uncomment the next line and set to correct version number:
//Strconstant ManualVersionString = "en/1.4/"					//1.4 is December2018 release
//Strconstant ManualVersionString = "en/1.5.1/"				//this was for September2020 release. 
Strconstant ManualVersionString = "en/1.7.0/"				   //Cleaned up manuals for 2026 release.  
//*** For development version uncomment next line, it points to latest (development) version of manuals:
//Strconstant ManualVersionString = "en/latest/"		//this is for beta version, so it sees current version of manual. 
strconstant strConstVerCheckwwwAddress="https://usaxs.xray.aps.anl.gov/staff/jan-ilavsky/IrenaNikaRecords/VersionCheck.php?"
//replaced with root:Packages:IrenaConfigFolder:UseUserNameString
// Names handling: 
//  IN2G_ReturnUserSampleName(FolderPathToData) returns name, either folder name or content of UserName string
//  IN2G_CreateUserName(NameIn,MaxShortLength, MakeUnique, FolderWaveStrNum) returns name for specific element
//Igor 9 handling:
// disabled IN2G_CheckScreenSize, not needed since IP9 can scale panels down. 
//  
//*************************************************************************\
//* Copyright (c) 2005 - 2026, Argonne National Laboratory
//* This file is distributed subject to a Software License Agreement found
//* in the file LICENSE that is included with this distribution. 
//*************************************************************************/
//
//2.38 includes IN2_AgentSupport.ipf (agent mode: IN2G_SetAgentMode, IN2G_Alert, IN2G_Abort, ...) for AI agents via the Igor MCP server (11/2026).
//2.37 IN2G_RebinLogData: optional Wwindow (FX4 smoothing window); with isFX4 the bin error counts only
//     independent points, RMS/sqrt(max(n/meanWindow,1)) (Matilda 11/2026).
//2.34 added IN2G_CorMapScore(measuredW, modelW, uncertaintyW) — returns C/log₂(N) similarity score (Franke & Jeffries 2010)
//2.33	upgrade to IP9, remvoe some older code not needed
//2.32 fix IP8.x bug
//2.31 fix IN2G_AddWaveStatistics to write statistics data in Y wave data folder. 
//2.30 added IN2G_Find2DDataInFolderTree, needed to search for 2D images in imported HDF5 folder tree. 
//2.29 Fixed IN2G_BrowserDuplicateItem() to handle liberal names. 
//2.28 Added to IP9 right click browser option to duplicate folder or wave (IN2G_BrowserDuplicateItem())
//2.27 added IN2G_ReturnLabelForAxis(WindowName, "bottom|top")
//2.26 disabled IN2G_CheckScreenSize for IP9
//2.25 added IN2G_AddWaveStatistics() to right click TopTrace menu. Adds wave stats results and lines with average, ave+sdev, ave-Sdev
//2.24 new version of IN2G_DuplicateGraphAndData which can copy data with same names. Igor 9 fixes and improvements. 
//2.23 add IN2G_AddButtonsToBrowser(), which calls IN2G_ExtractInfoFromFldrname(). Use: adds button (via hooks functions) tgo DataBrowser and that will extract info from SampleName strings we are using. 
//2.22 minor fix to IN2G_ColorTopGrphRainbow
		//added 	IN2G_RemoveDataFromGraph(topGraphStr = "IRB1_ATSASInterfacePanel#DataDisplay")
		//fix IN2G_ResetSizesForAllPanels so it does not busticate panels which cannot be scaled (Bio tools) and do not have scaling information
		//		improved all panel scaling support, so it now scales embedded graphs.  
		//add IN2G_DuplGraphInPanelSubwndw(String gname)		which recreates graph from panel as separate graph. Return this: DupWindwFromPanel
		//added IN2G_ForceDeleteFolder(fullPathToFolder)	- this is dangerous function which deletes a folder with no questions asked on user computer. Provided by AC from WM. 
		//added IN2G_ConvertTimeStringToSecs(instring) converts various string type times into real time in seconds
//2.21 added bunch of formating tools for graphs:
		//IN2G_OffsetTopGrphTraces(LogXAxis, XOffset ,LogYAxis, YOffset)
		//IN2G_LegendTopGrphFldr(FontSize, MaxItems, UseFolderName, UseWavename)
		//IN2G_VaryLinesTopGrphRainbow(LineThickness, varyLines)
		//IN2G_VaryMarkersTopGrphRainbow(UseOpenSYmbols, SymbolSize, SameSymbol)
		//IN2G_ColorTopGrphRainbow()
//2.20 modified IN2G_ConvertDataDirToList to IN2G_ConvertDataDirToListNew and used that. This will break list of spe scans for step scanning and needs to be fixed.
//2.19 Added IN2G_CleanStringForgrep(stringIn) which is used to comment out special characters used in grep, so they can be used as part of names... 
//2.18 modified IN2G_PanelResizePanelSize(s) to move panels in the view if they are due to change of resolution left outside of the view. This may not work well on dual monitor systems, though... 
//2.17 added create ColorScale for USAXS graphs. 
//2.16 Fix IN2G_PanelResizePanelSize to return 0 when handled, seems needed to prevent GUI problems. 
//2.15 minor modification of some functions to speed it up a bit... Added long names warning. 
//2.14 added function IN2G_ReturnUnitsForYAxis(Ywave) which creates units string for Intensity vs Q Intensity axis based on wave note. 
//2.13 Get the Igor8 long files names support sorted out. 
//2.12 redirect to new VersionCheck location.
//2.11 Added IN2G_CreateUserName(NameIn,MaxShortLength, MakeUnique, FolderWaveStrNum) to handle names of different lengts
//		modified IN2G_LegendTopGrphFldr to have max number of items in legend to keep the list under controls. Most code uses 15 at this time. And control if use of folder, wave, or both names. 
//		modified IN2G_ColorTopGrphRainbow to have basic colors for few waves (up to 4). Then colorization as expected.   
//2.10 Modifed startup panel controls to better handle rescaling panels on startup. 
//2.09 fixed errror when both Nika and Irena check for update at the smae time and MeesageFromAuthor is already opened. 
//2.08 Nika removed DoubleClickConverts=root:Packages:Convert2Dto1D:DoubleClickConverts as it is not needed anymore. 
//2.07 ManualVersionNumber modifications for beta versions and release versions. 
//2.06 added IN2G_GetAndDisplayUpdateMessage()
//2.05 added now function to set graph size and more controls for it (constants). IN2G_GetGraphWidthHeight
//2.04 added function to convert Q wave to log-Q wave (IN2G_ConvertTologspacing)
//2.03 added recording to web site with version check. 
//2.02 added overwrite for screen size abort. 
//2.01 added IN2G_ReturnUserSampleName(FolderPathToData)  which returns sample name... 
//2.00 added saving of color table for Nika, requested feature. 
//1.99 added IN2G_ResetPanelSize(PanelName) to rescale panels back to "user size" selected in current Igor experiment. 
//1.98 more changes to screen check, modified the function called by AfterCompileHook functions to provide proper user input for small screens
//1.97 trying to fix checking for small displays on WIndows.
//1.96 added IN2G_OpenNikaWebManual(WhichSpecificPage)
//1.95 added CheckForNewVersion(WhichPackage) which returns - from GitHub - current version of Irena, Nika, Indra (selected by WHichPackage)
//1.94 removed IN2G_PrintDebugWhichProCalled, sped up all code using it. 
//1.93 fix screenresolution check for high res displays
//1.92 added IN2G_CheckForGraphicsSetting() for AfterCompiledHook( ) functions. 
//1.91 add Function/T IN2G_RemoveInvisibleFiles(ListIn)
//1.90 fixed IN2G_ConvertDataDirToList not to fail on qrs data sets which contain "spec" as string in the names. 
//1.89 added IN2G_ListIgorProcFiles(), IN2G_FindVersionOfSingleFile, IN2G_DownloadFile
//1.88 fixes for panel scaling. 
//1.87 added log intensity interpolation function
//1.86 fixes for Package preferences
//1,85 added IN2G_PanelAppendSizeRecordNote, moved whole package preferences to this package and removd use of Nika preferneces. MOved panel scaling here. 
//1.84 added IN2G_ConvertPointToPix and IN2G_ConvertPixToPoint
//1.83 moved structure IrenaPanelDefaults from Irena since it is shared...GUI controls. 
//1.82 added IN2G_CloneWindow function
//1.81 added ////IN2G_PrintDebugStatement, fixed some unresolved dependencies. 
//1.80 added conversions between TTH, Q, and D in form of following functions: IN2G_COnvertQtoD etc. All take Thing to convert (e.g. Q) and wavelength (for uniformity, not used for Q-D). 
//     also added InsertSUbwindow to GraphMarquee and Color Traces to Graph menu. Added some xml functions I needed.  
//1.79 added IN2G_LegendTopGrphFldr(FontSize)
//1.78 added Function/S IN2G_CreateUniqueFolderName(InFolderName)	//takes folder name and returns unique version if needed
//       added IN2G_RemoveNaNsFrom7Waves
//1.77 minor change in CheckScreenSize function
//1.76 removed Exectue as prep for Igor 7
//1.75 removed wave/d, Function/d and variable/d. Obsolete
//1.74 added IN2G_EstimateFolderSize(FolderName)
//1.73 added IN2G_CheckForSlitSmearedRange() which checks if the slit smearing Qmax > 3*Slit length
//1.72 updated log rebinning search for parameters using Optimize. Much better... 
//1.71 added new log-rebinning routine using IgorExchange version of the code. Need to update other code topp use it. Modified to use standard error of mean. 
//1.70 added ANL copyright
//1.69 modified IN2G_roundToUncertainity to handle very small numbers. 
//1.86 added for log rebining functions tool to find start value to match minimum step. 
//1.67 added ZapNonLetterNumStart(strIN) which removes any non letter, non number start of the string for ASCII importer.
//1.66 Spline smoothing changed to use FREE waves. Changed direction of panel content move buttnos. 
//1.65 changed back to rtGlobals=2, need to check code much more to make it 3
//1.64 added checkbox, checkbox procedure and scrolling hook function for panels, fixed another indexes running out
//1.63 changed to rtGlobals=3
//1.62 added IN2G_roundToUncertainity(val, uncert,N)	 to prepare presentation of results with uncertainities for graphs and notebooks
//1.61 fixed IN2G_ReturnExistingWaveName to work wityh liberal names
//1.60 added IN2G_ReturnExistingWaveNameGrep
//1.59 added IN2G_ColorTopGrphRainbow()
//1.58 adds function to find different elements between two text waves
//1.57 speed up some of the functions
//1.56 added removeNaNs from 6 waves
//1.55 removed CursorMovedHook function and converted when needed to WindowHookFunctions
//1.54 optimization of some proceudres to gain speed. 12/10/2010, changed IN2G_FindFolderWithWaveTypes, 

//This is file containing genrally useful functions, which are used by two major packages - Indra 2 and Irena,
// and various other Igor projects I wrote. This file should bve fully backward compatible, please check that you have 
//the appropriate version available. If not, please get latest version from www.uni.aps.anl.gov/~ilavsky or
// e-mail me: ilavsky@aps.anl.gov.

//This is list of procedures with short description. 
//IN2G_DuplGraphInPanelSubwndw(String gname)		which recreates graph from panel as separate graph. Return this: DupWindwFromPanel
//
//IN2G_ForceDeleteFolder(fullPathToFolder)	- this is dangerous function which deletes a folder with no questions asked on user computer. Provided by AC from WM. 
//
//IN2G_ConvertTimeStringToSecs(instring)		-- return time in seconds from those formats below. Can be extended if needed. 
//							ISO format, without time zone String instring	// format     2013-10-02T01:22:35  (the seconds are optional)
//							YYYY-MM-DD hh:mm,     //"2019-06-20 13:44:26.555304"
//							Fri Jun 21 00:28:59 2019
//
//IN2G_RemoveDataFromGraph(topGraphStr = "IRB1_ATSASInterfacePanel#DataDisplay")		
//					removes all data from a graph, cleans it up. Needed for graphs in inserts of panesl
//
//IN2G_DuplGraphInPanelSubwndw(String gname)	
//					recreates graph from panel as separate graph. New graph name is subwindown name. 
//
//IN2G_ForceDeleteFolder(fullPathToFolder) 
//						this is dangerous function which deletes a folder with no questions asked on user computer. Provided by AC from WM. 
//Function IN2G_FindAVailableResultsGen(StringName, Foldername)
//			returns next available _XY number for results generation
//Function/T IN2G_ConvTextWaveToStringList(txWvIn)
//			this takes text wave and converts to list
//
//Function IN2G_DuplGraphInPanelSubwndw(String gname)
//    Recreates graph embedded in panel with name DupWindwFromPanel()
//		use: IN2G_DuplGraphInPanelSubwndw("IRB1_PDDFInterfacePanel#PDFDisplay")
//
//IN2G_ConvertTologspacing (qwave) converts Q wave in range of Qmin-Qmax to log spacing
//
//IN2G_ListIgorProcFiles()
//		lists procedure files for version checking. 
//IN2G_FindVersionOfSingleFile, IN2G_DownloadFile
//		functions supporting version checking
//
//IN2G_CreateUserName(NameIn,MaxShortLength, MakeUnique, FolderWaveStrNum)    returns string of length which user wants - and is Igor 8 aware, 
//			FolderWaveStrNum - 11 for folder, 1 for wave, 3 for string 4 for number
//
//Function/S IN2G_CreateUniqueFolderName(InFolderName)	//takes folder name and returns unique version if needed
//	string InFolderName										//this will take root:Packages:SomethingHere and will make SomethingHere unique if necessary. 
//Function IN2G_CheckForSlitSmearedRange(slitSmearedData,Qmax, SlitLength)
//   aborts execution with errro message if qmax < 3* slit length for slit smerared data
//
//Functions IN2G_startOfxmltag and IN2G_XMLtagContents are for reading xml files as text. From Jon Tischler. 
//
//Function IN2G_num2StrFull creates string with many more digits than built in function. From Jon Tischler. 
//
//IN2G_CloneWindow will clone current window (Graph or Table) and save separately the data and create a new graph. 
//   	Can be used when user wants to preserve existing Graph or Table for future use and is worried that Irena/Nika will destroy the data at some point. 
//
//Function IN2G_RebinLogData(Wx,Wy,NumberOfPoints,MinStep,[Wsdev,Wxwidth,W1, W2, W3, W4, W5])
//  Rebins data (x,y.etc) on log scale optionally with enforcing minimum step size. 
//
//Function IN2G_ScrollHook(info)
//  Should make panels scrollable, will need to test. 
//
//Function IN2G_FindInRecreation(WInRecIn, keyToFind)
//	takes widnow recreation and returns line with the keyToFind. Tested for margins...
//
//IN2G_AppendAnyText
//	checks for definitions and existence of logbook and appends the text to the end of the logbook
//	
//IN2G_AppendNoteToAllWaves(key,value)
//	appends (or replaces) key:value (str) pair to all waves in the folder
//	
// IN2G_AppendNoteToListOfWaves(ListOfWaveNames, Key,notetext)	
//	appends (or replaces) key:value (str) pair to waves listed in ListOfWaveNames and present in the folder
//
// IN2G_ReturnExistingWaveName(FolderNm,WaveMatchStr)
// IN2G_ReturnExistingWaveNameGrep(FolderNm,RegEx)
//	text function which returns either full string for wave name, if it exists in the folder probed or empty string if wave does not exist.
//
//IN2G_AppendorReplaceWaveNote(WaveNm,Key,Value)
//	Appends or replaces in note for wave $Wavename the key:Value
//
//IN2G_AppendStringToWaveNote(WaveNm,Str)		
//	this will append or replace new string with Keyword-list note to wave
//	
//IN2G_AutoAlignGraphAndPanel
//	Aligns next to each other graph (left) and panel (right)
//IN2G_AutoAlignPanelAndGraph()
//  Aligns next to each other panel (left) and graph(right)
//	
//IN2G_BasicGraphStyle
//	My basic graph style used in these macros. May be made later platform specific...
//	
//IN2G_CleanupFolderOfWaves
//	Deletes waves with names starting on fit_ and W_, which are used by Igor fitting routines
//	
//IN2G_CleanStringForgrep(stringIn)	
// Comments out special grep characters so they can be used in names. 
//
//IN2G_ConvertDataDirToList(str)
//	Converts string returned by FolderDirectory function into list of folders. Meant for directories of specXX types...
//	
//IN2G_CreateListOfItemsInFolder(datafolder, itemtype)
//	Generates list of items in directory specified. 1-directories, 2-waves, 4 - variables, 8- strings
//	
//Function/S IN2G_Find2DDataInFolderTree(StartPath) 
// finds 2 or 3D waves in folder tree, use to search for images in imported HDF5 data folder. 
//
//IN2G_FindFolderWithWaveTypes(startDF, levels, WaveTypes, LongShortType)
//	Returns list of folders with waves of given type. Long (1) type is full path, short (0) is  only folder names.

//IN2G_NewFindFolderWithWaveTypes(startDF, levels, WaveTypes, LongShortType)
//	Returns list of folders with waves of given type. Long (1) type is full path, short (0) is  only folder names. For one type, but should be faster then the old one... May behave differently.

//	 
//IN2G_FindFolderWithWvTpsList(startDF, levels, WaveTypes, LongShortType)
//	Returns list of folders with waves of given type - but takes list of wave types, separated by ";" or ",". Long (1) type is full path, short (0) is  only folder names.

//	 
//IN2G_FixTheFileName
//	Fixes file names from known info in the folder. May need tweaking for this version of Indra.
//
//IN2G_GetMeListOfEPICSKeys
//	Returns list of "useful" - UPD related - keywords used by spec...
//	
//IN2G_GetMeMostLikelyEPICSKey(str)
//	Returns list of EPICS keywords closest to str.
//	
//IN2G_KillAllGraphsAndTables
//	Kills all of the graphs and tables.
//	
//IN2G_KillGraphsAndTables
//	Kills top graph and, if exists, panel for UPD control.
//	
//IN2G_KillTopGraph
//	Name says it all...
//	
//IN2G_RemovePointWithCursorA
//	Sets point with cursor A to NaN, for R  wave creation also sets USAXS_PD point to NaN, to work with change of UPD parameters.
//
//IN2G_ReplaceColons(str)
//	Returns string with : replaced by _. 
//
//IN2G_ReplaceOrChangeList(MyList,Key,NewValue)
//	Returns MyList after replacing - or appending if needed - pair Key:NewValue
//
//IN2G_ResetGraph
//	Basically ctrl-A for graph. Users convenience...
//	
//IN2G_ReversXAxis
//	Guess what...
//	
//IN2G_ScreenWidthHeight(width/height)
//	Returns number such, that - independent on platform and screen resolution - the size of graph can be set in %. Use after multiplying by proper % size (60 for 60%).
//	
//IN2G_WindowTitle(WindowsName)
//	Returns WindowTitle of the WindowName.
//
//IN2G_RemoveNaNsFrom3Waves(Wv1,wv2,wv3)
//	Removes NaNs from 3 waves, used to clean NaNs from waves before desmearing etc.
//
//IN2G_RemoveNaNsFrom2Waves(Wv1,wv2)
//	Removes NaNs from 2 waves, used to clean NaNs from waves before desmearing etc.
//
//IN2G_RemoveNaNsFrom5Waves(Wv1,wv2,wv3,wv4,wv5)
//	Removes NaNs from 5 waves, used to clean NaNs from waves before desmearing etc.
// available also for 6, and 7 waves with similar names. IN2G_RemoveNaNsFrom7Waves
//
//IN2G_RemNaNsFromAWave(Wv1)	//removes NaNs from 1 wave
//assume same number of points in the waves
//
//IN2G_LogInterpolateIntensity(NewQ,OldQ,Intensity)		
//	Log interpolate Inteity to new Q points while fixing negative values. 
//
//IN2G_ReplaceNegValsByNaNWaves(Wv1,wv2,wv3)		
//	Replaces Negative values in 3 waves by NaNs , assume same number of points
//
//IN2G_GenerateLegendForGraph()
//	generates legend for graph and kills the old one. It uses wave names and waves notes to generate the 
//	proper label. Very useful...
//
//IN2G_ReturnLabelForAxis(GraphName, AxisName) - string function, returns label for graph/axis. Axis can only be bottom/top, if both, "bottom|top"
//
//IN2G_ColorTopGrphRainbow()
//    Colors top graph with rainbow colors
//these are similarly useful graph formating macros:
//IN2G_OffsetTopGrphTraces(LogXAxis, XOffset ,LogYAxis, YOffset)
//IN2G_LegendTopGrphFldr(FontSize, MaxItems, UseFolderName, UseWavename)
//IN2G_VaryLinesTopGrphRainbow(LineThickness, varyLines)
//IN2G_VaryMarkersTopGrphRainbow(UseOpenSYmbols, SymbolSize, SameSymbol)
//
//IN2G_LegendTopGrphFldr(FontSize)
//		Appedn legend containing the last folder name and wave name 
//
//IN2G_CleanupFolderOfGenWaves(fldrname)		
//cleans waves from waves created by generic plot
//
//IN2G_CheckFldrNmSemicolon(FldrName,Include)	
//this function returns string - probably path
//with ending semicolon included or not, depending on Include being 1 (include) and 0 (do not include)	
//
// IN2G_AutoscaleAxisFromZero(which,where)		
//this function autoscales axis from 0, which is "bottom", "left" etc., where is "up" or "down"
//
//IN2G_SetPointWithCsrAToNaN(ctrlname) : Buttoncontrol
//this function sets point with Csr A to Nan
//
//Function IN2G_AppendListToAllWavesNotes(notetext)	
//this function appends or replaces List to wave note  
//
//Function IN2G_WriteSetOfData(which)		
//this procedure saves selected data from current folder
//
//Function IN2G_PasteWnoteToWave(waveNm, textWv)
//this function pastes the content of wave named waveNm into textwave textWv, redimensiones as needed
//used to append the data to exported columns to the end
//
//Function IN2G_UniversalFolderScan(startDF, levels, FunctionName)
//runs Function called in stgring FunctionName in each subfolder of the startDF
//e.g. IN2G_UniversalFolderScan("root:USAXS:", 5, "IN2G_CheckTheFolderName()")
//
//Function IN2G_CheckTheFolderName()
// this function checks the current folder name and compares it with string in the folder
//and then fixes the pointers in the wavenotes
//
//IN2G_TrimExportWaves(Q,I,E)	
//this function trims export I, Q, E waves as required
//curently the two trims are - remove points with Q<0.0002 and with negative intensities
//this function is not used for export of R wave
//
//IN2G_CreateListOfScans(df) 
//this function together with the next behind it creates list of folders in any folder with SpecComments appended, used with 
//converting the scans
//
//Function IN2G_KillWavesFromList(WvList)
//this function kills all waves from list, use ; as list separator, no check for this is done
//
//Function IN2G_KillPanel(ctrlName) : ButtonControl
//this procedure kills panel which it is called from, so I can continue in paused for user procedure
//
//Function IN2G_AppendSizeTopWave(GraphName,BotWave, LeftWave, AxisPosition, LabelPosX, LabelPosY)
//Function IN2G_AppendGuinierTopWave(GraphName,BotWave, LeftWave,AxisPos,LabelX,LabelY)
//this function appends to the log-log graph size indicator. Assume that BotWave is Q vector in A-1
//appends LeftWave to top size axis. Use carefully, will screw up if bottom axis is scaled using axis dialog.

//Math functions for size distributions. All have same basic structure
//Parameters:
//	FD - volumetric size distribution (f(D)
//	Ddist - diameter distribution
//	MinPoint, MaxPoint - point numbers between which integrate (point numbers, not diameters)
//	removeNegs - set ot 1 to set negative diameters to 0, 0 to include them as negative numbers
//Volume Fraction Result is dimensionless
//Function IN2G_VolumeFraction(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Number density Result is in 1/A3
//Function IN2G_NumberDensity(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Specific Surface Result is in A2/A3
//Function IN2G_SpecificSurface(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Volume weighted mean diameter
//Function IN2G_VWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Number weighted mean diameter
//Function IN2G_NWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Volume weighted Standard deviation
//Function IN2G_VWStandardDeviation(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Number weighted Standard deviation
//Function IN2G_NWStandardDeviation(FD,Ddist,MinPoint,MaxPoint, removeNegs)
//
//Function/T IN2G_DivideWithErrors(A1,S1,A2,S2)		divides A1 by A2 ...A1/A2
//Function/T IN2G_MulitplyWithErrors(A1,S1,A2,S2)		A1*A2
//Function/T IN2G_SubtractWithErrors(A1,S1,A2,S2)		A1-A2
//Function/T IN2G_SumWithErrors(A1,S1,A2,S2)			A1+A2
//these functions do math with errors... Return string with first element result and second element error
//Function IN2G_ErrorsForDivision(A1,S1,A2,S2)
//Function IN2G_ErrorsForMultiplication(A1,S1,A2,S2)
//Function IN2G_ErrorsForSubAndAdd(A1,S1,A2,S2)
//these functions return the errors for numerical procedures
//
//Function IN2G_CreateItem(TheSwitch,NewName)
//this function creates strings or variables with the name passed
// TheSwitch =string or variable, NewName is the name for variable or string
//
//Function IN2G_IntegrateXY(xWave, yWave)
//copy of the integration XY proc from Wavemetrics, replaces yWave with it's increasing integral
//Function CursorMovedHook(info)   <<<<< removed in version 1.55 May 8, 2011 to avoid conflicts 
//this function makes various graphs in both Indra and Irena "live"
//
//IN2G_ChangePartsOfString(str,oldpart,newpart)
// this is small function which replaces part of the string (delimiter) with another one (new delimiter) 
//addopted from John Tishler
//IN2G_RemoveExtraQuote(str,starting,Ending)
//this is used to remove extra ' from parts of liberal names so they can be modified and used...
//
//Function IN2G_CheckScreenSize(which,MinVal),     which = height, width, MinVal is in pixles
//this checks for screen size and if the screen is smaller, aborts and returns error message
//  
//
//Function IR1G_UpdateSetVarStep(MyControlName,NewStepFraction)
// changes control step to fraction of the current value
//	
//Function IN2G_FolderSelectPanel(SVARString, TitleString,StartingFolder,FolderOrFile,AllowNew,AllowDelete,AllowRename,AllowLiberal)		
	// 	This is universal widget for programmers to call when user needs to select folder and possibly string/wave/variable name 
	//	User is allowed to manipulate folders and see their content, with functionality close to standard OS widgets
	//
	//	Help:
	//	SVARString 		full name of string (will be created, including folders, if necessary) which will have result in it
	//	TitleString 		Title of the panel which is used, so it can be customized.
	//	StartingFolder	if set to "" current folder is used, otherwise the first folder displayed will be set to this folder (if exists, if not, set to current)
	//
	// 	FolderOrFile 		set  to  0 to get back only folder path
	//					set to 1 if you want folder path and item (string/var/wave) name back. Uniqueness not required. 
	//					set to 2 to get path and UNIQUE item (string/var/wave) name
	//					Path starts from root: folder always!!!
	//	AllowNew		set to 1 to allow user to create new folder
	//	AllowDelete		set to 1 to allow user to delete folder
	//	AllowRename	set to 1 to allow user to rename existing folder

//Function IN2G_InputPeriodicTable(ButonFunctionName, NewWindowName, NewWindowTitleStr, PositionLeft,PositionTop)
//	string ButonFunctionName, NewWindowName, NewWindowTitleStr
//	variable PositionLeft,PositionTop
//	creates periodic table with buttons with element names. 
//	ButonFunctionName is string with button control function, which will be run, when the button is pressed. 
//	NewWindowName is the name of the window to be created (check yourself for uniquness), no spaces here!!!
//	NewWindowTitleStr is title string, spaces are OK
//	PositionLeft,PositionTop  are positions of teh left top corner to position it WRT another windows... 
//
//
//
//Function IN2G_SplineSmooth(n1,n2,xWv,yWv,dyWv,S,AWv,CWv)
//	variable n1,n2,S
//	Wave/Z xWv,yWv,dyWv,AWv,CWv
// 	CWv is optional parameter, if not needed use $"" as input and the function will not complain
// Input data
//	n1, n2 range of data (point numbers) between which to smooth data. Order independent.
//	xWv,yWv,dyWv  input waves. No changes to these waves are made
// 	S - smoothing factor. Range between 1 and 10^32 or so, varies wildly, often around 10^10
//	AWv,CWv	output waves. AWv contains values for points from yWv, CWv contains values needed for interpolation
// 	AWv and CWv are redimensioned to length of yWv and converted to real double precision
// Does the spline smoothing of data. Note, for SAS data you should do smoothing on log(Intensity) vs log(Q)
// move temporary log(intensity) to positive values by adding log(int) minimum...  
// Error: 	Error_log= Int_log*( 1/(Int_Log) - 1/(log(Int+Error)))
//
//
//
//Function/T IN2G_FixWindowsPathAsNeed(PathString,DoubleSingleQuotes, EndingQuotes)
//	string PathString			path from Igor Info on windows: c:program files:Wavemetrics:Igor Pro Folder
//	variable DoubleSingleQuotes, EndingQuotes	//DoubleSingleQuotes = 1 for single, 2 for double, EndingQuotes=1 for ending separator and 0 for none...
//
// IN2G_roundToUncertainity(val, uncert,N)
// returns val rounded to uncertainity with N number of singificant digits. 
// returns string with "val +/- Uncert" 
//
// IN2G_roundSignificant(val,N)
// returns val rounded to number of singificant digits
//
// IN2G_roundDecimalPlaces(val,N)
//returns val rounded to N decimal places (if needed)
//
//Function IN2G_GenerateSASErrors(IntWave,ErrWave,Pts_avg,Pts_avg_multiplier, IntMultiplier,MultiplySqrt,Smooth_Points)
//	wave IntWave,ErrWave
//	variable Pts_avg,Pts_avg_multiplier, IntMultiplier,MultiplySqrt,Smooth_Points
	//this function will generate some kind of SAXS errors using many different methods... 
	// formula E = IntMultiplier * R + MultiplySqrt * sqrt(R)
	// E += Pts_avg_multiplier * abs(smooth(R over Pts_avg) - R)
	// min number of points is 3
	//smooth final error wave, note minimum number of points to use is 2
//
//Function IN2G_printvec(w)
//	prints wave into history area with more sensible format...
//
// IN2G_FindNewTextElements(w1,w2,reswave)   finds different elements between the two text waves, returns reswave with the elements which are NOT 
//    common to the two waves w1 and w2. Takes TEXT waves, reswave is redimensioned 
//IN2G_ConvertPointToPix and IN2G_ConvertPixToPoint
//		convert points to pixels on current platform so scaling panels can be done platform independent. 
//

//*****************************************************************************************************************
//*****************************************************************************************************************
//=======================================================================================
// SECTION: Menu Definitions
//   Adds custom entries to Igor's Macros, GraphMarquee, TracePopup, GraphPopup,
//   and DataBrowserObjectsPopup right-click context menus.
//=======================================================================================
Menu "Macros"
	"Color waves.../1", IN2G_ColorTraces() //Ctrl+1
End

Menu "GraphMarquee"
       "Insert subwindow", IN2G_CreateSubwindowAtMarqee()
End

Menu "TracePopup"
		"Append WaveStats", IN2G_AddWaveStatistics()
      "Save as jpg", IN2G_SaveTopGraphJpg()
      "Save as pxp", IN2G_SaveTopGraphPXP()
end


Menu "GraphPopup"
       "Save as jpg", IN2G_SaveTopGraphJpg()
       "Save as h5xp or pxp", IN2G_SaveTopGraphPXP()
       "Clone this window with data", IN2G_CloneWindow()
       "Make limits Nice", IN2G_MakeGrphLimitsNice()
End


//this is right click Igor 9+ Data Browser functions, so they do not need to be buttons. 

Menu "DataBrowserObjectsPopup", dynamic		
		"--"
		// Only one of these menu items will be visible,
		// depending on whether or not a modifier key is pressed
		// when the menu is first displayed.
		IN2G_Display1vs2MenuString(0),/Q,IN2G_PlotBrowserSelectionXY(0)
		IN2G_Display1vs2MenuString(1),/Q,IN2G_PlotBrowserSelectionXY(1)
		IN2G_Append1vs2MenuString(0),/Q,IN2G_AppendBrowserSelectionXY(0)
		IN2G_Append1vs2MenuString(1),/Q,IN2G_AppendBrowserSelectionXY(1)
		IN2G_ShowTextWaveInfoMenuString(), /Q, IN2G_ExtractInfoFromFldrname()
		IN2G_DisplayDuplicateItemStr(), /Q, IN2G_BrowserDuplicateItem()
		"--"		
End

//=======================================================================================
// SECTION: Data Browser Right-Click Menu Functions
//   Implements DataBrowserObjectsPopup menu items: display/append wave pairs, extract
//   text wave info, duplicate selected folders or waves. Helper functions determine
//   which menu items are visible based on the current Data Browser selection.
//=======================================================================================
//************************************************************************************************
FUnction/S IN2G_DisplayDuplicateItemStr()
	if(strlen(GetBrowserSelection(-1))>0)		//this is cumbersome way to check if DataBrowser exists... hm... 
		String menuText = ""
		String BrowserSelStr = GetBrowserSelection(0)
		string LastFldr
		if(strlen(BrowserSelStr)>0)	
			Wave/Z w=$(BrowserSelStr)
			if(DataFolderExists(BrowserSelStr)||WaveExists(w))
				LastFldr = StringFromList(ItemsInList(BrowserSelStr,":")-1,BrowserSelStr,":")
				sprintf menuText, "Duplicate %s", LastFldr
			endif
		endif
		return menuText	
	endif		
end
//************************************************************************************************
Function IN2G_BrowserDuplicateItem()
	String BrowserSelStr = GetBrowserSelection(0)
	string NewItemNameStr, LastNameStr, OldItemStr, tempStr
	variable OrderNum
	if(strlen(BrowserSelStr)>0)
		Wave/Z w=$(BrowserSelStr)
		if(DataFolderExists(BrowserSelStr))	
			LastNameStr = StringFromList(ItemsInList(BrowserSelStr,":")-1,BrowserSelStr,":")
			NewItemNameStr = RemoveFromList(LastNameStr, BrowserSelStr, ":")+PossiblyQUoteName(IN2G_RemoveExtraQuote(LastNameStr,1,1)+"_dup")
			if(DataFolderExists(NewItemNameStr))
				OrderNum=0
				Do
					tempStr=NewItemNameStr+num2str(OrderNum)
					OrderNum+=1
				while(DataFolderExists(tempStr)&&OrderNum<20)
				if(OrderNum>19)
					IN2G_Alert(0, "Cannot duplicate folder, all allowed duplicates exist", title="Cannot duplicate folder")
				else
					NewItemNameStr=tempStr
				endif
			endif
			OldItemStr = RemoveEnding(BrowserSelStr, ":")
			DuplicateDataFolder $(OldItemStr), $(NewItemNameStr)
		elseif(WaveExists(w))
			LastNameStr = StringFromList(ItemsInList(BrowserSelStr,":")-1,BrowserSelStr,":")
			NewItemNameStr = RemoveFromList(LastNameStr, BrowserSelStr, ":")+PossiblyQUoteName(IN2G_RemoveExtraQuote(LastNameStr,1,1)+"_dup")
			Wave/Z oldWv=$(NewItemNameStr)
			if(WaveExists(oldWv))
				OrderNum=0
				Do
					tempStr=NewItemNameStr+num2str(OrderNum)
					OrderNum+=1
					Wave/Z oldWv=$(NewItemNameStr)
				while(WaveExists(oldWv)&&OrderNum<20)
				if(OrderNum>19)
					IN2G_Alert(0, "Cannot duplicate wave, all allowed duplicates exist", title="Cannot duplicate wave")
				else
					NewItemNameStr=tempStr
				endif
			endif
			OldItemStr = RemoveEnding(BrowserSelStr, ":")
			Duplicate $(OldItemStr), $(NewItemNameStr)
		endif
	endif
end
//************************************************************************************************
Function/S IN2G_ShowTextWaveInfoMenuString()
	WAVE/Z w1
	String menuText = ""
	Variable textWaveSelected = IN2G_GetSelectedTextWave(w1)
	if (textWaveSelected)
		sprintf menuText, "%s to Values", NameOfWave(w1)
	endif
	return menuText
End
//************************************************************************************************
// Returns the truth that the first selected object is a text wave.
Function IN2G_GetSelectedTextWave(WAVE/Z &w1)
	if (strlen(GetBrowserSelection(-1)) == 0)	// If true, DB is not open
		return 0
	endif
	
	WAVE/Z w1 = $(GetBrowserSelection(0))	// may be null
	if (WaveExists(w1) && (WaveType(w1, 1) == 2))
		return 1
	endif
	return 0
End
//************************************************************************************************
// If the Data Browser object list has
// two numeric waves selected, sets
// w1 to be the top selected wave and w2 to be
// the bottom selected wave. If reverse1and2
// is true, then the order is reversed.
// Returns 1 if the first two selected objects
// are numeric waves and 0 otherwise.
Function IN2G_GetWave1AndWave2(WAVE/Z &w1, WAVE/Z &w2, Variable reverse1and2)
	Variable twoNumericWavesSelected = 0
	if (strlen(GetBrowserSelection(-1)) == 0)
		return 0	// Data Browser is not open
	endif
	// Reverse w1 and w2 if a modifier key is pressed.
	Variable keyState = GetKeyState(0)
	WAVE/Z w1 = $(GetBrowserSelection(reverse1and2 ? 1 : 0))	// may be null
	WAVE/Z w2 = $(GetBrowserSelection(reverse1and2 ? 0 : 1))	// may be null
	if (WaveExists(w1) && WaveExists(w2) && (WaveType(w1, 1) == 1) && (WaveType(w2, 1) == 1))
		twoNumericWavesSelected = 1
	endif
	return twoNumericWavesSelected
End
//************************************************************************************************
// If reverse1and2 is false, do Display 1 vs 2
// If reverse1and2 is true, do Display 2 vs 1
Function/S IN2G_Display1vs2MenuString(Variable reverse1and2)
	WAVE/Z w1, w2
	if (reverse1and2 != (GetKeyState(0) != 0))
		return ""
	endif
	
	Variable twoNumericWavesSelected = IN2G_GetWave1AndWave2(w1, w2, reverse1and2)
	String menuText = ""
	if (twoNumericWavesSelected)
		sprintf menuText, "Display %s vs %s", NameOfWave(w1), NameOfWave(w2)
	endif
	return menuText
End
//************************************************************************************************
// If reverse1and2 is false, do Display 1 vs 2
// If reverse1and2 is true, do Display 2 vs 1
Function/S IN2G_Append1vs2MenuString(Variable reverse1and2)
	WAVE/Z w1, w2
	if (reverse1and2 != (GetKeyState(0) != 0))
		return ""
	endif
	
	Variable twoNumericWavesSelected = IN2G_GetWave1AndWave2(w1, w2, reverse1and2)
	String menuText = ""
	if (twoNumericWavesSelected)
		sprintf menuText, "AppendToGraph/W=%s %s vs %s", WinName(0,1), NameOfWave(w1), NameOfWave(w2)
	endif
	return menuText
End
//************************************************************************************************		
Function IN2G_AppendBrowserSelectionXY(Variable reverse1and2)
	WAVE/Z w1, w2
	Variable twoNumericWavesSelected = IN2G_GetWave1AndWave2(w1, w2, reverse1and2)
	if (twoNumericWavesSelected)
		AppendToGraph/W=$(WinName(0,1)) w1 vs w2 //as NameofWave(w1)+" vs "+NameofWave(w2)
		//Label left (NameofWave(w1))
		//Label bottom (NameofWave(w2))
	endif
End
//************************************************************************************************		
Function IN2G_PlotBrowserSelectionXY(Variable reverse1and2)
	WAVE/Z w1, w2
	Variable twoNumericWavesSelected = IN2G_GetWave1AndWave2(w1, w2, reverse1and2)
	if (twoNumericWavesSelected)
		Display/K=1 w1 vs w2 as NameofWave(w1)+" vs "+NameofWave(w2)
		Label left (NameofWave(w1))
		Label bottom (NameofWave(w2))
	endif
End

//=======================================================================================
// SECTION: Graph Save / Export and Window Recreation Utilities
//   Functions for saving the top graph as JPEG or Igor pxp, and for searching window
//   recreation strings for specific key information (e.g., margin values).
//=======================================================================================
//************************************************************************************************
//************************************************************************************************

Function IN2G_SaveTopGraphJpg()
		string topWindow=WinName(0,1)
		if(strlen(topWindow)<2)
			IN2G_Abort("This function does not work for subwindows in panels")
		endif
		//now we can grab some names for users on Irena specific gaphs. 
		string NewName=topWindow
		if(StringMatch(topWindow, "CCDImageToConvertFig" ))	//NIka 2D graph
			SVAR/Z UserSampleName=root:Packages:Convert2Dto1D:UserSampleName
			if(SVAR_Exists(UserSampleName))
				NewName = UserSampleName
			endif
		elseif(StringMatch(topWindow, "RcurvePlotGraph" ))	//USAXS data reduction
			SVAR/Z UserSampleName=root:Packages:Indra3:userFriendlySampleDFName
			if(SVAR_Exists(UserSampleName))
				NewName = UserSampleName
			endif
			
			
		endif
		
		SavePICT/E=-6/B=288	as (NewName)				//this is jpg
end
Function IN2G_SaveTopGraphPXP()
		string topWindow=WinName(0,1)
		if(strlen(topWindow)<2)
			IN2G_Abort("This function does not work for subwindows in panels")
		endif
		//now we can grab some names for users on Irena specific gaphs. 
		string NewName=topWindow
		if(StringMatch(topWindow, "CCDImageToConvertFig" ))	//NIka 2D graph
			SVAR/Z UserSampleName=root:Packages:Convert2Dto1D:UserSampleName
			if(SVAR_Exists(UserSampleName))
				NewName = UserSampleName
			endif
		elseif(StringMatch(topWindow, "RcurvePlotGraph" ))	//USAXS data reduction
			SVAR/Z UserSampleName=root:Packages:Indra3:userFriendlySampleDFName
			if(SVAR_Exists(UserSampleName))
				NewName = UserSampleName
			endif
		endif
		//SaveGraphCopy /I/T=1 /W=$(topWindow)	  			//this is h5xp
		SaveGraphCopy /I /W=$(NewName)	  			//this is pxp
end
//************************************************************************************************
//************************************************************************************************
Function/S IN2G_FindInRecreation(WInRecIn, keyToFind)
	string WInRecIn, keyToFInd
	//tested on margins for now... 
	
	Wave/T wt = ListToTextWave(WInRecIn, "\r")
	make/Free/T/N=0 wtWIthKey
	grep/E=(keyToFInd) wt as wtWIthKey
	string LineToParse=wtWIthKey[0]
	LineToParse = LineToParse[strsearch(LineToParse, keyToFInd, 0), inf]+","
	LineToParse = IN2G_TrimFrontBackWhiteSpace(LineToParse)
	return LineToParse
end
//=======================================================================================
// SECTION: Data Browser Info Extraction / Folder Path Utilities
//   Functions for extracting structured sample metadata from folder names, identifying
//   name components (e.g., scan number, sample ID), and forcibly deleting folders
//   (cross-platform). Also includes a threadsafe helper for sort-index extraction.
//=======================================================================================
//************************************************************************************************
//************************************************************************************************

Function IN2G_ExtractInfoFromFldrname()

	string SelectedWaveNm=GetBrowserSelection (0, 1)
	if(strlen(SelectedWaveNm)<=3)		//path must contain at least "root:"
			return 0
	endif
		//check for wave type, need string wave with foldernames...
	if(WaveType($(SelectedWaveNm),1)!=2)		//not text wave, bail out...
			return 0
	endif
	Wave/T SampleName = $(SelectedWaveNm)
	if(WaveDims(SampleName)!=1)			//thsi is not 1D array of somethign, which should be names. 
		return 0
	endif
	variable i, imax=numpnts(SampleName)
	
	DFref oldDf=GetDataFolderDFR()
	setDataFolder GetWavesDataFolderDFR(SampleName)
	make/O/N=(imax) TimeWave, TemperatureWave, PercentWave, OrderWave, NumWave
	String DataFolderName
	For(i=0;i<imax;i+=1)
		DataFolderName = SampleName[i]
		TimeWave[i]				=	IN2G_IdentifyNameComponent(DataFolderName, "_xyzmin")
		TemperatureWave[i] 	=	IN2G_IdentifyNameComponent(DataFolderName, "_xyzC")
		PercentWave[i] 			=	IN2G_IdentifyNameComponent(DataFolderName, "_xyzpct")
		OrderWave[i]				= 	IN2G_IdentifyNameComponent(DataFolderName, "_xyz")
		NumWave[i]				= 	IN2G_IdentifyNameComponent(DataFolderName, "_xyz_")
	endfor
	//clean up and leave only thoser who contain some numbers in tehm. 
	string ReportExisting=""
	wavestats/Q TimeWave
	if(V_npnts<=0 || V_avg<=0)
		KillWaves  TimeWave
	else
		ReportExisting+= " TimeWave;"
	endif
	wavestats/Q TemperatureWave
	if(V_npnts<=0 || V_avg<=0)
		KillWaves  TemperatureWave
	else
		ReportExisting+= " TemperatureWave;"
	endif
	wavestats/Q PercentWave
	if(V_npnts<=0 || V_avg<=0)
		KillWaves  PercentWave
	else
		ReportExisting+= " PercentWave;"
	endif
	wavestats/Q OrderWave
	if(V_npnts<=0 || V_avg<=0)
		KillWaves  OrderWave
	else
		ReportExisting+= " OrderWave;"
	endif
	print "Processed wave :"+SelectedWaveNm
	print "Extracted following data from names :"+ReportExisting
	
	setDataFolder oldDf
end

//**********************************************************************************************************


Function IN2G_IdentifyNameComponent(NameStr, whichComp)
		string NameStr, whichComp		//"_xyzC",  _xyzmin, _xyzpct, _xyz, _xyz_
		
		string NameStrLoc=StringFromList(ItemsInList(NameStr, ":")-1, NameStr, ":"  )
		string result="", tmpStr
		variable i
		if(StringMatch(whichComp, "_xyz"))
			FOr(i=ItemsInList(NameStrLoc, "_")-1;i>=0;i-=1)
				tmpStr = StringFromList(i, NameStrLoc, "_")
				if(GrepString(tmpStr, "^[-+]?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?$"))
					return str2num(tmpStr)
				endif
			endfor
		endif
		if(StringMatch(whichComp, "_xyz_"))
			FOr(i=ItemsInList(NameStrLoc, "_")-2;i>=0;i-=1)
				tmpStr = StringFromList(i, NameStrLoc, "_")
				if(GrepString(tmpStr, "^[-+]?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?$"))
					return str2num(tmpStr)
				endif
			endfor
		endif
		FOr(i=0;i<ItemsInList(NameStrLoc, "_");i+=1)
			tmpStr = StringFromList(i, NameStrLoc, "_")
			strswitch(whichComp)					// string switch
				case "_xyzC":						// execute if case matches expression
					if(GrepString(tmpStr, "^[-+]?[0-9]*\.?[0-9]+C$" ))
						return str2num(tmpStr)
					endif
					break							// exit from switch
				case "_xyzmin":	// execute if case matches expression
					if(GrepString(tmpStr, "^[-+]?[0-9]*\.?[0-9]+min$" ))
						return str2num(tmpStr)
					endif
					break
				case "_xyzpct":	// execute if case matches expression
					if(GrepString(tmpStr, "^[-+]?[0-9]*\.?[0-9]+pct$" ))
						return str2num(tmpStr)
					endif
					break
			endswitch		
		endfor
	return Nan
end

//************************************************************************************************
//************************************************************************************************
//**
// Forcefully delete a folder.  DeleteFolder also
// works but if the user hasn't told Igor not to prompt
// them before doing so then the tests won't finish running.
//
// BE CAREFUL USING THIS.
//*
Function IN2G_ForceDeleteFolder(fullPathToFolder)
	String fullPathToFolder
	Variable error
	String platform = IgorInfo(2)
	String errorMessage
	String envInfoString
	StrSwitch (platform)
		Case "Windows":
			try
				// Do some setup.
				String tmpDir = SpecialDirPath("Temporary", 0, 0, 0)
				AbortOnValue (numtype(strlen(tmpDir)) != 0 || !(strlen(tmpDir) > 0)), 1
  
				// Make sure that the directory we just got is, in fact, a directory.
				GetFileFolderInfo/Q tmpDir
				AbortOnValue (V_Flag >= 0 && !V_isFolder), 3
 
				// Set an Igor symbolic path to the temporary directory. 
				String tmpDirectoryPath = UniqueName("tmpPath", 12, 0)
				NewPath/Q $(tmpDirectoryPath), tmpDir
				AbortOnValue (V_flag), 5		// Setting of the new path failed.
 
				// Write a temporary batch file to the temporary directory that will
				// call the "rmdir" command from the command shell and save the
				// output of the command to a temporary file.
				String tempBatFileName, tempResultsFileName
				String tempBatFileFullPath, tempResultsFileFullPath
				Variable tempBatFileRefNum, tempResultsFileRefNum
 
				sprintf tempBatFileName, "IgorCommandScript_%.4u.bat", abs(trunc(StopMsTimer(-2)))
				Open/P=$(tmpDirectoryPath)/T=".bat"/Z=1 tempBatFileRefNum as tempBatFileName
				AbortOnValue (V_flag != 0), 7
 
				// Add a path separator character to the end of the path, if necessary, and add on the file name.
				tempBatFileFullPath = ParseFilePath(2, tmpDir, ":", 0, 0) + tempBatFileName
 
				// Convert the path into a windows path that uses "\" as the path separator.
				tempBatFileFullPath = ParseFilePath(5, tempBatFileFullPath, "\\", 0, 0)
 
 				// /s deletes all contents of directory and then the directory
 				// /q prevents DOS from asking us if we're sure.
 				String windowsFilePath = ParseFilePath(5, fullPathToFolder, "\\", 0, 0)
 				if (strlen(windowsFilePath) <= 0)
 					AbortOnValue 1, 8
 				endif
				fprintf tempBatFileRefNum, "rmdir \"%s\"/s /q \r\n", windowsFilePath
				Close tempBatFileRefNum
 
				// Call the batch file we just created.  Timeout after 2 seconds if this doesn't succeed.
				String scriptText
				sprintf scriptText, "cmd.exe /C \"%s\"", tempBatFileFullPath
				ExecuteScriptText/W=2/Z scriptText
 
				// Check for an error.
				AbortOnValue (V_flag != 0), 9
 
				// Delete the temporary batch file and temporary results file.
				DeleteFile/P=$(tmpDirectoryPath)/Z=1 tempBatFileName
				// If we get an error here we don't really care.  We've already got
				// the goods, so just run.
				break
			catch
				error = -1
			endtry
 
		Case "Macintosh":
			// This is a lot easier on the Macintosh because we can just use AppleScript.
			try
				// Figure out the POSIX path of the folder to delete.
				String posixPath = ParseFilePath(5, fullPathToFolder, "/", 0, 0)
				if (strlen(posixPath) > 0)
					String appleScriptCommand
					sprintf appleScriptCommand, "tell application \"Finder\"  to delete ((POSIX file \"%s\") as alias)", posixPath
					ExecuteScriptText/Z appleScriptCommand
					AbortOnValue V_flag, 1				
				endif
				envInfoString = S_Value
			catch
				errorMessage = "Could not execute AppleScript command."
				print errorMessage
				error = -1				
			endtry
			break
	EndSwitch
	if (numtype(strlen(tmpDirectoryPath)) == 0)		// Check for a null string
		KillPath/Z $(tmpDirectoryPath)	
	endif
	return error
end
//************************************************************************************************
//************************************************************************************************

threadsafe Function IN2G_ConvertTimeStringToSecs(instring)
    String instring
    //what strings?
    Variable year, month, day,hour,minute,second
    string WeekdayStr, MonthStr
 	 Variable N, UTC
	//	ISO format, without time zone String instring	// format     2013-10-02T01:22:35  (the seconds are optional)
	sscanf instring,"%4d-%2d-%2dT%2d:%2d:%2d", year,month,day,hour,minute,second
	N=V_flag
	if (N>5)
		UTC = date2secs(year, month, day )
		UTC += N>=4 ? hour*3600 : 0
		UTC += N>=5 ? minute*60 : 0
		UTC += N>=6 ? second : 0
		return UTC
	endif
	//YYYY-MM-DD hh:mm,     //"2019-06-20 13:44:26.555304"
    sscanf instring, "%4d%*[-]%2d%*[-]%2d%*[ ] %2d%*[:] %2d%*[:]%9f", year, month, day,hour,minute,second
    N=V_flag
    if(N>5)
		UTC = date2secs(year, month, day )
		UTC += N>=4 ? hour*3600 : 0
		UTC += N>=5 ? minute*60 : 0
		UTC += N>=6 ? second : 0
		return UTC
	endif
   	//Fri Jun 21 00:28:59 2019
    sscanf instring, "%3s%*[ ]%3s%*[ ]%2d%*[ ] %2d%*[:] %2d%*[:]%2d%*[ ]%4d", WeekdayStr, MonthStr, day, hour, minute, second, year
    N=V_flag
    if(N>5)
    	strswitch(MonthStr)	
    		case "Jan":	// execute if case matches expression
    			month=1
    			break		// exit from switch
    		case "Feb":	// execute if case matches expression
    			month=2
    			break		// exit from switch
    		case "Mar":	// execute if case matches expression
    			month=3
    			break		// exit from switch
    		case "Apr":	// execute if case matches expression
    			month=4
    			break		// exit from switch
    		case "May":	// execute if case matches expression
    			month=5
    			break		// exit from switch
    		case "Jun":	// execute if case matches expression
    			month=6
    			break		// exit from switch
    		case "Jul":	// execute if case matches expression
    			month=7
    			break		// exit from switch
    		case "Aug":	// execute if case matches expression
    			month=8
    			break		// exit from switch
    		case "Sep":	// execute if case matches expression
    			month=9
    			break		// exit from switch
    		case "Oct":	// execute if case matches expression
    			month=10
    			break		// exit from switch
    		case "Nov":	// execute if case matches expression
    			month=11
    			break		// exit from switch
    		case "Dec":	// execute if case matches expression
    			month=12
    			break		// exit from switch
    	endswitch
		UTC = date2secs(year, month, day )
		UTC += N>=4 ? hour*3600 : 0
		UTC += N>=5 ? minute*60 : 0
		UTC += N>=6 ? second : 0
		return UTC
	endif
	//default, return NaN so we can treat this as non-time string. 
   	return NaN
end
//************************************************************************************************
//************************************************************************************************
threadsafe Function IN2G_FindNumIndxForSort(StrnameIn)
	string StrnameIn
	//finds - starting at the end - number, separated by _ 
	//assume MaySampleName_0037_sub for example. Finds 0037 
	string tempStr
	variable i, imax, temVal
	imax = ItemsInList(StrnameIn, "_")
	For(i=imax-1;i>=0;i-=1)
		tempStr = StringFromList(i,StrnameIn,"_")
		if(numtype(str2num(tempStr))==0)
			return str2num(tempStr)
		endif
	endfor
	return 0
end
//=======================================================================================
// SECTION: General Data Management and Naming Utilities
//   Miscellaneous utilities: finding available result folder names, building Igor menu
//   strings, converting text waves to string lists, creating user-friendly names,
//   duplicating embedded graph subwindows, sanitizing strings for grep, retrieving
//   user sample names, returning axis labels, and converting Q waves to log spacing.
//=======================================================================================
//************************************************************************************************
//************************************************************************************************

Function IN2G_FindAVailableResultsGen(StringName, Foldername)
	string StringName, Foldername
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	DFref oldDf= GetDataFolderDFR()	
	setDataFolder $Foldername
	string tempname
	variable ii=0
	For(ii=0;ii<1000;ii+=1)
		tempname=StringName+"_"+num2str(ii)
		if (checkname(tempname,1)==0)
			break
		endif
	endfor
	setDataFolder oldDf
	return ii	
end

//****************************************************************************************
//****************************************************************************************
//****************************************************************************************

Function/S IN2G_MenuItemForGraph(menuItem, onlyForThisGraph)
	String menuItem, onlyForThisGraph
	String topGraph=WinName(0,1,1)
	if( CmpStr(topGraph,onlyForThisGraph) == 0 )
		return menuItem
	endif
	return "" 	// disappearing menu item
End

//************************************************************************************************
//************************************************************************************************

Function/T IN2G_ConvTextWaveToStringList(txtWvIn)
	wave/T txtWvIn
	
	string strOut=""
	variable i
	variable imax=numpnts(txtWvIn)
	For(i=0;i<imax;i+=1)
		strOut+=txtWvIn[i]+";"
	endfor	
	return strOut	
end


//************************************************************************************************
//************************************************************************************************

Function/T IN2G_CreateUserName(NameIn,I7MaxShortLength, MakeUnique, FolderWaveStrNum)
	string NameIn
	variable I7MaxShortLength, MakeUnique, FolderWaveStrNum
	//FolderWaveStrNum - 11 for folder, 1 for wave, 3 for string 4 for number
	
	NVAR useIgor8LongNames = root:Packages:IrenaConfigFolder:Igor8UseLongNames
	useIgor8LongNames=1
	
	NVAR/Z Igor7LongNamesWarning = root:Packages:IrenaConfigFolder:Igor7LongNamesWarning
	string resultStr
	resultStr =  IN2G_RemoveExtraQuote(NameIn,1,1)
	
	if (FolderWaveStrNum == 3 || FolderWaveStrNum == 4 )		// 1 for waves, 11 for folders, 3 and 4 for strings and variables
		resultStr = CleanupName(resultStr, 1)						// variables and strings must have only non liberal names anyway... 
	endif
	if (CheckName(resultStr,FolderWaveStrNum) != 0)				// 1 for waves, 11 for folders, 3 and 4 for strings and variables
		resultStr = CleanupName(resultStr, 1)						// Make sure it's valid for folders and waves
	endif
	if(MakeUnique&&(CheckName(resultStr,FolderWaveStrNum) != 0))
		resultStr = UniqueName(resultStr, 1, 0) 					// Make sure it's unique in the current folder
	endif
	
	return resultStr
end




//************************************************************************************************
//************************************************************************************************
//https://www.wavemetrics.com/forum/igor-pro-wish-list/request-duplicategraph-function
static Function/S IN2G_ReFactorWinRec(WRstr)
    string WRstr
   
    string gstr
    string fstr, istr, rstr, estr
   
    // remove the /W component
    gstr = "((?s).+)(Display/W=\(\\d+,\\d+,\\d+,\\d+\))((?s).+)"   
    SplitString/E=gstr WRstr, istr, rstr, estr   
    fstr = istr + "Display" + estr
   
    // remove the /HOST component
    gstr = "((?s).+)(/HOST=#)((?s).+)" 
    SplitString/E=gstr fstr, istr, rstr, estr  

    fstr = istr + estr
    return (fstr)
end

Function IN2G_DuplGraphInPanelSubwndw(String gname)
    String rec = WinRecreation(gname, 0)   
    Variable lines=ItemsInList(rec, "\r")
    Variable i
    String newrec = IN2G_ReFactorWinRec(rec)
    Execute newrec
end

//
//Function IN2G_DuplGraphInPanelSubwndw(String gname)
//    String rec = WinRecreation(gname, 0)    
//    Variable lines=ItemsInList(rec, "\r")
//    Variable i
//    String newrec=""
//    for (i = 0; i < lines; i++)
//        String oneline = StringFromList(i, rec, "\r")
//        if (StringMatch(oneline, "*Display*") && StringMatch(oneline, "*HOST*"))
//            oneline = IN2G_RemoveSlashW(oneline)
//            oneline = IN2G_RemoveSlashHost(oneline)
//        endif
//        newrec += oneline+"\r"
//    endfor
//    Execute newrec
//end
//static Function/S IN2G_RemoveSlashW(String aLine)
//    String newstr = ""
//    if (StringMatch(aLine, "*/W=*"))
//        Variable pos1 = StrSearch(aLine, "/W=", 0)
//        Variable pos2 = StrSearch(aLine, ")", pos1)
//        newstr = aLine[0,pos1-1]
//        newstr += aLine[pos2+1,strlen(aLine)]
//    endif  
//    return newstr
//end
//static Function/S IN2G_RemoveSlashHost(String aLine)
//    String newstr = ""
//    if (StringMatch(aLine, "*/HOST=*"))
//        Variable pos1 = StrSearch(aLine, "/HOST=", 0)
//        Variable pos2 = StrSearch(aLine, " ", pos1)     // This fails if there is another flag after /HOST=...
//        newstr = aLine[0,pos1-1]
//        newstr += aLine[pos2,strlen(aLine)]
//    endif 
//    return newstr
//end
//************************************************************************************************
//************************************************************************************************

Function/T IN2G_CleanStringForgrep(stringIn)	
	string stringIn
	
	string stringOut="", SingleChar
	string EscapeCharacters="[].^(){},"
	variable i
	for(i=0;i<strlen(stringIn);i+=1)
		SingleChar = stringIn[i]
		if(StringMatch(EscapeCharacters, "*"+SingleChar+"*" ))
			stringOut+="\\"+SingleChar
		else
			stringOut+=SingleChar
		endif
		
	endfor
	
	return stringOut
end
//************************************************************************************************
//************************************************************************************************
Function/T IN2G_ReturnUserSampleName(FolderPathToData)
	string FolderPathToData
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if(!(DataFolderExists(FolderPathToData)))
		return ""
	endif
	//OK, folder exists. Now does it have user string name, potentially long name?
	//global useUserFileNames = 1 if we want to use this string and 0 if not... 
	NVAR useUserFileNames = root:Packages:IrenaConfigFolder:UseUserNameString
	string UserSampleName
	SVAR/Z StringName = $(FolderPathToData+"UserSampleName")
	if(SVAR_Exists(StringName)&&useUserFileNames)
		if(Strlen(StringName)>0)
			return StringName
		endif
	endif
	//OK, string/long name does not exist, let's pick the folder name
	UserSampleName = StringFromList(ItemsInList(FolderPathToData, ":")-1, FolderPathToData, ":")
	UserSampleName = IN2G_RemoveExtraQuote(UserSampleName,1,1)
	return UserSampleName
end


//**************************************************************** 
//**************************************************************** 
Function/S IN2G_ReturnLabelForAxis(GraphName, AxisName)
	string GraphName, AxisName
	//string function, returns label for graph/axis. 
	//want to get label from axis here, example expected:
	//Label left "Intensity [arb]"
	//Label bottom "Q [A\\S-1\\M]"
	string OldClipb = GetScrapText()
	PutScrapText WinRecreation(GraphName, 0)
	Grep /E={AxisName,0}/Q/LIST "Clipboard"
	string MyAxisLabel = S_value[strsearch(S_value, "\"", 0)+1, strsearch(S_value, "\"", strlen(S_value)-1,1 )-1]
	MyAxisLabel = ReplaceString("\\\\", MyAxisLabel, "\\")
	PutScrapText OldClipb
	return MyAxisLabel
end



Function IN2G_ConvertTologspacing(WaveToRebin,MinStep)
		Wave WaveToRebin
		Variable  MinStep

		////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		//assume WaveToRebin is linearly binned... 
		if(WaveToRebin[1]-WaveToRebin[0]< MinStep)
				return 0			//nothing to do. Cannot be changed. 
		endif
		variable OldNumPnts=numpnts(WaveToRebin)
		variable StartX, EndX, CorrectStart, logStartX, logEndX
		if(WaveToRebin[0]<=0)				//log scale cannot start at 0, so let's pick something close to what user wanted...  
			WaveToRebin[0] = WaveToRebin[1]/2
		endif
		CorrectStart = WaveToRebin[0]
		if(MinStep>0)
			StartX = IN2G_FindCorrectLogScaleStart(WaveToRebin[0],WaveToRebin[numpnts(WaveToRebin)-1],OldNumPnts,MinStep)
		else
			StartX = CorrectStart
		endif
		Endx = StartX +abs(WaveToRebin[numpnts(WaveToRebin)-1] - WaveToRebin[0])
		make/O/D/FREE/N=(OldNumPnts) tempNewLogDist
		logstartX=log(startX)
		logendX=log(endX)
		tempNewLogDist = logstartX + p*(logendX-logstartX)/numpnts(tempNewLogDist)
		tempNewLogDist = 10^(tempNewLogDist)
		startX = tempNewLogDist[0]
		tempNewLogDist += CorrectStart - StartX
		WaveToRebin = tempNewLogDist
end		

//=======================================================================================
// SECTION: Update Checking / File Version Management
//   Functions for submitting version-check records to the web, checking platform
//   graphics settings and GUI fonts, filtering invisible files from lists, opening
//   the web manual, finding file version strings, and listing loaded procedure files.
//=======================================================================================
//****************************************************************
//****************************************************************
Function IN2G_SubmitCheckRecordToWeb(WhichPackage)
	string WhichPackage
	
	string Accesskey="IrenaNikaVersionCheck"
	string PackagesInstalled=WhichPackage
	string IgorVersionStr=IgorInfo(2)+" "+num2str(IgorVersion())
	string DataPath=SpecialDirPath("Igor Pro User Files", 0, 0, 0 )
	
	string pathtourl=""
	pathtourl = strConstVerCheckwwwAddress
	pathtourl += "key="+Accesskey+"&"
	pathtourl += "packages="+PackagesInstalled+"&"
	pathtourl += "igor_version="+IgorVersionStr+"&"
	pathtourl += "path="+DataPath	
	pathtourl = ReplaceString(" ", pathtourl, "%20")
	//print pathtourl
	URLRequest /TIME=2/Z url=pathtourl
	//print V_Flag
	//print V_responseCode
	//print S_serverResponse
end
//**************************************************************** 
//**************************************************************** 
Function IN2G_CheckForGraphicsSetting(DisplayResult) 
	variable DisplayResult
	//checks for resolution and if needed on Windows prints help to users
	variable CurHeight=	 floor(IN2G_ScreenWidthHeight("height")*100)			//needs to be corrected 
	variable Curwidth =	 floor(IN2G_ScreenWidthHeight("width")*100	)		//needs to be corrected 
	NVAR/Z LastCheck = root:Packages:IrenaNikaLastCompile
	string Message   

	//constant RequiredMinScreenHeight=790
	//constant  RequiredMinScreenWidth = 1200  
	if(!NVAR_Exists(LastCheck))
		NewDataFolder/O root:Packages
		variable/g root:Packages:IrenaNikaLastCompile
		NVAR LastCheck = root:Packages:IrenaNikaLastCompile 
	endif
	if((datetime - LastCheck > 20) || DisplayResult)		//more than 20 seconds from last compile
		if(stringMatch(IgorInfo(2),"Windows"))
			if(CurHeight<RequiredMinScreenHeight || Curwidth<RequiredMinScreenWidth) 
					//screen area too small, need to maximize Igor, may be at full screen this will work...
					//check if this is maximized already, if not, maximize and check again...
					GetWindow  kwFrameOuter  wsizeDC 
					if(V_left!=2 || V_right!=2 || V_top!=2 || V_bottom!=2)		//NOT maximized...
						print "Igor Pro screen area in window was too small, we needed to maximize it for test purpose. That's why Igor flashed on screen..."
						movewindow /F 2, 2, 2, 2
						DoUpdate 
						CurHeight=	 floor(IN2G_ScreenWidthHeight("height")*100)			//needs to be corrected 
						Curwidth =	 floor(IN2G_ScreenWidthHeight("width")*100	)		//needs to be corrected 
						MoveWindow/F 1, 1, 1, 1
					endif
			endif
			if(CurHeight<RequiredMinScreenHeight || Curwidth<RequiredMinScreenWidth)  
						//still too small, error message for user...
						print "********************************************************************************************************************************************************************"
						print "If you see this, Igor has too small screen area available for Irena/Nika/Indra panels and graphs. Following are instructions how to fix this, please, read :"
						print "Igor 7 \"pixels\" are scaled by screen resolution (DPI setting) set in system settings for displayed graphics (fonts, icons, etc.)."
						print "Therefore even seemingly displays with large number of physical pixels (high resolution displays) may not be large enough for Irena/Nika/Indra panels. "   
						print "Keep in minda, that it is the COMBINATION of display resolution (number of pixels) and screen resolution (DPI) which is important here."
						print "     You need to adjust your display settings to provide more area for the panels and graphs :" 
						print "*** Windows 10 :  Right click on Windows Desktop, select \"Display Settings\" and set slider in \"Change the size of text, apps, and other items\" (this changes DPI) "
						print "to smaller number, possibly down to 100% (= 96 DPI). Alternatively, you can also increase the display resolution (increase the number of pixels displayed). POSSIBLY BOTH! "
						print "You probably do NOT need to reboot. Note, it is the COMBINATION of display and screen resolutions (number of pixels and DPI settings) which matters."
						print "*** Windows 7  :  Right click on Windows Desktop, select \"Screen resolution\". You MAY be able to increase the display resolution (number of pixels system is using)."
						print "You may also need to click \"Make text and other items larger or smaller\" and in the next dialog you may need to select Smaller font size (DPI), possibly even 100% (96DPI)."
						print "This changes screen resolution (DPI settings). >>>>> And yes, it is confusing and terminology varies between Windows 7 and 10, I know... <<< " 
						print "You probably DO NEED to reboot. Note, it is the COMBINATION of display and screen resolutions (number of pixels and DPI settings) which matters."
						print " ----   You may need to test various display settings (DPI) and screen resolutions to have everything usable. ---- "
						print "There is extensive documentation in Igor which you can locate by running following command : DisplayHelpTopic \"High-Resolution Displays\", in the command line below. "
						print "*****************************************************************************************************************************************************************"
						print "To re-check the available area after making changes, use command \"Check Igor display size\", in USAXS, SAS2D, or SAS>\"Help, About, Manuals, Remove Irena\" menu."
						print "  ! ! ! !  If you do not fix this, some tools will NOT work.   ! ! ! ! "
						print "********************************************************************************************************************************************************************"
						Message = "Screen size available to Igor is too small, some Irena/Nika panels require up to "+num2str(RequiredMinScreenWidth)+"x"+num2str( RequiredMinScreenHeight)+" (w x h). "
						Message +="Your screen is "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". Please see history area for instructions how to fix this. If you do not fix this, some tools will not work. "
						IN2G_Alert(0, Message, title="Insufficient screen size found")
			elseif(DisplayResult)
				Message ="Your display size is "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". "
				IN2G_Alert(0, Message, title="Screen size available to Igor")
			else
				// print "Found display area "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". This should be sufficient for Irena/Nika/Indra package use. "
			endif   
		else					//Mac
			if(CurHeight<RequiredMinScreenHeight || Curwidth<RequiredMinScreenWidth) 
					print "********************************************************************************************************************************************************************"
					print "If you see this, Igor has too small screen area available for Irena/Nika/Indra panels and graphs. Following are instructions how to fis this, please, read : "
					print "On Macs you need to increase display resolution (increase number of pixels). If this is the highest resolution your monitor can do, you may need to get higher resolution monitor."
					print "*****************************************************************************************************************************************************************"
					print "To check the available area without restarting Igor Pro, use command \"Check Igor display size\", in USAXS, SAS2D, or SAS>\"Help, About, Manuals, Remove Irena\" menu."
					print "  ! ! ! !  If you do not fix this, some tools will NOT work.   ! ! ! ! "
					print "********************************************************************************************************************************************************************"
				Message = "Screen size available to Igor is too small, some Irena/Nika panels require up to "+num2str(RequiredMinScreenWidth)+"x"+num2str( RequiredMinScreenHeight)+" (w x h). "
				Message +="Your screen is "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". Please see history area for instructions how to fix this. If you do not fix this, some tools will not work. "
				IN2G_Alert(0, Message, title="Insufficient screen size found")
			elseif(DisplayResult)
				Message ="Your display size is "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". "
				IN2G_Alert(0, Message, title="Screen size available to Igor")
			else
				//print "Found display area "+num2str(floor(Curwidth))+"x"+num2str(floor(CurHeight))+". This should be sufficient for Irena/Nika/Indra package use. "
			endif  
		endif 
	endif
	LastCheck =  datetime
end

//**************************************************************** 
//**************************************************************** 
Function/T IN2G_RemoveInvisibleFiles(ListIn)
		string ListIn
		string ListOut
		//remove various invisible files and any other useless stuff... 
		//ListOut = GrepList(ListIn, "^[^.].*$" )
		ListOut = GrepList(ListIn, "^\." ,1 )
		ListOut = GrepList(ListOut, ".plist" ,1 )
		ListOut = GrepList(ListOut, ".DS_Store" ,1 )
		ListOut = RemoveFromList("EagleFiler Metadata.plist", ListOut)
		
		return ListOut
end
//**************************************************************** 
//**************************************************************** 
Function IN2G_OpenWebManual(WhichSpecificPage)
		String WhichSpecificPage
		BrowseURL "http://saxs-igorcodedocs.readthedocs.io/"+ManualVersionString+WhichSpecificPage
end
//**************************************************************** 
//**************************************************************** 
//************************************************************** 
//**************************************************************** 
Function IN2G_FindFileVersion(FilenameStr)
	string FilenameStr
	
	Wave/T PathToFIles= root:Packages:UseProcedureFiles:PathToFIles
	Wave/T FileNames=root:Packages:UseProcedureFiles:FileNames
	Wave FileVersions =root:Packages:UseProcedureFiles:FileVersions
	variable i, imax=Numpnts(FileNames), versionFound
	string tempname
	versionFound=-1
	For(i=0;i<imax;i+=1)
		tempname = FileNames[i]
		if(stringmatch(tempname,FileNameStr))
			versionFound = FileVersions[i]
			return versionFound
		endif
	endfor
	return -1
end

//**************************************************************** 
//**************************************************************** 
Function IN2G_ListIgorProcFiles()
	GetFileFolderInfo/Q/Z/P=Igor "Igor Procedures"	
	if(V_Flag==0)
		IN2G_ListProcFiles(S_Path,1 )
	endif
	GetFileFolderInfo/Q/Z IN2G_GetIgorUserFilesPath()+"Igor Procedures:"
	if(V_Flag==0)
		IN2G_ListProcFiles(IN2G_GetIgorUserFilesPath()+"Igor Procedures:",0)
	endif
	KillPath/Z tempPath
end
 //**************************************************************** 
//**************************************************************** 
//**************************************************************** 
//**************************************************************** 
static Function IN2G_ListProcFiles(PathStr, resetWaves)
	string PathStr
	variable resetWaves
	String abortMessage	//HR Used if we have to abort because of an unexpected error
	DFref oldDf= GetDataFolderDFR()
	//if PathStr="", we get weird errros on Igor 9
	//print PathStr
	//create location for the results waves...
	NewDataFolder/O/S root:Packages
	NewDataFolder/O/S root:Packages:UseProcedureFiles
	//if this is top call to the routine we need to wipe out the waves so we remove old junk
	string CurFncName=GetRTStackInfo(1)
	string CallingFncName=GetRTStackInfo(2)
	variable runningTopLevel=0
	if(!stringmatch(CurFncName,CallingFncName))
		runningTopLevel=1
	endif
	if(resetWaves)
			Make/O/N=0/T FileNames		
			Make/O/N=0/T PathToFiles
			Make/O/N=0 FileVersions
	endif
	//if this was first call, now the waves are gone.
	//and now we need to create the output waves
	Wave/Z/T FileNames
	Wave/Z/T PathToFiles
	Wave/Z FIleVersions
	If(!WaveExists(FileNames) || !WaveExists(PathToFiles) || !WaveExists(FIleVersions))
		Make/O/T/N=0 FileNames, PathToFIles
		Make/O/N=0 FileVersions
		Wave/T FileNames
		Wave/T PathToFiles
		Wave FileVersions
		//I am not sure if we really need all of those declarations, but, well, it should not hurt...
	endif 
	//this is temporary path to the place we are looking into now...  
	NewPath/Q/O tempPath, PathStr
	if (V_flag != 0)		//HR Add error checking to prevent infinite loop
		sprintf abortMessage, "Unexpected error creating a symbolic path pointing to \"%s\"", PathStr
		Print abortMessage	// To make debugging easier
		IN2G_Abort(abortMessage)
	endif
	//list al items in this path
	string ItemsInTheFolder= IndexedFile(tempPath,-1,"????")+IndexedDir(tempPath, -1, 0 )
	//HR If there is a shortcut in "Igor Procedures", ItemsInTheFolder will include something like "HDF5 Browser.ipf.lnk". Windows shortcuts are .lnk files.	
	//remove all . files. 
	ItemsInTheFolder = GrepList(ItemsInTheFolder, "^\." ,1)
	//Now we removed all junk files on Macs (starting with .)
	//now lets check what each of these files are and add to the right lists or follow...
	variable i, imax=ItemsInList(ItemsInTheFolder)
	string tempFileName, tempScraptext, tempPathStr
	variable IamOnMac, isItXOP
	if(stringmatch(IgorInfo(2),"Windows"))
		IamOnMac=0
	else
		IamOnMac=1
	endif
	For(i=0;i<imax;i+=1)
		tempFileName = stringfromlist(i,ItemsInTheFolder)
		GetFileFolderInfo/Z/Q/P=tempPath tempFileName
		isItXOP = IamOnMac * stringmatch(tempFileName, "*xop*" )
		
		if(V_isAliasShortcut)
			//HR If tempFileName is "HDF5 Browser.ipf.lnk", or any other shortcut to a file, S_aliasPath is a path to a file, not a folder.
			//HR Thus the "NewPath tempPath" command will fail.
			//HR Thus tempPath will retain its old value, causing you to recurse the same folder as before, resulting in an infinite loop.
			
			//is alias, need to follow and look further. Use recursion...
			if(strlen(S_aliasPath)>3)		//in case user has stale alias, S_aliasPath has 0 length. Need to skip this pathological case. 
				//HR Recurse only if S_aliasPath points to a folder. I don't really know what I'm doing here but this seems like it will prevent the infinite loop.
				GetFileFolderInfo/Z/Q/P=tempPath S_aliasPath	
				isItXOP = IamOnMac * stringmatch(S_Path, "*xop*" )
				if (V_flag==0 && V_isFolder&&!isItXOP)		//this is folder, so all items in the folder are included... Except XOP is folder too... 
					IN2G_ListProcFiles(S_Path, 0)
				elseif(V_flag==0 && (!V_isFolder || isItXOP))	//this is link to file. Need to include the info on the file...
					//*************
					Redimension/N=(numpnts(FileNames)+1) FileNames, PathToFiles,FileVersions
					tempFileName =stringFromList(ItemsInList(S_Path,":")-1, S_Path,":")
					tempPathStr = RemoveFromList(tempFileName, S_Path,":")
					FileNames[numpnts(FileNames)] = tempFileName
					PathToFiles[numpnts(FileNames)] = tempPathStr
					NewPath/Q/O tempPath, tempPathStr
					//try to get version from #pragma version = ... This seems to be the most robust way I found...
					if(stringmatch(tempFileName, "*.ipf"))
						//Grep/P=$(PathStr)/Z/Q/LIST/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName 
						Grep/P=tempPath/Z/Q/LIST/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName 
						//print S_Value
						//Grep/P=tempPath/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName as "Clipboard"
						//sleep/s (0.02)
						tempScraptext = S_Value //GetScrapText()
						if(strlen(tempScraptext)>10)		//found line with #pragma version"
							tempScraptext = replaceString("#pragma",tempScraptext,"")	//remove #pragma
							tempScraptext = replaceString("version",tempScraptext,"")		//remove version
							tempScraptext = replaceString("=",tempScraptext,"")			//remove =
							tempScraptext = replaceString("\t",tempScraptext,"  ")			//remove optional tabulators, some actually use them. 
							tempScraptext = removeending(tempScraptext," \r")			//remove optional tabulators, some actually use them. 
							//forget about the comments behind the text. 
		                                       //str2num is actually quite clever in this and converts start of the string which makes sense. 
							FileVersions[numpnts(FileNames)]=str2num(tempScraptext)
						else             //no version found, set to NaN
							FileVersions[numpnts(FileNames)]=NaN
						endif
					else                    //no version for non-ipf files
						FileVersions[numpnts(FileNames)]=NaN
					endif
				//************


				endif
			endif
			//and now when we got back, fix the path definition to previous or all will crash...
			NewPath/Q/O tempPath, PathStr
			if (V_flag != 0)		//HR Add error checking to prevent infinite loop
				sprintf abortMessage, "Unexpected error creating a symbolic path pointing to \"%s\"", PathStr
				Print abortMessage	// To make debugging easier
				IN2G_Abort(abortMessage)
			endif
		elseif(V_isFolder&&!isItXOP)	
			//is folder, need to follow into it. Use recursion.
			IN2G_ListProcFiles(PathStr+tempFileName+":", 0)
			//and fix the path back or all will fail...
			NewPath/Q/O tempPath, PathStr
			if (V_flag != 0)		//HR Add error checking to prevent infinite loop
				sprintf abortMessage, "Unexpected error creating a symbolic path pointing to \"%s\"", PathStr
				Print abortMessage	// To make debugging easier
				IN2G_Abort(abortMessage)
			endif
		elseif(V_isFile||isItXOP)
			//this is real file. Store information as needed. 
			Redimension/N=(numpnts(FileNames)+1) FileNames, PathToFiles,FileVersions
			FileNames[numpnts(FileNames)-1] = tempFileName
			PathToFiles[numpnts(FileNames)-1] = PathStr
			//try to get version from #pragma version = ... This seems to be the most robust way I found...
			if(stringmatch(tempFileName, "*.ipf"))
				//Grep/P=$(PathStr)/Z/Q/LIST/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName 
				Grep/P=tempPath/Z/Q/LIST/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName 
				//print S_Value
				//Grep/P=tempPath/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName as "Clipboard"
				//sleep/s(0.02)
				//if(SVAR_Exists(S_Value))
					tempScraptext = S_Value			//GetScrapText()
					if(strlen(tempScraptext)>10)		//found line with #pragma version"
						tempScraptext = replaceString("#pragma",tempScraptext,"")	//remove #pragma
						tempScraptext = replaceString("version",tempScraptext,"")		//remove version
						tempScraptext = replaceString("=",tempScraptext,"")			//remove =
						tempScraptext = replaceString("\t",tempScraptext,"  ")			//remove optional tabulators, some actually use them. 
						//forget about the comments behind the text. 
	                                       //str2num is actually quite clever in this and converts start of the string which makes sense. 
						FileVersions[numpnts(FileNames)-1]=str2num(tempScraptext)
					else             //no version found, set to NaN
						FileVersions[numpnts(FileNames)-1]=NaN
					endif
				//else
				//		FileVersions[numpnts(FileNames)-1]=NaN
				//endif
			else                    //no version for non-ipf files
				FileVersions[numpnts(FileNames)-1]=NaN
			endif 
		endif
	endfor
//	if(runningTopLevel)
//		//some output here...
//		print "Found   "+num2str(numpnts(FileNames))+"  files in   "+PathStr+" folder, its subfolders and linked folders and subfolders"
//		KillPath/Z tempPath
//	endif
 
	setDataFolder OldDf
end


//***********************************
//***********************************
//***********************************
//***********************************
static Function /S IN2G_Windows2IgorPath(pathIn)
	String pathIn
	String pathOut = ParseFilePath(5, pathIn, ":", 0, 0)
	return pathOut
End
//***********************************
//***********************************
//***********************************
//***********************************

static Function/S IN2G_GetIgorUserFilesPath()
	// This should be a Macintosh path but, because of a bug prior to Igor Pro 6.20B03
	// it may be a Windows path.
	String path = SpecialDirPath("Igor Pro User Files", 0, 0, 0)
	path = IN2G_Windows2IgorPath(path)
	return path
End

//***********************************
//***********************************

//**************************************************************** 
//**************************************************************** 
//**************************************************************** 
//**************************************************************** 

Function IN2G_FindVersionOfSingleFile(tempFileName,PathStr)
	string tempFileName, PathStr
		
		string tempScraptext, oldScrap
				//oldScrap = GetScrapText()
				//Grep/P=$(PathStr)/Z/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName as "Clipboard"
		Grep/P=$(PathStr)/Z/Q/LIST/E="(?i)^#pragma[ ]*version[ ]*=[ ]*" tempFileName 
		//SVAR S_Value
		tempScraptext = S_Value //GetScrapText()
		if(strlen(tempScraptext)>10)		//found line with #pragma version"
			tempScraptext = replaceString("#pragma",tempScraptext,"")	//remove #pragma
			tempScraptext = replaceString("version",tempScraptext,"")		//remove version
			tempScraptext = replaceString("=",tempScraptext,"")			//remove =
			tempScraptext = replaceString("\t",tempScraptext,"  ")			//remove optional tabulators, some actually use them. 
			tempScraptext = RemoveEnding(tempScraptext,"\r")			//remove optional tabulators, some actually use them. 
					//forget about the comments behind the text. 
					//PutScrapText oldScrap
         			//str2num is actually quite clever in this and converts start of the string which makes sense. 
			return str2num(tempScraptext)
		else             //no version found, set to NaN
					//PutScrapText oldScrap
			return NaN
		endif

end

//****************************************************************************************
//**************************************************************************************
Function IN2G_CheckPlatformGUIFonts()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR/Z Platform = root:Packages:Irena_Platform
	if(!SVAR_Exists(Platform))
		string/g root:Packages:Irena_Platform
		SVAR Platform = root:Packages:Irena_Platform
		Platform = ""
	endif
	string oldPlatform = Platform
	string CurPlatform = IgorInfo(2)
	string CurExpName=IgorInfo(1)
	if(!stringMatch(Platform, CurPlatform) || stringMatch(CurExpName,"Untitled"))			//different platform or new experiment. 
		IN2G_ReadIrenaGUIPackagePrefs(0)
	endif
	Platform = CurPlatform
end

//***********************************************************
//***********************************************************
structure IrenaPanelDefaults
	uint32 version					// Preferences structure version number. 100 means 1.00.
	uchar LegendFontType[50]		//50 characters for legend font name
	uchar PanelFontType[50]		//50 characters for panel font name
	uint32 defaultFontSize		//font size as integer
	uint32 LegendSize				//font size as integer
	uint32 TagSize					//font size as integer
	uint32 AxisLabelSize			//font size as integer
	int16 LegendUseFolderName	//font size as integer
	int16 LegendUseWaveName		//font size as integer
	variable LastUpdateCheck
	uint32 Uncertainity			//Nika specific - Uncertainity choice - 0 is Old, 1 is Std dev, and 2 is SEM
	variable LastUpdateCheckIrena
	variable LastUpdateCheckNika
	int16 DoNotRestorePanelSizes //do not restore panel sizes
	uchar NikaColorTable[20]		//20 characters for legend font name
	uint32 Igor8UseLongNames		// Use long names in gor 8+.
	uint32 UseUserNameString		// Use UserSampleName instead of folder names.
	uint32 UseLSQFitErrors		// Report least square fit uncertainties? 0 = no (default), 1 = yes
	uint32 reserved[76]			// Reserved for future use
	
endstructure
//=======================================================================================
// SECTION: Configuration / Package Preferences
//   Functions for the Irena/Nika/Indra configuration panel: initializing settings,
//   managing GUI font lists, saving and loading package preferences to/from Igor
//   experiment files, panel control procedures, and looking up default values.
//=======================================================================================
//***********************************************************
//***********************************************************

Function IN2G_ConfigMain()		//call configuration routine

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//this is main configuration utility... 
	IN2G_InitConfigMain()
	//DoWindow IR2C_MainConfigPanel
	DoWindow IN2G_MainConfigPanel
	if(!V_Flag)
		Execute ("IN2G_MainConfigPanelProc()")
	else
		DoWindow/F IN2G_MainConfigPanel
	endif
	IN2G_ReadIrenaGUIPackagePrefs(1)
end

//***********************************************************
//***********************************************************


Function IN2G_InitConfigMain()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//initialize lookup parameters for user selected items.
	DFref oldDf= GetDataFolderDFR()

	SetDataFolder root:
	NewDataFolder/O/S root:Packages
	NewDataFolder/O/S root:Packages:IrenaConfigFolder
	
	string ListOfVariables
	string ListOfStrings
	//here define the lists of variables and strings needed, separate names by ;...
	ListOfVariables="LegendSize;TagSize;AxisLabelSize;LegendUseFolderName;LegendUseWaveName;DefaultFontSize;LastUpdateCheck;"
	ListOfVariables+="SelectedUncertainity;LastUpdateCheckNika;LastUpdateCheckIrena;DoNotRestorePanelSizes;"
	ListOfVariables+="Igor8UseLongNames;UseUserNameString;UseLSQFitErrors;"
	ListOfStrings="FontType;ListOfKnownFontTypes;DefaultFontType;"
	variable i
	//and here we create them
	for(i=0;i<itemsInList(ListOfVariables);i+=1)	
		IN2G_CreateItem("variable",StringFromList(i,ListOfVariables))
	endfor		
										
	for(i=0;i<itemsInList(ListOfStrings);i+=1)	
		IN2G_CreateItem("string",StringFromList(i,ListOfStrings))
	endfor	
	//Now set default values
	String VariablesDefaultValues
	String StringsDefaultValues
	if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
		VariablesDefaultValues="LegendSize:8;TagSize:8;AxisLabelSize:8;LegendUseFolderName:0;LegendUseWaveName:0;"
	else
		VariablesDefaultValues="LegendSize:10;TagSize:10;AxisLabelSize:10;LegendUseFolderName:0;LegendUseWaveName:0;"
	endif
	StringsDefaultValues="FontType:"+StringFromList(0, IN2G_CreateUsefulFontList() ) +";"

	variable CurVarVal
	string CurVar, CurStr, CurStrVal
	For(i=0;i<ItemsInList(VariablesDefaultValues);i+=1)
		CurVar = StringFromList(0,StringFromList(i, VariablesDefaultValues),":")
		CurVarVal = numberByKey(CurVar, VariablesDefaultValues)
		NVAR temp=$(CurVar)
		if(temp==0)
			temp = CurVarVal
		endif
	endfor
	For(i=0;i<ItemsInList(StringsDefaultValues);i+=1)
		CurStr = StringFromList(0,StringFromList(i, StringsDefaultValues),":")
		CurStrVal = stringByKey(CurStr, StringsDefaultValues)
		SVAR tempS=$(CurStr)
		if(strlen(tempS)<1)
			tempS = CurStrVal
		endif
	endfor
	
	SVAR ListOfKnownFontTypes=ListOfKnownFontTypes
	ListOfKnownFontTypes=IN2G_CreateUsefulFontList()
	//Nika needs to be handled here also...
	SetDataFolder root:
	SetDataFolder root:Packages
	NewDataFolder/O/S root:Packages:Convert2Dto1D
	ListOfVariables="DoubleClickConverts;ErrorCalculationsUseOld;ErrorCalculationsUseStdDev;ErrorCalculationsUseSEM"
	for(i=0;i<itemsInList(ListOfVariables);i+=1)	
		IN2G_CreateItem("variable",StringFromList(i,ListOfVariables))
	endfor		

	setDataFolder OldDf
end
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************

Function/S IN2G_CreateUsefulFontList()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string SystemFontList=FontList(";")
	string PreferredFontList="Tahoma;Times;Arial$;Geneva;Palatino;Book Antiqua;"
	PreferredFontList+="Courier;Vardana;Monaco;Courier CE;System;Verdana;"
	
	variable i
	string UsefulList="", tempList=""
	For(i=0;i<ItemsInList(PreferredFontList);i+=1)
		tempList=GrepList(SystemFontList, stringFromList(i,PreferredFontList)) 
		if(strlen(tempList)>0)
			UsefulList+=tempList
		endif
	endfor
	return UsefulList
end

//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
Function IN2G_SaveIrenaGUIPackagePrefs(KillThem)
	variable KillThem
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	struct  IrenaPanelDefaults Defs
	IN2G_InitConfigMain()
	SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
	NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize
	NVAR LegendSize=root:Packages:IrenaConfigFolder:LegendSize
	NVAR TagSize=root:Packages:IrenaConfigFolder:TagSize
	NVAR AxisLabelSize=root:Packages:IrenaConfigFolder:AxisLabelSize
	NVAR LegendUseFolderName=root:Packages:IrenaConfigFolder:LegendUseFolderName
	NVAR LegendUseWaveName=root:Packages:IrenaConfigFolder:LegendUseWaveName
	NVAR LastUpdateCheckIrena=root:Packages:IrenaConfigFolder:LastUpdateCheckIrena
	NVAR LastUpdateCheckNika=root:Packages:IrenaConfigFolder:LastUpdateCheckNika
	NVAR LastUpdateCheck=root:Packages:IrenaConfigFolder:LastUpdateCheck
	NVAR SelectedUncertainity = root:Packages:IrenaConfigFolder:SelectedUncertainity
	NVAR DoNotRestorePanelSizes = root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes
	NVAR Igor8UseLongNames=root:Packages:IrenaConfigFolder:Igor8UseLongNames
	NVAR UseUserNameString=root:Packages:IrenaConfigFolder:UseUserNameString
	NVAR UseLSQFitErrors=root:Packages:IrenaConfigFolder:UseLSQFitErrors
	SVAR FontType=root:Packages:IrenaConfigFolder:FontType
	SVAR/Z ColorTableName = root:Packages:Convert2Dto1D:ColorTableName
	if(!SVAR_Exists(ColorTableName))
		NewDataFOlder/O root:Packages:Convert2Dto1D
		string/g root:Packages:Convert2Dto1D:ColorTableName
		SVAR ColorTableName = root:Packages:Convert2Dto1D:ColorTableName
	endif

	Defs.Version					=		3
	Defs.PanelFontType	 		= 		DefaultFontType
	Defs.defaultFontSize 		= 		DefaultFontSize 
	Defs.LegendSize 			= 		LegendSize
	Defs.TagSize 				= 		TagSize
	Defs.AxisLabelSize 		= 		AxisLabelSize
	Defs.LegendUseFolderName = 		LegendUseFolderName
	Defs.LegendUseWaveName 	= 		LegendUseWaveName
	Defs.LegendFontType		= 		FontType
	Defs.LastUpdateCheck		=		LastUpdateCheck
	Defs.LastUpdateCheckIrena	=	LastUpdateCheckIrena
	Defs.LastUpdateCheckNika	=		LastUpdateCheckNika
	Defs.Uncertainity  		= 		SelectedUncertainity
	Defs.DoNotRestorePanelSizes = DoNotRestorePanelSizes
	Defs.NikaColorTable	 = 		ColorTableName
	Defs.Igor8UseLongNames	 = 	Igor8UseLongNames
	Defs.UseUserNameString	 = 	UseUserNameString
	Defs.UseLSQFitErrors	 = 	UseLSQFitErrors
	
	if(KillThem)
		SavePackagePreferences /Kill   "IrenaNika" , "IrenaNikaDefaultPanelControls.bin", 0 , Defs		//does not work below 6.10
	else
		SavePackagePreferences /FLSH=1   "IrenaNika" , "IrenaNikaDefaultPanelControls.bin", 0 , Defs
	endif
end
//***********************************************************
//***********************************************************

Function IN2G_ReadIrenaGUIPackagePrefs(ForceRead)
	variable ForceRead
	//debugger
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	struct  IrenaPanelDefaults Defs 
	IN2G_InitConfigMain()
	//keep checking only rarely. 
	NVAR/Z LastDefaultsCheck=root:Packages:IrenaConfigFolder:LastDefaultsCheck
	if(!NVAR_Exists	(LastDefaultsCheck))
		variable/g root:Packages:IrenaConfigFolder:LastDefaultsCheck
		NVAR LastDefaultsCheck=root:Packages:IrenaConfigFolder:LastDefaultsCheck
		LastDefaultsCheck = 0
	endif
	if((DateTime - LastDefaultsCheck)>(60*60)||ForceRead)
		LastDefaultsCheck = DateTime
		SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
		NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize
		NVAR LegendSize=root:Packages:IrenaConfigFolder:LegendSize
		NVAR TagSize=root:Packages:IrenaConfigFolder:TagSize
		NVAR AxisLabelSize=root:Packages:IrenaConfigFolder:AxisLabelSize
		NVAR LegendUseFolderName=root:Packages:IrenaConfigFolder:LegendUseFolderName
		NVAR LegendUseWaveName=root:Packages:IrenaConfigFolder:LegendUseWaveName
		NVAR LastUpdateCheck=root:Packages:IrenaConfigFolder:LastUpdateCheck
		SVAR FontType=root:Packages:IrenaConfigFolder:FontType
		NVAR LastUpdateCheckIrena=root:Packages:IrenaConfigFolder:LastUpdateCheckIrena
		NVAR LastUpdateCheckNika=root:Packages:IrenaConfigFolder:LastUpdateCheckNika
		NVAR SelectedUncertainity = root:Packages:IrenaConfigFolder:SelectedUncertainity
		NVAR DoNotRestorePanelSizes=root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes
		NVAR Igor8UseLongNames=root:Packages:IrenaConfigFolder:Igor8UseLongNames
		NVAR UseUserNameString=root:Packages:IrenaConfigFolder:UseUserNameString
		NVAR UseLSQFitErrors=root:Packages:IrenaConfigFolder:UseLSQFitErrors
		variable PanelUp=0
		DOWindow IN2G_MainConfigPanel  
		if(V_Flag)
			PanelUp=1
		endif
		variable DoWarning=0, pOld, pStdDev, pSEM
		LoadPackagePreferences /MIS=1   "IrenaNika" , "IrenaNikaDefaultPanelControls.bin", 0 , Defs
		if(V_Flag==0)		
			//print Defs
			//print "Read Irena Panels and graphs preferences from local machine and applied them. "
			//print "Note that this may have changed font size and type selection originally saved with the existing experiment."
			//print "To change them please use \"Configure default fonts and names\""
			if(Defs.Version==1 || Defs.Version==2)		//Lets declare the one we know as 1
				//NI1_ReadNikaGUIPackagePrefs()				//read the old Nika preferences, if exist.... 
				DefaultFontType=Defs.PanelFontType
				DefaultFontSize = Defs.defaultFontSize
				LastUpdateCheck = Defs.LastUpdateCheck
				if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
					DefaultGUIFont /Win   all= {DefaultFontType, DefaultFontSize, 0 }
				else
					DefaultGUIFont /Mac   all= {DefaultFontType, DefaultFontSize, 0 }
				endif
				//and now recover the stored other parameters, no action on these...
				 LegendSize=Defs.LegendSize
				 TagSize=Defs.TagSize
				 AxisLabelSize=Defs.AxisLabelSize
				 LegendUseFolderName=Defs.LegendUseFolderName
				 LegendUseWaveName=Defs.LegendUseWaveName
				 FontType=Defs.LegendFontType
		 		 SelectedUncertainity = 0
				 LastUpdateCheckIrena = LastUpdateCheck
				 LastUpdateCheckNika  = LastUpdateCheck
			elseif(Defs.Version==3)
				DefaultFontType=Defs.PanelFontType
				if(strlen(DefaultFontType)<4)
					DefaultFontType="_IgorSmall"
				endif
				DefaultFontSize = Defs.defaultFontSize
				if(DefaultFontSize<6)
					DefaultFontSize=10
				endif
				LastUpdateCheck = Defs.LastUpdateCheckIrena
				LastUpdateCheckIrena = Defs.LastUpdateCheckIrena
				LastUpdateCheckNika = Defs.LastUpdateCheckNika
		 		SelectedUncertainity = Defs.Uncertainity 
				if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
					DefaultGUIFont /Win   all= {DefaultFontType, DefaultFontSize, 0 }
				else
					DefaultGUIFont /Mac   all= {DefaultFontType, DefaultFontSize, 0 }
				endif
				//and now recover the stored other parameters, no action on these...
				 LegendSize=Defs.LegendSize
				 TagSize=Defs.TagSize
				 AxisLabelSize=Defs.AxisLabelSize
				 LegendUseFolderName=Defs.LegendUseFolderName
				 LegendUseWaveName=Defs.LegendUseWaveName
				 FontType=Defs.LegendFontType
				 DoNotRestorePanelSizes = Defs.DoNotRestorePanelSizes
				 if(numtype(Defs.Igor8UseLongNames)==0)
				 	Igor8UseLongNames = Defs.Igor8UseLongNames
				 else
				 	Igor8UseLongNames = 1
				 	//print "Set Igor8UseLongNames to 1" 
				 endif	
				 if(numtype(Defs.UseUserNameString)==0)
				 	UseUserNameString = Defs.UseUserNameString
				 else
				 	UseUserNameString = 0
				 	print "Set UseUserNameString to 0" 
				 endif	
				 //UseLSQFitErrors was added in a reserved slot, older preference files have 0 there.
				 if(numtype(Defs.UseLSQFitErrors)==0)
				 	UseLSQFitErrors = Defs.UseLSQFitErrors
				 else
				 	UseLSQFitErrors = 0
				 endif	
				 
				//Nika uncertainity
				NVAR/z ErrorCalculationsUseOld=root:Packages:Convert2Dto1D:ErrorCalculationsUseOld
				NVAR/z ErrorCalculationsUseStdDev=root:Packages:Convert2Dto1D:ErrorCalculationsUseStdDev
				NVAR/z ErrorCalculationsUseSEM=root:Packages:Convert2Dto1D:ErrorCalculationsUseSEM
				DFref oldDf= GetDataFolderDFR()

				if(!NVAR_Exists(ErrorCalculationsUseOld))
					setDataFolder root:
					NewDataFolder/S/O Packages
					NewDataFolder/S/O Convert2Dto1D
					variable/g ErrorCalculationsUseOld, ErrorCalculationsUseStdDev, ErrorCalculationsUseSEM
					NVAR ErrorCalculationsUseOld=root:Packages:Convert2Dto1D:ErrorCalculationsUseOld
					NVAR ErrorCalculationsUseStdDev=root:Packages:Convert2Dto1D:ErrorCalculationsUseStdDev
					NVAR ErrorCalculationsUseSEM=root:Packages:Convert2Dto1D:ErrorCalculationsUseSEM
					setDataFolder OldDf
				endif
				pOld = ErrorCalculationsUseOld
				pStdDev = ErrorCalculationsUseStdDev
				pSEM = ErrorCalculationsUseSEM
				if(SelectedUncertainity==0)
					ErrorCalculationsUseOld=1
					ErrorCalculationsUseStdDev=0
					ErrorCalculationsUseSEM=0
				elseif(SelectedUncertainity==1)
					ErrorCalculationsUseOld=0
					ErrorCalculationsUseStdDev=1
					ErrorCalculationsUseSEM=0
				elseif(SelectedUncertainity==2)
					ErrorCalculationsUseOld=0
					ErrorCalculationsUseStdDev=0
					ErrorCalculationsUseSEM=1
				endif
				if(ErrorCalculationsUseOld && !pOld)
					print "Nika users : Uncertainty calculation method has changed to \"Old method (see manual for description)\""
				elseif(ErrorCalculationsUseStdDev && !pStdDev)
					print "Nika users : Uncertainty calculation method has changed to \"Standard deviation (see manual for description)\""
				elseif(ErrorCalculationsUseSEM && !pSEM)
					print "Nika users : Uncertainty calculation method has changed to \"Standard error of mean (see manual for description)\""
				endif
				SVAR/Z ColorTableName = root:Packages:Convert2Dto1D:ColorTableName
				if(!SVAR_Exists(ColorTableName))
					setDataFolder root:
					NewDataFolder/S/O Packages
					NewDataFolder/S/O Convert2Dto1D
					string/g ColorTableName
					SVAR ColorTableName = root:Packages:Convert2Dto1D:ColorTableName
					setDataFolder OldDf
				endif
				ColorTableName	= Defs.NikaColorTable	
				DoWIndow NI1A_Convert2Dto1DPanel
				if(V_Flag)
					PopupMenu ColorTablePopup,win=NI1A_Convert2Dto1DPanel,popvalue=ColorTableName
#if(Exists("NI1A_TopCCDImageUpdateColors")==6)					
					NI1A_TopCCDImageUpdateColors(1)
#endif
				endif
			else
				if(PanelUp==0)
					V_flag = IN2G_Alert(1, "Old version of GUI and Graph Fonts (font size and type preference) found. Do you want to update them now? These are set once on a computer and can be changed in \"Configure default fonts and names\"") 
					if(V_Flag==1)
						Execute("IN2G_MainConfigPanelProc() ")
					else
					//	SavePackagePreferences /Kill   "Irena" , "IrenaDefaultPanelControls.bin", 0 , Defs	//does not work below 6.10
					endif
				endif
			endif
		else 		//problem loading package defaults
			string defFnt
			variable defFntSize
			if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
				defFnt=stringFromList(0,IN2G_CreateUsefulFontList())
				defFntSize=12
			else
				defFnt="Geneva"
				defFntSize=9
			endif
			SVAR ListOfKnownFontTypes=root:Packages:IrenaConfigFolder:ListOfKnownFontTypes
			SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
			DefaultFontType = defFnt
			NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize
			DefaultFontSize = defFntSize
			IN2G_ChangePanelCOntrolsStyle()
			IN2G_SaveIrenaGUIPackagePrefs(0)
			V_flag = IN2G_Alert(1, "GUI and Graph defaults (font size and type preferences) not found. They were set to defaults. Do you want to set check now? These are set once on a computer and can be changed in \"Configure default fonts and names\" dialog") 
			if(V_Flag==1)
				Execute("IN2G_MainConfigPanelProc() ")
			endif	
		endif
	else
			//we read the parameters in the last hour. That shoudl be enough... 
	endif
end
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************

Proc IN2G_MainConfigPanelProc() 
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	DoWIndow IN2G_MainConfigPanel
	if(V_Flag)
		DoWIndow/F IN2G_MainConfigPanel
	else
		PauseUpdate    		// building window...
		NewPanel /K=1/W=(282,48,707,560) as "Configure Irena/Nika default fonts and names"
		DoWindow /C IN2G_MainConfigPanel
		SetDrawLayer UserBack
		SetDrawEnv fsize= 14,fstyle= 1,textrgb= (0,0,52224)
		DrawText 10,25,"Panels and graphs default fonts and names"
		SetDrawEnv fsize= 14,fstyle= 3, textrgb= (63500,4369,4369)
		DrawText 30,53,"Panel and controls font type & size (preference)"
		SetDrawEnv fsize= 14,fstyle= 3,textrgb= (63500,4369,4369)
		DrawText 30,150,"Graph text elements"
		SetDrawEnv fsize= 14,fstyle= 3,textrgb= (63500,4369,4369)
		DrawText 30,310,"Nika specific controls (if you need them)"
		SetDrawEnv fsize= 14,fstyle= 3,textrgb= (63500,4369,4369)
		DrawText 30,455,"Irena fitting tools uncertainties"
	//	SVAR ListOfKnownFontTypes=root:Packages:IrenaConfigFolder:ListOfKnownFontTypes
	
		PopupMenu DefaultFontType,pos={35,65},size={113,21},proc=IN2G_PopMenuProc,title="Panel Controls Font"
		PopupMenu DefaultFontType,mode=(1+WhichListItem(root:Packages:IrenaConfigFolder:DefaultFontType, root:Packages:IrenaConfigFolder:ListOfKnownFontTypes))
		PopupMenu DefaultFontType, popvalue=root:Packages:IrenaConfigFolder:DefaultFontType,value= #"IN2G_CreateUsefulFontList()"
		PopupMenu DefaultFontSize,pos={35,95},size={113,21},proc=IN2G_PopMenuProc,title="Panel Controls Font Size"
		PopupMenu DefaultFontSize,mode=(1+WhichListItem(num2str(root:Packages:IrenaConfigFolder:DefaultFontSize), "8;9;10;11;12;14;16;18;20;24;26;30;"))
		PopupMenu DefaultFontSize popvalue=num2str(root:Packages:IrenaConfigFolder:DefaultFontSize),value= #"\"8;9;10;11;12;14;16;18;20;24;26;30;\""
		Button DefaultValues title="Default",pos={290,70},size={120,20}
		Button DefaultValues proc=IN2G_KillPrefsButtonProc

		CheckBox DoNotRestorePanelSizes,pos={220,100},size={80,16},noproc,title="DO NOT restore Panel Sizes ?"
		CheckBox DoNotRestorePanelSizes,variable= root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes, help={"Check to avoid having Panel sizes restored"}

	
		PopupMenu LegendSize,pos={35,165},size={113,21},proc=IN2G_PopMenuProc,title="Legend Size"
		PopupMenu LegendSize,mode=(1+WhichListItem(num2str(root:Packages:IrenaConfigFolder:LegendSize), "8;9;10;11;12;14;16;18;20;24;26;30;"))
		PopupMenu LegendSize, popvalue=num2str(root:Packages:IrenaConfigFolder:LegendSize),value= #"\"8;9;10;11;12;14;16;18;20;24;26;30;\""
	//LegendUseFolderName:1;LegendUseWaveName
		CheckBox LegendUseFolderName,pos={195,165},size={25,16},noproc,title="Legend use Folder Names?"
		CheckBox LegendUseFolderName,variable= root:Packages:IrenaConfigFolder:LegendUseFolderName, help={"Check to use folder names in legends?"}
		CheckBox LegendUseWaveName,pos={195,205},size={25,16},noproc,title="Legend use Wave Names?"
		CheckBox LegendUseWaveName,variable= root:Packages:IrenaConfigFolder:LegendUseWaveName, help={"Check to use wave names in legends?"}
		PopupMenu TagSize,pos={49,195},size={96,21},proc=IN2G_PopMenuProc,title="Tag Size"
		PopupMenu TagSize,mode=(1+WhichListItem(num2str(root:Packages:IrenaConfigFolder:TagSize), "8;9;10;11;12;14;16;18;20;24;26;30;"))
		PopupMenu TagSize,popvalue=num2str(root:Packages:IrenaConfigFolder:TagSize),value= #"\"8;9;10;11;12;14;16;18;20;24;26;30;\""
		PopupMenu AxisLabelSize,pos={46,225},size={103,21},proc=IN2G_PopMenuProc,title="Label Size"
		PopupMenu AxisLabelSize,mode=(1+WhichListItem(num2str(root:Packages:IrenaConfigFolder:AxisLabelSize), "8;9;10;11;12;14;16;18;20;24;26;30;"))
		PopupMenu AxisLabelSize,popvalue=num2str(root:Packages:IrenaConfigFolder:AxisLabelSize),value= #"\"8;9;10;11;12;14;16;18;20;24;26;30;\""
		PopupMenu FontType,pos={48,255},size={114,21},proc=IN2G_PopMenuProc,title="Font type"
		PopupMenu FontType,mode=(1+WhichListItem(root:Packages:IrenaConfigFolder:FontType, root:Packages:IrenaConfigFolder:ListOfKnownFontTypes))
		PopupMenu FontType,popvalue=root:Packages:IrenaConfigFolder:FontType,value= #"root:Packages:IrenaConfigFolder:ListOfKnownFontTypes"
		//Long names handling
		CheckBox Igor8UseLongNames,pos={210,340},size={80,16},proc=IN2G_ConfigCheckProc,title="Use long names (Igor 8+) ?"
		CheckBox Igor8UseLongNames,variable= root:Packages:IrenaConfigFolder:Igor8UseLongNames, help={"Check to use long names in igor 8+?"}
		CheckBox UseUserNameString,pos={210,370},size={80,16},proc=IN2G_ConfigCheckProc,title="Use UserNameString ?"
		CheckBox UseUserNameString,variable= root:Packages:IrenaConfigFolder:UseUserNameString, help={"Check to use usernameString notfolder for GUI "}

		//Nika
		//CheckBox DoubleClickConverts,pos={250,340},size={80,16},noproc,title="Double click converts ?", mode=0
		//CheckBox DoubleClickConverts,variable= root:Packages:Convert2Dto1D:DoubleClickConverts, help={"Check to convert files on double click in Files selection"}
		CheckBox ErrorCalculationsUseOld,pos={10,340},size={80,16},proc=IN2G_ConfigErrorsCheckProc,title="Use Old Uncertainity ?", mode=1
		CheckBox ErrorCalculationsUseOld,variable= root:Packages:Convert2Dto1D:ErrorCalculationsUseOld, help={"Check to use Error estimates for before version 1.42?"}
		CheckBox ErrorCalculationsUseStdDev,pos={10,370},size={80,16},proc=IN2G_ConfigErrorsCheckProc,title="Use Std Devfor Uncertainity?", mode=1
		CheckBox ErrorCalculationsUseStdDev,variable= root:Packages:Convert2Dto1D:ErrorCalculationsUseStdDev, help={"Check to use Standard deviation for Error estimates "}
		CheckBox ErrorCalculationsUseSEM,pos={10,400},size={80,16},proc=IN2G_ConfigErrorsCheckProc,title="Use SEM for Uncertainity?", mode=1
		CheckBox ErrorCalculationsUseSEM,variable= root:Packages:Convert2Dto1D:ErrorCalculationsUseSEM, help={"Check to use Standard error of mean for Error estimates"}
		//Least square fitting uncertainties, used by Irena fitting tools
		CheckBox UseLSQFitErrors,pos={10,470},size={80,16},proc=IN2G_ConfigCheckProc,title="Report least square fit uncertainties ?"
		CheckBox UseLSQFitErrors,variable= root:Packages:IrenaConfigFolder:UseLSQFitErrors
		CheckBox UseLSQFitErrors,help={"Report least square fit parameter uncertainties (Igor W_sigma) together with fitted parameters. These are meaningful ONLY if uncertainties of your data are correct. Default is off."}
		Button OKButton title="OK",pos={290,520},size={120,20}
		Button OKButton proc=IN2G_KillPrefsButtonProc
	endif

EndMacro
//***********************************************************
//***********************************************************
//***********************************************************
Function IN2G_PopMenuProc(ctrlName,popNum,popStr) : PopupMenuControl
	String ctrlName
	Variable popNum
	String popStr
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (cmpstr(ctrlName,"LegendSize")==0)
		NVAR LegendSize=root:Packages:IrenaConfigFolder:LegendSize
		LegendSize = str2num(popStr)
	endif
	if (cmpstr(ctrlName,"TagSize")==0)
		NVAR TagSize=root:Packages:IrenaConfigFolder:TagSize
		TagSize = str2num(popStr)
	endif
	if (cmpstr(ctrlName,"AxisLabelSize")==0)
		NVAR AxisLabelSize=root:Packages:IrenaConfigFolder:AxisLabelSize
		AxisLabelSize = str2num(popStr)
	endif
	if (cmpstr(ctrlName,"FontType")==0)
		SVAR FontType=root:Packages:IrenaConfigFolder:FontType
		FontType = popStr
	endif
	if (cmpstr(ctrlName,"DefaultFontType")==0)
		SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
		DefaultFontType = popStr
		IN2G_ChangePanelControlsStyle()
	endif
	if (cmpstr(ctrlName,"DefaultFontSize")==0)
		NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize
		DefaultFontSize = str2num(popStr)
		IN2G_ChangePanelControlsStyle()
	endif
	IN2G_SaveIrenaGUIPackagePrefs(0)
End

//***********************************************************
//***********************************************************
Function IN2G_ConfigErrorsCheckProc(cba) : CheckBoxControl
	STRUCT WMCheckboxAction &cba

	NVAR ErrorCalculationsUseOld=root:Packages:Convert2Dto1D:ErrorCalculationsUseOld
	NVAR ErrorCalculationsUseStdDev=root:Packages:Convert2Dto1D:ErrorCalculationsUseStdDev
	NVAR ErrorCalculationsUseSEM=root:Packages:Convert2Dto1D:ErrorCalculationsUseSEM
	NVAR SelectedUncertainity=root:Packages:IrenaConfigFolder:SelectedUncertainity

	switch( cba.eventCode )
		case 2: // mouse up
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
			Variable checked = cba.checked
			if(stringmatch(cba.ctrlName,"ErrorCalculationsUseOld"))
				ErrorCalculationsUseOld = checked
				ErrorCalculationsUseStdDev=!checked
				ErrorCalculationsUseSEM=!checked
				SelectedUncertainity=0
			endif
			if(stringmatch(cba.ctrlName,"ErrorCalculationsUseStdDev"))
				ErrorCalculationsUseOld = !checked
				ErrorCalculationsUseStdDev=checked
				ErrorCalculationsUseSEM=!checked
				SelectedUncertainity=1
			endif
			if(stringmatch(cba.ctrlName,"ErrorCalculationsUseSEM"))
				ErrorCalculationsUseOld = !checked
				ErrorCalculationsUseStdDev=!checked
				ErrorCalculationsUseSEM=checked
				SelectedUncertainity=2
			endif
			break
	endswitch

	return 0
End
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//Checkboxes on the configuration panel which are meant to be remembered must store the preference
//right away. IN2G_ConfigMain force-reads the preference file every time the panel is opened, so a
//value which lives only in the global variable is thrown away unless the user happens to close with OK.
//Used by UseLSQFitErrors, Igor8UseLongNames and UseUserNameString.
//DoNotRestorePanelSizes deliberately does NOT use this - it is not meant to be remembered.
Function IN2G_ConfigCheckProc(cba) : CheckBoxControl
	STRUCT WMCheckboxAction &cba

	switch( cba.eventCode )
		case 2: // mouse up
			//control names are the same as the names of the globals in IrenaConfigFolder
			NVAR/Z ThisSetting = $("root:Packages:IrenaConfigFolder:"+cba.ctrlName)
			if(NVAR_Exists(ThisSetting))
				ThisSetting = cba.checked
			endif
			IN2G_SaveIrenaGUIPackagePrefs(0)
			break
	endswitch

	return 0
End

//***********************************************************
//***********************************************************
Function IN2G_KillPrefsButtonProc(ba) : ButtonControl
	STRUCT WMButtonAction &ba

	switch( ba.eventCode )
		case 2: // mouse up
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
			// click code here
			if(stringmatch(ba.ctrlName,"OKBUtton"))
				IN2G_SaveIrenaGUIPackagePrefs(0)
 				KillWIndow/Z IN2G_MainConfigPanel
			elseif(stringmatch(ba.ctrlName,"DefaultValues"))
				string defFnt
				variable defFntSize
				if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
					defFnt=stringFromList(0,IN2G_CreateUsefulFontList())
					defFntSize=12
				else
					defFnt="Geneva"
					defFntSize=9
				endif
				SVAR ListOfKnownFontTypes=root:Packages:IrenaConfigFolder:ListOfKnownFontTypes
				SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
				DefaultFontType = defFnt
				NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize
				DefaultFontSize = defFntSize
				IN2G_ChangePanelCOntrolsStyle()
				IN2G_SaveIrenaGUIPackagePrefs(0)
				PopupMenu DefaultFontType,win=IN2G_MainConfigPanel, mode=(1+WhichListItem(defFnt, ListOfKnownFontTypes))
				PopupMenu DefaultFontSize,win=IN2G_MainConfigPanel, mode=(1+WhichListItem(num2str(defFntSize), "8;9;10;11;12;14;16;18;20;24;26;30;"))
			endif
			break
	endswitch
	return 0
End

//***********************************************************
//***********************************************************
//***********************************************************

//***********************************************************
//***********************************************************
Function/S IN2G_LkUpDfltStr(StrName)
	string StrName

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string result
	DFref oldDf= GetDataFolderDFR()

	SetDataFolder root:
	if(!DataFolderExists("root:Packages:IrenaConfigFolder"))
		IN2G_InitConfigMain()
	endif
	SetDataFolder root:Packages
	setDataFolder root:Packages:IrenaConfigFolder
	SVAR /Z curString = $(StrName)
	if(!SVAR_exists(curString))
		IN2G_InitConfigMain()
		SVAR curString = $(StrName)
	endif	
	result = 	"'"+curString+"'"
	setDataFolder OldDf
	return result
end
//***********************************************************
//***********************************************************

Function/S IN2G_LkUpDfltVar(VarName)
	string VarName

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string result
	DFref oldDf= GetDataFolderDFR()

	SetDataFolder root:
	if(!DataFolderExists("root:Packages:IrenaConfigFolder"))
		IN2G_InitConfigMain()
	endif
	SetDataFolder root:Packages
	setDataFolder root:Packages:IrenaConfigFolder
	NVAR /Z curVariable = $(VarName)
	if(!NVAR_exists(curVariable))
		IN2G_InitConfigMain()
		NVAR curVariable = $(VarName)
	endif	
	if(curVariable>=10)
		result = num2str(curVariable)
	else
		result = "0"+num2str(curVariable)
	endif
	setDataFolder OldDf
	return result
end
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************

//***********************************************************
//***********************************************************
//This returns 1 when user asked for least square fit uncertainties to be reported, 0 otherwise.
//Safe to call from any Irena/Nika/Indra tool at any time, it creates the configuration
//folder and the variable when they are missing (old experiments).
//***********************************************************
//***********************************************************
//Reduced Chi-squared = Chi-squared/(N-P), where N is the number of fitted data points and P the
//number of fitted (free) parameters. This is the quantity which should be near 1 for a good fit
//when the uncertainties of the data are correct. Igor's V_chisq is the RAW weighted sum of squares,
//sum over points of ((data-model)/uncertainty)^2, and is NOT divided by anything.
//All Irena fitting tools use this one function so the definition cannot drift apart between them.
Function IN2G_ReducedChiSq(ChiSq, NumPoints, NumParams)
	variable ChiSq, NumPoints, NumParams

	variable DegreesOfFreedom = NumPoints - NumParams
	if(!(DegreesOfFreedom>=1))			//also catches NaN and negative values
		DegreesOfFreedom = 1
	endif
	return ChiSq/DegreesOfFreedom
End

//***********************************************************
//***********************************************************
Function IN2G_UseLSQFitErrors()

	NVAR/Z UseLSQFitErrors = root:Packages:IrenaConfigFolder:UseLSQFitErrors
	if(!NVAR_Exists(UseLSQFitErrors))
		IN2G_InitConfigMain()
		NVAR/Z UseLSQFitErrors = root:Packages:IrenaConfigFolder:UseLSQFitErrors
		if(!NVAR_Exists(UseLSQFitErrors))
			return 0
		endif
	endif
	if(numtype(UseLSQFitErrors)!=0)
		return 0
	endif
	return (UseLSQFitErrors!=0)
end
//***********************************************************
//***********************************************************

Function IN2G_ChangePanelControlsStyle()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR DefaultFontType=root:Packages:IrenaConfigFolder:DefaultFontType
	NVAR DefaultFontSize=root:Packages:IrenaConfigFolder:DefaultFontSize

	if (stringMatch(IgorInfo(2),"*Windows*"))		//Windows
		DefaultGUIFont /Win   all= {DefaultFontType, DefaultFontSize, 0 }
	else
		DefaultGUIFont /Mac   all= {DefaultFontType, DefaultFontSize, 0 }
	endif

end
//***********************************************************
//=======================================================================================
// SECTION: Panel Resizing and Scaling
//   Attaches resize hooks to panels so that controls reposition/resize when the user
//   drags the panel window. Also: resetting all panels to stored sizes, saving and
//   reading panel size information in window notes, and point/pixel conversion.
//=======================================================================================
//***********************************************************
//***********************************************************
//***********************************************************
//***********************************************************
Function IN2G_AddResizeInformationToPanel(panelName)
			string panelName
			IN2G_PanelAppendSizeRecordNote(panelName)
			SetWindow $panelName,hook(ResizePanelControls)=IN2G_PanelResizePanelSize
			IN2G_ResetPanelSize(panelName,1)
			STRUCT WMWinHookStruct s
			s.eventcode=6
			s.winName=panelName
			IN2G_PanelResizePanelSize(s)
end
//***********************************************************
Function IN2G_PanelResizePanelSize(s)
	STRUCT WMWinHookStruct &s
		//add to the end of panel forming macro these two lines:

	if ( s.eventCode == 6 && (WinType(s.winName)==7))	// resized and is panel, not usable for others. 
		////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		GetWindow $(s.winName), note
		string OrigInfo=S_Value
		if(strlen(OrigInfo)<20)				//too short for anything meaningful
			return 0
		endif
		//print OrigInfo
		//print StringByKey("DataDisplay", OrigInfo)	
		GetWindow $s.winName wsize					 
		//wsizeRM?, wsizeDC returns pixels, wsize is in points.
		//MoveWindow is in points <<<<<< !!!!!!!   
		//ModifyControl pos is in pixels, size is in pixels
		//convert using: WidthPoints= WidthPixels * PanelResolution(panelName)/ScreenResolution
		//John Weeks, WM
		//1) Use GetWindow wsize to get window coordinates, not wsizeDC
		//2) For use with MoveWindow, (which wants points, unless you use /I or /M) just use those coordinates.
		//3) For use with NewPanel and for positioning and sizing controls, scale the coordinates using screenResolution/PanelResolution("winname")
		Variable left = V_left
		Variable right = V_right 
		Variable top = V_top
		Variable bottom = V_bottom
		variable horScale, verScale, OriginalWidth, OriginalHeight, CurHeight, CurWidth
		variable moveLeft, MoveRight, MoveTop, moveBottom 			//these need to be in points!! What a mess...
		//variable moveConvFac=PanelResolution(s.winName)/ScreenResolution
		variable OriginalResolution=NumberByKey("Resolution", OrigInfo, ":", ";")
		//SCREEN1:DEPTH=32,RECT=0,0,3840
		string ScreenInfo=StringByKey("SCREEN1", IgorInfo(0)  , ":", ";")+","
		ScreenInfo = RemoveListItem(0, ScreenInfo, ",")
		variable ScreenWidth=str2num(stringFromList(2,StringByKey("RECT", ScreenInfo, "=", ";"),","))
		variable ScreenHeight=str2num(stringFromList(3,StringByKey("RECT", ScreenInfo, "=", ";"),","))
		if(numtype(OriginalResolution)!=0)
			if(StringMatch(IgorInfo(2), "Windows" )) 
				OriginalResolution = 96
			else	//Windows 
				OriginalResolution = 72
			endif
		endif 
		//debug
		variable moveConvFac=screenResolution/OriginalResolution
		OriginalWidth = NumberByKey("PanelWidth", OrigInfo, ":", ";")		//pixels
		OriginalHeight = NumberByKey("PanelHeight", OrigInfo, ":", ";")	//pixels
		CurWidth = abs(right-left) 													//with DC is pixels
		CurHeight = abs(bottom-top)													//with DC is pixels

		variable scaleWidth, scaleheight
		scaleWidth = CurWidth/OriginalWidth
		scaleheight = CurHeight/OriginalHeight
		//variable scaleSelect=min(scaleWidth,scaleheight)		//pick smaller
		variable scaleSelect=(scaleWidth+scaleheight)/2		//average values. 
		scaleSelect = min(scaleSelect,8)							//8 is max allowed
		scaleSelect = max(scaleSelect,0.25)						//0.25 is min allowed 
		modifyPanel/W=$(s.winName) expand=scaleSelect
		//GetWindow $(s.winName) wsize
		//variable newWidth = V_right - V_left
		//variable newHeight = V_bottom - V_top		
		variable newWidth = OriginalWidth*scaleSelect
		variable newHeight = OriginalHeight*scaleSelect
		MoveWindow/W=$(s.winName) left, top, left+newWidth, top+newHeight
		moveLeft = left
		MoveTop = top
		MoveRight = left+newWidth
		moveBottom = top+newHeight
		//Better way, let's lets store it in preferences...
		STRUCT IrenaNikaPanelSizePos PrefsPos
		PrefsPos.version = kPrefsVersion
		PrefsPos.panelCoords[0] = MoveRight-moveLeft		//width
		PrefsPos.panelCoords[1] = moveBottom-MoveTop		//height
		PrefsPos.panelCoords[2] = moveLeft					//left
		PrefsPos.panelCoords[3] = MoveTop						//top
		PrefsPos.panelCoords[4] = MoveRight					//right
		PrefsPos.panelCoords[5] = moveBottom					//bottom
		string Prefname=s.winName+".bin"
		SavePackagePreferences/FLSH=1 kPackageName, Prefname, kPrefsRecordID, PrefsPos	
		return 1
	else
		return 0	
	endif
end


//***********************************************************
//***********************************************************
// Structure definition for panel position and size restore... 
	static Constant kPrefsVersion = 100
	static StrConstant kPackageName = "Irena Nika SAS packages"
	static Constant kPrefsRecordID = 0

Structure IrenaNikaPanelSizePos
	uint32	version		// Preferences structure version number. 100 means 1.00.
	double panelCoords[6]	// width, height, left, top, right, bottom
	uint32 reserved[100]	// Reserved for future use
EndStructure

//***********************************************************
//***********************************************************
Function IN2G_ResetSizesForAllPanels(WindowProcNames)
	string WindowProcNames			//contains list of panels of this package
	//this function is used after compile and will reset all panels to proper size...
	variable i
	string PanelName
	For(i=0;i<ItemsInList(WindowProcNames);i+=1)
		PanelName = StringFromList(0,(StringFromList(i, WindowProcNames, ";")+"="),"=")
		DoWindow $PanelName 
		if(V_Flag)
			//Need to check, if the panel has panel note with description, and if needed do nothing
			//look in note for "PanelLeft:"
			GetWindow $panelName, note				//store existing note. 
			string ExistingNote=S_Value
			if(GrepString(S_Value, "PanelLeft:" ))		//there is record of size, we can continue...
				IN2G_ResetPanelSize(PanelName, 0)
				DoWIndow/F $(PanelName)
				STRUCT WMWinHookStruct s
				s.eventcode=6
				s.winName=panelName
				IN2G_PanelResizePanelSize(s)
			endif
		endif 
	endfor
end
//***********************************************************
//***********************************************************

Function IN2G_ResetPanelSize(PanelNameLocal, setSizeIfNeeded)
	string PanelNameLocal
	variable setSizeIfNeeded

	NVAR/Z DoNotRestorePanelSizes=root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes
	if(!NVAR_Exists(DoNotRestorePanelSizes))
		NewDataFOlder/O root:Packages
		NewDataFOlder/O root:Packages:IrenaConfigFolder
		variable/g root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes
		NVAR DoNotRestorePanelSizes=root:Packages:IrenaConfigFolder:DoNotRestorePanelSizes
	endif

	string packageFileName = PanelNameLocal+".bin"
	STRUCT IrenaNikaPanelSizePos PrefsPos
	LoadPackagePreferences kPackageName, packageFileName, kPrefsRecordID, PrefsPos
	variable Left, Top, right, bottom, width, height
	string PanelNameOld
	if(PrefsPos.version!=kPrefsVersion)
		print "Preferences for panel "+PanelNameLocal+" not found or wrong version found..."
	endif
	width 	= 	PrefsPos.panelCoords[0]
	height	=	PrefsPos.panelCoords[1]
	Left	=	PrefsPos.panelCoords[2]
	Top		=	PrefsPos.panelCoords[3]
	right	=	PrefsPos.panelCoords[4]
	bottom	=	PrefsPos.panelCoords[5]
	variable FoundValidPrefs=0
	if(width>100 && height>100 && Left < right && top < bottom && PrefsPos.version==kPrefsVersion)
		FoundValidPrefs = 1
	endif
	//separate scaling for large panels
	variable WidthScale=50
	variable HeightScale = 70
	if(stringmatch(PanelNameLocal,"IR3D_DataMergePanel"))
		WidthScale = 95
		HeightScale = 90
	endif
	GetWindow $PanelNameLocal wsize				
	if(Width> IN2G_ScreenWidthHeight("Width")*WidthScale)
		Width = IN2G_ScreenWidthHeight("Width")*WidthScale
	endif
	if(Height> IN2G_ScreenWidthHeight("Height")*HeightScale)
		Height = IN2G_ScreenWidthHeight("Height")*HeightScale
	endif
	variable keys= GetKeyState(0)
	if(keys>0 || FoundValidPrefs<1 || DoNotRestorePanelSizes)		//ANY modifier key was pressed or no/incorrect pref file was found, reset the size
		//nothing to do here, resetting size
	else
		//need to figure out how much to resize the panel here. 
		variable curExpand, newExpand
		//curExpand=PanelResolution($PanelNameLocal)/PanelResolution("")
		modifyPanel/W=$(PanelNameLocal) expand=1
		GetWindow $PanelNameLocal wsize
		//V_left, V_top, V_right, V_bottom
		newExpand = 0.5*((width/(V_right-V_left))+(Height/(V_bottom-V_top)))
		modifyPanel/W=$(PanelNameLocal) expand=newExpand
	endif
	//and save new widnwos position. 
	GetWindow $PanelNameLocal wsize
	MoveWindow/W=$PanelNameLocal V_left, V_top, V_right, V_bottom
	PrefsPos.version = kPrefsVersion
	PrefsPos.panelCoords[0] = V_right-V_left		//width
	PrefsPos.panelCoords[1] = V_bottom-V_top		//height
	PrefsPos.panelCoords[2] = V_left					//left
	PrefsPos.panelCoords[3] = V_top					//top 
	PrefsPos.panelCoords[4] = V_right					//right
	PrefsPos.panelCoords[5] = V_bottom				//bottom
	if(setSizeIfNeeded)
		SavePackagePreferences/FLSH=1 kPackageName, packageFileName, kPrefsRecordID, PrefsPos
	endif

	
end
//***********************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_PanelAppendSizeRecordNote(panelName)
	string panelName
	string PanelRecord=""
	//find size of the panel
	DoWIndow $panelName
	if(V_Flag==0)
		return 0
	endif
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//store main window size
	GetWindow $panelName wsize 		//this value is in pixels
	variable PLatform=0		//0 Mac, 1 Windows
	if(StringMatch(IgorInfo(2), "Windows"))
		PLatform = 1
	endif
	//John Weeks, WM
	//1) Use GetWindow wsize to get window coordinates, not wsizeDC
	//2) For use with MoveWindow, (which wants points, unless you use /I or /M) just use those coordinates.
	//3) For use with NewPanel and for positioning and sizing controls, scale the coordinates using screenResolution/PanelResolution("winname")
	PanelRecord+="PanelLeft:"+num2str(V_left)+";PanelWidth:"+num2str(V_right-V_left)+";PanelTop:"+num2str(V_top)+";PanelHeight:"+num2str(V_bottom-V_top)+";Resolution:"+num2str(ScreenResolution)+";"	
	if(PLatform)	//WIndows
		Button ResizeButton title=" \\W532",size={18,18}, win=$panelName, pos={IN2G_ConvertPointToPix(panelName, V_right-V_left-10),IN2G_ConvertPointToPix(panelName, V_bottom-V_top-10)}, disable=2
	else
		Button ResizeButton title=" \\W532",size={18,18}, win=$panelName, pos={IN2G_ConvertPointToPix(panelName, V_right-V_left-18),IN2G_ConvertPointToPix(panelName, V_bottom-V_top-18)}, disable=2
	endif
	GetWindow $panelName, note				//store existing note. 
	string ExistingNote=S_Value
	variable i, j
	string ControlsRecords=""
	string ListOfPanels=panelName+";"
	string TmpNm=""
	string controlslist=""
	string tmpPanelName, tmpName1
	string SubwindowList=ChildWindowList(panelName )		//do we have subwindows? 
	if(Strlen(SubwindowList)>0)
		ListOfPanels+=SubwindowList
	endif
	controlslist = ControlNameList("", ";")		
	For(i=0;i<ItemsInList(controlslist, ";");i+=1)
		TmpNm = StringFromList(i, controlslist, ";")
		ControlInfo $(TmpNm)				//Dimensions and position of the named control in pixels
		//V_Height, V_Width, V_top, V_left
		ControlsRecords+=TmpNm+"Left:"+num2str(V_left)+";"+TmpNm+"Width:"+num2str(V_width)+";"+TmpNm+"Top:"+num2str(V_top)+";"+TmpNm+"Height:"+num2str(V_Height)+";"
		//special cases...
		if(abs(V_Flag)==5||abs(V_Flag)==3)		//SetVariable
			ControlsRecords+=TmpNm+"bodyWidth:"+StringByKey("bodyWidth", S_recreation, "=",",")+";"
		endif
	endfor
	For(j=1;j<ItemsInList(ListOfPanels,";");j+=1)
			tmpPanelName = StringFromList(j, ListOfPanels,";")
			tmpName1 = StringFromList(0, ListOfPanels,";")+"#"+StringFromList(j, ListOfPanels,";")
			//record position of the subwindow, may be needed... 
			GetWindow $tmpName1 wsize 
			//print V_left; print V_right; print V_top; print V_Bottom
			ControlsRecords+=tmpName1+"Left:"+num2str(V_left)+";"+tmpName1+"Right:"+num2str(V_right)+";"+tmpName1+"Top:"+num2str(V_top)+";"+tmpName1+"Bottom:"+num2str(V_Bottom)+";"
			setActiveSubwindow $tmpName1
			controlslist = ControlNameList(tmpName1, ";")		
			For(i=0;i<ItemsInList(controlslist, ";");i+=1)
				TmpNm = StringFromList(i, controlslist, ";")
				ControlInfo $(TmpNm)
				ControlsRecords+=tmpPanelName+TmpNm+"Left:"+num2str(V_left)+";"+tmpPanelName+TmpNm+"Width:"+num2str(V_width)+";"+tmpPanelName+TmpNm+"Top:"+num2str(V_top)+";"+tmpPanelName+TmpNm+"Height:"+num2str(V_Height)+";"
				//special cases...
				if(abs(V_Flag)==5||abs(V_Flag)==3)		//SetVariable
					ControlsRecords+=tmpPanelName+TmpNm+"bodyWidth:"+StringByKey("bodyWidth", S_recreation, "=",",")+";"
				endif
			endfor
			SetActiveSubwindow ##
	endfor
	if(!StringMatch(ExistingNote, "*;"))
		ExistingNote+=";"
	endif
	SetWindow $panelName, note=ExistingNote+PanelRecord+ControlsRecords
end

//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_ConvertPointToPix(PanelName, PointsIn)
	string PanelName
	variable PointsIn
	variable PixsOut
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	PixsOut = PointsIn* ScreenResolution/PanelResolution(PanelName)
	return PixsOut
end
Function IN2G_ConvertPixToPoint(PanelName, PixsIn)
	string PanelName
	variable PixsIn
	variable PointsOut
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	PointsOut = PixsIn/(ScreenResolution/PanelResolution(PanelName))
	return PointsOut
end
#if Exists("PanelResolution") != 3
Static Function PanelResolution(wName)	// For compatibility with Igor 7
	String wName
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 72
End
#endif

//*****************************************************************************************************************
//*****************************************************************************************************************
//Function ////IN2G_PrintDebugStatement(CurrentDebugLevel, DebugLevel,DebugStatement)
//	variable CurrentDebugLevel, DebugLevel
//	string DebugStatement
//	
//	if(CurrentDebugLevel>=DebugLevel)
//		string Location=GetRTStackInfo(3)
//		print Secs2Date(DateTime,2)	+Secs2Time(DateTime,3)+"  :  "+Location +" : "+ DebugStatement
//	endif
//
//end
//*****************************************************************************************************************
////*****************************************************************************************************************
//Function IN2G_PrintDebugWhichProCalled(FunctionName)
//	string FunctionName
//	if(IrenaDebugLevel==5)
//		
//		print Secs2Date(DateTime,2)	+Secs2Time(DateTime,3)+"  :  now in "+GetRTStackInfo(1)	
//	endif
//end
//
//=======================================================================================
// SECTION: Graph / Window Utilities
//   Functions for cloning windows (graph or table) with their data, color-coding
//   wave traces, and inserting a subwindow at the current graph marquee selection.
//=======================================================================================
//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_CloneWindow()
	string NewWindowName
	string topWindow=WinName(0,1)
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//IN2G_CloneWindow2()
	IN2G_DuplicateGraphAndData()	
end
//*****************************************************************************************************************
//*****************************************************************************************************************
static Function IN2G_DuplicateGraphAndData()
	//this will duplicate top X-Y graph and copy all data (including optional error bars) to new folder. 
	//Only X-Y graphs supported. 
	//fails on graphs with subwindow for now!
	String curr_folder=GetDataFolder(1)
	string GraphwinNmOld=WinName(0,1)
	String win_rec=WinRecreation(GraphwinNmOld,0)									//recreation macro for current old graph.
	string GraphwinNmNew
	if(strlen(GraphwinNmOld)<1)
		print "No top graph"
		abort
	endif
	Variable i,j
	String trace, tempYName, tempXName, nameStr
	String traces, SubwindowNames
	//create a copy of the current top graph 
	DoWIndow/F $(GraphwinNmOld)
	DoIgorMenu "Edit", "Duplicate"		
	if(V_Flag!=1)
		print "Could not clone window, something went wrong or no graph window exists"
		abort	
	endif		
	//was duplicated. need to copy data									//success, new graph created 
	setDataFolder root:														//need to be in root to be able to check for name
	GraphwinNmNew=WinName(0,1)												//name which Duplicate Graph command created 
	nameStr=GraphwinNmNew
	SubwindowNames = ChildWindowList(GraphwinNmNew)					//list of subwindows... 
	if(CheckName(nameStr,11)!=0)
		nameStr = uniquename(nameStr,11,0)									//if needed, modified folder name to be unique in root folder
	endif
	//nameStr is now unique folder name based on GraphwinNmNew 
	//this is the main window... 
	NewDataFolder /S root:$nameStr											//new folder for data. 
	traces=TraceNameList(GraphwinNmNew,";",3)							//all traces in the new graph
	for(i=ItemsInList(traces)-1;i>=0;i-=1)								//iterate from back or #N will keep being reordered
		trace=StringFromList(i,traces)										//a trace
		Wave TraceWave=TraceNameToWaveRef(GraphwinNmNew,trace)		//waveY
		Wave /Z TraceXWave=XWaveRefFromTrace(GraphwinNmNew,trace)	//waveX if exists
		tempYName = NameOfWave(TraceWave)									//waveY name
		if(CheckName(tempYName, 1)!=0)
			tempYName = uniquename(tempYName,1,0)							//if needed modified waveY name to be unique in current folder
		endif
		Duplicate/O TraceWave $tempYName									//copy of waveY in current folder.  
		if(waveexists(TraceXWave))											//same treatment for X wave, if exists
			tempXName = NameOfWave(TraceXWave)
			if(CheckName(tempXName, 1)!=0)
				tempXName = uniquename(tempXName,1,0)						//if needed modified waveX name to be unique in current folder
			endif
			Duplicate /O TraceXWave $tempXName								//copy of waveX in current folder.  
			ReplaceWave /X/W=$(GraphwinNmNew) trace=$(trace) , $tempXName		//this swaps the old X wave with the new copy
		endif
		ReplaceWave /W=$(GraphwinNmNew) trace=$(trace) , $tempYName				//this swaps the old Y wave with the new copy
	endfor
	//now we need to deal with subwindows, if present...
	string SubWinName, tempSubWinFullname
	if(ItemsInList(SubwindowNames)>0)
		For(j=0;j<ItemsInList(SubwindowNames);j+=1)
			SubWinName = StringFromList(j,SubwindowNames)
			tempSubWinFullname = GraphwinNmNew+"#"+SubWinName
			NewDataFolder /S $(SubWinName)
			traces=TraceNameList(tempSubWinFullname,";",3)
			for(i=ItemsInList(traces)-1;i>=0;i-=1)								//iterate from back or #N will keep being reordered
					trace=StringFromList(i,traces)										//a trace
					Wave TraceWave=TraceNameToWaveRef(tempSubWinFullname,trace)		//waveY
					Wave /Z TraceXWave=XWaveRefFromTrace(tempSubWinFullname,trace)	//waveX if exists
					tempYName = NameOfWave(TraceWave)									//waveY name
					if(CheckName(tempYName, 1)!=0)
						tempYName = uniquename(tempYName,1,0)							//if needed modified waveY name to be unique in current folder
					endif
					Duplicate/O TraceWave $tempYName									//copy of waveY in current folder.  
					if(waveexists(TraceXWave))											//same treatment for X wave, if exists
						tempXName = NameOfWave(TraceXWave)
						if(CheckName(tempXName, 1)!=0)
							tempXName = uniquename(tempXName,1,0)						//if needed modified waveX name to be unique in current folder
						endif
						Duplicate /O TraceXWave $tempXName								//copy of waveX in current folder.  
						ReplaceWave /X/W=$(tempSubWinFullname) trace=$(trace) , $tempXName		//this swaps the old X wave with the new copy
					endif
					ReplaceWave /W=$(tempSubWinFullname) trace=$(trace) , $tempYName				//this swaps the old Y wave with the new copy
			endfor
			setDataFolder root:$nameStr
		endfor
	endif
	//these are X-Y data, now we need to copy error bars also...
	win_rec=WinRecreation(GraphwinNmNew,0)									//recreation macro for current updated graph.
	String errorbar_names, errorbar_name
	String errorbar_path
	String line, lineNew
	// Copy error bars if they exist. Assume only symmetric (+/- error wave) error bars   
	for(i=0;i<ItemsInList(win_rec,"\r");i+=1)		  
		line=StringFromList(i,win_rec,"\r")
		if(StringMatch(line, "*/HOST*"))										//here start subwindow syntax, get out of here and go to subwindows... 
			break
		endif
		if(StringMatch(line,"*ErrorBars*"))								//line with "ErrorBars command"
			SplitString/E=",.*" line											//ugly way of pulling out errorbar_path
			sscanf S_value,"%*[^=]=(%[^)])",errorbar_names				//ugly way of pulling out errorbar_path
			for(j=0;j<1;j+=1)
				errorbar_path=StringFromList(j,errorbar_names,",")	//errorbar_path now is path to wave for error bars, again, assuming same up/down. 	
				sscanf errorbar_path,"%[^[])",errorbar_path				//ugly way of pulling out errorbar_path
				errorbar_name=StringFromList(ItemsInList(errorbar_path,":")-1,errorbar_path,":")		//get error wave name
				if(CheckName(errorbar_name, 1)!=0)
	 				errorbar_name = uniquename(errorbar_name,1,0)			//make the new error wave name unique, if necessary... 
				endif
				Duplicate /O $("root"+errorbar_path) $errorbar_name		//duplicate to new wave
			endfor
			lineNew = ReplaceString(errorbar_path, line, errorbar_name)		//create a new ErrorBar command line for error bars
			Execute/Q/Z(lineNew)															//and run it on the graph. 
		endif
	endfor
	//done with error bars in main graph... 
	//subwindows are next... 
	if(ItemsInList(SubwindowNames)>0)											//are tehre any subwindows?
		For(j=0;j<ItemsInList(SubwindowNames);j+=1)							//iterate over them
			SubWinName = StringFromList(j,SubwindowNames)					//this is the subwindow name
			tempSubWinFullname = GraphwinNmNew+"#"+SubWinName				//full name including main graph name
			setDataFolder $(SubWinName)											//here should be data 
			win_rec=WinRecreation(tempSubWinFullname,0)						//this is recreation macro for subwindow only 
			for(i=0;i<ItemsInList(win_rec,"\r");i+=1)		  				//look for Errorbar line
				line=StringFromList(i,win_rec,"\r")							
				if(StringMatch(line,"*ErrorBars*"))								//line with "ErrorBars command"
					SplitString/E=",.*" line											//ugly way of pulling out errorbar_path
					sscanf S_value,"%*[^=]=(%[^)])",errorbar_names				//ugly way of pulling out errorbar_path
					for(j=0;j<1;j+=1)
						errorbar_path=StringFromList(j,errorbar_names,",")	//errorbar_path now is path to wave for error bars, again, assuming same up/down. 	
						sscanf errorbar_path,"%[^[])",errorbar_path				//ugly way of pulling out errorbar_path
						errorbar_name=StringFromList(ItemsInList(errorbar_path,":")-1,errorbar_path,":")		//get error wave name
						if(CheckName(errorbar_name, 1)!=0)
			 				errorbar_name = uniquename(errorbar_name,1,0)			//make the new error wave name unique, if necessary... 
						endif
						Duplicate /O $("root"+errorbar_path) $errorbar_name		//duplicate to new wave
					endfor
					lineNew = ReplaceString(errorbar_path, line, errorbar_name)									//create a new ErrorBar command line for error bars
					lineNew = ReplaceString("ErrorBars", lineNew, "ErrorBars /W="+tempSubWinFullname)		//create a new ErrorBar command line for error bars, need to add /W=Win#Subwin
					Execute(lineNew)																						//and run it on the graph. 
				endif
			endfor
			setDataFolder root:$nameStr												//back to main folder. 
		endfor
	endif		
	DoWindow/T $(GraphwinNmNew), "Duplicate of "+GraphwinNmOld+", data in root:"+nameStr					//append user friendly name. 
	//should be done. 
	SetDataFolder $curr_folder
end 
 

//*****************************************************************************************************************
//*****************************************************************************************************************
 
//Macro IN2G_ColorWaves()
//	Variable rev = 1
//	String colorTable = "RainbowCycle"
//	IN2G_ColorTraces(rev, colorTable)
//End
// 
Function IN2G_ColorTraces( )
//% V1.5
	Variable rev = 1
	String colorTable = "RainbowCycle"
 
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String list = TraceNameList( "", ";", 1 )
	Variable numItems = ItemsInList( list )
	if ( numItems == 0 )
		return 0
	endif
 
	ColorTab2Wave $colorTable
	Wave M_colors	
 
	Variable index, traceindex
	for( index = 0; index < numItems; index += 1 )			
		Variable row = ( index/numItems )*DimSize( M_Colors, 0 )
		traceindex = ( rev == 0 ? index : numItems - index )
		Variable red = M_Colors[ row ][ 0 ], green = M_Colors[ row ][ 1 ], blue = M_Colors[ row ][ 2 ]
		ModifyGraph/Z rgb[ traceindex ] = ( red, green, blue )
	endfor
 
	KillWaves/Z M_colors
End

//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_CreateSubwindowAtMarqee()
       GetMarquee/K
       Variable left= V_left, right= V_right, top= V_top, bottom= V_bottom

			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
       GetWindow kwTopWin, gsize
       String slashw
       sprintf slashw,"/W=(%g,%g,%g,%g)",left/V_right,top/V_bottom,right/V_right,bottom/V_bottom

       String wName
       Prompt wName,"Graph or table to insert",popup, WinList("*", ";","WIN:3")
       IN2G_AgentNoDialog("pick a window")
       DoPrompt "pick a window",wName
       if( V_Flag )
               return 0
       endif

       String rm= WinRecreation(wName,0)
       Variable swpos= StrSearch(rm,"/W",0)
       Variable swend= StrSearch(rm,")",swpos)

       rm[swpos,swend]="/HOST=#"+slashw

       // here we try to insert a return before stuff that doesn't apply to the inset gets executed
       Variable i,quitpos= -1
       String quitstrs= "ShowInfo;ShowTools;ControlBar;NewPanel"
       for(i=0;;i+=1)
               String quitstr= StringFromList(i,quitstrs)
               if( strlen(quitstr) == 0 )
                       break
               endif
               quitpos=  StrSearch(rm,quitstr,0)
               if( quitpos != -1 )
                       break;
               endif
       endfor
       if( quitpos != -1 )
               rm[quitpos]= "return;"
       endif
       Execute rm
end

//=======================================================================================
// SECTION: Coordinate Conversions (Q <-> d-spacing <-> 2-theta)
//   One-line conversion functions between scattering vector Q (inverse Angstrom),
//   d-spacing (Angstrom), and two-theta (degrees). Wavelength parameter is accepted
//   for uniformity but is only used for 2-theta conversions.
//=======================================================================================
//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_ConvertQtoD(Qval,wavelength)	//D is in A, Q in A^-1
	variable Qval,wavelength
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 2*pi/Qval
end
Function IN2G_ConvertDtoQ(Dval,wavelength)		//D is in A, Q in A^-1
	variable Dval,wavelength
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 2*pi/Dval
end
Function IN2G_ConvertTTHtoQ(TTH,wavelength)		//TTH is in degrees, Q in A^-1	
	variable TTH,wavelength
	//q = 4pi sin(theta)/lambda
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 4*pi*sin(TTH*pi/360)/wavelength
end
Function IN2G_ConvertQtoTTH(Qval,wavelength)		//TTH is in degrees, Q in A^-1
	variable Qval,wavelength
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 114.592 * asin(Qval* wavelength / (4*pi))
end
Function IN2G_ConvertDtoTTH(Dval,wavelength)		//D is in A, TTH is degrees
	variable Dval,wavelength
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return 114.592 * asin((2 * pi / Dval)* wavelength / (4*pi))
end
Function IN2G_ConvertTTHtoD(TTH,wavelength)		//TTH is in degrees, D in A
	variable TTH,wavelength
	//q = 4pi sin(theta)/lambda
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	return wavelength/(2*sin(TTH*pi/360))
end
//*****************************************************************************************************************
//*************************************************************************************************************************************

Function/T IN2G_num2StrFull(val)
	Variable val
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable i = IN2G_placesOfPrecision(val)
	Variable absVal = abs(val)
	i = (absVal>=10 && absVal<1e6) ? max(i,1+floor(log(absVal))) : i
	String str, fmt
	sprintf fmt, "%%.%dg",i
	sprintf str,fmt,val
	return str
End

//*****************************************************************************************************************
//*************************************************************************************************************************************
static Function IN2G_placesOfPrecision(a)	// number of significant figures in a number (at most 16)
	Variable a
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	a = IN2G_roundSignificant(abs(a),17)
	Variable i
	for (i=1;i<18;i+=1)
		if (abs(a-IN2G_roundSignificant(a,i))/a<1e-15)
			break
		endif
	endfor
	return i
End

//*****************************************************************************************************************
//*************************************************************************************************************************************

ThreadSafe Function/T IN2G_XMLtagContents(xmltag,buf,[occurance,start])
	String xmltag
	String buf
	Variable occurance									// use 0 for first occurance, 1 for second, ...
	Variable &start										// offset in buf, start searching at buf[start], new start is returned
																// both occurance and start may be used together, but usually you only want to use one of them
	occurance = ParamIsDefault(occurance) ? 0 : occurance
	Variable startLocal = ParamIsDefault(start) ? 0 : start
	startLocal = numtype(startLocal) || startLocal<1 ? 0 : round(startLocal)

	Variable i0,i1
	if (startLocal>0)
		i0 = IN2G_startOfxmltag(xmltag,buf[startLocal,Inf],occurance) + startLocal
	else
		i0 = IN2G_startOfxmltag(xmltag,buf,occurance)
	endif
	if (i0<0)
		return ""
	endif
	i0 = strsearch(buf,">",i0)						// character after '>' in intro
	if (i0<0)												// this is an ERROR
		return ""
	endif
	i0 += 1													// start of contents

	i1 = strsearch(buf,"</"+xmltag+">",i0)-1	// character just before closing '<tag>'
	startLocal = strsearch(buf,">",i1)+1			// character just after closing '<tag>'

	if (i1<i0 || i1<0)
		if (!ParamIsDefault(start))
			start = -1
		endif
		return ""
	endif

	if (!ParamIsDefault(start))
		start = startLocal
	endif

	return buf[i0,i1]
End

//*****************************************************************************************************************
//*************************************************************************************************************************************
Strconstant ListOfPackageNames ="Irena;Nika;Indra;"
Strconstant WebAddressForConfFile ="https://raw.githubusercontent.com/jilavsky/SAXS_IgorCode/master/"
Strconstant NameOfConfFile ="IgorInstallerConfig.xml"
Strconstant NameOfUpdateMessageFile ="UpdateMessage.ifn"

//=======================================================================================
// SECTION: Version Checking / Update System / XML Parsing
//   Functions for checking online for new package versions, displaying update messages,
//   parsing release lists and content from the update server, and XML attribute/tag
//   parsing utilities used in CanSAS/Nexus file reading.
//=======================================================================================

Function IN2G_CheckForNewVersion(WhichPackage)
	string WhichPackage
	
	variable NewVerNumber 
	string FileContent, CurrentReleaseName
	Make/T/Free/N=0 ListOfReleases
	
	string ConfigFileURL=WebAddressForConfFile+NameOfConfFile
	URLRequest/Z/TIME=5 url=ConfigFileURL
	if (V_Flag != 0)
		print "Could not get configuration file from server."
		NewVerNumber = NaN
		return NewVerNumber
	endif
	FileContent =  S_serverResponse
	FileContent=IN2G_XMLremoveComments(FileContent)		//get rid of comments, confuse rest of the code... 
	string InstallerText=IN2G_XMLtagContents("IgorInstaller",FileContent)	//if nothing, wrong format
	if(strlen(InstallerText)<10)	//no real content
		print "Bad content of file with configuration."
		NewVerNumber = NaN
		return NewVerNumber
	endif
	CurrentReleaseName = IN2G_GetCurrentRelease(InstallerText)
	IN2G_ListReleases(FileContent, ListOfReleases)
	variable i, indx
	For(i=0;i<DimSize(ListOfReleases,0);i+=1)
		if(StringMatch(ListOfReleases[i][0],CurrentReleaseName))
			indx=i
			break
		endif
	endfor
	//print ListOfReleases[indx][2]
	NewVerNumber = NumberByKey(WhichPackage, ListOfReleases[indx][2], "=", ";")
	return NewVerNumber
end

//  ======================================================================================  //
//  ======================================================================================  //

Function IN2G_GetAndDisplayUpdateMessage()
		//checks for update message and if available, gets it and presents to user. 
	DoWIndow MessageFromAuthor
	if(V_Flag)		//message already exists...
		return 0
	endif
			string FileContent
	string ConfigFileURL=WebAddressForConfFile+NameOfUpdateMessageFile
	URLRequest/Z/TIME=2 url=ConfigFileURL
	if (V_Flag != 0)
		print "Could not get Update message file from server."
		return 0
	endif
	FileContent =  S_serverResponse
	variable refNum
	NewPath/O/C/Q TempUserUpdateMessage, SpecialDirPath("Temporary",0,0,0)
	Open/P=TempUserUpdateMessage  refNum as NameOfUpdateMessageFile
	FBinWrite refNum, FileContent
	Close refNum
	OpenNotebook/k=1/N=MessageFromAuthor/P=TempUserUpdateMessage/Z NameOfUpdateMessageFile
   return 1
end
//  ======================================================================================  //
//  ======================================================================================  //
Function/T IN2G_ListReleases(str, Releasetw)
	string str
	wave/T Releasetw
	
	Redimension/N=(0,3) Releasetw
	variable rel_i, beta_i
	rel_i = 0
	string InstallerConfigStr, ListOfReleases
	InstallerConfigStr = IN2G_XMLtagContents("InstallerConfig",str)
	ListOfReleases = IN2G_XMLNodeList(InstallerConfigStr)		//all nodes on this level
	ListOfReleases = GrepList(ListOfReleases, "release")		//just the ones called release
	string ReleaseAttribs, ReleaseStr, ListOfTags, TagList, Curtag
	variable i, j
	for(i=0;i<ItemsInList(ListOfReleases);i+=1)
		ReleaseAttribs = IN2G_XMLattibutes2KeyList("release",InstallerConfigStr,occurance=i)
		ReleaseStr = IN2G_XMLtagContents("release",InstallerConfigStr,occurance=i)
		ListOfTags = IN2G_XMLNodeList(ReleaseStr)
		TagList=IN2G_ReadReleaseContent(ReleaseStr)
		rel_i+=1
		redimension/N=(rel_i,3) Releasetw
		Releasetw[rel_i-1][0]=StringByKey("name", ReleaseAttribs,"=")
		if(Stringmatch(StringByKey("beta", ReleaseAttribs,"="),"true"))
			Releasetw[rel_i-1][1]= "beta"
		else
			Releasetw[rel_i-1][1]= "normal"
		endif 
		Releasetw[rel_i-1][2]=TagList
	endfor
end
//**************************************************************** 
Function/T IN2G_ReadReleaseContent(Str)
	string Str
		
	string Content=""
	variable i, j
	string tempStr, tmpList
	string ListOfTags=IN2G_XMLNodeList(Str)
	string ListOfPackages, ListOfOtherStuff
	ListOfOtherStuff = GrepList(ListOfTags, "Package",1)
	ListOfPackages = GrepList(ListOfTags,"Package")
	For(i=0;i<ItemsInList(ListOfPackages);i+=1)
		tempStr=IN2G_XMLtagContents(stringFromList(i,ListOfPackages),Str, occurance=i)
		Content+=IN2G_ReadPackageContent(tempStr)
	endfor	

	For(i=0;i<ItemsInList(ListOfOtherStuff);i+=1)
		tempStr=IN2G_XMLtagContents(stringFromList(i,ListOfOtherStuff),Str)
		Content+=StringFromList(i,ListOfOtherStuff)+"="+tempStr+";"
	endfor	
	return Content
end
//**************************************************************** 
Function/T IN2G_ReadPackageContent(Str)
	string Str
		
	string Content=""
	variable i, j
	string tempStr, tmpList, PackageName
	string ListOfTags=IN2G_XMLNodeList(Str)
	string ListOfOtherStuff=RemoveFromList("name", ListOfTags)
	ListOfOtherStuff=RemoveFromList("version", ListOfOtherStuff)
	PackageName=IN2G_XMLtagContents("name",Str)
	Content+=PackageName+"="+IN2G_XMLtagContents("version",Str)+";"

	For(i=0;i<ItemsInList(ListOfOtherStuff);i+=1)
		tempStr=IN2G_XMLtagContents(stringFromList(i,ListOfOtherStuff),Str)
		Content+=PackageName+"_"+StringFromList(i,ListOfOtherStuff)+"="+tempStr+";"
	endfor	
	return Content
end


//*****************************************************************************************************************
//*************************************************************************************************************************************

ThreadSafe Function IN2G_startOfxmltag(xmltag,buf,occurance)	// returns the index into buf pointing to the start of xmltag
	String xmltag, buf
	Variable occurance									// use 0 for first occurance, 1 for second, ...

	Variable i0,i1, i, start
	for (i=0,i0=0;i<=occurance;i+=1)
		start = i0
		i0 = strsearch(buf,"<"+xmltag+" ",start)	// find start of a tag with attributes
		i1 = strsearch(buf,"<"+xmltag+">",start)	// find start of a tag without attributes
		i0 = i0<0 ? Inf : i0
		i1 = i1<0 ? Inf : i1
		i0 = min(i0,i1)
		i0 += (i<occurance) ? strlen(xmltag)+2 : 0	// for more, move starting point forward
	endfor
	i0 = numtype(i0) || i0<0 ? -1 : i0
	return i0
End
//  ======================================================================================  //
Function/T IN2G_XMLattibutes2KeyList(xmltag,buf,[occurance,start])// return a list with all of the attribute value pairs for xmltag
	String xmltag											// name of tag to find
	String buf												// buf containing xml
	Variable occurance									// use 0 for first occurance, 1 for second, ...
	Variable &start										// offset in buf, start searching at buf[start], new start is returned
																// both occurance and start may be used together, but usually you only want to use one of them
	occurance = ParamIsDefault(occurance) ? 0 : occurance
	Variable startLocal = ParamIsDefault(start) ? 0 : start
	startLocal = numtype(startLocal) || startLocal<1 ? 0 : round(startLocal)

	Variable i0,i1
	if (startLocal>0)
		i0 = IN2G_startOfxmltag(xmltag,buf[startLocal,Inf],occurance) + startLocal
	else
		i0 = IN2G_startOfxmltag(xmltag,buf,occurance)
	endif
	if (i0<0)
		return ""
	endif
	i0 += strlen(xmltag)+2								// start of attributes
	i1 = strsearch(buf,">",i0)-1						// end of attributes
	String key, value, keyVals=""

	if (i1 < i0)											// this is an ERROR
		startLocal = -1
	else
		startLocal = i1 + 2								// character just after closing '>'
		// parse buf into key=value pairs
		buf = buf[i0,i1]
		buf = ReplaceString("\t",buf," ")
		buf = ReplaceString("\r",buf," ")
		buf = ReplaceString("\n",buf," ")
		buf = IN2G_TrimFrontBackWhiteSpace(buf)
		i0 = 0
		do
			i1 = strsearch(buf,"=",i0,0)
			key = IN2G_TrimFrontBackWhiteSpace(buf[i0,i1-1])
			i0 = strsearch(buf,"\"",i1,0)+1				// character after the first double quote around value
			i1 = strsearch(buf,"\"",i0,0)-1				// character before the second double quote around value
			value = buf[i0,i1]
			if (strlen(key)>0)
				keyVals = ReplaceStringByKey(key,keyVals,value,"=")
			endif
			i0 = strsearch(buf," ",i1,0)					// find space separator, set up for next key="val" pair
		while(i0>0 && strlen(key))
	endif

	if (!ParamIsDefault(start))							// set start if it was passed
		start = startLocal
	endif
	return keyVals
End
//**************************************************************** 
ThreadSafe Function/T IN2G_TrimFrontBackWhiteSpace(str)
	String str
	str = IN2G_TrimLeadingWhiteSpace(str)
	str = IN2G_TrimTrailingWhiteSpace(str)
	return str
End
ThreadSafe Function/T IN2G_TrimLeadingWhiteSpace(str)
	String str
	Variable i, N=strlen(str)
	for (i=0;char2num(str[i])<=32 && i<N;i+=1)	// find first non-white space
	endfor
	return str[i,Inf]
End
ThreadSafe Function/T IN2G_TrimTrailingWhiteSpace(str)
	String str
	Variable i
	for (i=strlen(str)-1; char2num(str[i])<=32 && i>=0; i-=1)	// find last non-white space
	endfor
	return str[0,i]
End

//**************************************************************** 
ThreadSafe Function/T IN2G_XMLNodeList(buf)			// returns a list of node names at top most level in buf
	String buf
	String name,nodes=""
	Variable i0=0, i1,i2
	do
		i0 = strsearch(buf,"<",i0)					// find start of a tag
		if (i0<0)
			break
		endif
		i1 = strsearch(buf," ",i0)					// find end of tag name using i1 or i2, end will be in i1
		i1 = i1<0 ? Inf : i1
		i2 = strsearch(buf,">",i0)
		i2 = i2<0 ? Inf : i2
		i1 = min(i1,i2)
		if (numtype(i1) || (i1-i0-1)<1)
			break
		endif
		name = ReplaceString(";",buf[i0+1,i1-1],"_")// name cannot contain semi-colons
		nodes += name+";"

		i2 = strsearch(buf,"</"+name+">",i0)		// find the closer for this tag, check for '</name>'
		if (i2<0)
			i0 = strsearch(buf,">",i1+1)				// no '</name>', just a simple node
		else
			i0 = i2 + strlen(name) + 3				// first character after '</name>'
		endif
	while(i0>0)
	return nodes
End
//**************************************************************** 
Function/T IN2G_GetCurrentRelease(str)
	string str
	string VersionCheckStr
	VersionCheckStr = IN2G_XMLtagContents("VersionCheck",str)
	return IN2G_XMLtagContents("current_release",VersionCheckStr)
end

//**************************************************************** 
ThreadSafe Function/T IN2G_XMLremoveComments(str)	// remove all xml comments from str
	String str
	Variable i0,i1
	do
		i0 = strsearch(str,"<!--",0)					// start of a comment
		i1 = strsearch(str,"-->",0)					// end of a comment
		if (i0<0 || i1<=i0)
			break
		endif
		str[i0,i1+2] = ""									// snip out comment
	while(1)
	return str
End

//*****************************************************************************************************************
//=======================================================================================
// SECTION: XML Utilities (Native Igor Pro Implementation - No XOP Required)
//   Functions for reading and parsing XML files using only native Igor Pro string operations.
//   These replace the XMLutils XOP functionality for macOS compatibility.
//*****************************************************************************************************************

// Read entire XML file into a string
Function/T IN2G_XMLreadFile(filename)
	String filename
	
	variable fRef
	Open/R/Z fRef as filename
	if(V_Flag!=0)
		return ""
	endif

	FStatus fRef
	variable numBytes = V_logEOF
	if(numBytes<=0)
		Close fRef
		return ""
	endif
	string content = PadString("", numBytes, 0x20)		// preallocate, FBinRead fills it in one go
	FBinRead fRef, content
	Close fRef

	return content
End

//=======================================================================================
// Native XML document model and XPath subset evaluator (no XMLutils XOP required)
//
// IN2G_XMLparse() turns an xml string into a light weight node table. The table is cached
// in root:Packages:IN2G_XMLcache keyed on a hash of the source string, so a reader can
// issue hundreds of XPath queries against one file and only pay for parsing once.
//
// Node table waves, all indexed by node number in document order:
//		XMLname			local element name, any namespace prefix removed
//		XMLattr			attributes as a "key=value;" list, prefixes removed from the keys
//		XMLparent		parent node number, -1 for a top level element
//		XMLfirstChild	first child node number, -1 if there are none
//		XMLnextSib		next sibling node number, -1 if there are none
//		XMLlastDesc		highest node number inside this node's subtree (>= the node itself)
//		XMLsibIdx		1 based position among the siblings that carry the same name
//		XMLc0, XMLc1	character range of the element content within the source string.
//							XMLc1 < XMLc0 marks an empty or self closing element.
//
// Supported XPath subset. Namespace prefixes on element names are ignored, matching is
// done on local names only, which is what every reader in this codebase actually needs:
//		/a/b/c			absolute child path
//		//b				descendant search, from the document or below the preceding step
//		a[n]			1 based index among same named siblings
//		*				any element name
//		..				parent
//		.				self
//		/@name			trailing attribute selector
//=======================================================================================

static StrConstant IN2G_XMLcacheDF = "root:Packages:IN2G_XMLcache"
static StrConstant IN2G_XMLdescTok = "%%DESCENDANT%%"

// Local name of an element or attribute, i.e. everything after the last namespace colon.
Function/T IN2G_XMLlocalName(str)
	String str
	Variable i0 = strsearch(str, ":", Inf, 3)			// 3 = reverse, case insensitive
	if(i0>=0)
		return str[i0+1, Inf]
	endif
	return str
End

// Replace the five predefined xml entities and numeric character references.
Function/T IN2G_XMLdecodeEntities(str)
	String str
	if(strsearch(str, "&", 0)<0)						// nothing to do, the common case
		return str
	endif
	str = ReplaceString("&lt;", str, "<")
	str = ReplaceString("&gt;", str, ">")
	str = ReplaceString("&quot;", str, "\"")
	str = ReplaceString("&apos;", str, "'")
	String pre, num
	Variable i0, i1, code
	do													// numeric references, &#65; and &#x41;
		i0 = strsearch(str, "&#", 0)
		if(i0<0)
			break
		endif
		i1 = strsearch(str, ";", i0)
		if(i1<0 || i1-i0>10)
			break
		endif
		num = str[i0+2, i1-1]
		if(CmpStr(num[0],"x")==0 || CmpStr(num[0],"X")==0)
			code = str2num("0x"+num[1,Inf])
		else
			code = str2num(num)
		endif
		if(numtype(code) || code<1 || code>255)
			break										// leave anything we cannot represent alone
		endif
		str = str[0,i0-1] + num2char(code) + str[i1+1, Inf]
	while(1)
	str = ReplaceString("&amp;", str, "&")				// must be last
	return str
End

// Text content of an xml fragment: markup is dropped, CDATA sections are taken verbatim
// and entities are decoded in the ordinary text.
Function/T IN2G_XMLfragmentText(str)
	String str
	String out = ""
	Variable i0=0, i1, i2, n=strlen(str)
	do
		i1 = strsearch(str, "<", i0)
		if(i1<0)
			out += IN2G_XMLdecodeEntities(str[i0, n-1])
			break
		endif
		out += IN2G_XMLdecodeEntities(str[i0, i1-1])
		if(CmpStr(str[i1,i1+8], "<![CDATA[")==0)
			i2 = strsearch(str, "]]>", i1)
			if(i2<0)
				break
			endif
			out += str[i1+9, i2-1]						// verbatim, entities are not decoded
			i0 = i2+3
		else
			i0 = strsearch(str, ">", i1)
			if(i0<0)
				break
			endif
			i0 += 1
		endif
	while(i0<n)
	return out
End

// Parse the attribute part of an opening tag into a "key=value;" list. Namespace prefixes
// are stripped from the attribute names, so xsi:schemaLocation is keyed as schemaLocation.
Function/T IN2G_XMLparseAttributes(str)
	String str
	String keyVals="", key, value, quote
	Variable i0=0, i1, i2, n=strlen(str)
	do
		do												// skip white space before the name
			if(i0>=n || char2num(str[i0])>32)
				break
			endif
			i0 += 1
		while(1)
		if(i0>=n)
			break
		endif
		i1 = strsearch(str, "=", i0)
		if(i1<0)
			break
		endif
		key = IN2G_XMLlocalName(IN2G_TrimFrontBackWhiteSpace(str[i0, i1-1]))
		i1 += 1
		do												// skip white space before the value
			if(i1>=n || char2num(str[i1])>32)
				break
			endif
			i1 += 1
		while(1)
		quote = str[i1]
		if(CmpStr(quote,"\"")!=0 && CmpStr(quote,"'")!=0)
			break										// unquoted attribute value, give up here
		endif
		i2 = strsearch(str, quote, i1+1)
		if(i2<0)
			break
		endif
		value = IN2G_XMLdecodeEntities(str[i1+1, i2-1])
		if(strlen(key)>0)
			keyVals = ReplaceStringByKey(key, keyVals, value, "=", ";")
		endif
		i0 = i2+1
	while(i0<n)
	return keyVals
End

// Build the node table for xmlStr in data folder dfr.
Function IN2G_XMLparse(xmlStr, dfr)
	String xmlStr
	DFREF dfr

	Variable nChar = strlen(xmlStr)
	Variable capacity = 4096, maxDepth = 256, n = 0
	Make/O/T/N=(capacity) dfr:XMLname, dfr:XMLattr
	Make/O/D/N=(capacity) dfr:XMLparent, dfr:XMLfirstChild, dfr:XMLnextSib
	Make/O/D/N=(capacity) dfr:XMLlastDesc, dfr:XMLsibIdx, dfr:XMLc0, dfr:XMLc1
	WAVE/T XMLname = dfr:XMLname
	WAVE/T XMLattr = dfr:XMLattr
	WAVE XMLparent = dfr:XMLparent
	WAVE XMLfirstChild = dfr:XMLfirstChild
	WAVE XMLnextSib = dfr:XMLnextSib
	WAVE XMLlastDesc = dfr:XMLlastDesc
	WAVE XMLsibIdx = dfr:XMLsibIdx
	WAVE XMLc0 = dfr:XMLc0
	WAVE XMLc1 = dfr:XMLc1

	Make/FREE/D/N=(maxDepth) stackWv						// open elements, outermost first
	Make/FREE/T/N=(maxDepth) childCounts				// "name=count;" of children seen at each depth
	Make/FREE/D/N=(maxDepth) lastChild					// last child added at each depth, -1 if none
	Variable sp = 0										// number of currently open elements
	childCounts[0] = ""
	lastChild[0] = -1

	Variable pos=0, i0, i1, selfClose, nameEnd, parent, cnt, k, m
	String tagStr, tagName
	do
		i0 = strsearch(xmlStr, "<", pos)
		if(i0<0)
			break
		endif
		if(CmpStr(xmlStr[i0,i0+3], "<!--")==0)			// comment
			pos = strsearch(xmlStr, "-->", i0)
			pos = pos<0 ? nChar : pos+3
			continue
		endif
		if(CmpStr(xmlStr[i0,i0+8], "<![CDATA[")==0)		// character data, not markup
			pos = strsearch(xmlStr, "]]>", i0)
			pos = pos<0 ? nChar : pos+3
			continue
		endif
		i1 = strsearch(xmlStr, ">", i0)
		if(i1<0)
			break
		endif
		pos = i1+1
		tagStr = xmlStr[i0+1, i1-1]
		if(strlen(tagStr)==0)
			continue
		endif
		if(CmpStr(tagStr[0],"?")==0 || CmpStr(tagStr[0],"!")==0)		// declaration, doctype
			continue
		endif

		if(CmpStr(tagStr[0],"/")==0)					// ---- closing tag ----
			tagName = IN2G_XMLlocalName(IN2G_TrimFrontBackWhiteSpace(tagStr[1,Inf]))
			for(k=sp-1; k>=0; k-=1)						// innermost matching open element
				if(CmpStr(XMLname[stackWv[k]], tagName)==0)
					break
				endif
			endfor
			if(k<0)
				continue								// stray closing tag, ignore it
			endif
			for(m=sp-1; m>=k; m-=1)						// anything still open inside closes too
				XMLc1[stackWv[m]] = i0-1
				XMLlastDesc[stackWv[m]] = n-1
			endfor
			sp = k
			continue
		endif

		// ---- opening tag ----
		selfClose = CmpStr(tagStr[strlen(tagStr)-1],"/")==0
		if(selfClose)
			tagStr = tagStr[0, strlen(tagStr)-2]
		endif
		nameEnd = 0
		do
			if(nameEnd>=strlen(tagStr) || char2num(tagStr[nameEnd])<=32)
				break
			endif
			nameEnd += 1
		while(1)
		tagName = IN2G_XMLlocalName(tagStr[0, nameEnd-1])
		if(strlen(tagName)==0)
			continue
		endif
		if(n>=capacity)
			capacity *= 2
			Redimension/N=(capacity) XMLname, XMLattr, XMLparent, XMLfirstChild
			Redimension/N=(capacity) XMLnextSib, XMLlastDesc, XMLsibIdx, XMLc0, XMLc1
		endif
		parent = sp>0 ? stackWv[sp-1] : -1
		XMLname[n] = tagName
		XMLattr[n] = IN2G_XMLparseAttributes(tagStr[nameEnd, Inf])
		XMLparent[n] = parent
		XMLfirstChild[n] = -1
		XMLnextSib[n] = -1
		XMLlastDesc[n] = n
		XMLc0[n] = i1+1
		XMLc1[n] = i0									// empty until the closing tag is seen
		cnt = NumberByKey(tagName, childCounts[sp], "=", ";")
		cnt = numtype(cnt) ? 0 : cnt
		XMLsibIdx[n] = cnt+1
		childCounts[sp] = ReplaceStringByKey(tagName, childCounts[sp], num2istr(cnt+1), "=", ";")
		if(lastChild[sp]>=0)
			XMLnextSib[lastChild[sp]] = n
		elseif(parent>=0)
			XMLfirstChild[parent] = n
		endif
		lastChild[sp] = n
		n += 1
		if(!selfClose)
			if(sp+1>=maxDepth)
				maxDepth *= 2
				Redimension/N=(maxDepth) stackWv, childCounts, lastChild
			endif
			stackWv[sp] = n-1
			sp += 1
			childCounts[sp] = ""
			lastChild[sp] = -1
		endif
	while(pos<nChar)

	for(m=sp-1; m>=0; m-=1)								// close whatever the document left open
		XMLc1[stackWv[m]] = nChar-1
		XMLlastDesc[stackWv[m]] = n-1
	endfor

	// trimmed to the exact node count, so numpnts(XMLname) is the size of the document
	Redimension/N=(n) XMLname, XMLattr, XMLparent, XMLfirstChild
	Redimension/N=(n) XMLnextSib, XMLlastDesc, XMLsibIdx, XMLc0, XMLc1
End

// DFREF of the parsed node table for xmlStr, parsing it first if it is not already cached.
Function/DF IN2G_XMLgetDoc(xmlStr)
	String xmlStr

	String key = Hash(xmlStr, 1)
	if(DataFolderExists(IN2G_XMLcacheDF))
		DFREF old = $IN2G_XMLcacheDF
		SVAR/Z/SDFR=old cachedKey
		if(SVAR_Exists(cachedKey))
			if(CmpStr(cachedKey, key)==0)
				return old
			endif
		endif
		KillDataFolder/Z $IN2G_XMLcacheDF
	endif
	DFREF saveDFR = GetDataFolderDFR()
	NewDataFolder/O root:Packages
	NewDataFolder/O/S $IN2G_XMLcacheDF
	String/G cachedKey = key
	DFREF dfr = GetDataFolderDFR()
	SetDataFolder saveDFR
	IN2G_XMLparse(xmlStr, dfr)
	return dfr
End

// Remove "prefix:" from every element name in an xpath. Attribute steps keep their "@".
Function/T IN2G_XMLstripNSprefixes(xpath)
	String xpath
	if(strsearch(xpath, ":", 0)<0)						// nothing to do, the common case
		return xpath
	endif
	String out="", tok
	Variable i0=0, i1, n=strlen(xpath)
	do
		i1 = strsearch(xpath, "/", i0)
		if(i1<0)
			i1 = n
		endif
		tok = xpath[i0, i1-1]
		if(CmpStr(tok[0],"@")==0)
			out += "@" + IN2G_XMLlocalName(tok[1,Inf])
		else
			out += IN2G_XMLlocalName(tok)
		endif
		if(i1<n)
			out += "/"
		endif
		i0 = i1+1
	while(i0<=n)
	return out
End

// Split an xpath into its steps, dropping empty ones. "//" must already be expanded.
static Function/WAVE IN2G_XMLpathTokens(xpath)
	String xpath
	Make/FREE/T/N=0 tok
	Variable i0=0, i1, n=strlen(xpath), cnt=0
	do
		i1 = strsearch(xpath, "/", i0)
		if(i1<0)
			i1 = n
		endif
		if(i1>i0)
			cnt += 1
			Redimension/N=(cnt) tok
			tok[cnt-1] = xpath[i0, i1-1]
		endif
		i0 = i1+1
	while(i0<=n)
	return tok
End

// Evaluate an xpath against a parsed document. Returns a free numeric wave holding the
// matching node numbers in document order. Any trailing "/@attr" must be removed first.
Function/WAVE IN2G_XMLselect(dfr, xpath)
	DFREF dfr
	String xpath

	WAVE/T XMLname = dfr:XMLname
	WAVE XMLparent = dfr:XMLparent
	WAVE XMLfirstChild = dfr:XMLfirstChild
	WAVE XMLnextSib = dfr:XMLnextSib
	WAVE XMLlastDesc = dfr:XMLlastDesc
	WAVE XMLsibIdx = dfr:XMLsibIdx
	Variable nNodes = numpnts(XMLname)

	Make/FREE/D/N=0 empty
	if(nNodes<1)
		return empty
	endif

	String p = IN2G_XMLstripNSprefixes(xpath)
	p = ReplaceString("//", p, "/"+IN2G_XMLdescTok+"/")
	WAVE/T tok = IN2G_XMLpathTokens(p)

	Make/FREE/D/N=1 cur
	cur[0] = -1											// -1 stands for the document node
	Make/FREE/D/N=(nNodes) mark

	Variable t, c, j, node, first, last, wantIdx, br, descend=0, anyName
	String stepStr, nm
	for(t=0; t<numpnts(tok); t+=1)
		stepStr = tok[t]
		if(CmpStr(stepStr, IN2G_XMLdescTok)==0)
			descend = 1
			continue
		endif
		if(CmpStr(stepStr,".")==0)
			continue
		endif
		if(CmpStr(stepStr,"..")==0)						// parent axis
			mark = 0
			for(c=0; c<numpnts(cur); c+=1)
				node = cur[c]
				if(node>=0 && XMLparent[node]>=0)
					mark[XMLparent[node]] = 1
				endif
			endfor
			Extract/FREE/INDX mark, cur, mark==1
			descend = 0
			continue
		endif

		wantIdx = 0										// optional [n] predicate
		br = strsearch(stepStr, "[", 0)
		if(br>=0)
			wantIdx = str2num(stepStr[br+1, Inf])
			wantIdx = numtype(wantIdx) ? 0 : wantIdx
			nm = stepStr[0, br-1]
		else
			nm = stepStr
		endif
		anyName = CmpStr(nm,"*")==0

		mark = 0
		for(c=0; c<numpnts(cur); c+=1)
			node = cur[c]
			if(descend)									// every node inside the subtree
				if(node<0)
					first = 0
					last = nNodes-1
				else
					first = node+1
					last = XMLlastDesc[node]
				endif
				for(j=first; j<=last; j+=1)
					if(anyName || CmpStr(XMLname[j], nm)==0)
						if(wantIdx==0 || XMLsibIdx[j]==wantIdx)
							mark[j] = 1
						endif
					endif
				endfor
			else										// direct children only
				if(node<0)
					j = 0								// top level elements are chained from node 0
				else
					j = XMLfirstChild[node]
				endif
				do
					if(j<0)
						break
					endif
					if(anyName || CmpStr(XMLname[j], nm)==0)
						if(wantIdx==0 || XMLsibIdx[j]==wantIdx)
							mark[j] = 1
						endif
					endif
					j = XMLnextSib[j]
				while(1)
			endif
		endfor
		Extract/FREE/INDX mark, cur, mark==1
		descend = 0
		if(numpnts(cur)<1)
			return empty
		endif
	endfor

	if(numpnts(cur)==1)
		if(cur[0]<0)									// the path selected nothing but the document
			return empty
		endif
	endif
	return cur
End

// Full path of a node, with 1 based sibling indices, e.g. "/SASroot[1]/SASentry[2]/Title[1]"
Function/T IN2G_XMLnodePath(dfr, node)
	DFREF dfr
	Variable node
	WAVE/T XMLname = dfr:XMLname
	WAVE XMLparent = dfr:XMLparent
	WAVE XMLsibIdx = dfr:XMLsibIdx
	String path = ""
	do
		if(node<0)
			break
		endif
		path = "/" + XMLname[node] + "[" + num2istr(XMLsibIdx[node]) + "]" + path
		node = XMLparent[node]
	while(1)
	return path
End

// Text content of a node: all text nodes in its subtree, entities decoded and trimmed.
Function/T IN2G_XMLnodeText(dfr, xmlStr, node)
	DFREF dfr
	String xmlStr
	Variable node
	WAVE XMLc0 = dfr:XMLc0
	WAVE XMLc1 = dfr:XMLc1
	WAVE XMLfirstChild = dfr:XMLfirstChild
	if(node<0)
		return ""
	endif
	if(XMLc1[node] < XMLc0[node])						// empty or self closing
		return ""
	endif
	String s = xmlStr[XMLc0[node], XMLc1[node]]
	if(strsearch(s, "<", 0)>=0)
		s = IN2G_XMLfragmentText(s)					// child elements and/or CDATA present
	else
		s = IN2G_XMLdecodeEntities(s)
	endif
	return IN2G_TrimFrontBackWhiteSpace(s)
End

// If xpath ends in an attribute selector, "/@name", return the element path and put the
// attribute name in attrName. Otherwise return xpath unchanged and set attrName to "".
static Function/T IN2G_XMLsplitAttr(xpath, attrName)
	String xpath
	String &attrName
	attrName = ""
	Variable i0 = strsearch(xpath, "/@", Inf, 3)		// 3 = reverse, case insensitive
	if(i0>=0)
		attrName = IN2G_XMLlocalName(xpath[i0+2, Inf])
		return xpath[0, i0-1]
	endif
	return xpath
End

//=======================================================================================
// Public API. These keep the signatures of the XMLutils XOP calls they replace, so the
// readers migrated off the XOP need only the name change.
//=======================================================================================

// Namespace URI of the document: the root element's default xmlns, or failing that the
// URI half of its schemaLocation attribute. Returns "" when neither is present.
Function/T IN2G_XMLgetNamespace(xmlStr)
	String xmlStr

	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE/T XMLattr = dfr:XMLattr
	if(numpnts(XMLattr)<1)
		return ""
	endif
	String attrs = XMLattr[0]
	String ns = StringByKey("xmlns", attrs, "=", ";", 0)
	if(strlen(ns)>0)
		return ns
	endif
	String schemaLoc = StringByKey("schemaLocation", attrs, "=", ";", 0)
	if(strlen(schemaLoc)>0)
		schemaLoc = IN2G_TrimFrontBackWhiteSpace(schemaLoc)
		Variable spacePos = strsearch(schemaLoc, " ", 0)
		if(spacePos>=0)
			return IN2G_TrimFrontBackWhiteSpace(schemaLoc[spacePos+1, Inf])
		endif
		return schemaLoc
	endif
	return ""
End

// Kept for source compatibility. Namespace prefixes are ignored by the XPath evaluator,
// so no substitution is needed and the xpath is returned unchanged.
Function/T IN2G_XMLreplaceNamespacePrefix(xpath, namespace)
	String xpath, namespace
	return xpath
End

// Every element in the document as a ";" separated list of indexed paths.
// Mirrors XMLelemlist(fileID) from the XMLutils XOP.
Function/T IN2G_XMLcreateElementList(xmlStr)
	String xmlStr

	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE/T XMLname = dfr:XMLname
	String elements=""
	Variable i
	for(i=0; i<numpnts(XMLname); i+=1)
		elements += IN2G_XMLnodePath(dfr, i) + ";"
	endfor
	return elements
End

// String value at an xpath, or default when the path matches nothing.
// A trailing "/@name" selects an attribute instead of the element text.
Function/T IN2G_XMLstrFmXpath(xmlStr, xpath, namespace, default)
	String xmlStr, xpath, namespace, default

	String attrName
	String elemPath = IN2G_XMLsplitAttr(xpath, attrName)
	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE nodes = IN2G_XMLselect(dfr, elemPath)
	if(numpnts(nodes)<1)
		return default
	endif
	if(strlen(attrName)>0)
		WAVE/T XMLattr = dfr:XMLattr
		String v = StringByKey(attrName, XMLattr[nodes[0]], "=", ";", 0)
		if(strlen(v)<1)
			return default
		endif
		return v
	endif
	return IN2G_XMLnodeText(dfr, xmlStr, nodes[0])
End

// All values matching an xpath, joined with delimiter. Returns "" if nothing matches.
// Note that delimiter is a literal separator here, not a set of separator characters,
// so callers should split the result with the same string.
Function/T IN2G_XMLwaveFmXpath(xmlStr, xpath, namespace, delimiter)
	String xmlStr, xpath, namespace, delimiter

	String attrName
	String elemPath = IN2G_XMLsplitAttr(xpath, attrName)
	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE nodes = IN2G_XMLselect(dfr, elemPath)
	if(numpnts(nodes)<1)
		return ""
	endif
	WAVE/T XMLattr = dfr:XMLattr
	String values="", one
	Variable i
	for(i=0; i<numpnts(nodes); i+=1)
		if(strlen(attrName)>0)
			one = StringByKey(attrName, XMLattr[nodes[i]], "=", ";", 0)
		else
			one = IN2G_XMLnodeText(dfr, xmlStr, nodes[i])
		endif
		if(i>0)
			values += delimiter
		endif
		values += one
	endfor
	return values
End

// Indexed paths of every node matching an xpath, as a ";" separated list.
Function/T IN2G_XMLlistXpath(xmlStr, xpath, namespace)
	String xmlStr, xpath, namespace

	String attrName
	String elemPath = IN2G_XMLsplitAttr(xpath, attrName)
	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE nodes = IN2G_XMLselect(dfr, elemPath)
	String result=""
	Variable i
	for(i=0; i<numpnts(nodes); i+=1)
		result += IN2G_XMLnodePath(dfr, nodes[i]) + ";"
	endfor
	return result
End

// Attributes of the first node matching an xpath, as a "key=value;" list. Pass keySep to
// get a different key separator, for instance ":" to match the old XOP element list.
Function/T IN2G_XMLlistAttr(xmlStr, xpath, namespace, [keySep])
	String xmlStr, xpath, namespace
	String keySep

	DFREF dfr = IN2G_XMLgetDoc(xmlStr)
	WAVE nodes = IN2G_XMLselect(dfr, xpath)
	if(numpnts(nodes)<1)
		return ""
	endif
	WAVE/T XMLattr = dfr:XMLattr
	String attrs = XMLattr[nodes[0]]
	if(ParamIsDefault(keySep))
		return attrs
	endif
	if(CmpStr(keySep,"=")==0)
		return attrs
	endif
	String out="", item							// rebuild with the requested key separator
	Variable i, eq
	for(i=0; i<ItemsInList(attrs, ";"); i+=1)
		item = StringFromList(i, attrs, ";")
		eq = strsearch(item, "=", 0)
		if(eq>0)
			out += item[0,eq-1] + keySep + item[eq+1, Inf] + ";"
		endif
	endfor
	return out
End
//  ======================================================================================  //
// Returns the contents of the next <xmltag>...</xmltag> element found at or after start.
// Unlike IN2G_XMLtagContents, this counts nesting depth, so it works correctly when an
// element of the same name is nested inside itself. PDF-4+/PDF-5+ cards do exactly that:
//		<intensity><theta>..</theta><da>..</da><intensity>100</intensity>..</intensity>
// start is updated to the character index just past the closing tag, so repeated calls
// walk through all sibling elements. When nothing further is found, start is set to -1
// and "" is returned. Self closing tags (<tag/>) return "" but advance start normally.
Function/T IN2G_XMLnextElement(xmltag, buf, start)
	String xmltag, buf
	Variable &start												// in/out, byte offset into buf

	Variable pos = (numtype(start) || start<0) ? 0 : start
	Variable bufLen = strlen(buf)
	Variable i0, i1, depth, contentStart, nextOpen, nextClose
	String closeStr = "</"+xmltag+">"

	i0 = IN2G_XMLfindOpenTag(xmltag, buf, pos)			// find the opening tag
	if(i0<0)
		start = -1
		return ""
	endif
	i1 = strsearch(buf, ">", i0)								// end of the opening tag
	if(i1<0)
		start = -1
		return ""
	endif
	if(cmpstr(buf[i1-1],"/")==0)								// <tag/> is empty, nothing to descend into
		start = i1+1
		return ""
	endif

	contentStart = i1+1
	depth = 1
	pos = contentStart
	do
		nextClose = strsearch(buf, closeStr, pos, 0)
		if(nextClose<0)											// unbalanced xml
			start = -1
			return ""
		endif
		nextOpen = pos												// count same name openers before this closer
		do
			nextOpen = IN2G_XMLfindOpenTag(xmltag, buf, nextOpen)
			if(nextOpen<0 || nextOpen>nextClose)
				break
			endif
			i1 = strsearch(buf, ">", nextOpen)
			if(i1<0)
				break
			endif
			if(cmpstr(buf[i1-1],"/")!=0)						// ignore self closing tags
				depth += 1
			endif
			nextOpen = i1+1
		while(1)
		depth -= 1
		pos = nextClose + strlen(closeStr)
		if(depth<=0)
			start = pos
			return buf[contentStart, nextClose-1]
		endif
	while(pos<bufLen)

	start = -1
	return ""
End
//  ======================================================================================  //
// Helper for IN2G_XMLnextElement. Index of the next "<xmltag" in buf at or after start
// which is a real tag start (next character is >, /, or white space) and not merely a
// prefix of a longer tag name (so "h" does not match "<hkl>"). Returns -1 if not found.
Function IN2G_XMLfindOpenTag(xmltag, buf, start)
	String xmltag, buf
	Variable start

	Variable tagLen = strlen(xmltag), i0
	Variable pos = (numtype(start) || start<0) ? 0 : start
	String ch
	do
		i0 = strsearch(buf, "<"+xmltag, pos, 0)
		if(i0<0)
			return -1
		endif
		ch = buf[i0+tagLen+1]
		if(cmpstr(ch,">")==0 || cmpstr(ch,"/")==0 || char2num(ch)<=32)
			return i0
		endif
		pos = i0 + tagLen + 1									// prefix of a longer name, keep looking
	while(1)
	return -1
End
//  ======================================================================================  //

// Release the cached document model. Mirrors XmlCloseFile(fileID, save) from the XOP.
// Calling this is optional, the cache holds one document and is replaced on the next parse.
Function IN2G_XMLcloseFile()
	KillDataFolder/Z $IN2G_XMLcacheDF
End

//*****************************************************************************************************************
//=======================================================================================
// SECTION: Folder Utilities / Slit Smearing Check / Log Rebinning
//   Functions for estimating data folder size, checking slit-smearing Q-range validity,
//   rebinning data on a log scale with optional error propagation and minimum step
//   enforcement, and finding optimal log scale starting values.
//=======================================================================================
//*************************************************************************************************************************************
// Calculates the experiment size and returns it in bytes
// Last Modified 2012/07/09 by Jamie Boyd
Function IN2G_EstimateFolderSize (dataFolder)
	string dataFolder
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable expSize
	// this folder
	variable iObj, nObjs = CountObjects(dataFolder, 1), aWaveType
	for (iObj =0; iObj < nObjs; iObj +=1, expSize += 320)
		WAVE aWave = $dataFolder + GetIndexedObjName(dataFolder, 1, iObj )
		aWaveType = WaveType (aWave)
		if ((aWaveType & 0x2) || (aWaveType & 0x20)) // 32 bit int or 32 bit float
			expSize += 4 * NumPnts (aWave) * SelectNumber((aWaveType & 0x1) , 1,2)
		elseif(aWaveType & 0x4) // 64 bit float
			expSize += 8 * NumPnts (aWave) * SelectNumber((aWaveType & 0x1) , 1,2)
		elseif(aWaveType & 0x8) // 8 bit int
			expSize += NumPnts (aWave) * SelectNumber((aWaveType & 0x1) , 1,2)
		elseif(aWaveType & 0x10) // 16 bit int
			expSize += 2 * NumPnts (aWave) * SelectNumber((aWaveType & 0x1) ,1,2)
		endif
	endfor
	// subfolders
	nObjs = CountObjects(dataFolder, 4)
	for (iObj =0; iObj < nObjs; iObj += 1)
		expSize += IN2G_EstimateFolderSize ( dataFolder + possiblyquoteName(GetIndexedObjName (dataFolder, 4, iObj)) + ":")
	endfor
	return expSize
end
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_CheckForSlitSmearedRange(slitSmearedData,Qmax, SlitLength,[userMessage])
	variable slitSmearedData,Qmax, SlitLength
	string userMessage
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable isUM= ParamIsDefault(userMessage)
	
	if(slitSmearedData)
		if(Qmax<3* SlitLength)
			if(isUM)
				IN2G_Abort("For slit smeared data you need to model/fit to Qmax at least 3* Slit length") 
			else
				IN2G_Abort("For slit smeared data you need to model/fit to Qmax at least 3* Slit length."+userMessage) 
			endif
		endif
	endif

end

//**********************************************************************************************************
//**********************************************************************************************************
//**********************************************************************************************************
//This routine will rebin data on log scale. It will produce new Wx and Wy with new NumberOfPoints
//If MinStep > 0 it will try to set the values so the minimum step on log scale is MinStep
//optional Wsdev is standard deviation for each Wy value, it will be propagated through - sum(sdev^2)/numpnts in each bin. 
//optional Wxwidth will generate width of each new bin in x. NOTE: the edge is half linear distance between the two points, no log  
//skewing is done for edges. Therefore the width is really half of the distance between p-1 and p+1 points.  
//optional W1-5 will be averaged for each bin , so this is way to propagate other data one may need to. 
//**********************************************************************************************************
//**********************************************************************************************************
//**********************************************************************************************************
Function IN2G_RebinLogData(Wx,Wy,NumberOfPoints,MinStep,[Wsdev,Wxsdev, Wxwidth,W1, W2, W3, W4, W5,isFX4,Wwindow])
		Wave Wx, Wy
		Variable NumberOfPoints, MinStep
		Wave Wsdev,Wxsdev
		Wave Wxwidth
		Wave W1, W2, W3, W4, W5
		Variable isFX4
		Wave Wwindow		//FX4: effective number of raw points behind each input point (smoothing), returned as bin mean
		////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		variable CalcSdev, CalcWidth, CalcW1, CalcW2, CalcW3, CalcW4, CalcW5, CalcXSdev
		CalcSdev = ParamIsDefault(Wsdev) ?  0 : 1
		CalcXSdev = ParamIsDefault(Wxsdev) ?  0 : 1
		CalcWidth = ParamIsDefault(Wxwidth) ?  0 : 1
		CalcW1 = ParamIsDefault(W1) ?  0 : 1
		CalcW2 = ParamIsDefault(W2) ?  0 : 1
		CalcW3 = ParamIsDefault(W3) ?  0 : 1
		CalcW4 = ParamIsDefault(W4) ?  0 : 1
		CalcW5 = ParamIsDefault(W5) ?  0 : 1
		isFX4  = ParamIsDefault(isFX4) ?  0 : isFX4
		variable CalcWindow = ParamIsDefault(Wwindow) ?  0 : 1
		
		variable OldNumPnts=numpnts(Wx)
		if(2*NumberOfPoints>OldNumPnts)
			print "User requested rebinning of data, but old number of points is less than 2*requested number of points, no rebinning done"
			return 0
		endif
		variable StartX, EndX, iii, isGrowing, CorrectStart, logStartX, logEndX
		if(Wx[0]<=0)				//log scale cannot start at 0, so let's pick something close to what user wanted...  
			Wx[0] = Wx[1]/2
		endif
		CorrectStart = Wx[0]
		if(MinStep>0)
			StartX = IN2G_FindCorrectLogScaleStart(Wx[0],Wx[numpnts(Wx)-1],NumberOfPoints,MinStep)
		else
			StartX = CorrectStart
		endif
		Endx = StartX +abs(Wx[numpnts(Wx)-1] - Wx[0])
		isGrowing = (Wx[0] < Wx[numpnts(Wx)-1]) ? 1 : 0
		make/O/D/FREE/N=(NumberOfPoints) tempNewLogDist, tempNewLogDistBinWidth
		logstartX=log(startX)
		logendX=log(endX)
		tempNewLogDist = logstartX + p*(logendX-logstartX)/numpnts(tempNewLogDist)
		tempNewLogDist = 10^(tempNewLogDist)
		startX = tempNewLogDist[0]
		tempNewLogDist += CorrectStart - StartX
	
 		tempNewLogDistBinWidth[1,numpnts(tempNewLogDist)-2] = tempNewLogDist[p+1] - tempNewLogDist[p-1]
 		tempNewLogDistBinWidth[0] = tempNewLogDistBinWidth[1]
 		tempNewLogDistBinWidth[numpnts(tempNewLogDist)-1] = tempNewLogDistBinWidth[numpnts(tempNewLogDist)-2]
		make/O/D/FREE/N=(NumberOfPoints) Rebinned_WvX, Rebinned_WvY, Rebinned_Wv1, Rebinned_Wv2,Rebinned_Wv3, Rebinned_Wv4, Rebinned_Wv5, Rebinned_Wsdev, Rebinned_Wxsdev, Rebinned_Window
		Rebinned_Window=0
		Rebinned_WvX=0
		Rebinned_WvY=0
		Rebinned_Wv1=0	
		Rebinned_Wv2=0	
		Rebinned_Wv3=0	
		Rebinned_Wv4=0	
		Rebinned_Wv5=0	
		Rebinned_Wsdev=0	
		Rebinned_Wxsdev=0	

		variable i, j
		variable cntPoints, BinHighEdge
		//variable i will be from 0 to number of new points, moving through destination waves
		j=0		//this variable goes through data to be reduced, therefore it goes from 0 to numpnts(Wx)
		For(i=0;i<NumberOfPoints;i+=1)
			cntPoints=0
			BinHighEdge = tempNewLogDist[i]+tempNewLogDistBinWidth[i]/2
			if(isGrowing)
				Do
					Rebinned_WvX[i] 	+= Wx[j]
					Rebinned_WvY[i]	+= Wy[j]
					if(CalcW1)
						Rebinned_Wv1[i]	+= W1[j]
					endif
					if(CalcW2)
						Rebinned_Wv2[i]	+= W2[j]
					endif
					if(CalcW3)
						Rebinned_Wv3[i]	+= W3[j]
					endif
					if(CalcW4)
						Rebinned_Wv4[i] 	+= W4[j]
					endif
					if(CalcW5)
						Rebinned_Wv5[i] 	+= W5[j]
					endif
					if(CalcSdev)
						Rebinned_Wsdev[i] += Wsdev[j]^2
					endif
					if(CalcXSdev)
						Rebinned_WXsdev[i] += WXsdev[j]^2
					endif
					if(CalcWindow)
						Rebinned_Window[i] += Wwindow[j]
					endif
					cntPoints+=1
					j+=1
				While(Wx[j-1]<BinHighEdge && j<OldNumPnts)
			else
				Do
					Rebinned_WvX[i] 	+= Wx[j]
					Rebinned_WvY[i]	+= Wy[j]
					if(CalcW1)
						Rebinned_Wv1[i]	+= W1[j]
					endif
					if(CalcW2)
						Rebinned_Wv2[i]	+= W2[j]
					endif
					if(CalcW3)
						Rebinned_Wv3[i]	+= W3[j]
					endif
					if(CalcW4)
						Rebinned_Wv4[i] 	+= W4[j]
					endif
					if(CalcW5)
						Rebinned_Wv5[i] 	+= W5[j]
					endif
					if(CalcSdev)
						Rebinned_Wsdev[i] += Wsdev[j]^2
					endif
					if(CalcXSdev)
						Rebinned_WXsdev[i] += WXsdev[j]^2
					endif
					if(CalcWindow)
						Rebinned_Window[i] += Wwindow[j]
					endif
					cntPoints+=1
					j+=1
				While((Wx[j-1]>BinHighEdge) && (j<OldNumPnts))
			endif
			Rebinned_WvX[i]/=cntPoints	 
			Rebinned_WvY[i]/=cntPoints
			if(CalcW1)
				Rebinned_Wv1[i]/=cntPoints
			endif
			if(CalcW2)
				Rebinned_Wv2[i]/=cntPoints
			endif
			if(CalcW3)
				Rebinned_Wv3[i]/=cntPoints
			endif
			if(CalcW4)
				Rebinned_Wv4[i]/=cntPoints
			endif
			if(CalcW5)
				Rebinned_Wv5[i]/=cntPoints
			endif
			if(CalcWindow)		//mean smoothing window of the bin
				Rebinned_Window[i] = max(Rebinned_Window[i]/cntPoints, 1)
			endif
			if(CalcSdev)
				if(isFX4) 
					Rebinned_Wsdev[i]=sqrt(Rebinned_Wsdev[i]/cntPoints)		//RMS of the inputs = error of ONE point
					if(CalcWindow)
						//smoothed neighbours share raw data: the bin mean is worth n/(mean window) independent
						//points; dividing by sqrt(n) would count the smoothing a second time (Matilda 11/2026)
						Rebinned_Wsdev[i] /= sqrt(max(cntPoints/Rebinned_Window[i], 1))
					endif
				else //old 
					Rebinned_Wsdev[i]=sqrt(Rebinned_Wsdev[i])/cntPoints	 
				endif
			endif
			if(CalcXSdev)
				if(isFX4) 
					Rebinned_Wxsdev[i]=sqrt(Rebinned_Wxsdev[i])/cntPoints	 
				else
					Rebinned_Wxsdev[i]=sqrt(Rebinned_Wxsdev[i]/cntPoints)	
				endif 
			endif
		endfor

	Redimension/N=(numpnts(Rebinned_WvX))/D Wx, Wy
	Wx=Rebinned_WvX
	Wy=Rebinned_WvY

	if(CalcW1)
		Redimension/N=(numpnts(Rebinned_WvX))/D W1
		W1=Rebinned_Wv1
	endif
	if(CalcW2)
		Redimension/N=(numpnts(Rebinned_WvX))/D W2
		W2=Rebinned_Wv2
	endif
	if(CalcW3)
		Redimension/N=(numpnts(Rebinned_WvX))/D W3
		W3=Rebinned_Wv3
	endif
	if(CalcW4)
		Redimension/N=(numpnts(Rebinned_WvX))/D W4
		W4=Rebinned_Wv4
	endif
	if(CalcW5)
		Redimension/N=(numpnts(Rebinned_WvX))/D W5
		W5=Rebinned_Wv5
	endif

	if(CalcSdev)
		Redimension/N=(numpnts(Rebinned_WvX))/D Wsdev
		Wsdev = Rebinned_Wsdev
	endif
	if(CalcxSdev)
		Redimension/N=(numpnts(Rebinned_WvX))/D Wxsdev
		Wxsdev = Rebinned_Wxsdev
	endif
	
	if(CalcWidth)
		Redimension/N=(numpnts(Rebinned_WvX))/D Wxwidth
		Wxwidth = tempNewLogDistBinWidth
	endif
	if(CalcWindow)
		Redimension/N=(numpnts(Rebinned_WvX))/D Wwindow
		Wwindow = Rebinned_Window
	endif
end		
//**********************************************************************************************************
//**********************************************************************************************************
//**********************************************************************************************************
Function IN2G_FindCorrectLogScaleStart(StartValue,EndValue,NumPoints,MinStep)
	variable StartValue,EndValue,NumPoints,MinStep
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Make/Free/N=3 w
	w={EndValue-StartValue, NumPoints,MinStep}
	Optimize /H=100/L=1e-5/I=100/T=(MinStep/50)/Q myFindStartValueFunc, w
	//Test this works?
//	variable startX=log(V_minloc)
//	variable endX=log(V_minloc+range)
//	variable LastMinStep = 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//	print LastMinStep
	return V_minloc
end
//**********************************************************************************************************
//**********************************************************************************************************
Function myFindStartValueFunc(w,x1)
	Wave w		//this is {totalRange, NumSteps,MinStep}
	Variable x1	//this is startValue where we need to start with log stepping...
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable LastMinStep = 10^(log(X1) + (log(X1+w[0])-log(X1))/w[1]) - 10^(log(X1))
	return abs(LastMinStep-w[2])
End
//**********************************************************************************************************
//**********************************************************************************************************

//Function IN2G_FindCorrectLogScaleStart(StartValue,EndValue,NumPoints,MinStep)
//	variable StartValue,EndValue,NumPoints,MinStep
//	//find Start/end values for log scale so the step betwen first and second point is MinStep
//	variable TotalValueDiff=abs(EndValue-StartValue)
//	variable startX, endX, LastMinStep, LastStartValue, calcStep
//	variable difer, NumIterations
//	if(StartValue<=1e-8)
//		StartValue=0.01
//	endif
//	startX=log(StartValue)
//	endX=log(StartValue+TotalValueDiff)
//	LastMinStep = 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//	LastStartValue = StartValue
//	NumIterations = 0
//	if(LastMinStep>MinStep)		//need to increase the start value
//		LastStartValue-=TotalValueDiff/(2*NumPoints)
//		Do
//			LastStartValue+=TotalValueDiff/(2*NumPoints)
//			startX = log(LastStartValue)
//			endX = log(LastStartValue+TotalValueDiff)
//			calcStep= 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//			NumIterations+=1
//		while((calcStep<MinStep) && (NumIterations<500))
//		if(NumIterations>=500)
//			abort "Cannot find correct minstep for log distribution" 
//		endif
//		return LastStartValue
//	else								//need to decrease start value
//		LastStartValue+=TotalValueDiff/(2*NumPoints)
//		Do
//			LastStartValue-=TotalValueDiff/(2*NumPoints)
//			startX = log(LastStartValue)
//			endX = log(LastStartValue+TotalValueDiff)
//			calcStep = 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//		while((calcStep>MinStep)&&(LastStartValue>0) && (NumIterations<500))
//		if(NumIterations>=500)
//			abort "Cannot find correct minstep for log distribution" 
//		endif
//		return LastStartValue
//	endif
//end
//**********************************************************************************************************
//**********************************************************************************************************
//**********************************************************************************************************
//Function IN2G_FindCorrectStart(StartValue,EndValue,NumPoints,MinStep)
//	variable StartValue,EndValue,NumPoints,MinStep
//	
//	variable AngleDiff=abs(EndValue-StartValue)
//	variable startX, endX, LastMinStep, LastStartAngle, calcStep
//	variable difer		//=10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//	if(StartValue<=0.01)
//		StartValue=1
//	endif
//	startX=log(StartValue)
//	endX=log(StartValue+AngleDiff)
//	LastMinStep = 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//	LastStartAngle = StartValue
//	if(LastMinStep<MinStep)		//need to decrease the start angle
//		Do
//			LastStartAngle+=0.1
//			startX = log(LastStartAngle)
//			endX = log(LastStartAngle+AngleDiff)
//			calcStep= 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//		while((calcStep<MinStep)&&(LastStartAngle<300))
//		return LastStartAngle
//	else			//need to increase start angle
//		Do
//			LastStartAngle-=LastStartAngle/20
//			startX = log(LastStartAngle)
//			endX = log(LastStartAngle+AngleDiff)
//			calcStep = 10^(startX + (endX-startX)/NumPoints) - 10^(startX)
//		while((calcStep>MinStep)&&(LastStartAngle>0))
//		return LastStartAngle
//	endif
//end
//=======================================================================================
// SECTION: Panel Scroll Control / Wave Name Lookup / Data Utilities
//   ING2_AddScrollControl adds a scroll button to panels. Also: finding new elements
//   between two text waves, returning existing wave names by match pattern or regex,
//   creating arbitrary data folders, and printing waves to the history area.
//=======================================================================================
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//FUNCTIONS AND PROCEDURES FOR USE IN ALL INDRA 2 MACROS
Function ING2_AddScrollControl()
	//string WindowName
//	getWindow kwTopWin, wsizeDC
	//CheckBox ScrollWidown title="\\W614",proc=IN2G_ScrollWindowCheckProc, pos={V_right-75,2}
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
//	Button ScrollButtonUp title="\\W617",pos={(V_right-V_left)-17,2},size={15,15}, proc=IN2G_ScrollButtonProc
//	Button ScrollButtonDown title="\\W623",pos={(V_right-V_left)-17,17},size={15,15}, proc=IN2G_ScrollButtonProc
end
//*****************************************************************************************************************
//*****************************************************************************************************************

//*****************************************************************************************************************
//*****************************************************************************************************************
static Function IN2G_MoveControlsPerRequest(WIndowName, HowMuch)
	variable HowMuch
	string WIndowName			
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String controls = ControlNameList(WIndowName)
	controls = RemoveFromList("ScrollButtonDown", controls )
	controls = RemoveFromList("ScrollButtonUp", controls )
	ModifyControlList controls, win=$WIndowName, pos+={0,HowMuch}	
	//now have to deal with special cases, in the case of Data manipulation we have two subwindows
//	if(stringmatch(WindowName,"IR1D_DataManipulationPanel"))
//		variable OriginalHeight, NewTop, NewBottom, NewTop2, NewBottom2
//		GetWindow IR1D_DataManipulationPanel#Top wsize
//		OriginalHeight = V_Bottom-V_top
//		NewTop = V_top+HowMuch
//		NewBottom = V_bottom+HowMuch
////		if(NewTop<0)
////			NewTop=0
////			NewBottom = OriginalHeight
////		endif
//		MoveSubwindow/W=IR1D_DataManipulationPanel#Top fnum=(V_left, NewTop, V_right, NewBottom )
//		//GetWindow IR1D_DataManipulationPanel#Bot wsize
//		NewTop2 = NewTop+OriginalHeight+3
//		NewBottom2 = NewBottom+OriginalHeight+3
//		MoveSubwindow/W=IR1D_DataManipulationPanel#Bot fnum=(V_left, NewTop2, V_right, NewBottom2 )
//	endif
end
//*****************************************************************************************************************
//*****************************************************************************************************************
////*****************************************************************************************************************
//
Function IN2G_FindNewTextElements(w1,w2,reswave)
	Wave/t w1,w2,reswave
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//comment, up to 1e4 points seems reasonably fast (0.2sec), then gets really slow, 1e5 is 14 seconds. 
	make/n=(numpnts(w1) + numpnts(w2))/free/t total
	total[] = w1[p]
	total[numpnts(w1), numpnts(total)-1] = w2[p - numpnts(w1)]

	sort total, total
	make/n=(numpnts(total))/I/free sorter
	redimension/n=(numpnts(total) + 1) total
	sorter = selectnumber(stringmatch(total[p], total[p+1]), 0, 1)
	redimension/n=(numpnts(total) -1) total
	duplicate/free sorter, sorter2

	sorter2 = sorter[p -1] == 1? 1:sorter(p)

	sort sorter2, sorter2, total
	findvalue/I=1/z sorter2
	deletepoints V_value, numpnts(total), total
	duplicate/O/T total, reswave

End
//
////*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
Function/T IN2G_ReturnExistingWaveName(FolderNm,WaveMatchStr)
	string FolderNm,WaveMatchStr
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if(!DataFolderExists(FolderNm))
		return ""
	endif
	DFref oldDf= GetDataFolderDFR()

	setDataFolder FolderNm
	string ListOfWvs=IN2G_ConvertDataDirToList(DataFolderDir(2))
	setDataFolder OldDf
	string WaveNmFound=""
	variable i
	For(i=0;i<itemsInList(ListOfWvs);i+=1)
		if(stringmatch(StringFromList(i,ListOfWvs),WaveMatchStr))
			WaveNmFound = StringFromList(i,ListOfWvs)
			return possiblyquotename(WaveNmFound)
		endif
	endfor
	return WaveNmFound
end
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
Function/T IN2G_ReturnExistingWaveNameGrep(FolderNm,WaveMatchStr)
	string FolderNm,WaveMatchStr
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if(!DataFolderExists(FolderNm))
		return ""
	endif
	DFref oldDf= GetDataFolderDFR()

	setDataFolder FolderNm
	string ListOfWvs=IN2G_ConvertDataDirToList(DataFolderDir(2))
	setDataFolder OldDf
	string WaveNmFound=""
	variable i
	For(i=0;i<itemsInList(ListOfWvs);i+=1)
		if(grepString(StringFromList(i,ListOfWvs),"(?i)"+WaveMatchStr))
			WaveNmFound = StringFromList(i,ListOfWvs)
			return WaveNmFound
		endif
	endfor
	return WaveNmFound
end
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
Function IN2G_CreateAndSetArbFolder(folderPathStr)
	string folderPathStr
	//takes folder path string, if it starts with root: cretaes all folders as necessary, if not then creates folder from current location.
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i, istart=0
	if(stringmatch(stringFromList(0,folderPathStr,":"),"root"))
		setDataFolder root:
		istart=1
	endif
	For(i=istart;i<ItemsInList(folderPathStr,":");i+=1)
		NewDataFolder/O/S $(IN2G_RemoveExtraQuote(StringFromList(i,folderPathStr,":"),1,1))
	endfor
	
end	
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_printvec(w)		// print a vector to screen
	Wave w
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String name=NameOfWave(w)
	Wave/T tw=$GetWavesDataFolder(w,2)
	Wave/C cw=$GetWavesDataFolder(w,2)
	Variable waveIsComplex = WaveType(w) %& 0x01
	Variable numeric = (WaveType(w)!=0)
	Variable i=0, n
	n = numpnts(w)
	printf "%s = {", name
	do
		if (waveIsComplex)						// a complex wave
			printf "(%g, %g)", real(cw[i]),imag(cw[i])
		endif
		if (numeric %& (!waveIsComplex))		// a simple number wave
			printf "%g", w[i]
		endif
		if (!numeric)							// a text wave
			printf "'%s'", tw[i]
		endif
		if (i<(n-1))
			printf ",  "
		endif
		i += 1
	while (i<n)
	printf "}\r"
End

//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************

//=======================================================================================
// SECTION: Error Generation / Number Rounding / String Formatting
//   Functions for generating synthetic SAXS errors from intensity data, rounding
//   numbers to significant figures or decimal places, formatting values paired with
//   their uncertainties, fixing Windows file paths, and extracting folder names.
//=======================================================================================
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_GenerateSASErrors(IntWave,ErrWave,Pts_avg,Pts_avg_multiplier, IntMultiplier,MultiplySqrt,Smooth_Points)
	wave IntWave,ErrWave
	variable Pts_avg,Pts_avg_multiplier, IntMultiplier,MultiplySqrt,Smooth_Points
	//this function will generate some kind of SAXS errors using many differnt methods... 
	// formula E = IntMultiplier * R + MultiplySqrt * sqrt(R)
	// E += Pts_avg_multiplier * abs(smooth(R over Pts_avg) - R)
	// min number of poitns is 3
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (Pts_avg<3)
		Pts_avg=3
	endif
	redimension/D/N=(numpnts(IntWave)) ErrWave		//make sure erorr wave has right dimension..
	ErrWave = IntMultiplier * IntWave + MultiplySqrt * (sqrt(IntWave))
	if(Pts_avg_multiplier>0)
		Duplicate/O IntWave, tempErrors_Smooth
		smooth /E=3 Pts_avg, tempErrors_Smooth
		ErrWave += Pts_avg_multiplier * abs(tempErrors_Smooth - IntWave)
		Killwaves/Z tempErrors_Smooth
		//there are end effects here... As result the Pts_avg/2 from start and at end are wrong... replace with Pts_avg/2+1 point
		variable i, num2replace, NumPntsN
		NumPntsN = numpnts(IntWave)-1
		num2replace = floor(Pts_avg/2) 
		For (i=0;i<=(num2replace);i+=1)
			ErrWave[i] = ErrWave[num2replace+1]
			ErrWave[NumPntsN-i] = ErrWave[NumPntsN - (num2replace+1)]		
		endfor
	endif
	if(Smooth_Points>1)
		Smooth/E=3 /B Smooth_Points, ErrWave
	endif
end

//*****************************************************************************************************************
//*****************************************************************************************************************
Function/S IN2G_roundToUncertainity(val, uncert,N)		//returns properlly formated "Val +/- Uncert" string
	variable val, uncert,N
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	uncert = IN2G_roundSignificant(uncert,N)  		//this rounds uncert to N sig. digits
	variable decPlaces, allPlaces
	string tempStr, tmpExpStr
	variable tempVar, tmpExpNum
	if (uncert<1)		//only decimal places in uncertainity
		sprintf tempStr, "%g", uncert
		if(stringmatch(tempStr,"*e-*"))
			tmpExpStr = tempStr[strsearch(tempStr, "e-", 0),inf]
			tmpExpNum = str2num("1"+tmpExpStr)
			decPlaces = strlen(tempStr[0,strsearch(tempStr, "e-", 0)-1])-1
			val = IN2G_roundDecimalPlaces(val/tmpExpNum,decPlaces)
			val*=tmpExpNum	
		else
			decPlaces = strlen(tempStr)-2
			val = IN2G_roundDecimalPlaces(val,decPlaces)		
		endif
	elseif(uncert>=1)
		if((ceil(uncert)-uncert)==0)		//the rounded uncertinity is integer
			decPlaces=0
			tempVar = floor(log(uncert))
			val = 10^tempVar * round(val/(10^tempVar))
		else			//it has decimal places...
			sprintf tempStr, "%g", uncert		//all of the numbers
			tempVar = floor(log(floor(uncert)))+2 	//numbers before decimal point
			tempVar = strlen(tempStr) - tempVar
			val = IN2G_roundDecimalPlaces(val,tempVar)
			decPlaces=tempVar
		endif
	endif
	string ValStr, UncertStr
	if(val<1e6&&val>1e-4)
		sprintf ValStr, "%."+num2str(decPlaces)+"g" ,val
	else
		sprintf ValStr, "%g" ,val
	endif
	sprintf UncertStr, "%g" ,uncert
	return ValStr+" +/- "+UncertStr
end
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_roundSignificant(val,N)        // round val to N significant figures
        Variable val                    // input value to round
        Variable N                      // number of significant figures

			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        if (val==0 || numtype(val))
                return val
        endif
        Variable is,tens
        is = sign(val)
        val = abs(val)
        tens = 10^(N-floor(log(val))-1)
        return is*round(val*tens)/tens
End
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_roundDecimalPlaces(val,N)        // round val to N decimal places, if needed
        Variable val                    // input value to round
        Variable N                      // number of significant figures


			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        if (val==0 || numtype(val))
                return val
        endif
        Variable is,tens
        is = sign(val)
        val = abs(val)
        tens = floor(0.5+val*10^N)
        return is*tens/10^N
End


//*****************************************************************************************************************
//*****************************************************************************************************************

Function/T IN2G_FixWindowsPathAsNeed(PathString,DoubleSingleQuotes, EndingQuotes)
	string PathString
	variable DoubleSingleQuotes, EndingQuotes	//1 for single, 2 for double
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string Separator
	if(DoubleSingleQuotes==1)
		Separator="\\"
	else
		Separator="\\\\"
	endif
	variable i
	string tempCommand=StringFromList(0,PathString,":")+":"+Separator
		For (i=1;i<ItemsInList(PathString,":")-1;i+=1)
			tempCommand+=StringFromList(i,PathString,":")+Separator
		endfor
			tempCommand+=StringFromList(ItemsInList(PathString,":")-1,PathString,":")
		if(EndingQuotes)
			tempCommand+=Separator	
		endif
	return tempCommand
end

//*****************************************************************************************************************
//*****************************************************************************************************************
Function/S IN2G_ExtractFldrNmFromPntr(FullPointerToWaveVarStr)
	string FullPointerToWaveVarStr
	//returns only the folder part of full pointer to wave/string/variable returned by IN2G_FolderSelectPanel
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable numItems=ItemsInList(FullPointerToWaveVarStr,":")
	
	string tempStr=RemoveFromList(StringFromList(numItems-1,FullPointerToWaveVarStr,":"), FullPointerToWaveVarStr , ":")
	if(DataFolderExists(tempStr))
		return tempStr
	else
		return ""
	endif
end

//=======================================================================================
// SECTION: Graph Formatting / Visualization
//   Functions for removing data from graphs, color-coding traces with rainbow colors,
//   adding wave statistics annotations, making axis limits nice, varying markers and
//   line styles, offsetting traces, generating folder-based legends, and showing/
//   hiding error bars on the top graph.
//=======================================================================================
////*****************************************************************************************************************
////*****************************************************************************************************************
Function IN2G_RemoveDataFromGraph([topGraphStr])
	string topGraphStr

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph
	if(ParamIsDefault(topGraphStr))
		topGraph=WinName(0,1)
	else
		topGraph=topGraphStr	
	endif
	variable i, numTraces
	string TraceNames
	
	TraceNames= TraceNameList(topGraph,";",3)
	numTraces = ItemsInList(TraceNames)
	//remove all traces...
	For(i=0;i<numTraces;i+=1)
		RemoveFromGraph/W=$(topGraph) /Z $(StringFromList(i,TraceNames))
	endfor

end

////*****************************************************************************************************************
////*****************************************************************************************************************

Function IN2G_ColorTopGrphRainbow([topGraphStr])
	string topGraphStr

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph
	if(ParamIsDefault(topGraphStr))
		topGraph=WinName(0,1)
	else
		topGraph=topGraphStr	
	endif
	Variable traceIndex, numTraces
	Variable i, iRed, iBlue, iGreen, io, w, Red, Blue, Green,  ColorNorm
	if( strlen(topGraph) )
		numTraces =  ItemsInList(TraceNameList(topGraph,";",3))
		if (numTraces > 4)
		    variable r,g,b,scale
		    colortab2wave Rainbow
		    wave M_colors
			 For(i=0;i<numTraces;i+=1)
			        scale =  (numTraces-i-1)  / (numTraces-1) * dimsize(M_colors,0)
			        r = M_colors[scale][0]
			        g = M_colors[scale][1]
			        b = M_colors[scale][2]
			       ModifyGraph/Z/W=$(topGraph) rgb[i]=( r, g, b )
			 endfor
		else
			ModifyGraph/Z/W=$(topGraph) rgb[0]=(65535,0,0),rgb[1]=(0,0,65535),rgb[2]=(0,65535,0),rgb[3]=(0,0,0)
		endif
	endif
	KillWaves/Z M_colors
end
////*****************************************************************************************************************
////*****************************************************************************************************************
Function IN2G_AddWaveStatistics()

	GetLastUserMenuInfo
	//Print S_graphName, S_traceName
	String topGraph = S_graphName
	Wave Wv=TraceNameToWaveRef(S_graphName, S_traceName)
	variable Aset=strlen(CsrInfo(A, S_graphName)) > 0
	variable Bset=strlen(CsrInfo(B, S_graphName)) > 0
	variable StartPnt, EndPnt, tmpStart, tmpEnd
	if(Aset)
		tmpStart = pcsr(A, S_graphName)
	else
		tmpStart = 0
	endif
	if(Bset)
		tmpEnd = pcsr(B, S_graphName)
	else
		tmpEnd = numpnts(Wv)-1
	endif
	StartPnt= min(tmpStart, tmpEnd)
	EndPnt= max(tmpStart, tmpEnd)
	string OldDf=GetDataFolder(1)
	SetDataFolder $(GetWavesDataFolder(Wv,1))
	WaveStats/Q/R=[StartPnt,EndPnt] Wv
				//V_sdev = 	IN2G_roundSignificant(V_sdev,2)
	string TagText="Statistics on "+S_traceName+"\n"
	TagText+="Average = "+num2str(IN2G_roundSignificant(V_avg,3))+" +/- "+num2str(IN2G_roundSignificant(V_sdev,2))+"\n"
	TagText+="Standard deviation [%] = "+num2str(100*IN2G_roundSignificant((V_sdev/V_avg),2))+"\n"
	TagText+="Min  = "+num2str(V_min)+"\n"+"Max = "+num2str(V_max)
	
				//TagText+="Average = "+ IN2G_roundToUncertainity(V_avg, V_sdev,2)+"\n" //"Average = "+num2str(IN2G_roundSignificant(V_avg,2))+" ; "+"sdev = "+num2str(V_sdev)+"\n"
				//TagText+="Min = "+num2str(IN2G_roundSignificant(V_min,4))+" ; "+"Max = "+num2str(IN2G_roundSignificant(V_max,4))
	TextBox/C/W=$(S_graphName)/N=AutoWaveStatsRes/F=0/A=MC TagText
	Duplicate/O/R=[StartPnt,EndPnt] Wv, $(S_traceName+"_avg"), $(S_traceName+"_min"), $(S_traceName+"_max")
	Wave MeanWv=$(S_traceName+"_avg")
	MeanWv = V_avg
	Wave MinWv=$(S_traceName+"_min")
	MinWv = V_avg-V_sdev
	Wave MaxWv=$(S_traceName+"_max")
	MaxWv = V_avg+V_sdev
	CheckDisplayed /W=$(S_graphName) $(NameOfWave(MeanWv))
	if(V_Flag==0)
		Wave/Z WvX = XWaveRefFromTrace(S_graphName, S_traceName)
		if(WaveExists(WvX))
			KillWaves/Z $(S_traceName+"_X")
			Duplicate/O/R=[StartPnt,EndPnt] WvX, $(S_traceName+"_X")
			Wave WvX2 = $(S_traceName+"_X")
			AppendToGraph /W=$(S_graphName) MeanWv, MinWv, MaxWv vs WvX2
		else
			AppendToGraph /W=$(S_graphName) MeanWv, MinWv, MaxWv 
		endif
		ModifyGraph /W=$(S_graphName) lstyle($(NameOfWave(MeanWv)))=11,lsize($(NameOfWave(MeanWv)))=2,rgb($(NameOfWave(MeanWv)))=(0,0,65535)
		ModifyGraph /W=$(S_graphName) lstyle($(NameOfWave(MinWv)))=17,rgb($(NameOfWave(MinWv)))=(0,0,0),lstyle($(NameOfWave(MaxWv)))=17,rgb($(NameOfWave(MaxWv)))=(0,0,0)
	endif
	SetDataFolder OldDf
end
////*****************************************************************************************************************
////*****************************************************************************************************************


Function IN2G_MakeGrphLimitsNice([topGraphStr])
	string topGraphStr

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph
	if(ParamIsDefault(topGraphStr))
		topGraph=WinName(0,1)
	else
		topGraph=topGraphStr	
	endif
	//this will now set nice limits for the top graph
	string AxisUsed=AxisList(topGraph)
	string OneAxis, AxisInfoStr
	variable i, isLog, CurMin, CurMax, newMin, newMax
	For(i=0;i<ItemsInList(AxisUsed);i+=1)
		OneAxis = stringFromList(i, AxisUsed)
		AxisInfoStr= AxisInfo(topGraph, OneAxis )
		isLog = NumberByKey("log(x)", AxisInfoStr, "=", ";")
		GetAxis /W=$(topGraph)/Q $(OneAxis)
		CurMin = V_min
		CurMax = V_max
		if(isLog)		 
			newMin = IN2G_NiceSignificant(CurMin,1,0)
			newMax = IN2G_NiceSignificant(CurMax,1,1)
		else
			newMin = IN2G_NiceSignificant(CurMin,1,0)
			newMax = IN2G_NiceSignificant(CurMax,1,1)
		endif
		SetAxis /W=$(topGraph) $(OneAxis), newMin, newMax

	endfor
end
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_NiceSignificant(val,N, UpDown)        // round val to N significant figures
        Variable val                    // input value to round
        Variable N                      // number of significant figures
        variable UpDown					   // 1 for up, 0 for down. 

			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        if (val==0 || numtype(val))
                return val
        endif
        Variable is,tens
        is = sign(val)
        val = abs(val)
        tens = 10^(N-floor(log(val))-1)
        if(UpDown)	
       	 return is*ceil(val*tens)/tens
       else
       	 return is*floor(val*tens)/tens
       endif
End

////*****************************************************************************************************************
////*****************************************************************************************************************

Function IN2G_VaryMarkersTopGrphRainbow(UseOpenSYmbols, SymbolSize, SameSymbol)
	variable UseOpenSYmbols, SymbolSize, SameSymbol

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph=WinName(0,1)
	Variable traceIndex, numTraces
	Variable i
	make/Free/N=10 ClosedSymb, OpenSymb
	ClosedSymb = {19,16,17, 23, 26, 29 ,18, 15, 14, 52,60}
	OpenSymb = {8, 5, 6, 22, 25, 28, 7, 4, 3, 56, 61}
	if(strlen(topGraph))
		numTraces =  ItemsInList(TraceNameList(topGraph,";",3))
		//print TraceNameList(topGraph,";",3)
		if(SameSymbol)
			ModifyGraph/W=$(topGraph) marker = 8, msize[i]=SymbolSize		
		else
			if (UseOpenSYmbols)
				For(i=0;i<numTraces;i+=1)
			   	    ModifyGraph/Z/W=$(topGraph) marker[i]=OpenSymb[i-10*floor(i/10)], msize[i]=SymbolSize
				endfor	
			else		//symbol set1
				For(i=0;i<numTraces;i+=1)
			   	    ModifyGraph/Z/W=$(topGraph) marker[i]=ClosedSymb[i-10*floor(i/10)], msize[i]=SymbolSize
				endfor
			endif
		endif
	endif
end
////*****************************************************************************************************************
////*****************************************************************************************************************

Function IN2G_VaryLinesTopGrphRainbow(LineThickness, varyLines)
	variable LineThickness, varyLines

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph=WinName(0,1)
	Variable traceIndex, numTraces
	Variable i
	if(strlen(topGraph))
		numTraces =  ItemsInList(TraceNameList(topGraph,";",3))
		//print TraceNameList(topGraph,";",3)
		if(varyLines)
			For(i=0;i<numTraces;i+=1)
		   	   ModifyGraph/Z/W=$(topGraph) lstyle[i]=i-18*floor(i/18), lsize[i]=LineThickness
			endfor	
		else
			ModifyGraph/W=$(topGraph) lstyle = 0 , lsize=0
		endif
	endif
end
////*****************************************************************************************************************
////*****************************************************************************************************************

Function IN2G_OffsetTopGrphTraces(LogXAxis, XOffset ,LogYAxis, YOffset)
	variable LogXAxis, XOffset ,LogYAxis, YOffset

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph=WinName(0,1)
	Variable traceIndex, numTraces
	Variable i
	if(strlen(topGraph))
		ModifyGraph/Z/W=$(topGraph) muloffset = {0,0}, offset={0,0}
		numTraces =  ItemsInList(TraceNameList(topGraph,";",3))
		For(i=0;i<numTraces;i+=1)
			if(LogXAxis)
				if(LogYAxis)		//both log axes...
					ModifyGraph/Z/W=$(topGraph) muloffset[i] = {XOffset^i,YOffset^i}
				else //X log, y lin
					ModifyGraph/Z/W=$(topGraph) muloffset[i] = {XOffset^i,0}, offset[i] = {0,i*YOffset}
				endif
			else
				if(LogYAxis)		//y log, x lin...
					ModifyGraph/Z/W=$(topGraph) offset[i] = {i*XOffset,0}, muloffset[i] = {0,YOffset^i}
				else			//both lin	
			 	  ModifyGraph/Z/W=$(topGraph) offset[i] = {i*XOffset,i*YOffset}
			 	endif
		 	endif
		endfor
	endif
end
///******************************************************************************************
///******************************************************************************************
Function IN2G_LegendTopGrphFldr(FontSize, MaxItems, UseFolderName, UseWavename, [topGraphStr, WaveNoteNameKeyStr])
	variable FontSize, MaxItems, UseFolderName, UseWavename
	string topGraphStr, WaveNoteNameKeyStr

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph
	if(ParamIsDefault(topGraphStr))
		topGraph=WinName(0,1)
	else
		topGraph=topGraphStr	
	endif
	variable UseWaveNote=0
	string WaveNoteNameKey
	if(ParamIsDefault(WaveNoteNameKeyStr))
		UseWaveNote=0
		WaveNoteNameKey=""
	else
		UseWaveNote=1
		WaveNoteNameKey=WaveNoteNameKeyStr
	endif
	string TmpStr2
	if(strlen(topGraph)>0)
		string Traces=TraceNameList(topGraph, ";", 1 )
		string legendStr="", tmpStr
		if(Fontsize<10)
			legendStr="\Z0"+num2str(floor(FontSize))	
		else
			legendStr="\Z"+num2str(floor(FontSize))	
		endif
		variable i, imax, test2
		imax=ItemsInList(Traces , ";")
		variable stepI=1
		if(imax>MaxItems)
				stepI = ceil(imax/MaxItems)
		endif
		For(i=0;i<imax;i+=stepI)
			tmpStr = StringFromList(i,traces)
			if(UseFolderName && UseWavename)
				legendStr+="\\s("+tmpStr+") "+GetWavesDataFolder(TraceNameToWaveRef(topGraph, tmpStr),0)+":"+tmpStr
			elseif(UseFolderName && !UseWavename)
				legendStr+="\\s("+tmpStr+") "+GetWavesDataFolder(TraceNameToWaveRef(topGraph, tmpStr),0)
			elseif(!UseFolderName && UseWavename)
				legendStr+="\\s("+tmpStr+") "+tmpStr
			elseif(UseWaveNote)
				Wave tempWv=TraceNameToWaveRef(topGraph, tmpStr)
				TmpStr2 =  StringByKey(WaveNoteNameKey, Note(tempWv), "=",";") 
				legendStr+="\\s("+TmpStr+") "+TmpStr2
			endif
			if (i<imax-stepI)
				legendStr+="\r"
			endif
		endfor
		if(i!=(imax+stepI-1))	//append the very last one if not done yet... 
			i=imax-1
			legendStr+="\r"
			tmpStr = StringFromList(i,traces)
			if(UseFolderName && UseWavename)
				legendStr+="\\s("+tmpStr+") "+GetWavesDataFolder(TraceNameToWaveRef(topGraph, tmpStr),0)+":"+tmpStr
			elseif(UseFolderName && !UseWavename)
				legendStr+="\\s("+tmpStr+") "+GetWavesDataFolder(TraceNameToWaveRef(topGraph, tmpStr),0)
			elseif(!UseFolderName && UseWavename)
				legendStr+="\\s("+tmpStr+") "+tmpStr
			elseif(UseWaveNote)
				Wave tempWv=TraceNameToWaveRef(topGraph, tmpStr)
				TmpStr2 =  StringByKey(WaveNoteNameKey, Note(tempWv), "=",";") 
				legendStr+="\\s("+TmpStr+") "+tmpStr2
			endif
		endif	
		Legend/C/N=text0/A=LB/W=$(topGraph) legendStr
	endif
end
///******************************************************************************************
///******************************************************************************************
Function IN2G_ShowHideErrorBars(ShowErroBars, [topGraphStr])
	variable ShowErroBars
	string topGraphStr

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String topGraph, TraceNames
	variable numTraces, i
	variable LT, TT
	if(ParamIsDefault(topGraphStr))
		topGraph=WinName(0,1)
	else
		topGraph=topGraphStr	
	endif
	if(strlen(topGraph)>0)
		TraceNames=TraceNameList(topGraph,";",3)
		numTraces =  ItemsInList(TraceNames)
			For(i=0;i<numTraces;i+=1)
				if(ShowErroBars)
			   	   ErrorBars/W=$(topGraph)/L=1/T=1  $(StringFromList(i,TraceNames)),Y, nochange, nochange
				else
			   	   ErrorBars/W=$(topGraph)/L=0/T=0  $(StringFromList(i,TraceNames)),Y, nochange, nochange
				endif
			endfor	
	endif

end

//*****************************************************************************************************************
//*****************************************************************************************************************

//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_FolderSelectPanel(SVARString, TitleString,StartingFolder,FolderOrFile,AllowNew,AllowDelete,AllowRename,AllowLiberal,ExecuteMyFunction)		
	string SVARString, TitleString, StartingFolder, ExecuteMyFunction	
	variable FolderOrFile, AllowNew,AllowDelete,AllowRename	,AllowLiberal		
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//		Jan Ilavsky, 12/13/2003 version 1
	// 	This is universal widget for programmers to call when user needs to select folder and possibly string/wave/variable name 
	//	User is allowed to manipulate folders and see their content, with functionality close to standard OS widgets
	//
	//	Help:
	//	SVARString 		full name of string (will be created, including folders, if necessary) which will have result in it
	//	TitleString 		Title of the panel which is used, so it can be customized.
	//	StartingFolder	if set to "" current folder is used, otherwise the first folder displayed will be set to this folder (if exists, if not, set to current)
	//
	// 	FolderOrFile 		set  to  0 to get back only folder path
	//					set to 1 if you want folder path and item (string/var/wave) name back. Uniqueness not required. 
	//					set to 2 to get path and UNIQUE item (string/var/wave) name
	//					Path starts from root: folder always!!!
	//	AllowNew		set to 1 to allow user to create new folder
	//	AllowDelete		set to 1 to allow user to delete folder
	//	AllowRename	set to 1 to allow user to rename existing folder
	//	ExecuteMyFunction	string with function to call when user is done. Set to "" if no function (just kill this panel) should be called.
	//
	// 	a panel with this name:      IN2G_FolderSelectPanelPanel     , is used. Only one can exist at a time... Existing will be killed...
	// 	to use properly, call this function:
	//				IN2G_FolderSelectPanel("root:Packages:HereIsTheResult", "This is panel title for user to know what I want","root:xxxx",1,1,1,1)
	//		to get folder path and name,   or
	//				IN2G_FolderSelectPanel("root:Packages:HereIsTheResult", "This is panel title for user to know what I want","root:xxxx",0,1,1,1)
	//		to get path to folder only
	//	 and then do
	//		           PauseForUser  IN2G_SelectFolderPanelPanel
	//					note !!!!  this disables the double clicking selection, you need to use buttons...
	//	when done find result in the 
	//				SVAR StringWithResult=$(SVARString)    {in this example :SVAR StringWithResult=$("root:Packages:HereIsTheResult")}
	//	should work for Igor 4 and Igor 5 with minor differences (button colors do not work in Igor 4)
	//
	//	Note, that following string: 			SVAR LastFolder=root:Packages:FolderSelectPanel:LastFolder
	//	is used to store last folder the tool was in before it was finished/canceled and hopefully also killed. This can be use to return user in the same place...
	//
	//	Note, that if user hits Cancel, the panel is killed AND the string variable is left set to "", so to check for user cancel check the strlen()...
	//
	// Example of use:
	// 	IN2G_FolderSelectPanel("root:Packages:ControlString","Select this particular path","root:",1,1,1,1,"YourContinueFunction()")

	
	string CurrentDF= GetDataFolder(1)

	IN2G_FolderSelectInitialize(CurrentDF,SVARString,StartingFolder,FolderOrFile,AllowLiberal,ExecuteMyFunction)
	IN2G_FolderSelectRefreshList()
	IN2G_FolderSelectRefFldrCont()
	IN2G_FolderSelectPanelW(TitleString,FolderOrFile,AllowNew,AllowDelete,AllowRename)
	setDataFolder OldDf
end
//*****************************************************************************************************************
//*****************************************************************************************************************

static Function IN2G_FolderSelectInitialize(OldDf,SVARStringL,StartingFolder,FolderOrFileL,AllowLiberalL,ExecuteMyFunctionL)
	string OldDf,SVARStringL,StartingFolder,ExecuteMyFunctionL
	variable FolderOrFileL,AllowLiberalL

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i, imax=ItemsInList(SVARStringL,":")
	For(i=0;i<imax-1;i+=1)
		if (cmpstr(StringFromList(i,SVARStringL,":"),"root")==0)
			setDataFolder root:
		else
			NewDataFolder/O/S $(StringFromList(i,SVARStringL,":"))
		endif	
	endfor
	string/g $(SVARStringL)
	
	NewDataFolder/O/S root:Packages
	NewDataFolder/O/S root:Packages:FolderSelectPanel
	string/g CurrentFolder=OldDf
	if (strlen(StartingFolder)>0 && DataFOlderExists(StartingFolder))
		CurrentFolder=StartingFolder
	endif
	string/g NewName
	string/g SVARString=SVARStringL
	string/g ExecuteMyFunction=ExecuteMyFunctionL
	string/g LastFolder
	variable/g DisplayWaves
	variable/g AllowLiberal=AllowLiberalL
	variable/g DisplayStrings
	variable/g DisplayVariables
	variable/g FolderOrFile=FolderOrFileL
	SVAR/Z testString=$(SVARString)
	if(!SVAR_Exists(testString))
		IN2G_Abort("There was problem with definition of pointer")
	endif
	make/O/T/N=1 ListOfSubfolders, ListWithFolderContent
	ListOfSubfolders[0]="Up dir"
end
//*****************************************************************************************************************
//*****************************************************************************************************************

static Function IN2G_FolderSelectRefreshList()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	DFref oldDf= GetDataFolderDFR()

	SVAR CurrentFolder=root:Packages:FolderSelectPanel:CurrentFolder
	Wave/T ListOfSubfolders=root:Packages:FolderSelectPanel:ListOfSubfolders
	if (cmpstr(CurrentFolder[strlen(CurrentFolder)-1],":")!=0)
		CurrentFolder+=":"
	endif
	string tempStr=CurrentFolder
	variable StartIndex=0
	variable NumItems
	setDataFolder tempStr
	string CurrentList=stringByKey("FOLDERS",DataFolderDir(1),":")
	variable i, imax=ItemsInList(CurrentList,",")
	if(cmpstr(tempStr,"root:")==0)
		NumItems=imax
	else
		NumItems=imax+1
	endif
	redimension/N=(NumItems) ListOfSubfolders
	if(cmpstr(tempStr,"root:")!=0)
		ListOfSubfolders[0] ="Up dir"
		StartIndex=1
	endif
		FOr(i=0;i<imax;i+=1)
		ListOfSubfolders[i+StartIndex] =StringFromList(i,CurrentList,",")
	endfor
	DoWIndow IN2G_FolderSelectPanelPanel
	if(V_Flag)
		ListBox ListOfSubfolders,selRow=-1, row=0, win=IN2G_FolderSelectPanelPanel
		DoUpdate
	endif
	setDataFolder OldDf
end

//*****************************************************************************************************************
//*****************************************************************************************************************

static Function IN2G_FolderSelectRefFldrCont()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	DFref oldDf= GetDataFolderDFR()

	SVAR CurrentFolder=root:Packages:FolderSelectPanel:CurrentFolder
	SVAR LastFolder=root:Packages:FolderSelectPanel:LastFolder
	Wave/T ListWithFolderContent=root:Packages:FolderSelectPanel:ListWithFolderContent
	NVAR DisplayWaves=root:Packages:FolderSelectPanel:DisplayWaves
	NVAR DisplayStrings=root:Packages:FolderSelectPanel:DisplayStrings
	NVAR DisplayVariables=root:Packages:FolderSelectPanel:DisplayVariables
	if (cmpstr(CurrentFolder[strlen(CurrentFolder)-1],":")!=0)
		CurrentFolder+=":"
	endif
	string tempStr=CurrentFolder
	setDataFolder tempStr
	string CurrentListW=""
	string CurrentListV=""
	string CurrentListS=""
	string CurrentList=""
	if (DisplayWaves)
		 CurrentListW=stringByKey("WAVES",DataFolderDir(2),":")
		 if(strlen(CurrentListW)>0)
		 	CurrentListW="Waves..............,"+CurrentListW+","
		 endif
	endif
	if (DisplayVariables)
		 CurrentListV=stringByKey("VARIABLES",DataFolderDir(4),":")
		 if(strlen(CurrentListV)>0)
		 	CurrentListV="Variables..............,"+CurrentListV+","
		 endif
	endif
	if (DisplayStrings)
		 CurrentListS=stringByKey("STRINGS",DataFolderDir(8),":")
		 if(strlen(CurrentListS)>0)
		 	CurrentListS="Strings..............,"+CurrentListS+","
		 endif
	endif
	CurrentList=CurrentListW+CurrentListV+CurrentListS
	variable i, imax=ItemsInList(CurrentList,",")
	redimension/N=(imax) ListWithFolderContent
	For(i=0;i<imax;i+=1)
		ListWithFolderContent[i] =StringFromList(i,CurrentList,",")
	endfor
	setDataFolder OldDf
end
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_FolderSelectCheckProc(ctrlName,checked) : CheckBoxControl
	String ctrlName
	Variable checked
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if(cmpstr(ctrlName,"DisplayWaves"))
	
	endif
	IN2G_FolderSelectRefFldrCont()
End


Function IN2G_FolderSelectListBoxProc(ctrlName,row,col,event)
	String ctrlName
	Variable row
	Variable col
	Variable event	//1=mouse down, 2=up, 3=dbl click, 4=cell select with mouse or keys
					//5=cell select with shift key, 6=begin edit, 7=end
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR CurrentFolder=root:Packages:FolderSelectPanel:CurrentFolder
	SVAR LastFolder=root:Packages:FolderSelectPanel:LastFolder
	SVAR NewName=root:Packages:FolderSelectPanel:NewName
	NVAR FolderOrFile=root:Packages:FolderSelectPanel:FolderOrFile
	NVAR AllowLiberal=root:Packages:FolderSelectPanel:AllowLiberal
	Wave/T ListOfSubfolders=root:Packages:FolderSelectPanel:ListOfSubfolders
	Wave/T ListWithFolderContent=root:Packages:FolderSelectPanel:ListWithFolderContent

	DFref oldDf= GetDataFolderDFR()


	if(cmpstr(ctrlName,"ListOfSubfolders")==0)
		if(event==3)
			ControlInfo ListOfSubfolders
			if (stringmatch(ListOfSubfolders[V_value], "*Up dir*" ))
				CurrentFolder=RemoveFromList(stringFromList(ItemsInList(CurrentFolder,":")-1,CurrentFolder,":"), CurrentFolder , ":") 
				if (strlen(CurrentFolder)<=1)
					CurrentFolder="root:"
				endif
			else
				CurrentFolder=CurrentFolder+possiblyQUoteName(ListOfSubfolders[V_value])
				LastFolder=CurrentFolder
			endif
			SetVariable DisplayValue,disable=1,win=IN2G_FolderSelectPanelPanel
			Button EditStrOrVar, disable=1,win=IN2G_FolderSelectPanelPanel
			IN2G_FolderSelectRefreshList()
			IN2G_FolderSelectRefFldrCont()
		endif
	endif
	if(cmpstr(ctrlName,"ListOfFolderContent")==0 && FolderOrFile>0)
		if(event==2)
			setDataFolder CurrentFolder
			ControlInfo ListOfFolderContent
			string tempName
			if (strlen(ListWithFolderContent[V_value])>0)
				tempName = ListWithFolderContent[V_value]
			endif
			variable objType=exists(tempName)
			if (objType==2)
				SetVariable DisplayValue,disable=0,noedit=1,frame=0,value=$(CurrentFolder+tempName), win=IN2G_FolderSelectPanelPanel
				Button EditStrOrVar, disable=0,win=IN2G_FolderSelectPanelPanel
			else
				SetVariable DisplayValue,disable=1,win=IN2G_FolderSelectPanelPanel
				Button EditStrOrVar, disable=1,win=IN2G_FolderSelectPanelPanel
			endif
			if(objType==1)
				Button EditStrOrVar, disable=0,win=IN2G_FolderSelectPanelPanel
			endif
		
		endif

		if(event==3)
			variable isOK=0
			setDataFolder CurrentFolder
			ControlInfo ListOfFolderContent
			if (strlen(ListWithFolderContent[V_value])>0)
				NewName = ListWithFolderContent[V_value]
				if (AllowLiberal)		//liberal names allowed, check for wave name (can be liberal)
					if (CheckName(NewName,1)==0)
						isOK=1
					else
						isOK=0
					endif
				else					//liberal names not allowed, check for variable (cannot be liberal)
					if (CheckName(NewName,3)==0)
						isOK=1
					else
						isOK=0
					endif
				endif
				if (!isOK)
						if (FolderOrFile>1)
							Button Done, title="NotUnique",disable=2,fColor=(0,0,0),win=IN2G_FolderSelectPanelPanel
						else
							Button Done, title="Done/NotUnique",disable=0,fColor=(65280,48896,48896),win=IN2G_FolderSelectPanelPanel
						endif
				else
						Button Done, title="Done",disable=0,fColor=(0,0,0),win=IN2G_FolderSelectPanelPanel
				endif  			
			endif
		endif
	endif
	setDataFOlder OldDf
	return 0
End
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_FolderSelectButtonProc(ctrlName) : ButtonControl
	String ctrlName

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		DFref oldDf= GetDataFolderDFR()

		SVAR CurrentFolder=root:Packages:FolderSelectPanel:CurrentFolder
		SVAR LastFolder=root:Packages:FolderSelectPanel:LastFolder
		Wave/T ListOfSubfolders=root:Packages:FolderSelectPanel:ListOfSubfolders
		Wave/T ListWithFolderContent=root:Packages:FolderSelectPanel:ListWithFolderContent
		string NewName
		string KillNameFldr



	if(cmpstr(ctrlName,"EditStrOrVar")==0)
			setDataFolder CurrentFolder
			ControlInfo ListOfFolderContent
			string tempName
			if (strlen(ListWithFolderContent[V_value])>0)
				tempName = ListWithFolderContent[V_value]
			endif
			variable objType=exists(tempName)
			if (objType==2)			//string or variable
				SetVariable DisplayValue,noedit=0, frame=1, win=IN2G_FolderSelectPanelPanel
			elseif(objType==1)		//wave
				edit/K=1 $(tempName)
			endif
	endif
	if(cmpstr(ctrlName,"CreateNewFolder")==0)
		Prompt NewName, "Input name for new folder, up to 28 characters and \"   \" around the test"
		IN2G_AgentNoDialog("Get New Folder Name")
		DoPrompt "Get New Folder Name", NewName
		if(V_Flag)
			abort
		endif
		NewName=possiblyQuoteName(NewName[0,31])
		setDataFOlder CurrentFolder
		NewDataFolder/O/S $(CurrentFolder+NewName)
		CurrentFolder=GetDataFolder(1)
		LastFolder=CurrentFolder
		IN2G_FolderSelectRefreshList()
		IN2G_FolderSelectRefFldrCont()
		IN2G_FolderSelectSetVarProc("NewName",1,"","")		//this fixes the button "done" into appropriate state
	endif
	if(cmpstr(ctrlName,"DeleteFolder")==0)
		V_flag = IN2G_Alert(1, "Deleting folder is unrecoverable, are you sure that you want to do this? You can loose data...")
		if(V_Flag==1)
			ControlInfo ListOfSubfolders
			KillNameFldr=possiblyQuoteName(ListOfSubfolders[V_value])
			if(cmpstr(KillNameFldr,"'Up dir'")==0)
				abort
			endif
			if (DataFOlderExists (CurrentFolder+KillNameFldr))
				KillDataFOlder $(CurrentFolder+KillNameFldr)
			endif
			IN2G_FolderSelectRefreshList()
			IN2G_FolderSelectRefFldrCont()
			IN2G_FolderSelectSetVarProc("NewName",1,"","")		//this fixes the button "done" into appropriate state
		endif
	endif
	if(cmpstr(ctrlName,"OpenFolder")==0)
			ControlInfo ListOfSubfolders
			if (V_value<0)
				abort
			endif
			if (stringmatch(ListOfSubfolders[V_value], "*Up dir*" ))
				CurrentFolder=RemoveFromList(stringFromList(ItemsInList(CurrentFolder,":")-1,CurrentFolder,":"), CurrentFolder , ":") 
				if (strlen(CurrentFolder)<=1)
					CurrentFolder="root:"
				endif
			else
				CurrentFolder=CurrentFolder+possiblyQUoteName(ListOfSubfolders[V_value])
				LastFolder=CurrentFolder
		endif
			IN2G_FolderSelectRefreshList()
			IN2G_FolderSelectRefFldrCont()
			IN2G_FolderSelectSetVarProc("NewName",1,"","")		//this fixes the button "done" into appropriate state
	endif
	if(cmpstr(ctrlName,"RenameFolder")==0)
			ControlInfo ListOfSubfolders
			KillNameFldr=possiblyQuoteName(ListOfSubfolders[V_value])
			Prompt NewName, "Input new name for the selected folder, up to 28 characters and \"   \" around the test"
			IN2G_AgentNoDialog("Get New Folder Name")
			DoPrompt "Get New Folder Name", NewName
			if(V_Flag)
				abort
			endif
	//		NewName=possiblyQuoteName(NewName[0,29])
			NewName=(NewName[0,29])
			RenameDataFolder $(CurrentFolder+KillNameFldr), $(NewName)
			IN2G_FolderSelectRefreshList()
			IN2G_FolderSelectRefFldrCont()
			IN2G_FolderSelectSetVarProc("NewName",1,"","")		//this fixes the button "done" into appropriate state
	endif

	if(cmpstr(ctrlName,"Done")==0)
		SVAR SVARString=root:Packages:FolderSelectPanel:SVARString
		SVAR WHereToPutRes=$SVARString
		NVAR FolderOrFile=root:Packages:FolderSelectPanel:FolderOrFile
		SVAR NewNameStr=root:Packages:FolderSelectPanel:NewName
		SVAR ExecuteMyFunction=root:Packages:FolderSelectPanel:ExecuteMyFunction
		if(FolderOrFile)
			WHereToPutRes=CurrentFolder+possiblyQuoteName(NewNameStr)
		else
			WHereToPutRes=CurrentFolder	
		endif
		LastFolder=CurrentFolder
		KillWIndow/Z IN2G_FolderSelectPanelPanel
		if (strlen(ExecuteMyFunction)>0)
			Execute(ExecuteMyFunction)
		endif
	endif
	if(cmpstr(ctrlName,"CancelBtn")==0)
		SVAR SVARString=root:Packages:FolderSelectPanel:SVARString
		SVAR WHereToPutRes=$SVARString
		NVAR FolderOrFile=root:Packages:FolderSelectPanel:FolderOrFile
		SVAR NewNameStr=root:Packages:FolderSelectPanel:NewName
		LastFolder=CurrentFolder
		WHereToPutRes=""	
		KillWIndow/Z IN2G_FolderSelectPanelPanel
	endif


	setDataFolder OldDf
End
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IN2G_FolderSelectSetVarProc(ctrlName,varNum,varStr,varName) : SetVariableControl
	String ctrlName
	Variable varNum
	String varStr
	String varName
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	NVAR AllowLiberal=root:Packages:FolderSelectPanel:AllowLiberal

	if(cmpstr("NewName",ctrlName)==0)
		SVAR CurrentFolder=root:Packages:FolderSelectPanel:CurrentFolder
		SVAR NewName=root:Packages:FolderSelectPanel:NewName
		NVAR FolderOrFile=root:Packages:FolderSelectPanel:FolderOrFile
		DFref oldDf= GetDataFolderDFR()

		variable isOK=0
		setDataFolder CurrentFolder
		NewName = cleanupName((NewName)[0,31],AllowLiberal)
//		NewName = (possiblyQuoteName(NewName))
		if (AllowLiberal)		//liberal names allowed, check for wave name (can be liberal)
			if (CheckName(NewName,1)==0)
				isOK=1
			else
				isOK=0
			endif
		else					//liberal names not allowed, check for variable (cannot be liberal)
			if (CheckName(NewName,3)==0)
				isOK=1
			else
				isOK=0
			endif
		endif
		if (!isOK)
				if (FolderOrFile>1)
					Button Done, title="NotUnique",disable=2,fColor=(0,0,0),win=IN2G_FolderSelectPanelPanel
				else
					Button Done, title="Done/NotUnique",disable=0,fColor=(65280,48896,48896),win=IN2G_FolderSelectPanelPanel
				endif
		else
				Button Done, title="Done",fColor=(0,0,0),disable=0,win=IN2G_FolderSelectPanelPanel
		endif  
		setDataFolder oldDf
	endif
End
//*****************************************************************************************************************
//*****************************************************************************************************************

static Function IN2G_FolderSelectPanelW(TitleString,FolderOrFile,AllowNew,AllowDelete,AllowRename)
	string TitleString
	variable FolderOrFile,AllowNew,AllowDelete,AllowRename
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	KillWIndow/Z IN2G_FolderSelectPanelPanel
 	//PauseUpdate    		// building window...
	NewPanel /K=1/W=(100,60,630,340)/N=IN2G_FolderSelectPanelPanel as TitleString
	//DoWindow/C IN2G_FolderSelectPanelPanel
	TitleBox Title title="   "+TitleString+"   ",disable=2,frame=0,pos={1,3}
	TitleBox Title font="Arial Black",fSize=11,fColor=(0,0,0), labelBack=(56576,56576,56576)
	SetVariable CurrentFolder,pos={3,25},size={500,19},disable=2, title="Current Folder: "
	SetVariable CurrentFolder,labelBack=(56576,56576,56576),fSize=12,frame=0,help={"Name of currently selected folder"}
	SetVariable CurrentFolder,limits={0,0,0},value= root:Packages:FolderSelectPanel:CurrentFolder
	if (FolderOrFile)
		SetVariable NewName,pos={3,45},size={500,19},title="Current  Name: ", proc=IN2G_FolderSelectSetVarProc
		SetVariable NewName,help={"Name of new wave/variable/string"}, frame=1,labelBack=(56576,56576,56576)
		SetVariable NewName,value= root:Packages:FolderSelectPanel:NewName,fSize=12
	endif
	ListBox ListOfSubfolders,pos={3,70},size={250,130},proc=IN2G_FolderSelectListBoxProc
	ListBox ListOfSubfolders,listWave=root:Packages:FolderSelectPanel:ListOfSubfolders
	ListBox ListOfSubfolders,mode= 1,editStyle= 1,help={"Double clisk on folder to go to, select folder and click on Delete/Rename/Open folder buttons"}

	CheckBox DisplayWaves title="Show waves?",proc=IN2G_FolderSelectCheckProc, pos={260,70}
	CheckBox DisplayWaves variable=root:Packages:FolderSelectPanel:DisplayWaves
	CheckBox DisplayWaves help={"Check here to display waves in the currently selected folder below"}	
	CheckBox DisplayStrings title="Strings?",proc=IN2G_FolderSelectCheckProc, pos={365,70}
	CheckBox DisplayStrings variable=root:Packages:FolderSelectPanel:DisplayStrings
	CheckBox DisplayStrings help={"Check here to display string in the currently selected folder below"}	
	CheckBox DisplayVariables title="Variables?",proc=IN2G_FolderSelectCheckProc, pos={440,70}
	CheckBox DisplayVariables variable=root:Packages:FolderSelectPanel:DisplayVariables
	CheckBox DisplayVariables help={"Check here to display variables in the currently selected folder below"}	
	
	ListBox ListOfFolderContent,pos={255,90},size={265,110},proc=IN2G_FolderSelectListBoxProc
	ListBox ListOfFolderContent,listWave=root:Packages:FolderSelectPanel:ListWithFolderContent
	ListBox ListOfFolderContent,mode= 1, frame=1, editStyle= 1,help={"Content of folder selected above, to move around use buttons, double click may not work... "}

	if(AllowNew)
		Button CreateNewFolder,pos={10,225},size={100,20},proc=IN2G_FolderSelectButtonProc,title="New fldr"
		Button CreateNewFolder,help={"Click to create new folder in the current folder displayed in the blue field"},fSize=10
	endif
	if(AllowDelete)
		Button DeleteFolder,pos={10,250},size={100,20},proc=IN2G_FolderSelectButtonProc,title="Delete fldr"
		Button DeleteFolder,help={"Click to delete existing folder selected in the box above"},fSize=10
	endif
	Button OpenFolder,pos={120,225},size={100,20},proc=IN2G_FolderSelectButtonProc,title="Open fldr"
	Button OpenFolder,help={"Click to open folder selected in the box above"}, font="Times New Roman",fSize=10
	if(AllowRename)
		Button RenameFolder,pos={120,250},size={100,20},proc=IN2G_FolderSelectButtonProc,title="Rename fldr"
		Button RenameFolder,help={"Click to rename existing folder selected in the box above"},fSize=10
	endif
	SetVariable DisplayValue,pos={20,205},size={400,19},title="Value : ", proc=IN2G_FolderSelectSetVarProc
	SetVariable DisplayValue,fSize=10,frame=0,help={"Value of selected variable or string"}, limits={-inf,inf,0}, noedit=1,disable=1
	//SetVariable DisplayValue,value= "  "
	Button EditStrOrVar,pos={420,205},size={100,20},proc=IN2G_FolderSelectButtonProc,title="Edit",disable=1
	Button EditStrOrVar,help={"Click to edit value of selected string, variable, or wave"},fSize=10
	Button CancelBtn,pos={240,250},size={100,20},proc=IN2G_FolderSelectButtonProc,title="Cancel",fSize=10
	Button CancelBtn,help={"Click to here to Cancel. "}
	Button Done,pos={360,250},size={150,20},proc=IN2G_FolderSelectButtonProc,title="Done/Continue",fSize=10
	Button Done,help={"Click to here to continue. If the W/S/V name selected exists and it is allowed this button is RED, if it is not allowed button is greyed. "}
	DoUpdate
	IN2G_FolderSelectSetVarProc("NewName",1,"","")
EndMacro
//*****************************************************************************************************************
//*****************************************************************************************************************
//=======================================================================================
// SECTION: String / Quote Utilities, Math Utilities, Error Propagation
//   IR1G_UpdateSetVarStep updates a SetVariable control step size. Also: removing
//   extra quotes from liberal names, replacing string delimiters, integrating XY data,
//   creating Igor global variables/strings by name, and error propagation math
//   (division, multiplication, addition/subtraction).
//=======================================================================================
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************

Function IR1G_UpdateSetVarStep(MyControlName,NewStepFraction)
	string MyControlName
	variable NewStepFraction
	//updates setVar step. Needs setVarName, and fraction of current value to be new step
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	ControlInfo $MyControlName
	variable StepFraction=NewStepFraction
	variable keys= GetKeyState(0)
	if(keys>0)	//any modifier key pressed, make smaller steps
		StepFraction=NewStepFraction*0.1
	endif
	variable NewStep=V_Value * StepFraction
	variable startS =strsearch(S_recreation,"{",strsearch(S_recreation,"limits",0))
	variable endS =strsearch(S_recreation,"}",strsearch(S_recreation,"limits",0))
	variable oldMin=str2num((stringFromList(0,S_recreation[startS+1,endS-1],",")))
	variable oldMax=str2num((stringFromList(1,S_recreation[startS+1,endS-1],",")))
	SetVariable $(MyControlName),limits={oldMin,oldMax,(NewStep)}
end
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************



Function/T IN2G_RemoveExtraQuote(str,starting,Ending)
	String str
	variable starting,Ending
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (starting)
		if(cmpstr(str[0],"'")==0)
			str = str[1,inf]
		endif
	endif
	if (ending)
		if(cmpstr(str[strlen(str)-1],"'")==0)
			str = str[0,strlen(str)-2]
		endif
	endif
	return str
End

//*****************************************************************************************************************
//*****************************************************************************************************************



Function/T IN2G_ChangePartsOfString(str,oldpart,newpart)
	String str
	String oldpart
	String newpart

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable id=strlen(oldpart)
	Variable i
	do
		i = strsearch(str,oldpart,0 )
		if (i>=0)
			str[i,i+id-1] = newpart
		endif
	while(i>=0)
	//replaceString would be better????
	return str
End


//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************
//*****************************************************************************************************************


//Function CursorMovedHook(info)
//		string info
//	//	print info     GRAPH:IR1_OneSampleEvaluationGraph;CURSOR:A;
//	//                     TNAME:TotalNumberDist;MODIFIERS:0;ISFREE:0;POINT:88;  
//
//	if (cmpstr(StringByKey("Graph", info), "IR1_OneSampleEvaluationGraph")==0)
//		NVAR GR1_AutoUpdate=root:Packages:SAS_Modeling:GR1_AutoUpdate
//		if (GR1_AutoUpdate)
//			Execute("IR1G_CalculateStatistics()")
//		endif
//	endif
//
//	if (cmpstr(StringByKey("Graph", info), "CheckGraph1")==0)
//		string/g root:Packages:DesmearWorkFolder:CsrMoveInfo
//		SVAR CsrMoveInfo=root:Packages:DesmearWorkFolder:CsrMoveInfo
//		CsrMoveInfo=info
//		Execute("IN2D_CursorMoved()")
//	endif
//	if (cmpstr(StringByKey("Graph", info), "CheckTheBackgroundExtns")==0)
//		string/g root:Packages:Irena_desmearing:CsrMoveInfo
//		SVAR CsrMoveInfo=root:Packages:Irena_desmearing:CsrMoveInfo
//		CsrMoveInfo=info
//		Execute("IR1B_CursorMoved()")
//	endif
//	
//	if (cmpstr(StringByKey("Graph", info), "BckgSubtCheckGraph1")==0)
//		string/g root:Packages:SubtrBckgWorkFldr:CsrMoveInfo
//		SVAR CsrMoveInfo=root:Packages:SubtrBckgWorkFldr:CsrMoveInfo
//		CsrMoveInfo=info
//		Execute("IN2Q_CursorMoved()")
//	endif
//	if (cmpstr(StringByKey("Graph", info), "HES_PorodGraphWindow")==0)
//	//	string/g root:CsrMoveInfo
//	//	SVAR CsrMoveInfo=root:CsrMoveInfo
//	//	CsrMoveInfo=info
//		Execute("HES_FitPorodLine()")
//	endif
//	
//end



//**********************************************************************************************
//**********************************************************************************************

Function IN2G_IntegrateXY(xWave, yWave)
	Wave xWave, yWave						// input/output X, Y waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable yp,ypm1,sum=0
	Variable pt=1,n=numpnts(yWave)
	ypm1=yWave[0]
	yWave[0]= 0
	do
		yp= yWave[pt]
		sum +=  0.5*(yp + ypm1) * (xWave[pt] - xWave[pt-1])
		yWave[pt]= sum
		ypm1= yp
		pt+=1
	while( pt<n )
End

//**********************************************************************************************
//**********************************************************************************************
Function IN2G_CreateItem(TheSwitch,NewName)
	string TheSwitch, NewName
//this function creates strings or variables with the name passed
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if(strlen(NewName)<1)
		return 0
	endif
	if (cmpstr(TheSwitch,"string")==0)
		SVAR/Z test=$NewName
		if (!SVAR_Exists(test))
			string/g $NewName
			SVAR testS=$NewName
			testS=""
		endif
	endif
	if (cmpstr(TheSwitch,"variable")==0)
		NVAR/Z testNum=$NewName
		if (!NVAR_Exists(testNum))
			variable/g $NewName
			NVAR testV=$NewName
			testV=0
		endif
	endif
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_ErrorsForDivision(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function divides A1 by A2 with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Error=(sqrt((A1^2*S2^4)+(S1^2*A2^4)+((A1^2+S1^2)*A2^2*S2^2))) / (A2*(A2^2-S2^2))
	
	return Error
end	

Function IN2G_ErrorsForMultiplication(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function multiplies two numbers with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Error=sqrt((A1*S2)^2+(A2*S1)^2+(S1*S2)^2)
	
	return Error
end	

Function IN2G_ErrorsForSubAndAdd(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function subtracts A2 from A1 with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Error=sqrt(S1^2+S2^2)
	
	return Error
end	


Function/T IN2G_DivideWithErrors(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function divides A1 by A2 with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Result=A1/A2
	variable Error=(sqrt((A1^2*S2^4)+(S1^2*A2^4)+((A1^2+S1^2)*A2^2*S2^2))) / (A2*(A2^2-S2^2))
	
	return num2str(Result)+";"+num2str(Error)
end	


Function/T IN2G_MulitplyWithErrors(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function multiplies two numbers with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Result=A1*A2
	variable Error=sqrt((A1*S2)^2+(A2*S1)^2+(S1*S2)^2)
	
	return num2str(Result)+";"+num2str(Error)
end	


Function/T IN2G_SubtractWithErrors(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function subtracts A2 from A1 with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Result=A1-A2
	variable Error=sqrt(S1^2+S2^2)
	
	return num2str(Result)+";"+num2str(Error)
end	

Function/T IN2G_SumWithErrors(A1,S1,A2,S2)
	variable A1, S1, A2, S2	//this function sums two numbers with errors
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable Result=A1+A2
	variable Error=sqrt(S1^2+S2^2)
	
	return num2str(Result)+";"+num2str(Error)
end	



//=======================================================================================
// SECTION: Graph Size Axis / Guinier Axis Annotation
//   Functions for appending d-spacing size axes and Guinier axes to log-log SAXS
//   graphs, linking them to the primary Q axis with appropriate scaling and labels.
//=======================================================================================
//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendSizeTopWave(GraphName,BotWave, LeftWave,AxisPos,LabelX,LabelY)
	Wave BotWave, LeftWave
	String GraphName
	Variable AxisPos,LabelX,LabelY
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string CurrentListOfrWaves=TraceNameList(GraphName,";",1)
	//here we store what traces are in the graph before	
	duplicate/O BotWave, root:Packages:Indra3:MyTopWave
	
	Wave NewTopWave=root:Packages:Indra3:MyTopWave
	
	NewTopWave=2*pi/NewTopWave
	
	ModifyGraph/W=$GraphName mirror(bottom)=0
	AppendtoGraph/T=SizeAxis/W=$GraphName LeftWave vs NewTopWave
	SetAxis/W=$GraphName /A/R SizeAxis
	ModifyGraph/W=$GraphName log(SizeAxis)=1
	
	string NewListOfWaves=TraceNameList(GraphName,";",1)
	//New list of waves in the graph
	string NewWaveName=StringFromList(ItemsInList(NewListOfWaves)-1, NewListOfWaves)
	
	ModifyGraph/W=$GraphName mode($NewWaveName)=2
	Label/W=$GraphName SizeAxis "\Z09 2*pi/Q [A]"
	ModifyGraph/W=$GraphName tick(SizeAxis)=2
	ModifyGraph/W=$GraphName lblPos(SizeAxis)=LabelY,freePos(SizeAxis)=AxisPos, lblLatPos(SizeAxis)=LabelX
end
//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendGuinierTopWave(GraphName,BotWave, LeftWave,AxisPos,LabelX,LabelY)
	Wave BotWave, LeftWave
	String GraphName
	Variable AxisPos,LabelX,LabelY
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string CurrentListOfrWaves=TraceNameList(GraphName,";",1)
	//here we store what traces are in the graph before	
	duplicate/O BotWave, root:Packages:Indra3:MyTopWave
	
	Wave NewTopWave=root:Packages:Indra3:MyTopWave
	
	NewTopWave=(2*pi)^2/NewTopWave
	
	ModifyGraph/W=$GraphName mirror(bottom)=0
	AppendtoGraph/T=SizeAxis/W=$GraphName LeftWave vs NewTopWave
	SetAxis/W=$GraphName /A/R SizeAxis
	ModifyGraph/W=$GraphName log(SizeAxis)=1
	
	string NewListOfWaves=TraceNameList(GraphName,";",1)
	//New list of waves in the graph
	string NewWaveName=StringFromList(ItemsInList(NewListOfWaves)-1, NewListOfWaves)
	
	ModifyGraph/W=$GraphName mode($NewWaveName)=2
	Label/W=$GraphName SizeAxis "\Z09 (2*pi/Q)^2 [A^2]"
	ModifyGraph/W=$GraphName tick(SizeAxis)=2
	ModifyGraph/W=$GraphName lblPos(SizeAxis)=LabelY,freePos(SizeAxis)=AxisPos, lblLatPos(SizeAxis)=LabelX
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_KillPanel(ctrlName) : ButtonControl
	String ctrlName

	//this procedure kills panel which it is called from, so I can continue in
	//paused for user procedure
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string PanelName=WinName(0,64)
	DoWindow /K $PanelName
End

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AutoscaleAxisFromZero(WindowName,which,where)		//this function autoscales axis from 0
	string WindowName, which, where
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (cmpstr(where,"up")==0)
		SetAxis/W=$(WindowName) /A/E=0 $which
		DoUpdate
		GetAxis/W=$(WindowName)/Q $(which)
		SetAxis/W=$(WindowName) $(which) 0, V_max
	else
		SetAxis/W=$(WindowName) /A/E=0 $(which)
		DoUpdate
		GetAxis/W=$(WindowName) /Q $(which)
		SetAxis/W=$(WindowName) $(which) V_min, 0	
	endif
end


Function/S IN2G_CheckFldrNmSemicolon(FldrName,Include)	//this function returns string - probably path
	string FldrName		//with ending semicolon included or not, depending on Include being 1 (include) 
	variable Include		//and 0 (do not include)
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (Include==0)	//do not include :
		if (cmpstr(":", FldrName[StrLen(FldrName)-1])==0)
			return FldrName[0, StrLen(FldrName)-2]		// : is there, remove
		else
			return FldrName							// : is not  there, do not change
		endif
	else				//include :
		if (cmpstr(":", FldrName[StrLen(FldrName)-1])==0)
			return FldrName							// : is there, return
		else
			return FldrName+":"					//is not there , add
		endif	
	endif
end 


Function IN2G_CleanupFolderOfGenWaves(fldrname)		//cleans waves from waves created by generic plot
	string fldrname
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string dfold=GetDataFolder(1)
	setDataFolder fldrname
	string ListOfWaves=WaveList("Generic*",";","")+WaveList("MyFitWave*",";",""), temp
	variable i=0, imax=ItemsInList(ListOfWaves)
	For(i=0;i<imax;i+=1)
		temp=StringFromList(i,ListOfWaves)
		KillWaves/Z $temp
	endfor
	setDataFolder dfold
end


//**********************************************************************************************
//**********************************************************************************************
	
Function IN2G_AppendAnyText(TextToBeInserted)	//this function checks for existance of notebook
	string TextToBeInserted						//and appends text to the end of the notebook
	    
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	TextToBeInserted=TextToBeInserted+"\r"
    SVAR/Z nbl=root:Packages:Indra3:NotebookName
	if(SVAR_exists(nbl))
		if (strsearch(WinList("*",";","WIN:16"),nbl,0)!=-1)				//Logs data in Logbook
			Notebook $nbl selection={endOfFile, endOfFile}
			Notebook $nbl text=TextToBeInserted
		endif
	endif
end

//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_WindowTitle(WindowName)		//this function returns the title of the Window 
             String WindowName						//wwith WindowName
      
	    
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
             String RecMacro
             Variable AsPosition, TitleEnd
             String TitleString
      
             if (strlen(WindowName) == 0)
                     WindowName=WinName(0,1)         // Name of top graph window
             endif
      
             if (wintype(WindowName) == 0)
                     return ""                       // No window by that name
             endif
      
             RecMacro = WinRecreation(WindowName, 0)
             AsPosition = strsearch(RecMacro, " as \"", 0)
             if (AsPosition < 0)
                     TitleString = WindowName        // No title, return name
             else
                     AsPosition += 5                 // Found " as ", get following
                                                     //  quote mark
                     TitleEnd = strsearch(RecMacro, "\"", AsPosition)
                     TitleString = RecMacro[AsPosition, TitleEnd-1]
             endif
      
             return TitleString
     end

//**********************************************************************************************
//**********************************************************************************************

Function/T IN2G_ConvertDataDirToList(Str)		//converts   FOLDERS:spec1,spec2,spec3,spec4; type fo strring into list
	string str
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	str=RemoveListItem(0, Str , ":")					//remove the "FOLDERS"
	variable i=0, imax=itemsInList(str,",")			//working parameters
	string strList="", tmpstr						//working parameters
	str=str[0,strlen(str)-3]						//remove  /r; at the end
	if(stringmatch(str,"*,spec*"))					//here we have list of spec scans
		for(i=0;i<imax;i+=1)
			tmpstr=StringFromList(i, str, ",")							
			strList+=tmpstr[4,inf] +";"		
		endfor
		strList=SortList(strList,";",2)
		str=""
		for(i=0;i<imax;i+=1)							
			str+="spec"+StringFromList(i, strList, ";")+";"		
		endfor						
		strList=str				
 	else
		strList = ReplaceString(",", str, ";" )+";"
		if(strlen(strList)==1)
			strList=""
		endif
 	endif
 					
	return strList
end
//**********************************************************************************************
//**********************************************************************************************

Function/T IN2G_ConvertDataDirToListNew(Str)		//converts   FOLDERS:spec1,spec2,spec3,spec4; type fo strring into list
	string str
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	str=RemoveListItem(0, Str , ":")					//remove the "FOLDERS"
	variable i=0, imax=itemsInList(str,",")			//working parameters
	string strList="", tmpstr						//working parameters
	str=str[0,strlen(str)-3]						//remove  /r; at the end
	strList = ReplaceString(",", str, ";" )+";"
	if(strlen(strList)==1)
		strList=""
	endif				
	return strList
end


//**********************************************************************************************
//**********************************************************************************************

//Function/T IN2G_CreateListOfItemsInFolder(df,item)			//Generates list of items in given folder
//	String df
//	variable item										//1-directories, 2-waves, 4 - variables, 8- strings
//	
//	String dfSave
//	dfSave=GetDataFolder(1)
//	string MyList=""
//	
//	if (DataFolderExists(df))
//		SetDataFolder $df
//		MyList= IN2G_ConvertDataDirToList(DataFolderDir(item))	//here we convert the WAVES:wave1;wave2;wave3 into list
//		SetDataFolder $dfSave
//	else
//		MyList=""
//	endif
//	return MyList
//end
//**********************************************************************************************
//**********************************************************************************************

Function/T IN2G_CreateListOfItemsInFolder(df,item)			//Generates list of items in given folder
	String df
	variable item										//1-directories, 2-waves, 4 - variables, 8- strings
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string MyList=""
	DFREF TestDFR=$(df)
	if (DataFolderRefStatus(TestDFR))
		//MyList= IN2G_ConvertDataDirToList(DataFolderDir(item, TestDFR))				//here we convert the WAVES:wave1;wave2;wave3 into list
		MyList= IN2G_ConvertDataDirToListNew(DataFolderDir(item, TestDFR))				// this one does not handle now specNumber lists... 	
		return MyList
	else
		return ""
	endif
end

////**********************************************************************************************
////**********************************************************************************************
//Function/T IN2G_CreateListOfItemsInFldrDFR(dfDFR,item)			//Generates list of items in given folder
//	DFREF dfDFR
//	variable item										//1-directories, 2-waves, 4 - variables, 8- strings
//	
//	//String dfSave
//	//dfSave=GetDataFolder(1)
//	string MyList=""
//	//DFREF TestDFR=$(df)
//	if (DataFolderRefStatus(TestDFR))
//	//	SetDataFolder $df
//		//DataFolderDir(mode [, dfr ] )
//		MyList= IN2G_ConvertDataDirToList(DataFolderDir(item, TestDFR))	//here we convert the WAVES:wave1;wave2;wave3 into list
//		return MyList
//	//	SetDataFolder $dfSave
//	else
//		return ""
//	//	MyList=""
//	endif
//end

//**********************************************************************************************
//**********************************************************************************************

Function/T IN2G_GetMeListOfEPICSKeys()		//returns list of useful keywords for UPD table panel
		
	String dfSave, result="", tempstring="", KeyWordResult=""
	dfSave=GetDataFolder(1)
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR SpecFile=root:Packages:Indra3:PanelSpecScanSelected
	SetDataFolder $SpecFile
	SVAR EPICS_PVs=EPICS_PVs
	result="DCM_energy:"+StringByKey("DCM_energy",EPICS_PVs)+";"
	result+= EPICS_PVs[strsearch(EPICS_PVs,"UPD",0), inf]
	result+= "I0AmpDark;I0AmpGain;"			//added to pass throug some of the IO new stuff...

	SetDataFolder $dfSave
	variable i=0, imax=ItemsInList(result,";" )
	for(i=0;i<imax;i+=1)	
		tempstring=StringFromList(i, result, ";")	
		KeyWordResult+=StringFromList(0, tempstring,":")+";"						
	endfor											
	return KeyWordResult
end

//**********************************************************************************************
//**********************************************************************************************

Function/T IN2G_GetMeMostLikelyEPICSKey(str)		//this returns the most likely EPICS key - closest to str
	string str
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	str="*"+str+"*"
	String result="", tempstring=""
	Variable pos=0, i=0
	tempstring=IN2G_GetMeListOfEPICSKeys()	
	For (i=0;i<ItemsInList(tempstring);i+=1)
		if (stringmatch(StringFromList(i,tempstring), str ))
			result+=StringFromList(i,tempstring)+";"
		endif
	endfor
	return result
end

//**********************************************************************************************
//**********************************************************************************************

//Function/T IN2G_ReplaceColons(str)	//replaces colons in the string with _
//	string str
//	
//	variable i=0, imax=ItemsInList(str,":")
//	string str2=""
//	
//	For(i=0;i<imax;i+=1)
//		str2+=StringFromList(i, str,":")+"_"
//	endfor
//	return str2
//end

//=======================================================================================
// SECTION: Wave Note Utilities
//   Functions for appending, replacing, and reading key:value pairs in Igor wave notes.
//   Covers operations on single waves, lists of waves, and all waves in a folder.
//=======================================================================================
//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendListToAllWavesNotes(notetext)	//this function appends or replaces note (key/note) 
	string notetext							//to all waves in the folder
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string ListOfWaves=WaveList("*",";",""), temp
	variable i=0, imax=ItemsInList(ListOfWaves)
	For(i=0;i<imax;i+=1)
		temp=stringFromList(i,listOfWaves)
		IN2G_AppendListToWaveNote(temp,Notetext)
	endfor
end

Function IN2G_AppendListToWaveNote(WaveNm,NewValue)		//this will replace or append new Keyword-list note to wave
	string WaveNm, NewValue
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Wave Wv=$WaveNm
	string Wnote=note(Wv)
	Wnote=NewValue				
	Note /K Wv
	Note Wv, Wnote
end


Function IN2G_AddListToWaveNote(WaveNm,NewValue)		//this will replace or append new Keyword-list note to wave
	string WaveNm, NewValue
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Wave Wv=$WaveNm
	string Wnote=note(Wv)
	Wnote+=NewValue				//fix 2008/08 changed to add new note, not kill it... 
	Note /K Wv
	Note Wv, Wnote
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendNoteToListOfWaves(ListOfWaveNames, Key,notetext)	//this function appends or replaces note (key/note) 
	string ListOfWaveNames, Key, notetext							//to ListOfWaveNames waves in the folder
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string ListOfWaves=ListOfWaveNames, temp
	variable i=0, imax=ItemsInList(ListOfWaves)
	For(i=0;i<imax;i+=1)
		temp=stringFromList(i,listOfWaves)
		IN2G_AppendorReplaceWaveNote(temp,Key,Notetext)
	endfor
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendNoteToAllWaves(Key,notetext)	//this function appends or replaces note (key/note) 
	string Key, notetext							//to all waves in the folder
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string ListOfWaves=WaveList("*",";",""), temp
	variable i=0, imax=ItemsInList(ListOfWaves)
	For(i=0;i<imax;i+=1)
		temp=stringFromList(i,listOfWaves)
		IN2G_AppendorReplaceWaveNote(temp,Key,Notetext)
	endfor
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendorReplaceWaveNote(WaveNm,KeyWrd,NewValue)		//this will replace or append new Keyword-list note to wave
	string WaveNm, KeyWrd, NewValue
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Wave/Z Wv=$WaveNm
	if(WaveExists(Wv))
		string Wnote=note(Wv)
		Wnote=ReplaceStringByKey(KeyWrd, Wnote, NewValue,"=")
		Note /K Wv
		Note Wv, Wnote
	endif
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AppendStringToWaveNote(WaveNm,Str)		//this will append new string with Keyword-list note to wave
	string WaveNm, Str
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Wave Wv=$WaveNm
	string Wnote=note(Wv)
	string tempCombo
	string tempKey
	string tempVal
	variable i=0, imax=ItemsInList(Str,";")
	For (i=0;i<imax;i+=1)
		tempCombo=StringFromList(i,Str,";")
		tempKey=StringFromList(0,tempCombo,"=")
		tempVal=StringFromList(1,tempCombo,"=")
		Wnote=ReplaceStringByKey(TempKey, Wnote, tempVal,"=")
	endfor
	Note /K Wv
	Note Wv, Wnote
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AutoAlignGraphAndPanel()
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string GraphName=Winname(0,1)
	string PanelName=WinName(0,64)
	AutopositionWindow/M=0 /R=$GraphName $PanelName
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_AutoAlignPanelAndGraph()
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string GraphName=Winname(0,1)
	string PanelName=WinName(0,64)
	AutopositionWindow/M=0 /R=$PanelName $GraphName 
end


//**********************************************************************************************
//**********************************************************************************************

Function IN2G_CleanupFolderOfWaves()		//cleans waves from fit_ and W_ waves

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string ListOfWaves=WaveList("W_*",";","")+WaveList("fit_*",";",""), temp
	variable i=0, imax=ItemsInList(ListOfWaves)
	For(i=0;i<imax;i+=1)
		temp=StringFromList(i,ListOfWaves)
		KillWaves/Z $temp
	endfor
end


//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_FixTheFileName()		//this will not work so simple, we need to remove symbols not allowed in operating systems
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string filename=GetDataFolder(1)
	SVAR SourceSPECDataFile=SpecSourceFileName
	SVAR specDefaultFile=root:specDefaultFile
	filename=RemoveFromList("root",filename,":")
	variable bla=ItemsInList(filename,":"), i=0
	string fixedfilename=StringFromList (0, SourceSPECDataFile, ".")
	Do 
		fixedfilename=fixedfilename +"_"+StringFromList(i, filename, ":")
		i=i+1
	while (i<bla)
	return fixedfilename
end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_KillAllGraphsAndTables(ctrlname) :Buttoncontrol
//      this function kills (without saving) all existing
//      graphs, tables, and layouts.  It returns the number
//      of windows that were killed (if you are interested).
//      So you can use it as:
//              print KillGraphsAndTables()
//      or just,
//              KillGraphsAndTables()
	string ctrlname
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        	
	if (strlen(WinList("UPD control",";","WIN:64"))>0)		//Kills the controls when not needed anymore
			KillWIndow/Z PDcontrols
	endif

        String wName=WinName(0, 71)              // 1=graphs, 2=tables,4=layouts, 64=panels = 71
        Variable n=0
        if (strlen(wName)<1)
                return n
        endif
        do
                dowindow /K $wName
                n += 1
                wName=WinName(0, 7)
        while (strlen(wName)>0)
        return n
End

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_KillGraphsAndTables(ctrlname) :Buttoncontrol
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
      String wName=WinName(0, 1)              // 1=graphs, 2=tables,4=layouts
                dowindow /K $wName
	if (strlen(WinList("IN2A_UPDControlPanel",";","WIN:64"))>0)	//Kills the controls when not needed anymore
			KillWIndow/Z  IN2A_UPDControlPanel
	endif
End


Function IN2G_KillGraphsTablesEnd(ctrlname) :Buttoncontrol
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
      String wName=WinName(0, 1)              // 1=graphs, 2=tables,4=layouts
                dowindow /K $wName
	if (strlen(WinList("IN2A_UPDControlPanel",";","WIN:64"))>0)	//Kills the controls when not needed anymore
			KillWIndow/Z  IN2A_UPDControlPanel
	endif
       abort
End

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_KillTopGraph(ctrlname) :Buttoncontrol
	string ctrlname
       String wName=WinName(0, 1)              // 1=graphs, 2=tables,4=layouts

		////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
       dowindow /K $wName
End

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_KillWavesFromList(WvList)
	string WvList
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable items=ItemsInList(WvList), i
	For (i=0;i<items;i+=1)
		KillWaves/Z $(StringFromList(i, WvList))
	endfor
end
//=======================================================================================
// SECTION: Graph Styling / Color Waves / Screen Size / Cursor Point Editing
//   Standard graph style macro, color wave generation, screen and graph size utilities,
//   and button controls for setting NaN values at cursor positions or resetting axes.
//=======================================================================================
//**********************************************************************************************
//**********************************************************************************************

Proc IN2G_BasicGraphStyle()
	PauseUpdate    		// modifying window...
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	ModifyGraph/Z margin(top)=100
	ModifyGraph/Z mode=4, gaps=0
	ModifyGraph/Z zColor[0]={PD_range,0,10,Rainbow}
	ModifyGraph/Z mirror=1
	ModifyGraph/Z font="Times New Roman"
	ModifyGraph/Z minor=1
	ModifyGraph/Z fSize=12
	Label/Z left "Intensity"
	Label/Z bottom "Ar encoder"
	Duplicate/O PD_range, root:Packages:Indra3:MyColorWave							//creates new color wave
	IN2G_MakeMyColors(PD_range,root:Packages:Indra3:MyColorWave)						//creates colors in it
 	ModifyGraph mode=4, zColor={root:Packages:Indra3:MyColorWave,0,10,Rainbow}, margin(top)=100, mirror=1, minor=1
	showinfo												//shows info
	ShowTools/A											//show tools
	Button KillThisWindow pos={10,10}, size={100,25}, title="Kill window", proc=IN2G_KillGraphsTablesEnd
	Button ResetWindow pos={10,40}, size={100,25}, title="Reset window", proc=IN2G_ResetGraph
	Button Reverseaxis pos={10,70}, size={100,25}, title="Reverse X axis", proc=IN2G_ReversXAxis
EndMacro

//***********************************************************************************************************************************
//***********************************************************************************************************************************
//***********************************************************************************************************************************
//***********************************************************************************************************************************
//***********************************************************************************************************************************


Function IN2G_MakeMyColors(PDrange,NewColors)		//makes color wave for 
 	Wave PDrange, NewColors
 	
 	variable i=0
 	
 	NewColors = (PDrange[p]==1) ? 0   : NewColors[p]
 	NewColors = (PDrange[p]==2) ? 4.5 : NewColors[p]
 	NewColors = (PDrange[p]==3) ? 7.7 : NewColors[p]
 	NewColors = (PDrange[p]==4) ? 1.3 : NewColors[p]
 	NewColors = (PDrange[p]==5) ? 10  : NewColors[p]
 	
// 	Do
// 		if (PDrange[i]==1)		//range 1 color
// 			NewColors[i]=0
//		endif 	
// 		if (PDrange[i]==2)		//range 2 color
// 			NewColors[i]=4.5
//		endif 	
// 		if (PDrange[i]==3)		//range 3 color
// 			NewColors[i]=7.7
//		endif 	
// 		if (PDrange[i]==4)		//range 4 color
// 			NewColors[i]=1.3
//		endif 	
// 		if (PDrange[i]==5)		//range 5 color
// 			NewColors[i]=10
//		endif 	
// 	
// 	i+=1
// 	while(i<numpnts(PDrange)) 	
 end


//**********************************************************************************************
//**********************************************************************************************

Function IN2G_ScreenWidthHeight(what)			//keeps graphs the same size on all screens
	string what
	string temp

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable height
	variable width
	variable TopHeight = 20 //height of top bar and frame, best guess...
	variable ScreenRes = screenresolution/panelresolution("")
	TopHeight = TopHeight *screenresolution/96

	if(stringmatch(IgorInfo(2),"Windows"))

		GetWindow kwCmdHist wsize
		variable SmallHeight = V_bottom-V_top
		GetWindow kwCmdHist wsizeOuter
		variable LargeHeight = V_bottom-V_top
		TopHeight = LargeHeight - SmallHeight 

		GetWindow kwFrameInner  wsize 
		 height = ((V_bottom - V_top)-TopHeight)* ScreenRes
		 width = (V_right - V_left)*ScreenRes
		if (cmpstr(what,"width")==0)					//gets width of the screen
			return width/100						// /100 needed by graphs which use that value
		endif
		if (cmpstr(what,"height")==0)					//gets height of screen
			return height/100						// /100 needed by graphs which use that value
		endif
	else
		if (cmpstr(what,"width")==0)					//gets width of the screen
			temp= StringByKey("SCREEN1", IgorInfo(0))
			temp=stringFromList(3,  temp,",")
			return str2num(temp)/100						// /100 needed by graphs which use that value
		endif
		if (cmpstr(what,"height")==0)					//gets height of screen
			temp= StringByKey("SCREEN1", IgorInfo(0))
			temp=stringFromList(4,  temp,",")
			return str2num(temp)/100						// /100 needed by graphs which use that value
		endif
	endif
	return NaN
end

//**********************************************************************************************
//**********************************************************************************************
Function IN2G_GetGraphWidthHeight(what)			//keeps graphs the same size on all screens
	string what
	string temp

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable height
	variable width
	variable TempRetVal
	variable TopHeight = 20 //height of top bar and frame, best guess...
	variable ScreenRes = screenresolution/panelresolution("")
	TopHeight = TopHeight *screenresolution/96
	//constant MaxGraphWidthAllowed = 1200
	//constant MaxGraphHeightAllowed = 900
	//FillGraphVerticalRatio
	//FillGraphHorizontalRatio

	if(stringmatch(IgorInfo(2),"Windows"))

		GetWindow kwCmdHist wsize
		variable SmallHeight = V_bottom-V_top
		GetWindow kwCmdHist wsizeOuter
		variable LargeHeight = V_bottom-V_top
		TopHeight = LargeHeight - SmallHeight 

		GetWindow kwFrameInner  wsize
		 height = ((V_bottom - V_top)-TopHeight)* ScreenRes
		 width = (V_right - V_left)*ScreenRes
		if (cmpstr(what,"width")==0)					//gets width of the screen
			TempRetVal = width
			if(TempRetVal>MaxGraphWidthAllowed)
				TempRetVal = MaxGraphWidthAllowed
			endif
			return (TempRetVal*FillGraphHorizontalRatio/ScreenRes)-TypicalPanelHorizontalSize	
		endif
		if (cmpstr(what,"height")==0)					//gets height of screen
			TempRetVal = height
			if(TempRetVal>MaxGraphHeightAllowed)
				TempRetVal = MaxGraphHeightAllowed
			endif
			return TempRetVal* FillGraphVerticalRatio/ScreenRes
		endif
	else
		if (cmpstr(what,"width")==0)					//gets width of the screen
			temp= StringByKey("SCREEN1", IgorInfo(0))
			temp=stringFromList(3,  temp,",")
			//return str2num(temp)/100						// /100 needed by graphs which use that value
			TempRetVal = str2num(temp)
			if(TempRetVal>MaxGraphWidthAllowed)
				TempRetVal = MaxGraphWidthAllowed
			endif
			return (TempRetVal*FillGraphHorizontalRatio)-TypicalPanelHorizontalSize
		endif
		if (cmpstr(what,"height")==0)					//gets height of screen
			temp= StringByKey("SCREEN1", IgorInfo(0))
			temp=stringFromList(4,  temp,",")
			TempRetVal = str2num(temp)
			if(TempRetVal>MaxGraphHeightAllowed)
				TempRetVal = MaxGraphHeightAllowed
			endif
			return TempRetVal*FillGraphVerticalRatio
		endif
	endif
	return NaN
end


//**********************************************************************************************
//**********************************************************************************************
Function IN2G_SetPointWithCsrAToNaN(ctrlname) : Buttoncontrol			// Removes point in wave
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable pointNumberToBeRemoved=xcsr(A)				//this part should be done always
		Wave FixMe=CsrWaveRef(A)
		FixMe[pointNumberToBeRemoved]=NaN
																//if we need to fix more waves, it can be done here
		cursor/P A, $CsrWave(A), pointNumberToBeRemoved+1		//set the cursor to the right so we do not scare user
End

Function IN2G_SetPointsBetweenCsrsToNaN(ctrlname) : Buttoncontrol			// Removes point in wave
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable pointNumberStart=xcsr(A)				//this part should be done always
	variable pointNumberEnd=xcsr(B)	
		Wave FixMe=CsrWaveRef(A)
		if (pointNumberStart<pointNumberEnd)
			FixMe[pointNumberStart, pointNumberEnd]=NaN
		else
			FixMe[pointNumberEnd,pointNumberStart]=NaN
		endif													//if we need to fix more waves, it can be done here
		cursor/P B, $CsrWave(B), pointNumberEnd+1
		cursor/P A, $CsrWave(A), pointNumberStart-1		//set the cursor to the right so we do not scare user
End

Function IN2G_SetPointsSmallerCsrAToNaN(ctrlname) : Buttoncontrol			// Removes point in wave
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable pointNumberToBeRemoved=xcsr(A)				//this part should be done always
		Wave FixMe=CsrWaveRef(A)
		FixMe[0, pointNumberToBeRemoved]=NaN
																//if we need to fix more waves, it can be done here
		cursor/P A, $CsrWave(A), pointNumberToBeRemoved+1		//set the cursor to the right so we do not scare user
End

Function IN2G_SetPointsLargerCsrBToNaN(ctrlname) : Buttoncontrol			// Removes point in wave
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable pointNumberToBeRemoved=xcsr(B)				//this part should be done always
		Wave FixMe=CsrWaveRef(B)
		FixMe[pointNumberToBeRemoved, numpnts(FixMe)-1]=NaN
																//if we need to fix more waves, it can be done here
		cursor/P B, $CsrWave(B), pointNumberToBeRemoved-1		//set the cursor to the right so we do not scare user
End


Function IN2G_RemovePointWithCursorA(ctrlname) : Buttoncontrol			// Removes point in wave
	string ctrlname
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (strlen(CsrWave(A))==0)
		IN2G_Abort("cursor A is not in the graph...nothing to do...")
	endif
	variable pointNumberToBeRemoved=xcsr(A)
	if (strlen(CsrWave(B))!=0)
//		if (cmpstr("RemovePointDSM",ctrlname)!=0)
			IN2G_Alert(0, "Remove cursor B [square] before proceeding")
			//Abort
//		endif
	else
				//this part should be done always
		Wave FixMe=CsrWaveRef(A)
		FixMe[pointNumberToBeRemoved]=NaN
				//if we need to fix more waves, it can be done here

		if (cmpstr(ctrlname,"RemovePointR")==0)				//This is from R wave creation, set PD_intensity to NaN test for ctrlname (where we call you from?)
			Wave USAXS_PD 								//here fix other waves
			USAXS_PD[pointNumberToBeRemoved]=NaN
		endif
		cursor/P A, $CsrWave(A), pointNumberToBeRemoved+1		//set the cursor to the right so we do not scare user
	endif
End

//**********************************************************************************************
//**********************************************************************************************

//Function/T IN2G_ReplaceOrChangeList(MyList,KeyWrd,NewValue)		//this will replace or append new Keyword-list combo to MyList
//	string MyList, KeyWrd, NewValue
//	if (stringmatch(MyList, "*;"+KeyWrd+":*" ))
//		MyList=ReplaceStringByKey(KeyWrd, MyList, Newvalue  , ":"  , "=")	//key exists, replace
//	else
//		MyList+=KeyWrd+":"+NewValue+";"								//key does not exist, append
//	endif
//	return MyList
//end

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_ResetGraph(ctrlname) : Buttoncontrol
	string ctrlname
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		SetAxis/A										//rescales graph to automatic scaling
End

//**********************************************************************************************
//**********************************************************************************************

Function IN2G_ReversXAxis(ctrlname) : Buttoncontrol
	string ctrlname
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SetAxis/A/R bottom									//reverse X axis
End

//**********************************************************************************************
//**********************************************************************************************

//Function/T IN2G_AppendOrReplaceList(List,Key,Value,sep)	//replace or append to list
//	string List, Key, Value,sep
//	if (stringmatch(List, "*"+Key+"*" ))		//Lets fix the ASBParameters in Packages/USAXS 
//		List=ReplaceStringByKey(Key, List, Value, sep, ";")		//key exists, replace
//	else
//		List+=Key+sep+Value+";"										//key does not exist, append
//	endif
//	return List
//	
//end

//=======================================================================================
// SECTION: Folder Search / Data Discovery
//   Functions for searching folder trees for 2D/3D data waves, for folders containing
//   specific wave types (single type code or type list), and legacy alternate versions
//   of the folder search routines (IN2G_NewFindFolderWithWaveTypes is unused).
//=======================================================================================
//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_Find2DDataInFolderTree(StartPath) 
	string StartPath
	
	string ListOfCandidates=""
	string ListOfFolderCandiates=""
	ListOfFolderCandiates = IN2G_FindFolderWithWaveTypes(StartPath, 10, "*", 1)
	variable i, j
	string TempPath, TempListOfWaves, TmpWaveName
	For(i=0;i<ItemsInList(ListOfFolderCandiates);i+=1)
		TempPath = StringFromList(i, ListOfFolderCandiates)
		SetDataFolder $(TempPath)
		TempListOfWaves = StringByKey("WAVES", DataFolderDir(2), ":",";")
		FOr(j=0;j<ItemsInList(TempListOfWaves,",");j+=1)
			TmpWaveName = TempPath+StringFromList(j,TempListOfWaves,",")
			Wave w= $(TmpWaveName)
			if(waveType(w,1)==1)
				//numeric wave
				if(WaveDims(w)>1)
					ListOfCandidates+=TmpWaveName+";"
				endif
			endif
			
		endfor
	endfor 	
	return ListOfCandidates
end
//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_FindFolderWithWvTpsList(startDF, levels, WaveTypes, LongShortType)
        String startDF, WaveTypes                  // startDF requires trailing colon.
        Variable levels, LongShortType		//set 1 for long type and 0 for short type return
        			//returns the list of folders with specCommand with "uascan" in it - may not work yet for sbuascan 
        String dfSave
        String list = "", templist, tempWvName, tempWaveType
        variable i, skipRest, j
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	        
        dfSave = GetDataFolder(1)
  	
  	if (!DataFolderExists(startDF))
  		return ""
  	endif
  	
        SetDataFolder startDF
        
       // templist = DataFolderDir(0)
        templist = DataFolderDir(1)
        skipRest=0
        string AllWaves = ";"+WaveList("*",";","")
//	For(i=0;i<ItemsInList(WaveList("*",";",""));i+=1)
//		tempWvName = StringFromList(i, WaveList("*",";","") ,";")
//	 //   	 if (Stringmatch(WaveList("*",";",""),WaveTypes))
		For(j=0;j<ItemsInList(WaveTypes);j+=1)

			if(skipRest || strlen(AllWaves)<2)
				//nothing needs to be done
			else
				tempWaveType = stringFromList(j,WaveTypes)
			    	 if (Stringmatch(AllWaves,"*;"+tempWaveType+";*") && skipRest==0)
					if (LongShortType)
				            		list += startDF + ";"
							skipRest=1
				      	else
			     		      		list += GetDataFolder(0) + ";"
		      					skipRest=1
			      		endif
		        	endif
		      //  endfor
	        endif
   	     endfor
        levels -= 1
        if (levels <= 0)
                return list
        endif
        
        String subDF
        Variable index = 0
        do
                String temp
                temp = PossiblyQuoteName(GetIndexedObjName(startDF, 4, index))     	// Name of next data folder.
                if (strlen(temp) == 0)
                        break                                                                           			// No more data folders.
                endif
     	              subDF = startDF + temp + ":"
            		 list += IN2G_FindFolderWithWvTpsList(subDF, levels, WaveTypes, LongShortType)       	// Recurse.
                index += 1
        while(1)
        
        SetDataFolder(dfSave)
        return list
End
//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_FindFolderWithWaveTypes(startDF, levels, WaveTypes, LongShortType)
        String startDF, WaveTypes                  // startDF requires trailing colon.
        Variable levels, LongShortType		//set 1 for long type and 0 for short type return
        //12/18/2010, JIL, trying to speed this up and fix this... 
        //Empty folders shoudl be skipped. If mask string is "*", then any non-empty folder should be included... 
        			 
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        String dfSave
        String list = "", templist, tempWvName, TempWvList
        variable i, skipRest
        
        dfSave = GetDataFolder(1)
  	
		  	if (!DataFolderExists(startDF))
		  		return ""
		  	endif
  	
        SetDataFolder startDF
        
        //templist = DataFolderDir(0)
        templist = DataFolderDir(1)
        skipRest=0
		 	//first treat the empty folders... 
		 	string AllWaves=WaveList("*",";","")
	 		if(strlen(AllWaves)>0 && cmpstr(WaveTypes,"*")==0)  //if the folder is NOT empty and matchstr="*", then we need to include this folder... 
	 			if (LongShortType)
		            		list += startDF + ";"
					skipRest=1
		      	else
	     		      	list += GetDataFolder(0) + ";"
	      				skipRest=1
	      		endif	
		 	elseif(strlen(AllWaves)>0)									//folder not empty, but need to test match strings... 
			  TempWvList = 	WaveList(WaveTypes,";","")
			  For(i=0;i<ItemsInList(TempWvList);i+=1)
					tempWvName = StringFromList(i, TempWvList ,";")
					if (Stringmatch(tempWvName,WaveTypes))
						if (LongShortType)
					           	list += startDF + ";"
									break
					      	else
				     		      list += GetDataFolder(0) + ";"
			      				break
				      		endif
			        	endif
			        //	endif
		        endfor
		 else		//folder empty, nothing to do...
		 
	 	 endif
 
        levels -= 1
        if (levels <= 0)
                return list
        endif
        
        String subDF
        Variable index = 0
        do
                String temp
                temp = PossiblyQuoteName(GetIndexedObjName(startDF, 4, index))     	// Name of next data folder.
                if (strlen(temp) == 0)
                        break                                                                           			// No more data folders.
                endif
     	              subDF = startDF + temp + ":"
            		 list += IN2G_FindFolderWithWaveTypes(subDF, levels, WaveTypes, LongShortType)       	// Recurse.
                index += 1
        while(1)
        
        SetDataFolder(dfSave)
        return list
End
//**********************************************************************************************
//**********************************************************************************************

Function/S IN2G_NewFindFolderWithWaveTypes(startDF, levels, WaveTypes, LongShortType)
        String startDF, WaveTypes                  // startDF requires trailing colon.
        Variable levels, LongShortType		//set 1 for long type and 0 for short type return
        			 
        String dfSave
        String list = "", templist, tempWvName
        variable i, skipRest
        
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        dfSave = GetDataFolder(1)
  	if (!DataFolderExists(startDF))
  		return ""
  	endif
  	
        SetDataFolder startDF
        
        //templist = DataFolderDir(0)
        templist = DataFolderDir(1)
 //		new method?
 		if (Stringmatch(WaveList("*",";",""),WaveTypes))
			if (LongShortType)
		      		if(!stringmatch(startDf, "*:Packages*" ))		
		            		list += startDF + ";"
	     		      	endif
		      	else
	     		      		list += GetDataFolder(0) + ";"
	      		endif
        	endif

 
        levels -= 1
        if (levels <= 0)
                return list
        endif
        
        String subDF
        Variable index = 0
        do
                String temp
                temp = PossiblyQuoteName(GetIndexedObjName(startDF, 4, index))     	// Name of next data folder.
                if (strlen(temp) == 0)
                        break                                                                           			// No more data folders.
                endif
     	              subDF = startDF + temp + ":"
            		 list += IN2G_NewFindFolderWithWaveTypes(subDF, levels, WaveTypes, LongShortType)       	// Recurse.
                index += 1
        while(1)
        
        SetDataFolder(dfSave)
        return list
End

//=======================================================================================
// SECTION: NaN Removal / Data Cleaning / Log Interpolation
//   Functions for removing NaN-containing points from sets of 1 to 10 synchronized
//   waves, log-interpolating intensity to new Q points, and replacing negative
//   intensity values with NaN. Also includes axis units string lookup (single-use).
//=======================================================================================
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom3Waves(Wv1,wv2,wv3)							//removes NaNs from 3 waves
	Wave Wv1, Wv2, Wv3					//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom2Waves(Wv1,wv2)							//removes NaNs from 3 waves
	Wave Wv1, Wv2					//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2)
			Deletepoints i, 1, Wv1, Wv2
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom1Wave(Wv1)							//removes NaNs from 3 waves
	Wave Wv1				//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2)
			Deletepoints i, 1, Wv1
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom5Waves(Wv1,wv2,wv3,wv4,wv5)		//removes NaNs from 5 waves
	Wave Wv1, Wv2, Wv3, wv4,wv5					//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2 || numtype(Wv4[i])==2 || numtype(Wv5[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3,wv4,wv5
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom6Waves(Wv1,wv2,wv3,wv4,wv5,wv6)		//removes NaNs from 6 waves
	Wave Wv1, Wv2, Wv3, wv4,wv5, wv6					//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2 || numtype(Wv4[i])==2 || numtype(Wv5[i])==2 || numtype(Wv6[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3,wv4,wv5, wv6
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom7Waves(Wv1,wv2,wv3,wv4,wv5,wv6, wv7)		//removes NaNs from 6 waves
	Wave Wv1, Wv2, Wv3, wv4,wv5, wv6	, wv7				//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2 || numtype(Wv4[i])==2 || numtype(Wv5[i])==2 || numtype(Wv6[i])==2 || numtype(Wv7[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3,wv4,wv5, wv6, wv7
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom10Waves(Wv1,wv2,wv3,wv4,wv5,wv6, wv7, wv8, wv9, wv10)		//removes NaNs from 6 waves
	Wave Wv1, Wv2, Wv3, wv4,wv5, wv6	, wv7, wv8, wv9, wv10				//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2 || numtype(Wv4[i])==2 || numtype(Wv5[i])==2 || numtype(Wv6[i])==2 || numtype(Wv7[i])==2 || numtype(Wv8[i])==2 || numtype(Wv9[i])==2 || numtype(Wv10[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3,wv4,wv5, wv6, wv7, wv8, wv9, wv10	
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemoveNaNsFrom4Waves(Wv1,wv2,wv3,wv4)		//removes NaNs from 4 waves
	Wave Wv1, Wv2, Wv3, wv4				//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2 || numtype(Wv2[i])==2 || numtype(Wv3[i])==2 || numtype(Wv4[i])==2)
			Deletepoints i, 1, Wv1, Wv2, Wv3,wv4
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_RemNaNsFromAWave(Wv1)	//removes NaNs from 1 wave
	Wave Wv1			//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (numtype(Wv1[i])==2)
			Deletepoints i, 1, Wv1
		endif
	endfor
end
//**********************************************************************************************
//**********************************************************************************************
Function IN2G_LogInterpolateIntensity(NewQ,NewIntensity, OldQ,Intensity)		//Interrpolate Intensity on log scale
	Wave NewQ,NewIntensity,OldQ,Intensity			//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Duplicate/Free Intensity,TmpInt
	wavestats/Q TmpInt
	variable Offset
	if(V_min<1e-30)
		Offset=3*abs(V_min)
	else
		Offset = 0
	endif
	TmpInt = TmpInt[p]+Offset
	TmpInt = log(TmpInt)
	NewIntensity = interp(NewQ,OldQ, TmpInt)
	NewIntensity = 10^NewIntensity
	NewIntensity = NewIntensity[p]-Offset
end
	
//**********************************************************************************************
//**********************************************************************************************

Function IN2G_ReplaceNegValsByNaNWaves(Wv1,wv2,wv3)			//replaces Negative values in 3 waves by NaNs 
	Wave Wv1, Wv2, Wv3					//assume same number of points in the waves
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable i=0, imax=numpnts(Wv1)-1
	for (i=imax;i>=0;i-=1)
		if (Wv1[i]<0 || Wv2[i]<0 || Wv3[i]<0)
			//Deletepoints i, 1, Wv1, Wv2, Wv3
			Wv1[i]=NaN
			Wv2[i]=NaN
			Wv3[i]=NaN
		endif
	endfor
end

//=======================================================================================
// SECTION: Legend Generation / Data Export / File Name Utilities / Folder Scan
//   Functions for generating graph legends from wave notes, exporting selected data
//   from a folder to ASCII files, fixing file names from SPEC data, zapping control
//   codes from strings, creating unique folder/file names, trimming export waves,
//   pasting wave notes to text waves, and universal folder scanning with callbacks.
//=======================================================================================
//************************************************************************************************************************
//************************************************************************************************************************
Function/S IN2G_ReturnUnitsForYAxis(Ywave)
	wave Ywave
	//this function creates string with units for Y wave for graphs. Uses units string in wave note, if exists
	string OldNote=note(Ywave)
	string Yunits=""
	if(stringmatch(nameofWave(Ywave),"*Intensity*"))
		Yunits = "cm\\S-1\\M"			//this is default for intensity
	endif
	if(strlen(StringByKey("Units", OldNote,"="))>0)			//we have units string
		strswitch(StringByKey("Units", OldNote,"="))			// string switch
			case "cm2/g":			// execute if case matches expression
				Yunits = "cm\\S2\\M\\Z"+IN2G_LkUpDfltVar("AxisLabelSize")+"/g\\M"
				break		// exit from switch
			case "cm2/cm3":			// execute if case matches expression
				Yunits = "cm\\S2\\M\\Z"+IN2G_LkUpDfltVar("AxisLabelSize")+"/cm\\S3\\M"
				break					// exit from switch
			default:					// optional default expression executed
				Yunits = "Arbitrary"
		endswitch
		
	endif
	return Yunits
end
//************************************************************************************************************************
//************************************************************************************************************************

Function IN2G_GenerateLegendForGraph(fntsize,WNoteName,RemoveRepeated)  //generates legend for graphs and kills the old one, fntsize is font size
	variable fntsize, WNoteName, RemoveRepeated							//WNoteName=1 use name from Wname  key in Wave Note
			//finds name of the old legend and generates new one with the same name, if the legend does not exists
			//it cretaes new one with name legend1
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	variable NumberOfWaves=ItemsInList(TraceNameList("",";",1))
	if (NumberOfWaves==0)
		return 0
	endif
	variable i=0, HashPosition=-1
	string LegendName=""
	if (strsearch(Winrecreation("",0),"Legend/N=",0)<1)
		LegendName="Legend1"
	else
		LegendName=WinRecreation("",0)[strsearch(Winrecreation("",0),"Legend/N=",0)+9, strsearch(WinRecreation("",0),"Legend/N=",0)+25]
		LegendName=StringFromList(0,LegendName, "/")
	endif
	string fntsizeStr
	if (fntsize<10)
		fntsizeStr="0"+num2str(fntsize)
	else
		fntsizeStr=num2str(fntsize)
	endif
	variable repeated=0
	string NewLegend=""
#if(Exists("IN2G_LkUpDfltStr")==6)
	NewLegend ="\\F"+IN2G_LkUpDfltStr("FontType")
#endif	
	NewLegend +="\\Z"+fntsizeStr
	
	Do
		HashPosition=strsearch(stringFromList(i,TraceNameList("",";",1)),"#   ",0)
//		if (RemoveRepeated)
//			if (HashPosition>0)
//				repeated=1
//			endif
//		endif	
//		if (!repeated)
			NewLegend+="\\s("+stringFromList(i,TraceNameList("",";",1))+")\t"
			if (WNoteName)
				NewLegend+=StringByKey("Wname", note(WaveRefIndexed("",i,1)),"=")
			else
				if (HashPosition>=0)
					NewLegend+=stringFromList(i,TraceNameList("",";",1))[0,HashPosition-1]
				else
					NewLegend+=stringFromList(i,TraceNameList("",";",1))	
				endif
			endif 
			NewLegend+="   "+StringByKey("UserSampleName", note(WaveRefIndexed("",i,1)),"=")
			NewLegend+="  Units:  "+StringByKey("Units", note(WaveRefIndexed("",i,1)),"=")
		i+=1
			if (i<NumberOfWaves)
				NewLegend+="\r"
			endif
//		endif
	while (i<NumberOfWaves)
	
	Legend/N=$LegendName/K
	Legend/J/N=$LegendName/J/S=3/A=LB/F=0/B=1 NewLegend
end

//*************************************************************************************************
//*************************************************************************************************


Function IN2G_WriteSetOfData(which)		//this procedure saves selected data from current folder
	string which
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	PathInfo ExportDatapath
	IN2G_AgentNoDialog("Select folder for exported data..." + " (create symbolic path ExportDatapath with NewPath/O ExportDatapath, <folder> instead)")
	NewPath/C/O/M="Select folder for exported data..." ExportDatapath
		if (V_flag!=0)
			abort
		endif
	
	string IncludeData="yes"
	
	Prompt IncludeData, "Evaluation and Description data include within file or separate?", popup, "within;separate"
	IN2G_AgentNoDialog("Export Data dialog")
	DoPrompt "Export Data dialog", IncludeData
	if (V_flag)
		abort
	endif

	
	string filename=IN2G_FixTheFileName2()
	if (cmpstr(IgorInfo(2),"P")>0) 										// for Windows this cmpstr (IgorInfo(2)...)=1
		filename=filename[0,30]										//30 letter should be more than enough...
	else																//running on Mac, need shorter name
		filename=filename[0,20]										//lets see if 20 letters will not cause problems...
	endif	
	filename=IN2G_GetUniqueFileName(filename)
	if (cmpstr(filename,"noname")==0)
		return 1
	endif
	string filename1
	Make/T/O WaveNoteWave 
	
//	Proc ExportDSMWaves()
	if (cmpstr(which,"DSM")==0)
		filename1 = filename+".dsm"
		if (exists("DSM_Int")==1)
				Wave DSM_Qvec
				Wave DSM_Int
				Wave DSM_Error
				Duplicate/O DSM_Qvec, Exp_Qvec
				Duplicate/O DSM_Int, Exp_Int
				Duplicate/O DSM_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)
			
			IN2G_PasteWnoteToWave("DSM_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error as filename1
//				Save/A/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath			
				filename1 = filename1[0, strlen(filename1)-5]+"_dsm.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif		
		endif
	endif
//	Proc ExportBKGWaves()
	if (cmpstr(which,"BKG")==0)
		filename1 = filename+".bkg"
		if (exists("BKG_Int")==1)
				Wave BKG_Qvec
				Wave BKG_Int
				Wave BKG_Error
				Duplicate/O BKG_Qvec, Exp_Qvec
				Duplicate/O BKG_Int, Exp_Int
				Duplicate/O BKG_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)
			
			IN2G_PasteWnoteToWave("BKG_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error as filename1
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath			
				filename1 = filename1[0, strlen(filename1)-5]+"_bkg.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif		
		endif
	endif
//	Proc ExportM_BKGWaves()
	if (cmpstr(which,"M_BKG")==0)
		filename1 = filename+"_m.bkg"
		if (exists("BKG_Int")==1)
				Wave M_BKG_Qvec
				Wave M_BKG_Int
				Wave M_BKG_Error
				Duplicate/O M_BKG_Qvec, Exp_Qvec
				Duplicate/O M_BKG_Int, Exp_Int
				Duplicate/O M_BKG_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)
			
			IN2G_PasteWnoteToWave("M_BKG_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error as filename1
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath			
				filename1 = filename1[0, strlen(filename1)-5]+"_mbkg.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif		
		endif
	endif
	
//	Proc ExportSMRWaves()
	if (cmpstr(which,"SMR")==0)
		filename1 = filename+".smr"
		if (exists("SMR_Int")==1)
				Wave SMR_Qvec
				Wave SMR_Int
				Wave SMR_Error
				Duplicate/O SMR_Qvec, Exp_Qvec
				Duplicate/O SMR_Int, Exp_Int
				Duplicate/O SMR_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)
		
			IN2G_PasteWnoteToWave("SMR_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n" /P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error as filename1
//				Save/A/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath
				filename1 = filename1[0, strlen(filename1)-5]+"_smr.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif	
		endif
	endif

//	Proc ExportM_SMRWaves()
	if (cmpstr(which,"M_SMR")==0)
		filename1 = filename+"_m.smr"
		if (exists("M_SMR_Int")==1)
				Wave SMR_Qvec
				Wave M_SMR_Int
				Wave M_SMR_Error
				Duplicate/O SMR_Qvec, Exp_Qvec
				Duplicate/O M_SMR_Int, Exp_Int
				Duplicate/O M_SMR_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)

			IN2G_PasteWnoteToWave("M_SMR_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error  as filename1
//				Save/A/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath		
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath		
				filename1 = filename1[0, strlen(filename1)-5]+"_msmr.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif
		endif
	endif
	
//	Proc ExportM_DSMWaves()
	if (cmpstr(which,"M_DSM")==0)
		filename1 = filename+"_m.dsm"
		if (exists("M_DSM_Int")==1)
				Wave M_DSM_Qvec
				Wave M_DSM_Int
				Wave M_DSM_Error
				Duplicate/O M_DSM_Qvec, Exp_Qvec
				Duplicate/O M_DSM_Int, Exp_Int
				Duplicate/O M_DSM_Error, Exp_Error
				IN2G_TrimExportWaves(Exp_Qvec,Exp_Int, Exp_Error)

			IN2G_PasteWnoteToWave("M_DSM_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave,Exp_Qvec,Exp_Int, Exp_Error  as filename1
//				Save/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath	
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Exp_Qvec,Exp_Int, Exp_Error as filename1				///P=Datapath	
				filename1 = filename1[0, strlen(filename1)-5]+"_mdsm.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif
			
		endif
	endif
		
//	Proc ExportRWaves()
	if (cmpstr(which,"R")==0)
		filename1 = filename+".R"
		if (exists("R_Int")==1)
			Wave Qvec
			Wave R_Int
			Wave R_Error
			IN2G_PasteWnoteToWave("R_Int", WaveNoteWave,"#   ")
			if (cmpstr(IncludeData,"within")==0)
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave, Qvec, R_Int, R_Error  as filename1
//				Save/A/G/M="\r\n"/P=ExportDatapath Qvec,R_Int,R_error as filename1			///P=Datapath
			else
				Save/I/G/M="\r\n"/P=ExportDatapath Qvec,R_Int,R_error as filename1			///P=Datapath
				filename1 = filename1[0, strlen(filename1)-3]+"_R.txt"											//here we include description of the 
				Save/I/G/M="\r\n"/P=ExportDatapath WaveNoteWave as filename1		//samples with this name
			endif
		endif
	endif
	
	KillWaves/Z WaveNoteWave, Exp_Qvec, Exp_Int, Exp_Error
end

Function/S IN2G_FixTheFileName2()
	WAVE USAXS_PD
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	if (WaveExists(USAXS_PD))
		string SourceSPECDataFile=stringByKey("DATAFILE",Note(USAXS_PD),"=")
		string intermediatename=StringFromList (0, SourceSPECDataFile, ".")+"_"+GetDataFolder(0)
		return IN2G_ZapControlCodes(intermediatename)
	else
		return "noname"
	endif
end

Function/T IN2G_ZapControlCodes(str)
	String str
	Variable i = 0
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	do
		if (char2num(str[i,i])<32)
			str[i,i+1] = str[i+1,i+1]
		endif
		i += 1
	while(i<strlen(str))
	i=0
	do
		if (char2num(str[i,i])==39)
			str[i,i+1] = str[i+1,i+1]
		endif
		i += 1
	while(i<strlen(str))
	return str
End

Function/T ZapNonLetterNumStart(strIN)
	string strIN
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable i = 0
	//a = 97, A=65
	//z =122, Z=90
	//0 = 48
	//9 = 57
	variable tV
	do
		tV = char2num(strIN[0])
		if (tv<48 || (tv>57 && tv<65) || (tv>90 && tv<97) || tv>122)			
			strIN = strIN[1,strlen(strIn)-1]
		else
			break
		endif
	while(strlen(strIN)>0)
	return strIN
end
//***********************************************************************************************
//************************************************************************************************

Function/S IN2G_CreateUniqueFolderName(InFolderName)	//takes folder name and returns unique version if needed
	string InFolderName			//thsi is root:Packages:SomethingHere, will make SomethingHere unique. 
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string OutFoldername, tmpFldr
	OutFoldername =InFolderName 
	if(DataFolderExists(InFolderName))
		string OldDf
		OldDf=GetDataFolder(1)
		variable NumParts, i
		NumParts = ItemsInList(InFolderName  , ":")
		setDataFolder root:
		for(i=1;i<NumParts-1;i+=1)
			tmpFldr = IN2G_RemoveExtraQuote(StringFromList(i, InFolderName,":"),1,1)
			SetDataFolder tmpFldr
		endfor
		OutFoldername = GetDataFolder(1)
		OutFoldername+=UniqueName(StringFromList(NumParts-1, InFolderName,":"), 11, 0)
		setDataFolder OldDf
	endif
	return OutFoldername
end
//***********************************************************************************************
//************************************************************************************************

Function/S IN2G_GetUniqueFileName(filename)
	string filename
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	string FileList= IndexedFile(ExportDatapath,-1,"????" )
	variable i
	string filename1=filename
	if (stringmatch(FileList, "*"+filename1+"*"))
		i=0
		do
			filename1= filename+"_"+num2str(i)
		i+=1
		while(stringmatch(FileList, "*"+filename1+"*"))
	endif
	return filename1
end

//***********************************************************************************************
//************************************************************************************************

Function IN2G_TrimExportWaves(Q,I,E)	//this function trims export I, Q, E waves as required
	Wave Q
	Wave I
	Wave E
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	//here we trim for small Qs
	
	variable ic=0, imax=numpnts(Q)
	
	for(ic=imax;ic>=0;ic-=1)							// herew e remove points with Q<0.0002
		if (Q[ic]<0.0002)
			DeletePoints ic,1, Q, I, E
		endif								
	endfor											
	for(ic=imax;ic>=0;ic-=1)							// and here we remove points with negative intensities
		if (I[ic]<0)
			DeletePoints ic,1, Q, I, E
		endif								
	endfor											
	
end
//************************************************************************************************
//************************************************************************************************
Function IN2G_PasteWnoteToWave(waveNm, textWv,separator)	
	string waveNm, separator
	Wave/T TextWv
	//this function pastes the content of Wave note from waveNm to textWv
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Wave WvwithNote=$waveNm
	string ListOfNotes=note(WvwithNote)
	//remove empty lines
	ListOfNotes=ReplaceString(";;", ListOfNotes, ";") 
	ListOfNotes=ReplaceString("\r", ListOfNotes, ";") 
	ListOfNotes=ReplaceString("\r\n", ListOfNotes, ";") 
	ListOfNotes=ReplaceString("\n", ListOfNotes, ";") 

	
	variable ItemsInLst=ItemsInList(ListOfNotes), i=0	
	Redimension /N=(ItemsInLst) TextWv 
	
	For (i=0;i<ItemsInLst;i+=1)
		TextWv[i]=Separator+stringFromList(i,ListOfNotes)
	endfor
end

//=======================================================================================
// SECTION: Universal Folder Scan / USAXS Scan Utilities
//   IN2G_UniversalFolderScan recursively applies a callback function to each subfolder.
//   IN2G_CheckTheFolderName verifies folder name consistency in wave notes.
//   IN2G_CreateListOfScans and IN2G_AppendScanNumAndComment support USAXS scan logging.
//=======================================================================================
//************************************************************************************************
//************************************************************************************************


Function IN2G_UniversalFolderScan(startDF, levels, FunctionName)
        String startDF, FunctionName                  	// startDF requires trailing colon.
        Variable levels							//set 1 for long type and 0 for short type return
        			 
			////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
        //fix if the startDF does not have trailing colon
        if (strlen(startDF)>1)
        	if (stringmatch(":", startDF[strlen(StartDF)-1,strlen(StartDF)-1] )!=1)
        		StartDf=StartDF+":"
        	endif
        endif			 
        String dfSave
        String list = "", templist
        
        dfSave = GetDataFolder(1)
        if (!DataFolderExists(startDF))
        	return 0
        endif
        SetDataFolder startDF
        
        templist = DataFolderDir(1)

    	 //here goes the function which needs to be called
    	  Execute(FunctionName)
    	  
        levels -= 1
        if (levels <= 0)
                return 1
        endif
        
        String subDF
        Variable index = 0
        do
                String temp
                temp = PossiblyQuoteName(GetIndexedObjName(startDF, 4, index))     	// Name of next data folder.
                if (strlen(temp) == 0)
                        break                                                                           			// No more data folders.
                endif
     	              subDF = startDF + temp + ":"
            		 IN2G_UniversalFolderScan(subDF, levels, FunctionName)		      	// Recurse.
                index += 1
        while(1)
        
        SetDataFolder(dfSave)
        return 1
End

//************************************************************************************************
//************************************************************************************************

Function IN2G_CheckTheFolderName()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR/Z FolderName
	if (!SVAR_Exists(FolderName))	
		string/g FolderName=GetDataFolder(0)+";"+GetDataFolder(1)
	endif

	string CurrentFldrNameShort=getDataFolder(0)
	string CurrentFldrNameLong=GetDataFolder(1)

	if (cmpstr(CurrentFldrNameShort,stringFromList(0,FolderName))!=0)
	//	print "Short name changed :"+CurrentFldrNameShort
		FolderName=RemoveListItem(0,FolderName)
		FolderName=CurrentFldrNameShort+";"+FolderName
		IN2G_AppendNoteToAllWaves("UserSampleName",CurrentFldrNameShort)
	endif
	if (cmpstr(CurrentFldrNameLong,stringFromList(1,FolderName))!=0)
	//	print "Long name changed :"+CurrentFldrNameLong
		IN2G_AppendAnyText("Folder name change. \rOld: "+stringFromList(1,FolderName)+"   , new:  "+CurrentFldrNameLong)
		FolderName=RemoveListItem(1,FolderName)
		FolderName=FolderName+CurrentFldrNameLong
		IN2G_AppendNoteToAllWaves("USAXSDataFolder",CurrentFldrNameLong) 
	endif
end

//***********************************************************************************************
//***********************************************************************************************

Function/T IN2G_CreateListOfScans(df)			//Generates list of items in given folder
	String df
//	String Type
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	String dfSave
	dfSave=GetDataFolder(1)
	string/G root:Packages:Indra3:MyList=""
	SVAR MyList=root:Packages:Indra3:MyList
	
	if (DataFolderExists(df))
		SetDataFolder $df
		IN2G_UniversalFolderScan(GetDataFolder(1), 5, "IN2G_AppendScanNumAndComment()")	//here we convert the WAVES:wave1;wave2;wave3 into list
		SetDataFolder $dfSave
	else
		MyList=""
	endif
	return MyList
end
//***********************************************************************************************
//***********************************************************************************************
Function IN2G_AppendScanNumAndComment()

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	SVAR List=root:Packages:Indra3:MyList
	SVAR/Z SpecComment
	if (SVAR_Exists(SpecComment))
		List+=GetDataFolder(0)+"     "+SpecComment+";"
	endif
end

//***********************************************************************************************
//***********************************************************************************************

//=======================================================================================
// SECTION: Size Distribution Math / Screen Check / Periodic Table / Spline Smoothing
//   Functions for computing size distribution statistics (volume fraction, number
//   density, specific surface, mean diameters, standard deviations) from a volume
//   size distribution FD over a diameter range. Also: screen size checking (disabled
//   for IP9), an unused interactive periodic table panel, and cubic spline smoothing.
//=======================================================================================
//Little math for the SAS results

//Volume Fraction Result is dimensionless
Function IN2G_VolumeFraction(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable VolumeFraction=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				VolumeFraction+=FD[i]*binwidth
			endif
		else											//OK, include negative FDs
			VolumeFraction+=FD[i]*binwidth
		endif
	endfor

	return VolumeFraction
end
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

//Number density Result is in 1/A3
Function IN2G_NumberDensity(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable NumberDensity=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				NumberDensity+=(FD[i]*binwidth)/((pi/6)*(Ddist[i])^3)
			endif
		else											//OK, include negative FDs
			NumberDensity+=(FD[i]*binwidth)/((pi/6)*(Ddist[i])^3)
		endif
	endfor

	return NumberDensity
end

//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

//Specific Surface Result is in A2/A3
Function IN2G_SpecificSurface(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable SpecificSurface=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				SpecificSurface+=(6*FD[i]*binwidth)/(Ddist[i])
			endif
		else											//OK, include negative FDs
			SpecificSurface+=(6*FD[i]*binwidth)/(Ddist[i])
		endif
	endfor

	return SpecificSurface
end
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************


//Volume weighted mean diameter
Function IN2G_VWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable VWMeanDiameter=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				VWMeanDiameter+=(FD[i]*binwidth*Ddist[i])
			endif
		else											//OK, include negative FDs
			VWMeanDiameter+=(FD[i]*binwidth*Ddist[i])
		endif
	endfor

	VWMeanDiameter/=IN2G_VolumeFraction(FD,Ddist,MinPoint,MaxPoint, removeNegs)

	return VWMeanDiameter
end
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

//Number weighted mean diameter
Function IN2G_NWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable NWMeanDiameter=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				NWMeanDiameter+=(FD[i]*binwidth*Ddist[i])/((pi/6)*Ddist[i]^3)
			endif
		else											//OK, include negative FDs
			NWMeanDiameter+=(FD[i]*binwidth*Ddist[i])/((pi/6)*Ddist[i]^3)
		endif
	endfor

	NWMeanDiameter/=IN2G_NumberDensity(FD,Ddist,MinPoint,MaxPoint, removeNegs)

	return NWMeanDiameter
end
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

//Volume weighted Standard deviation
Function IN2G_VWStandardDeviation(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable VWStandardDeviation=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				VWStandardDeviation+=(FD[i]*binwidth*Ddist[i]^2)
			endif
		else											//OK, include negative FDs
			VWStandardDeviation+=(FD[i]*binwidth*Ddist[i]^2)
		endif
	endfor

	VWStandardDeviation/=IN2G_VolumeFraction(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	VWStandardDeviation-=(IN2G_VWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs))^2
	VWStandardDeviation=sqrt(VWStandardDeviation)

	return VWStandardDeviation
end

//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

//Number weighted Standard deviation
Function IN2G_NWStandardDeviation(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	Wave FD, Ddist
	Variable MinPoint, MaxPoint, removeNegs
	
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable temp
	if (MaxPoint<MinPoint)	//lets make sure the min is min and max is max
		temp=MaxPoint
		MaxPoint=MinPoint
		MinPoint=temp
	endif
	
	variable FDlength=numpnts(FD)
	variable DdistLength=numpnts(Ddist)

	if (FDlength!=Ddistlength)
		abort 			//if the waves with data do not have the same length, this makes no sense
	endif

	if (MinPoint<0)
		abort 			//again, no sense, you cannot have minPoint smaller than 0
	endif
	
	if (MaxPoint>FDlength-1)
		abort			//you cannot ask for data beyond the range of waves
	endif
	
	variable NWStandardDeviation=0
	variable i=0
	variable binwidth=0
	
	For (i=MinPoint;i<=MaxPoint; i+=1)
		if(i<(Ddistlength-1))				//here we check for the last point so we calcualte properly the bin width
			binwidth=(Ddist[i+1]-Ddist[i])
		else
			binwidth=Ddist[i]*((Ddist[i]/Ddist[i-1])-1)		//last point bin width (Pete's suggestion)
		endif
		if (removeNegs)								//if we set this input param to 1, negative FD are replaced by 0 
			if (FD[i]>=0)
				NWStandardDeviation+=(FD[i]*binwidth*Ddist[i]^2)/((pi/6)*Ddist[i]^3)
			endif
		else											//OK, include negative FDs
			NWStandardDeviation+=(FD[i]*binwidth*Ddist[i]^2)/((pi/6)*Ddist[i]^3)
		endif
	endfor

	NWStandardDeviation/=IN2G_NumberDensity(FD,Ddist,MinPoint,MaxPoint, removeNegs)
	NWStandardDeviation-=(IN2G_NWMeanDiameter(FD,Ddist,MinPoint,MaxPoint, removeNegs))^2
	NWStandardDeviation=sqrt(NWStandardDeviation)

	return NWStandardDeviation
end

//*******************************************************************************************************
//*******************************************************************************************************
//*******************************************************************************************************
//*******************************************************************************************************
Function IN2G_CheckScreenSize(which,MinVal)
	string which
	variable MinVal
	//this checks for screen size and if the screen is smaller, aborts and returns error message
	// which = height, width, 
	//MinVal is in pixles
	
	//pretty much useless since IP9, so just print instructions for small screens
	
//	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
//#if(IgorVersion()>8.1)
//	return 1
//#endif
//
//	if (cmpstr(which,"width")!=0 && cmpstr(which,"height")!=0)
//		Abort "Error in IN2G_CheckScreenSize procedure. Major bug. Contact me: ilavsky@aps.anl.gov, please)"
//	endif
	variable currentSizeInPixles=IN2G_ScreenWidthHeight(which)*100			//needs to be corrected 
//	NVAR/Z PreventIrenaNikaScreenSizeCheck = root:Packages:PreventIrenaNikaScreenSizeCheck
//	variable PreventCheck = 0
//	if(NVAR_exists(PreventIrenaNikaScreenSizeCheck))
//		PreventCheck=PreventIrenaNikaScreenSizeCheck
//	endif
//	if(!PreventCheck)
		if (currentSizeInPixles<MinVal)
			print "Screen size is smaller than expected to fit the panel. If panel si too large, right click and use \"Expansion\" to shrink as needed"


//			if (cmpstr(which,"height")==0)
//				print "Height of your screen is too small. If you want to prevent checking screen size (it may make your system not usable)"
//				print " run following function in command line: PreventIrenaNikaScreenSizeCheck(1)"
//				print " to restore screen size check back, run PreventIrenaNikaScreenSizeCheck(0)"
//				Abort "Height of your screen is too small for this panel. You have : "+num2str(floor(currentSizeInPixles))+", you need : "+num2str(floor(MinVal))+". On Windows you may : maximize the Igor widnow, reduce dpi setting (% scaling in Display settings), or increase display resolution. On Mac increase display resolution."
//			else
//				print "Width of your screen is too small. If you want to prevent checking screen size (it may make your system not usable)"
//				print " run following function in command line: PreventIrenaNikaScreenSizeCheck(1)"
//				print " to restore screen size check back, run PreventIrenaNikaScreenSizeCheck(0)"
//				Abort "Width of your screen is too small for this panel. You have : "+num2str(floor(currentSizeInPixles))+", you need : "+num2str(floor(MinVal))+". On Windows you may : maximize the Igor window, reduce dpi setting (% scaling in Display settings) or increase display resolution. On Mac increase display resolution."
//			endif
		endif
//	endif
end

Function PreventIrenaNikaScreenSizeCheck(YesNo)
	Variable yesNo
	
	variable/g root:Packages:PreventIrenaNikaScreenSizeCheck=yesNo
	
end
//*******************************************************************************************************
//*******************************************************************************************************
//*******************************************************************************************************
//*******************************************************************************************************

Function IN2G_InputPeriodicTable(ButonFunctionName, NewWindowName, NewWindowTitleStr, PositionLeft,PositionTop)
	string ButonFunctionName, NewWindowName, NewWindowTitleStr
	variable PositionLeft,PositionTop
	//PauseUpdate    		// building window...
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	Variable pleft=PositionLeft,ptop=PositionTop,pright=PositionLeft+380,pbottom=PositionTop+145			// these change panel size
	NewPanel/K=1 /W=(pleft,ptop,pright,pbottom)
	DoWindow/C/T $(NewWindowName),NewWindowTitleStr
	ModifyPanel cbRGB=(65280,48896,48896)
	SetDrawLayer UserBack
	Variable left=10,top=5										// this change position within panel		
	Button H,pos={left,top},size={20,15},proc=$(ButonFunctionName),title="\Zr090H" 
	Button D,pos={left+20,top},size={20,15},proc=$(ButonFunctionName),title="\Zr090D" 
	Button T,pos={left+40,top},size={20,15},proc=$(ButonFunctionName),title="\Zr090T" 
	Button He,pos={left+340,top},size={20,15},proc=$(ButonFunctionName),title="\Zr090He" 
	Button Li,pos={left,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090Li" 
	Button Be,pos={left+20,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090Be" 
	Button B,pos={left+240,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090B" 
	Button C,pos={left+260,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090C" 
	Button N,pos={left+280,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090N" 
	Button O,pos={left+300,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090O" 
	Button F,pos={left+320,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090F" 
	Button Ne,pos={left+340,top+15},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ne" 
	Button Na,pos={left,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Na" 
	Button Mg,pos={left+20,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Mg" 
	Button Al,pos={left+240,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Al" 
	Button Si,pos={left+260,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Si" 
	Button P,pos={left+280,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090P" 
	Button S,pos={left+300,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090S" 
	Button Cl,pos={left+320,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Cl" 
	Button Ar,pos={left+340,top+30},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ar" 
	Button K,pos={left,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090K" 
	Button Ca,pos={left+20,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ca" 
	Button Sc,pos={left+40,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Sc" 
	Button Ti,pos={left+60,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ti" 
	Button V,pos={left+80,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090V" 
	Button Cr,pos={left+100,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Cr" 
	Button Mn,pos={left+120,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Mn" 
	Button Fe,pos={left+140,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Fe" 
	Button Co,pos={left+160,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Co" 
	Button Ni,pos={left+180,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ni" 
	Button Cu,pos={left+200,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Cu" 
	Button Zn,pos={left+220,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Zn" 
	Button Ga,pos={left+240,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ga" 
	Button Ge,pos={left+260,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ge"
	Button As,pos={left+280,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090As" 
	Button Se,pos={left+300,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Se" 
	Button Br,pos={left+320,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Br" 
	Button Kr,pos={left+340,top+45},size={20,15},proc=$(ButonFunctionName),title="\Zr090Kr" 
	Button Rb,pos={left,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Rb" 
	Button Sr,pos={left+20,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Sr" 
	Button Y,pos={left+40,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Y" 
	Button Zr,pos={left+60,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Zr" 
	Button Nb,pos={left+80,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Nb" 
	Button Mo,pos={left+100,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Mo" 
	Button Tc,pos={left+120,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Tc" 
	Button Ru,pos={left+140,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ru" 
	Button Rh,pos={left+160,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Rh" 
	Button Pd,pos={left+180,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pd" 
	Button Ag,pos={left+200,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ag" 
	Button Cd,pos={left+220,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Cd" 
	Button In,pos={left+240,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090In" 
	Button Sn,pos={left+260,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Sn" 
	Button Sb,pos={left+280,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Sb" 
	Button Te,pos={left+300,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Te" 
	Button I,pos={left+320,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090I" 
	Button Xe,pos={left+340,top+60},size={20,15},proc=$(ButonFunctionName),title="\Zr090Xe" 
	Button Cs,pos={left,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Cs" 
	Button Ba,pos={left+20,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ba" 
	Button La,pos={left+40,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090La" 
	Button Hf,pos={left+60,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Hf" 
	Button Ta,pos={left+80,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ta" 
	Button W,pos={left+100,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090W" 
	Button Re,pos={left+120,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Re" 
	Button Os,pos={left+140,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Os" 
	Button Ir,pos={left+160,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ir" 
	Button Pt,pos={left+180,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pt" 
	Button Au,pos={left+200,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Au" 
	Button Hg,pos={left+220,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Hg" 
	Button Tl,pos={left+240,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Tl" 
	Button Pb,pos={left+260,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pb" 
	Button Bi,pos={left+280,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Bi" 
	Button Po,pos={left+300,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Po" 
	Button At,pos={left+320,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090At" 
	Button Rn,pos={left+340,top+75},size={20,15},proc=$(ButonFunctionName),title="\Zr090Rn" 
	Button Fr,pos={left,top+90},size={20,15},proc=$(ButonFunctionName),title="\Zr090Fr" 
	Button Ra,pos={left+20,top+90},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ra" 
	Button Ac,pos={left+40,top+90},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ac" 
	Button Ce,pos={left+80,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ce" 
	Button Pr,pos={left+100,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pr" 
	Button Nd,pos={left+120,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Nd" 
	Button Pm,pos={left+140,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pm" 
	Button Sm,pos={left+160,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Sm" 
	Button Eu,pos={left+180,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Eu" 
	Button Gd,pos={left+200,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Gd" 
	Button Tb,pos={left+220,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Tb" 
	Button Dy,pos={left+240,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Dy" 
	Button Ho,pos={left+260,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Ho" 
	Button Er,pos={left+280,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Er" 
	Button Tm,pos={left+300,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Tm" 
	Button Yb,pos={left+320,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Yb" 
	Button Lu,pos={left+340,top+105},size={20,15},proc=$(ButonFunctionName),title="\Zr090Lu" 
	Button Th,pos={left+80,top+120},size={20,15},proc=$(ButonFunctionName),title="\Zr090Th" 
	Button Pa,pos={left+100,top+120},size={20,15},proc=$(ButonFunctionName),title="\Zr090Pa" 
	Button U,pos={left+120,top+120},size={20,15},proc=$(ButonFunctionName),title="\Zr090U" 
End


//**************************
// Smoothing function by Jan Ilavsky, February 24 2004. 
//*******************Conversion of Pete Jemian's smoothing C code   * SplineSmooth.c */
// coded acording to "Smoothing by Spline Functions"
//	Christian H. Reisnch
//	Numerische Mathematik 10 (1967) 177 - 183.
//
//description:
//SplineSmooth fits a natural smoothing spline to "noisy" data with
//specified standard deviations.  The natural end conditions mean that
//the curvature (array c) is zero on each end.  The smoothing is in
//the least squares sense such that:
//SUM[i=n1..n2]( s >= (( Spline(x[i]) - y[i])/dy[i] )^2 )
//where equality holds unless f describes a straight line.  
//
//input:
//	n1, n2:	indices of first and last data points, n2 > n1, the code will fix if n1>n2
//	x, y, dy:	arrays of abcissa, ordinate, & standard deviation
//						of ordinate.  The components of array x must be
//						strictly increasing.
//	s:			non-negative smoothing parameter.
//					S = zero yields a cubic spline fit.
//					S = infinty yields a straight line (least squares) fit.
//output:
//	a, c:	arrays of spline coefficients
//						spline(xx) = b*a[klo] + d*a[khi] +
//							((b*b*b-b)*c[klo]+(d*d*d-d)*c[khi])*(h*h)/6.0;
//					and		b = (x[khi]-xx)/h;
//					and		d = (xx-x[klo])/h;
//					where		h = x[khi] - x[klo];
//					when		x[klo] <= xx < x[khi];
//					and		n1 <= i < n2;
//		Note:
//			if (xx == x[n2]) 
//				spline(xx) = a[n2];
//			In effect, vector a contains the new "y" values for normal splines
//			and vector c contains the associated curvatures.
//

//Function used to test:	
//	Wave DSM_Qvec
//	Wave DSM_Int
//	Wave DSM_Error
//	Wave DSM_Int_smooth
//	Wave CWave
//	
//	Duplicate/O DSM_Int, DSM_Int_log, DSM_Error_log
//	Duplicate/O DSM_Qvec, DSM_Qvec_log
//	
//	DSM_Qvec_log = log( DSM_Qvec)
//	DSM_Int_log= log(DSM_Int)
//	variable scaleMe
//	wavestats/Q DSM_Int_log
//	scaleMe = 2*(-V_min)
//	DSM_Int_log+= scaleMe
//	DSM_Error_log= DSM_Int_log*( 1/(DSM_Int_Log) - 1/(log(DSM_Int+DSM_Error)))
//	
//	IN2G_SplineSmooth(0,113,DSM_Qvec_log,DSM_Int_Log,DSM_Error_Log,param,DSM_Int_Smooth,$"")
//	
//	DSM_Int_smooth-=scaleMe
//	DSM_Int_smooth = 10^DSM_Int_smooth
//end
//**********************************************************************	*/
//=======================================================================================
// SECTION: Spline Smoothing / Panel Scroll Button
//   IN2G_SplineSmooth performs cubic spline smoothing on XY data with error weights.
//   IN2G_ScrollButtonProc and IN2G_ScrollHook implement vertical panel scrolling.
//=======================================================================================
Function IN2G_SplineSmooth(n1,n2,xWv,yWv,dyWv,S,AWv,CWv)
	variable n1,n2,S
	Wave/Z xWv,yWv,dyWv,AWv,CWv
	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
		// CWv is optional parameter, if not needed use $"" as input and the function will not complain
		// Input data
		//	n1, n2 range of data (point numbers) between which to smooth data. Order independent.
		//	xWv,yWv,dyWv  input waves. No changes to these waves are made
		// 	S - smoothing factor. Range between 1 and 10^32 or so, varies wildly, often around 10^10
		//	AWv,CWv	output waves. AWv contains values for points from yWv, CWv contains values needed for interpolation
		// 	AWv and CWv are redimensioned to length of yWv and converted to real double precision
		if((numpnts(xWv) != numpnts(yWv)) || (numpnts(xWv) !=numpnts(dyWv)))
			IN2G_Abort("Input waves in IN2G_SplineSmooth require same length")
		endif 
		if((n1>n2)) 
			variable tempn=n1
			n1=n2
			n2=tempn
		endif
		if((n1>n2) || (n1<0) || (n2>=numpnts(xWv)))
			IN2G_Abort("Data range selection in IN2G_SplineSmooth is wrong, input range out of input wave length")
		endif
		DFref oldDf= GetDataFolderDFR()

		NewDataFolder/O/S root:Packages
		NewDataFolder/O/S root:Packages:SmoothData
		variable i,m1,m2,e,f,f2,g,h,pv, WaveCWvExisted
		if(WaveExists(CWv))
			WaveCWvExisted=1
		else
			make/O CWv
			WaveCWvExisted=0
		endif
		Redimension/R/D/N=(numpnts(yWv)) AWv,CWv
		Make/O/D/Free/N=(n2+1) bWv, dWv		//the first n1 indexes will not be used
		m1=n1-1
		m2=n2+1
		Make/O/D/Free/N=(m2+1) rWv, r1Wv, r2Wv, tWv, t1Wv, uWv, vWv
		rWv=0
		bWv=0
		dWv=0
		r1Wv=0
		r2Wv=0
		uWv=0
		tWv=0
		t1Wv=0
		vWv=0
		pv=0
		
		m1=n1+2
		m2=n2-2
		h=xWv[m1] - xWv[n1]
		if (h<0)
			SetDataFolder OldDf
			IN2G_Abort("Array x not strictly increasing in SplineSmooth")
		endif
		f=(yWv[m1]-yWv[n1])/h
		For(i=m1;i<=m2;i+=1)
			g=h
			h=xWv[i+1] - xWv[i]
			if(h<=0)
				SetDataFolder OldDf
				IN2G_Abort("Array x not strictly increasing in SplineSmooth")
			endif
			e=f
			f = (yWv[i+1]-yWv[i])/h
			aWv[i]=f - e
			tWv[i]=2*(g+h)/3
			t1Wv[i]=h/3
			r2Wv[i]=dyWv[i-1]/g
			rWv[i]=dyWv[i+1]/h
			r1Wv[i]=-dyWv[i] * (1/g + 1/h)
		endfor
		bWv[m1,m2] = rWv^2 + r1Wv^2 + r2Wv^2
		cWv[m1,m2] = rWv[p] * r1Wv[p+1] + r1Wv[p] * r2Wv[p+1]
		dWv[m1,m2] = rWv[p] * r2Wv[p+2]
		f2 = -S
		Do
			For(i=m1;i<=m2;i+=1)
				r1Wv[i-1] = f * rWv[i-1]
				r2Wv[i-2] = g * rWv[i-2]
				rWv[i] = 1/(pv * bWv[i] + tWv[i] - f * r1Wv[i-1] - g * r2Wv[i-2])
				uWv[i] = aWv[i] - r1Wv[i-1] * uWv[i-1] - r2Wv[i-2] * uWv[i-2]
				f = pv * cWv[i] + t1Wv[i] - h * r1Wv[i-1]
				g = h
				h = pv * dWv[i]
			endfor
			For(i=m2;i>=m1;i-=1)
			uWv[i] = rWv[i] * uWv[i] - r1Wv[i] * uWv[i+1] - r2Wv[i] * uWv[i+2]
			endfor
			e = 0
			h = 0
			For(i=n1;i<=m2;i+=1)
				g =h
				h = (uWv[i+1] - uWv[i]) / (xWv[i+1] - xWv[i])
				vWv[i] = (h - g) * (DyWv[i])^2
				e += vWv[i] * (h - g)
			endfor
			g = -h * (dyWv[n2])^2
			vWv[n2] = g
			e -= g * h
			g = f2
			f2 = e * pv * pv
			if((f2>=S) || (f2<=g))
				break		//normal terminating conditions
			endif
			f = 0 
			h = (vWv[m1] - vWv[n1]) / (xWv[m1] - xWv[n1])
			For(i=m1;i<=m2;i+=1)
				g = h
				h = (vWv[i+1] - vWv[i]) / (xWv[i+1] - xWv[i])
				g = h - g -r1Wv[i-1] * rWv[i] - r2Wv[i-2] * rWv[i-2]
				f = f + g * rWv[i] * g
				rWv[i] = g
			endfor
			h = e - pv*f
			if (h>0)
				pv += (S - f2)/((sqrt(s/e)+pv)*h)
			endif
		while (h>0)
		aWv = yWv - pv*vWv		//* new knots */
		if(n1>0)
			aWv[0,n1]=Nan
		endif
		if(n2<numpnts(aWv)-1)
			aWv[n2, ]=NaN
		endif
		if(WaveCWvExisted)
			cWv = uWv				//* new curvatures */
			if(n1>0)
				cWv[0,n1]=Nan
			endif
			if(n2<numpnts(aWv)-1)
				cWv[n2, ]=NaN
			endif
		else
			KillWaves/Z cWv
		endif
		KillWaves/Z bWv, dWv, rWv, r1Wv, r2Wv, tWv, t1Wv, uWv, vWv
		setDataFolder OldDf
end
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************
//=======================================================================================
// SECTION: CorMap Similarity Score (Franke & Jeffries 2010)
//   IN2G_CorMapScore computes C/log₂(N) where C is the longest run of same-sign
//   normalized residuals and N is the number of finite data points.
//
//   Interpretation:
//     ≈ 1.0  — residuals indistinguishable from random noise (excellent fit)
//     > 1.0  — systematic model-data mismatch; larger = worse
//
//   Public entry point:
//     IN2G_CorMapScore(measuredW, modelW, uncertaintyW)
//       measuredW    — measured intensities
//       modelW       — model intensities (same Q grid as measuredW)
//       uncertaintyW — uncertainties (sigma) on measured data only
//       returns C/log₂(N), or NaN if fewer than 2 finite points
//=======================================================================================
Function IN2G_CorMapScore(measuredW, modelW, uncertaintyW)
	Wave measuredW, modelW, uncertaintyW

	Variable nPts = numpnts(measuredW)
	Variable nFinite, i, idx, rv, maxRun, curRun
	Make/FREE/N=(nPts)/D residuals
	residuals = (measuredW - modelW) / uncertaintyW

	// Count finite residuals
	nFinite = 0
	for (i = 0; i < nPts; i += 1)
		if (numtype(residuals[i]) == 0)
			nFinite += 1
		endif
	endfor

	if (nFinite < 2)
		return NaN
	endif

	// Extract signs of finite residuals (-1, 0, or +1)
	Make/FREE/N=(nFinite)/I signs
	idx = 0
	for (i = 0; i < nPts; i += 1)
		if (numtype(residuals[i]) == 0)
			rv = residuals[i]
			signs[idx] = (rv > 0) ? 1 : ((rv < 0) ? -1 : 0)
			idx += 1
		endif
	endfor

	// Longest run of consecutive same-sign values
	maxRun = 1
	curRun = 1
	for (i = 1; i < nFinite; i += 1)
		if (signs[i] == signs[i-1])
			curRun += 1
		else
			curRun = 1
		endif
		maxRun = max(maxRun, curRun)
	endfor

	// C/log₂(N): ~1.0 for random noise, >1.0 for systematic mismatch
	// log₂(N) = log(N)/log(2) where log() is base-10 in Igor
	return maxRun * log(2) / log(nFinite)
End
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************

Function IN2G_ScrollButtonProc(ba) : ButtonControl
	STRUCT WMButtonAction &ba

	////IN2G_PrintDebugStatement(IrenaDebugLevel, 5,"")
	switch( ba.eventCode )
		case 2: // mouse up
			// click code here
			if(stringmatch(ba.ctrlName,"ScrollButtonUp"))
				IN2G_MoveControlsPerRequest(ba.win,60)
			endif
			if(stringmatch(ba.ctrlName,"ScrollButtonDown"))
				IN2G_MoveControlsPerRequest(ba.win, -60)
			endif			
			break
		case -1: // control being killed
			break
	endswitch

	return 0
End
//*******************************************************************
//*******************************************************************
//*******************************************************************
//*******************************************************************
