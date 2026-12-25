<#
  Base64-Poshverter.ps1 - Image to base64 converter for Windows (ps1 or ps2exe). Built on BigBlow_PoshTemplate.

  # --- Properties ---
  Title       : Base64-Poshverter
  Description : Convert images to base64 text: file, clipboard or drag and drop.
  Version     : 1.0.0					# File and product version (1 to 4 numbers)
  Product     :							# Product name (empty = Title)
  Author      :	frbigblow				# fills Company and Copyright when they are empty
  Company     :							# Publisher / company
  Copyright   :							# empty = (c) year + Author
  Trademark   :							# Legal trademarks
  Repository  : https://github.com/frbigblow/Base64-Poshverter

  # --- Files (paths relative to the script folder) ---
  Icon        :							# .ico (empty = MyScript.ico if present)
  Output      :							# exe name or path (empty = MyScript.exe)
  EmbedFiles  :							# target=source ; target=source  (extracted at startup)

  # --- Options yes / no (empty = no) ---
  NoConsole       :	yes						# no console window (GUI scripts)
  ConHost         :							# force conhost instead of Windows Terminal
  RequireAdmin    :							# ask for elevation (UAC) at startup
  DPIAware        :							# sharp display with Windows scaling
  LongPaths       :							# paths longer than 260 characters
  SupportOS       :							# declare support for recent Windows versions
  Virtualize      :							# registry/file virtualization (not with RequireAdmin)
  NoOutput        :							# no standard output
  NoError         :							# no error output
  NoVisualStyles  :							# classic Windows style (with NoConsole)
  ExitOnCancel    :							# exit when Cancel is clicked on an input prompt
  ConfigFile      :							# generate an .exe.config file
  UnicodeEncoding :							# Unicode console output
  CredentialGUI   :							# Get-Credential as a window (console mode)
  PrepareDebug    :							# data needed to debug the exe

  # --- Misc ---
  Arch        :							# x64, x86 or empty (automatic)
  Thread      : STA						# STA (default, required by WinForms) or MTA
  LCID        :							# exe language, e.g. 1033 = English, 1036 = French
 
  # --- Description ---
  Converter :
	- Open, paste or drop an image, with preview, dimensions and sizes
	- Copy the base64 text or save it as .txt, with an optional data:image/... prefix
	- Optional: minimize the window after copying or saving

  Framework (BigBlow_PoshTemplate) :
	- First launch installer, autostart, shortcuts, tray icon
	- Settings window, JSON configuration
	- Languages and themes (English and dark built in, others downloaded from GitHub)
	- Update check and automatic update from GitHub releases
	- DPI scaling, hidden console, memory trimming
	- Works as .ps1 or compiled with ps2exe (-noConsole -STA)
	
#>

# param() must be the first statement of a PowerShell script, so it sits above the EDIT ME zone.
param(
    [switch]$Relaunched,
    [switch]$Updated
)

# ######################################################################
#                               EDIT ME
# ######################################################################

# Identity (keep $Version in sync with the GitHub release tags)
$AppName     = 'Base64-Poshverter'        # program file name, window titles, release asset name
$Version     = '1.0.0'                    # x.y.z
$Author      = 'frbigblow'
$GithubOwner = 'frbigblow'
$GithubRepo  = 'Base64-Poshverter'
$RepoUrl     = "https://github.com/$GithubOwner/$GithubRepo"
$GithubBranch = 'main'                    # branch holding the lang\ and themes\ folders

# Files and Windows integration
$DataFolderName = "${AppName}Data"        # data subfolder next to the program
$RunValueName   = $AppName                # value name in HKCU\...\Run
$StartMenuName  = $AppName                # Start menu shortcut name (without .lnk)
$DesktopName    = $AppName                # desktop shortcut name (without .lnk)

# Defaults
$DefaultLang  = ''                        # '' = detect from the Windows UI language, or 'en', 'fr'...
$DefaultTheme = 'dark'                    # file name (without .json) in the themes folder
# Add a new setting here: it is loaded, type-checked and saved automatically.
$DefaultOptions = [ordered]@{
    AutoStart         = $false
    StartMenuShortcut = $false
    DesktopShortcut   = $false
    MinToTray         = $true
    MinimizeWindow    = $false
    CloseAfterStart   = $false
    CheckUpdates      = $false
    DataUriPrefix       = $false          # add data:image/...;base64, before the text
    MinimizeAfterOutput = $false          # minimize the window after copying or saving
}

# ======================================================================
#  ICONS - BASE64
#   - App icon : shortcuts (desktop / Start menu), window and taskbar
#   - Tray icon: notification area
# ======================================================================
$AppIconBase64 = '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H/9xlkf/4vLm/1vltP8136L/M96g/w9UN/8gn2//G4tg/yOzff8r2Jj/GIVa/wlAJ/8Xj2D/JNSR/yTRkTjq7tU+8+nN/1mEJ/9Sfx//Un8f/1J/H/9xlkj/4vLm/1vltP8136L/LcWN/xZvTP8XeFL/LNKV/yzamv8q1Zb/FHZP/x6qdP8l1ZP/JNaROOru0T7/8Nj/m65s/1J/H/9Sfx//Un8f/1J/H/90mkn/5PXn/1vltP8136L/M96g/zHdn/8w3J3/Ltub/yzamv8r2Jj/KdeW/yfWlf8k1pE46u7RPv/v1v/m37z/VIAh/1J/H/9Sfx//Un8f/6+9gP+RumL/5PXn/1vltP8136L/M96g/zHdn/8w3J3/Ltub/yzamv8r2Jj/KdeW/yjWljju7tE+/+7U///u1P+Jolj/Un8f/1J/H/93l0X//u7T/9bZpf+HtFb/5PXn/1vltP8136L/M96g/zHdn/8w3J3/Ltub/yzamv8r2Jj/KNaWOO7qzT7/7dL//+3S/9bTp/9Sfx//U38g/9jUqf//7dL//+3S/7LHff+6zo7/7/v0/1vltP8136L/M96g/zHdn/8w3J3/Ltub/yzamv8o1pY47urNPv/tz///7c///+3P/3eWRP+PpV3//+3P///tz///7c///ezN//3szf//8Nj/7/v0/1vltP8136L/M96g/zHdn/8w3J3/Ltub/y3amjhpaV0/QTs4/z9GP/88NjT/MjYt/zM7Mv82My//v7Gb///szf//7M3//+zN///szf//79b/7/v0/1rltP8136L/M96g/zHdn/8w3J3/LdqaONHNtD41MC//MYdm/zCRbP8taFH/LoRj/yY3L/+Cd2n//+vL///ry///68v//+vL///ry///79T/7vvz/1rls/8136L/M96g/zHdn/8y2po46urEPWBYUP8xLCz/MGBN/zKxgf8rQTf/JyMj/1FKQ///6sn//+rJ///qyf//6sn//+rJ///qyf//7tP/7vvz/1rls/8136L/M96g/zPZoDbi7M8bkIR0/zQvL/8xLi7/M6R5/y9aSP8qJib/Kycm//XgwP//6cf//+nH///px///6cf//+nH///px///7dH/7vvz/1rls/813aH+N92bFwAAAACclICtNzIy/zWWcP8zalT/MCsr/y0pKf8rJyf/yLab///oxf//6MX//+jF///oxf//6MX//+jF///oxf//7M//7vvz/2TmuKcAAAAAAAAAAFFRRxk6NjbiSVtP/0hBPv9GPzz/RD06/0I7OP+snIb//+fD///nw///58P//+fD///nw///58P//+fD//7nwv/57c+s3e7uDwAAAAAAAAAAAAAAAAAAAADb5MEd6uXAPe7mwT7u5sE+7ubBPu7mwT7u5sE+7ubBPu7mvT7q5r0+6ua9PurmvT7q5bw92+S4HQAAAAAAAAAAAAAAAP//8ADAADAAgAAQAIAAEACAABAAgAAQAIAAEACAABAAgAAQAIAAEACAABAAgAAQAIAAEACAABAAgAAQAIAAEACAABAAgAAQAMAAMAD///AAKAAAABgAAAAwAAAAAQAgAAAAAABgCQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//8BM92ZDy/fnxAv358QL9+fEC/fnxAv358QL9+fEC/fjxAfz48QH8+PEB/PjxAfz48QH8+PECLMiA8A//8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAV+GuIzXeo6c03qD0M92g/zHcnv8w3J3/Ltuc/y3amv8r2Zn/KtiX/ynXlv8n1pX/JtaT/yTVkv8j1JH/ItOP/yDSjv8e0Yz0HdGKpx7KhyIAAAAAAAAAAAAAAABymlAm7Pfu72vovP8136L/NN6h/zPdoP8x3J7/MNyd/y7bnP8t2pr/K9mZ/yrYl/8jvoP/H694/yXQj/8k1ZL/I9SR/yLTj/8eyYf/GrV5/x3Qi+ofz4cgAAAAAAAAAABWhCezf6BZ//H58/9r6Lz/Nd+i/zTeof8z3aD/Mdye/zDcnf8u25z/Ldqa/xqOYf8IOyT/C0ww/wpILf8kzY3/JNWS/yPUkf8Zomz/CD4l/x/RjP8e0IuqAAAAAJnMZgVTgSH6Un8f/3+gWf/x+fP/a+i8/zXfov803qH/M92g/zHcnv8w3J3/Ltqb/wg8JP8en23/KdSU/wc1H/8Xh1v/CD4l/wg+Jf8HOSL/BTAb/w5iP/8f0Yz2AP9/ApO6fxpSfx//Un8f/1J/H/9/oFn/8fnz/2vovP8136L/NN6h/zPdoP8x3J7/LdCU/wUuGv8ail7/JLiA/wYxHf8epnL/C0ww/x6yev8an2z/CD4l/yHPjP8g0o7/IsyZD7/pyRh+nE//Un8f/1J/H/9Sfx//f6BZ//H58/9r6Lz/Nd+i/zTeof8z3aD/L9SY/wUuGv8Ua0j/C0ct/xV2T/8q15b/ILF6/wxSNP8boW3/CD4l/yPUkf8i04//H8+PEL/pyRjLz6T/Un8f/1J/H/9Sfx//Un8f/3+gWf/x+fP/a+i8/zXfov803qH/M92g/wtFLP8gnGz/LdSX/x+hcP8q05T/KtiX/xV4UP8OWjr/CD4m/yTVkv8j1JH/H8+PEL/pyRj+8Nr/bZE8/1J/H/9Sfx//Un8f/1J/H/9/oVr/8fnz/2vovP8136L/NN6h/yOjc/8IOCL/C0Ur/w1PM/8s15j/K9mZ/yjRkv8KRCr/CD4m/ybWk/8k1ZL/H8+PEL/pyRj/8Nn/ucKO/1J/H/9Sfx//Un8f/1J/H/9Sfx//gKFa//H58/9r6Lz/Nd+i/zTeof8vzpT/KbyG/y/Ymv8u25z/Ldqa/yvZmf8ozI//JcSI/yfWlf8m1pP/H8+PEL/pyRj/8Nj/+ezR/2CILv9Sfx//Un8f/1J/H/9Sfx//Un8f/4yxY//y+/T/a+i8/zXfov803qH/M92g/zHcnv8w3J3/Ltuc/y3amv8r2Zn/KtiX/ynXlv8n1pX/H8+PEL/pyRj/79b//+/W/6e2eP9Sfx//Un8f/1J/H/9Sfx//eJhH/8nTmf+Su2b/8vv0/2vovP8136L/NN6h/zPdoP8x3J7/MNyd/y7bnP8t2pr/K9mZ/yrYl/8p15b/L9+PEL/pyRj/7tT//+7U/+/kw/9XgiT/Un8f/1J/H/9TgCD/2tas///u1P+lwXD/krtm//L79P9r6Lz/Nd+i/zTeof8z3aD/Mdye/zDcnf8u25z/Ldqa/yvZmf8q2Jf/L9+PEL/pyRj/7tL//+7S///u0v+VqmT/Un8f/1J/H/+Rp1///+7S///u0v/668z/hrFN/6XFe//4/fr/a+i8/zXfov803qH/M92g/zHcnv8w3J3/Ltuc/y3amv8r2Zn/L9+fEL/pyRj/7dD//+3Q///t0P/i2rL/U38g/1mEJ//s4b3//+3Q///t0P//7dD/6eK4/+jht///8tz/9/36/2rou/8136L/NN6h/zPdoP8x3J7/MNyd/y7bnP8t2pr/L9+fEK3WtxnGt6L/w7Sf/8O0n//Cs57/YHY7/3qGVf/Asp3/28qy///sz///7M///+zP///sz///7M////Hb//f9+v9q6Lv/Nd+i/zTeof8z3aD/Mdye/zDcnf8u25z/L9+fEJOwkxoyLi3/LTw1/yxKPf8oJCT/KUs9/yhYRf8kNy7/PTcz///szf//7M3//+zN///szf//7M3//+zN///w2v/3/fr/aui7/zXfov803qH/M92g/zHcnv8w3J3/L9+fEMnpyRhdVU7/MD84/zO8iP8vfV7/LWJN/y1yV/8oRzr/Ix8f/+jVuf//68v//+vL///ry///68v//+vL///ry///8Nn/9/35/2rou/8136L/NN6h/zPdoP8x3J7/L9+fEMfoxxeNgXP/MS0t/y8vLv8ykWz/MrCA/yo3Mf8nIyP/JSEh/7ankf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn///DX//f9+f9q6Lv/Nd+i/zTeof8z3aD/M92qD6r/qgO5q5T5NC8v/zItLf8wKyv/M6d7/zCCYv8qJib/KCQk/4R5av//6cf//+nH///px///6cf//+nH///px///6cf//+nH///v1v/3/fn/aui7/zXfov8z3aD2AP9/AgAAAADczq+xNzIy/zUwMP80gmP/NKV5/y8sK/8tKCj/KyYm/1RNRf//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//7tX/9/35/2rou/813qKrAAAAAAAAAADx6sAlSEI/8DdMQv81qHz/NDIx/zEtLf8vKyv/LSkp/y8qKv/2373//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+7T//T89+1S4bQiAAAAAAAAAAAAAAAAPDQ0akRAPr1vZ1v3dWpe/3NoXP9yZ1v/cGZa/3BlWf/p1LL//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv/858L3+efBq+/vxyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACqqqoDx+i8F8npvxi/6b8Yv+m/GL/pvxi/6b8Yv+m/GL/pvxi/6b8Yv+m/GL/pvxi/6b8Yv+m/GLzovBf///8CAAAAAAAAAAAAAAAAAAAAAP///wDgAAcAwAADAIAAAQCAAAEAgAABAIAAAQCAAAEAgAABAIAAAQCAAAEAgAABAIAAAQCAAAEAgAABAIAAAQCAAAEAgAABAIAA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oP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8r2Zn/KtiY/ynYl/8o15b/J9aV/ybVlL8AAAAAAAAAAP/w1r//8Nf///DX/4KeUf9Sfx//Un8f/1J/H/9Sfx//Un8f/1J/H/9TgCH/gKlJ/7HOkP//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8r2Zn/KtiY/ynYl/8o15b/JtaVvwAAAAAAAAAA/+7Vv//v1f//79X/z9Cj/1J/H/9Sfx//Un8f/1J/H/9Sfx//Un8f/5SqZf/w58T/d6k9/7HOkP//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8r2Zn/KtiY/ynYl/8o1pW/AAAAAAAAAAD/7tS//+7U///u1P/+7tP/cJM//1J/H/9Sfx//Un8f/1J/H/9bhSj/7uTC///u1P/X2qf/bKQw/7HOkP//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8r2Zn/KtiY/ynYlr8AAAAAAAAAAP/t0r//7tP//+7T///u0/++xI7/Un8f/1J/H/9Sfx//Un8f/626fv//7tP//+7T///u0/+zyH//a6Mv/7HOkP//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8r2Zn/KtiYvwAAAAAAAAAA/+3Rv//t0f//7dH//+3R//rqzP9jijD/Un8f/1J/H/9pjjf/+urM///t0f//7dH//+3R//3sz/+Rtlj/jLRT//z05P//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzamv8s2Zm/AAAAAAAAAAD/7NC//+3Q///t0P//7dD//+3Q/6y4ev9Sfx//Un8f/8fJlv//7dD//+3Q///t0P//7dD//+3Q//Hmwf/w5cD//+3Q///15v//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/Ltqb/yzZmb8AAAAAAAAAAP/szr//7M///+zP///sz///7M//8uTB/1mDJv99mkv//+zO///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///15f//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8v25z/LdqavwAAAAAAAAAA/+zNv//szf//7M3//+zN///szf//7M3/m61p/97XrP//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///15f//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDbnf8u2py/AAAAAAAAAAD/6sy//+vM///rzP//68z//+vM///rzP/66Mb//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z/+urN/9Pg1//n5dL//+vM///05P//////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//Mdye/zDcnb8AAAAAAAAAAP/qyr//68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL/9nh1P9Hu/n/LrX//y+1//+JzOj//+vL///04///////le7P/zbfo/8136L/NN6h/zPdoP8y3Z//MdyevwAAAAAAAAAA/+rJv6mbiP+HfG7/hnps/4R5a/+Dd2n/p5mF///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn/W8D0/y61//8utf//LrX//y61///E29n//+rJ///04v//////le7P/zbfo/8136L/NN6h/zPdoP8x3Z6/AAAAAAAAAAD66si7g3hq/zBiTv8ud1v/LWtT/ytyVv8zLiv//unH///qyP//6sj//+rI///qyP//6sj//+rI///qyP8ztv7/LrX//y61//8utf//LrX//5vR4v//6sj//+rI///04v//////le7P/zbfo/8136L/NN6h/zPdoLcAAAAAAAAAAPfpxY+1pY//Mi0t/zFcSv8xnHP/KTAs/yYiIv/dyqz//+nH///px///6cf//+nH///px///6cf//+nH/1rA8/8utf//LrX//y61//8utf//w9rX///px///6cf//+nH///z4f//////le7P/zbfo/8136L/NN2giQAAAAAAAAAA6enEMOLPsP41MDD/Mj03/zOfdf8tMC3/KiYm/6ych///6cX//+nF///pxf//6cX//+nF///pxf//6cX/2d/Q/0a7+f8utf//L7X//4jL5v//6cX//+nF///pxf//6cX//+nF///z4P//////le7P/zbeo/014aArAAAAAAAAAAAAAAAA9+fEkE1FQv82gGP/Mzs2/zEsLP8uKSn/fXFj///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT/+ufF/9Pd0P/n4sv//+jE///oxP//6MT//+jE///oxP//6MT//+jE///z3///////ne7RjQAAAAAAAAAAAAAAAAAAAAD///8Dp56JkbmokP66qZD/uaiP/7injv/Ou5///+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//ebB/vbx3pP///8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6uTAMffnwY355sC7/+bBv//mwb//5sG//+bBv//mwb//5sG//+bBv//mwb//5sG//+bBv//mwb//5sG//+bBv//mwb//5sG//+bBv//mwb//5sG/+ufBuvnnwYzq5LsxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//////gAAB/gAAAHwAAAA8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA8AAAAPgAAAH+AAAH/////8oAAAAKAAAAFAAAAABACAAAAAAAEAaAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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///C9uP/O+Cm/zbfo/8136L/NN6h/zPeoP8y3Z//Md2f/zHcnv8w3J3/L9uc/y7am/8t2pr/LNma/yvYmHAAAAAAAAAAAPLrznj/7dD//+3Q///t0P//7dD//+3Q///t0P91lUP/Un8f/1J/H/+arGj//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q//fpx//36cf//+3Q///t0f//+fH//////8L24/874Kb/Nt+j/zXfov803qH/M96g/zLdn/8x3Z//Mdye/zDcnf8v25z/Ltqb/y3amv8r2JhwAAAAAAAAAADy68x4/+zP///sz///7M///+zP///sz///7M//w8aR/1J/H/9ehiv/8uTB///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+3Q///58P//////wvbj/zvgpv8236P/Nd+i/zTeof8z3qD/Mt2f/zHdn/8x3J7/MNyd/y/bnP8u2pv/LdiacAAAAAAAAAAA8uvMeP/szv//7M7//+zO///szv//7M7//+zO//zqy/9mjDP/s7yB///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M////nw///////C9uP/O+Cm/zbfo/8136L/NN6h/zPeoP8y3Z//Md2f/zHcnv8w3J3/L9uc/y3amnAAAAAAAAAAAPLryXj/7M3//+zN///szf//7M3//+zN///szf//7M3/yMmV//zpyf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szv//+fD//////8L24/874Kb/Nt+j/zXfov803qH/M96g/zLdn/8x3Z//Mdye/zDcnf8v2ppwAAAAAAAAAADy6cl4/+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM//Poz/+o1eH/js7n/7DX3//56c3//+zN///57///////wvbj/zvgpv8236P/Nd+i/zTeof8z3qD/Mt2f/zHdn/8x3J7/L9qdcAAAAAAAAAAA8unHeP/ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL/+bk0f9Hu/n/LrX//y61//8utf//Vb/1//Lozv//68z///nv///////C9uP/O+Cm/zbfo/8136L/NN6h/zPeoP8y3Z//Md2f/y/anXAAAAAAAAAAAPLpx3jx3b//o5WD/6KUgv+hk4H/oJKA/5+Rf/+ekH7/yLef///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf9xxu7/LrX//y61//8utf//LrX//y61//+Lzef//+rJ///ry///+e///////8L24/874Kb/Nt+j/zXfov803qH/M96g/zLdn/8y3J9wAAAAAAAAAADz68dz7dm6/y8qKv8wdFn/K0k9/ypSQv8ukGr/KFtH/0lDPf//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj/N7f9/y61//8utf//LrX//y61//8utf//Ur72///qyP//6sj//+rJ///57v//////wvbj/zvgpv8236P/Nd+i/zTeof8z3qD/MduebAAAAAAAAAAA9urGVv/px/9PR0P/MDw2/zOrff8vfV7/KTEs/yYnJf8mIiH/8t6+///px///6cf//+nH///px///6cf//+nH///px///6cf//+nH/z65+/8utf//LrX//y61//8utf//LrX//1nA9P//6cf//+nH///px///6sj///ju///////C9uP/O+Cm/zbfo/8136L/NN6h/zLcoFEAAAAAAAAAAODqwRn96MX9gHVo/zItLf8wLCz/MYVl/zGbcv8pJSX/JyMj/8OxmP//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv+Iy+b/LrX//y61//8utf//LrX//y61//+j0t///+nG///pxv//6cb//+nG///qx///+O7//////8L24/874Kb/Nt+j/zTeofsw2p0VAAAAAAAAAAAAAAAA+ejErbCgi/81MDD/MzUy/zSwgP8wVUb/LCgo/yolJf+RhHP//+nF///pxf//6cX//+nF///pxf//6cX//+nF///pxf//6cX/9+bH/2/F7f8utf//LrX//y+1//+Cyuj//ejG///pxf//6cX//+nF///pxf//6cX//+nG///47f//////wvbj/zvgpv813qKmAAAAAAAAAAAAAAAAAAAAAO/nxyDZyKrvODMz/zaVb/80YU//MS0t/y8qKv8tKCj/YllP///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT/3eDO/8PZ1f/k4cz//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6cX///jt//////+99OHuNuOjHAAAAAAAAAAAAAAAAAAAAAAAAAAA7uW/PIB2aO19cWX/e3Bj/3pvYv94bWD/d2xf/4d7a///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///oxP/89+ru8vr2PQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADs7L8c+OfBpvzmwfz/58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC//zmwfz35sCm7OO/HAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADf6b8Y9ue/WPTmwXTy57948ue/ePLnv3jy57948ue/ePLnv3jy57948ue/ePLnv3jy57948ue/ePLlv3jy5b948uW/ePLlv3jy5b948uW/ePLlv3jy5b948uW/ePLlv3jy5b948ea/dPbnwVff378YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP//////AAAA//////8AAAD4AAAAHwAAAPAAAAAPAAAA4AAAAAcAAADAAAAAAwAAAMAAAAADAAAAwAAAAAMAAADAAAAAAwAAAMAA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ov8136L/NN6h/zPeoP8y3aD/Mt2f/zHcnv8w3J7/MNyd/y/bnP8u25z/Ltqb/y3amv8s2Zn/K9mZ/yvZmP8n15cgAAAAAAAAAAD/788g/+7S///u0v//7tL//+7S///u0v//7tL/9efH/1yFKf9Sfx//Un8f/1J/H/9Sfx//X4gt//Tmxv//7tL//+7S///u0v//7tL//+7S///u0v/P1Z3/a6Mv/2ujL//G05j///34///////i+/L/TOOt/zbfo/8136L/Nd+i/zTeof8z3qD/Mt2g/zLdn/8x3J7/MNye/zDcnf8v25z/Ltuc/y7am/8t2pr/LNmZ/yvZmf8n15cgAAAAAAAAAAD/788g/+3R///t0f//7dH//+3R///t0f//7dH//+3R/5+wbv9Sfx//Un8f/1J/H/9Sfx//t7+G///t0f//7dH//+3R///t0f//7dH//+3R///t0f//7dH/q8N1/6bBcP//7dH//+/V///8+P//////4vvy/0zjrf8236P/Nd+i/zXfov803qH/M96g/zLdoP8y3Z//Mdye/zDcnv8w3J3/L9uc/y7bnP8u2pv/Ldqa/yzZmf8n15cgAAAAAAAAAAD/788g/+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q/+rfuv9VgSL/Un8f/1J/H/9wkj3//OvN///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//OvM//vrzP//7dD//+3Q///v1f///Pj//////+L78v9M467/Nt+j/zXfov8136L/NN6h/zPeoP8y3aD/Mt2f/zHcnv8w3J7/MNyd/y/bnP8u25z/Ltqb/y3amv8v15cgAAAAAAAAAAD/788g/+zP///sz///7M///+zP///sz///7M///+zP///sz/+NpFr/Un8f/1J/H//Qz5///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7tT///z4///////j+/L/TOOu/zbfo/8136L/Nd+i/zTeof8z3qD/Mt2g/zLdn/8x3J7/MNye/zDcnf8v25z/Ltuc/y7am/8v15cgAAAAAAAAAAD/788g/+zO///szv//7M7//+zO///szv//7M7//+zO///szv/a1Kj/Un8f/4agVP//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+7T///8+P//////4/vy/0zjrv8236P/Nd+i/zXfov803qH/M96g/zLdoP8y3Z//Mdye/zDcnv8w3J3/L9uc/y7bnP8v15cgAAAAAAAAAAD/788g/+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3/fptL/+Xcs///7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///u0v///Pj//////+P78v9M467/Nt+j/zXfov8136L/NN6h/zPeoP8y3aD/Mt2f/zHcnv8w3J7/MNyd/y/bnP8v158gAAAAAAAAAAD/588g/+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z/8+PA///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//7dL///z4///////j+/L/TOOu/zbfo/8136L/Nd+i/zTeof8z3qD/Mt2g/zLdn/8x3J7/MNye/zDcnf8v158gAAAAAAAAAAD/58cg/+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry//06M7/lM/m/1W/9v9Ovff/fsrs/+Tk0v//68v//+3R///8+P//////4/vy/0zjrv8236P/Nd+i/zXfov803qH/M96g/zLdoP8y3Z//Mdye/zDcnv8v358gAAAAAAAAAAD/58cg/+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK//Hnzv9Rvvb/LrX//y61//8utf//LrX//zq4/P/U39X//+vK///t0P///Pf//////+P78v9M467/Nt+j/zXfov8136L/NN6h/zPeoP8y3aD/Mt2f/zHcnv8v358gAAAAAAAAAAD/58cg/+rJ/9vJrv+9rZf/vK2W/7yslv+7q5X/uquV/7qqlP+5qpP/4tCz///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ/4TL6f8utf//LrX//y61//8utf//LrX//y61//9Qvvb//+rK///qyf//7M////z3///////j+/L/TOOu/zbfo/8136L/Nd+i/zTeof8z3qD/Mt2g/zLdn/8v358gAAAAAAAAAAD358cg/+rJ/4h9bv8tKCj/LllH/yksKf8nKCb/KVhF/yhXRP8iKSX/YVhO///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ/0K6+v8utf//LrX//y61//8utf//LrX//y61//8utf//3+LR///qyf//6sn//+zO///89///////4/vy/0zjrv8236P/Nd+i/zXfov803qH/M96g/zLdoP8z3aEeAAAAAAAAAADM5cwU/+rI/7mpk/8wKyv/MXpd/zPBi/8sU0P/Ln5f/y1+X/8mODD/MCsp//3ox///6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI/zW3/f8utf//LrX//y61//8utf//LrX//y61//8utf//0t7U///qyP//6sj//+rI///szv///Pf//////+P78v9M467/Nt+j/zXfov8136L/NN6h/zPeoP822qMOAAAAAAAAAAAAAAAA+ujF5+nVtv8yLS3/MCsr/zBRQ/80xY7/Lnhb/yklJf8nIyP/JSEh/9nGqv//6cf//+nH///px///6cf//+nH///px///6cf//+nH///px///6cf//+nH/1vA8/8utf//LrX//y61//8utf//LrX//y61//8ztv7/8+bK///px///6cf//+nH///px///683///z3///////j+/L/TOOu/zbfo/8136L/Nd+i/zTeoOEAAAAAAAAAAAAAAAAAAAAA+OnFmv/pxv9NRkL/My4u/zEsLP8vNjL/NNaZ/y1WRf8pJSX/JyMj/6eYhP//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG/8DZ1/8vtf//LrX//y61//8utf//LrX//y61//+NzeX//+nG///pxv//6cb//+nG///pxv//6cb//+vM///89///////4/vy/0zjrv8236P/Nd+i/zXeoZQAAAAAAAAAAAAAAAAAAAAA7ObCKv3oxft9cmb/NjAw/zQvL/80oXf/Mo1q/y4pKf8sJyf/KiUl/3dsX///6cX//+nF///pxf//6cX//+nF///pxf//6cX//+nF///pxf//6cX//+nF///pxf+q1N3/OLj8/y61//8utf//MLb//4PK5//76Mb//+nF///pxf//6cX//+nF///pxf//6cX//+nF///ry////Pf//////+P78v9M467/Nt6j+jfjpSUAAAAAAAAAAAAAAAAAAAAAAAAAAPXoxIetnYj/ODMz/zaKaf81mXL/Mi0t/zArK/8uKir/LCgo/0dAO///6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT/8uXI/8LZ1f+619f/5uLL///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6sr///z2///////j+/L/VeWxgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAL+/vwTLvqKuPzk4/zhCPP83MjL/NTAw/zMuLv8xLCz/Lyoq/zArK//13rv//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+rK///89v/6//yvv/+/BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC/v78E9+fDhf3nwvv/58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//efC+/XqyYb///8EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOzmwir558KY++fC5v/nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB///nwf//58H//+fB//rmwOb458CY5ua8KgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANDnuRb3578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD/578g/+e/IP/nvyD3578g0Oe5FgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///////wAA////////AAD+AAAAAH8AAPgAAAAAPwAA8AAAAAAPAADgAAAAAAcAAOAAAAAABwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADAAAAAAAMAAMAAAAAAAwAAwAAAAAADAADgAAAAAAcAAOAAAAAABwAA8AAAAAAPAAD4AAAAAB8AAP4AAAAAfwAA////////AAD///////8AACgAAABAAAAAgAAAAAEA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0v//7tL//+7S///u0v//7tL//+7S///u0v//7tL/o7Nz/1J/H/9Sfx//Un8f/1J/H/9Sfx//Un8f/1J/H/9Sfx//jqVd///u0v//7tL//+7S///u0v//7tL//+7S///u0v//7tL/oL5p/2ujL/9roy//a6Mv/6zMiv////////////////+Q7s3/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y3Z//Mt2f/zHcnv8x3J7/MNyd/zDcnf8v25z/Ltuc/y7bm/8t2pv/Ldqa/yzamv8s2Zn/K9mZ/yvZmP8p15eAAAAAAAAAAAAAAAAAAAAAAP/t0YD/7tL//+7S///u0v//7tL//+7S///u0v//7tL//+7S/+3iv/9WgiP/Un8f/1J/H/9Sfx//Un8f/1J/H/9Sfx//WIMm/+vgvP//7tL//+7S///u0v//7tL//+7S///u0v//7tL//+7S//jqyv+Cr0n/a6Mv/2ujL/96qj//9fDa/////////////////5Duzf824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M92g/zLdn/8y3Z//Mdye/zHcnv8w3J3/MNyd/y/bnP8u25z/Ltub/y3am/8t2pr/LNqa/yzZmf8r2Zn/K9eXgAAAAAAAAAAAAAAAAAAAAAD/7dGA/+3R///t0f//7dH//+3R///t0f//7dH//+3R///t0f//7dH/kadg/1J/H/9Sfx//Un8f/1J/H/9Sfx//Un8f/6e1dv//7dH//+3R///t0f//7dH//+3R///t0f//7dH//+3R///t0f//7dH/5uC1/3GmNf9vpTP/3tys///t0f//9eX/////////////////kO7N/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPeoP8z3aD/Mt2f/zLdn/8x3J7/Mdye/zDcnf8w3J3/L9uc/y7bnP8u25v/Ldqb/y3amv8s2pr/LNmZ/yvZl4AAAAAAAAAAAAAAAAAAAAAA/+vPgP/t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q/97Yrv9Sfx//Un8f/1J/H/9Sfx//Un8f/2WLMv/46Mj//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P/H0ZP/xM+Q///t0P//7dD//+3Q///15f////////////////+Q7s3/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y3Z//Mt2f/zHcnv8x3J7/MNyd/zDcnf8v25z/Ltuc/y7bm/8t2pv/Ldqa/yzamv8r2ZmAAAAAAAAAAAAAAAAAAAAAAP/rz4D/7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD/f5tN/1J/H/9Sfx//Un8f/1J/H//AxY///+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD//+3Q///t0P//7dD///Xk/////////////////5Duzf824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M92g/zLdn/8y3Z//Mdye/zHcnv8w3J3/MNyd/y/bnP8u25z/Ltub/y3am/8t2pr/K9mZgAAAAAAAAAAAAAAAAAAAAAD/68+A/+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP/8zMm/9Sfx//Un8f/1J/H/93lkT//uzO///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///7M///+zP///sz///9eT/////////////////kO7N/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPeoP8z3aD/Mt2f/zLdn/8x3J7/Mdye/zDcnf8w3J3/L9uc/y7bnP8u25v/Ldqb/y3ZmYAAAAAAAAAAAAAAAAAAAAAA/+vNgP/szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv/+683/bpE7/1J/H/9TgCD/2dSn///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///05P////////////////+P7sz/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y3Z//Mt2f/zHcnv8x3J7/MNyd/zDcnf8v25z/Ltuc/y7bm/8t2ZuAAAAAAAAAAAAAAAAAAAAAAP/rzYD/7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO/7vBiP9Sfx//kKZd///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7//+zO///szv//7M7///Tj/////////////////4/uzP824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M92g/zLdn/8y3Z//Mdye/zHcnv8w3J3/MNyd/y/bnP8u25z/LdmbgAAAAAAAAAAAAAAAAAAAAAD/682A/+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf/56Mf/aI01/+zfuv//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//7M3//+zN///szf//9OP/////////////////j+7M/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPeoP8z3aD/Mt2f/zLdn/8x3J7/Mdye/zDcnf8w3J3/L9uc/y3bm4AAAAAAAAAAAAAAAAAAAAAA/+vLgP/rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM/+ndtv//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///04/////////////////+P7sz/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y3Z//Mt2f/zHcnv8x3J7/MNyd/zDcnf8v25uAAAAAAAAAAAAAAAAAAAAAAP/ry4D/68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM///rzP//68z//+vM/+bk0v+v1uD/nNHk/6/W3//m5NL//+vM///rzP//68z///Ti/////////////////4/uzP824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M92g/zLdn/8y3Z//Mdye/zHcnv8w3J3/L9udgAAAAAAAAAAAAAAAAAAAAAD/6cuA/+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v//+vL///ry///68v/+enM/4bM6f8wtv7/LrX//y61//8utf//MLb+/4bM6f/56cz//+vL///ry///9OL/////////////////j+7M/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPeoP8z3aD/Mt2f/zLdn/8x3J7/Mdye/y/bnYAAAAAAAAAAAAAAAAAAAAAA/+nJgP/ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//+vK///ryv//68r//urL/2zF7/8utf//LrX//y61//8utf//LrX//y61//8utf//bMXv//7qy///68r//+vK///04v////////////////+P7sz/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y3Z//Mt2f/zHcnv8v252AAAAAAAAAAAAAAAAAAAAAAP/pyYD/6sr/+ubG/+vYuv/r2Lr/69i6/+vXuv/r17r/6te6/+rXuv/q17r/6te5/+vXuv/+6sn//+rK///qyv//6sr//+rK///qyv//6sr//+rK///qyv//6sr//+rK///qyv//6sr//+rK///qyv//6sr//+rK/7DW3v8utf//LrX//y61//8utf//LrX//y61//8utf//LrX//y61//+w1t7//+rK///qyv//6sr///Ph/////////////////4/uzP824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M92g/zLdn/8y3Z//MdudgAAAAAAAAAAAAAAAAAAAAAD/6cmA/+rJ/5qMfP8tKCj/Kycn/yomJv8oJCT/JyMj/yYiIv8kICD/Ix8f/yEeHv8gHBz/mYx6///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf//6sn//+rJ///qyf9ewfP/LrX//y61//8utf//LrX//y61//8utf//LrX//y61//8utf//XsLy///qyf//6sn//+rJ///qyf//8+H/////////////////j+7M/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPeoP8z3aD/Mt2f/zHbn4AAAAAAAAAAAAAAAAAAAAAA+OrIfv/qyP+/r5j/Lyoq/y0wLf8zvIj/LVlH/yklJf8sZU7/MKl7/zCoev8rfF3/Ih4e/1xUSv//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj/OLj8/y61//8utf//LrX//y61//8utf//LrX//y61//8utf//LrX//zi4/P//6sj//+rI///qyP//6sj//+rI///z4f////////////////+P7sz/NuCj/zbfo/8136L/Nd+i/zTeof803qH/M96g/zPdoP8y2556AAAAAAAAAAAAAAAAAAAAAPXrx2n/6sj/7tq7/zEsLP8vKyv/MXZb/zXenv8wjmr/Kz82/yxbSP8rWkf/KEE2/yQgIP8tKCf//OfF///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI///qyP//6sj//+rI/ze3/f8utf//LrX//y61//8utf//LrX//y61//8utf//LrX//y61//83t/3//+rI///qyP//6sj//+rI///qyP//6sj///Pg/////////////////4/uzP824KP/Nt+j/zXfov8136L/NN6h/zTeof8z3qD/M9ueZAAAAAAAAAAAAAAAAAAAAADy7sc8/+nH///px/9SSkX/MSws/zArK/8wST7/NMSN/zPAiv8rQzj/KCQk/ycjI/8mIiL/JCAg/9TBpv//6cf//+nH///px///6cf//+nH///px///6cf//+nH///px///6cf//+nH///px///6cf//+nH///px/9gwfL/LrX//y61//8utf//LrX//y61//8utf//LrX//y61//8utf//YMHy///px///6cf//+nH///px///6cf//+nH///px///8+D/////////////////j+7M/zbgo/8236P/Nd+i/zXfov803qH/NN6h/zPdoDYAAAAAAAAAAAAAAAAAAAAA1P/UBvzoxvD/6cb/gnZp/zMuLv8yLS3/MCws/y8wLv8yl3D/Nd2d/y1XRv8pJSX/KCMj/yYiIv+ik4D//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb/sNXc/y61//8utf//LrX//y61//8utf//LrX//y61//8utf//LrX//7DV3P//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///z4P////////////////+P7sz/NuCj/zbfo/8136L/Nd+i/zPeouw/v38EAAAAAAAAAAAAAAAAAAAAAAAAAAD46cWX/+nG/7KijP81MDD/NC8v/zItLf8xLCz/MXdc/zXbnP8uSz//Kycn/yklJf8oJCT/cGZa///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG//3pxv9sxO7/LrX//y61//8utf//LrX//y61//8utf//LrX//23F7v/+6cb//+nG///pxv//6cb//+nG///pxv//6cb//+nG///pxv//6cb///Pf/////////////////4/uzP824KP/Nt+j/zXfov8036GRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6OjDIvzoxPjgzK7/NzIy/zYwMP80Ly//M25X/zXenv8xWUj/Lioq/y0oKP8rJyf/KiYm/0A6Nv//6MX//+jF///oxf//6MX//+jF///oxf//6MX//+jF///oxf//6MX//+jF///oxf//6MX//+jF///oxf//6MX/+OfH/4DJ6P8wtf//LrX//y61//8utf//MLX//4DJ6P/458f//+jF///oxf//6MX//+jF///oxf//6MX//+jF///oxf//6MX//+jF///oxf//89//////////////////j+7M/zbgo/8236P1M92hHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD26MV8/ufE/0lCP/84MjL/NmNQ/zXfn/80ZFD/Mi0t/zAsLP8vKir/LSkp/ywnJ/8qJib/5dCx///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT/5uLL/63U2/+b0OD/rdTb/+biy///6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///y3v////////////////+P7sz/Nt6idgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAqv+qA/nnwrV3bGH/OjQ0/zdhUP82aFT/NTAw/zQvL/8yLS3/MSws/y8rK/8uKSn/LCgo/7SkjP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT//+jE///oxP//6MT///Le////////////9//8tH///wIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADl5cwKtqmRtn9zZv99cmX/fXFk/3xwY/97b2L/em5i/3ltYf94bGD/d2xf/3ZrXv/Kt5z//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///6MP//+jD///ow///8t7/+v36ueX//woAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wP05sB//OfB+f/nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv/958L49ObAfqr/qgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOnpxCP458CX/OfC8P/nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC///nwv//58L//+fC//vnwfD458GW6eG9IwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALbatgfu5b889ea/aPbmwH7/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD/58GA/+fBgP/nwYD25sB+8ua/aO7lvzy22rYHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA///////////////////////8AAAAAD///4AAAAAAAf//AAAAAAAA//wAAAAAAAA/+AAAAAAAAB/4AAAAAAAAH/AAAAAAAAAP4AAAAAAAAAfgAAAAAAAAB+AAAAAAAAAH4AAAAAAAAAfgAAAAAAAAB8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA8AAAAAAAAADwAAAAAAAAAPAAAAAAAAAA+AAAAAAAAAH4AAAAAAAAAfgAAAAAAAAB+AAAAAAAAAH4AAAAAAAAAfwAAAAAAAAD/gAAAAAAAAf+AAAAAAAAB/8AAAAAAAAP/8AAAAAAAD//4AAAAAAAf///AAAAAA///////////////////////+JUE5HDQoaCgAAAA1JSERSAAABAAAAAQAIBgAAAFxyqGYAADR1SURBVHja7Z15fBvlnf8/z+iwJd92HOd2Locc5CIJN6ShBbKBpQcUSrfb7vaCbrelv90SGmi3S2n319Jtf7SUchQIECiQA3LfCUmchJDEsRMnju04dnxf8qHDujXP7w/HjmzL0sxoRpqRns+LYNmSZh6N5v39fJ8bYGJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJi0q6IVgu+07IzMz0wd36AN80CzFMJAnMJ0gpAfGMBPo9SZIAajYQYCPuamaSKUh+l8HgJ4e2AvotA30HhaiMwVPhhqye8p9rdV1y+atY/21gAUFCbOzdn5ASW3UVp+krAcCuofj6Dm0kN4nkfBfGVU+o5Dth322ylB78050t2FgCi1NbmreYMctODHMl4CNCvBAxGdrsxqT5rgNcL6tsVgG1THz296YGJDzhZABChA00Xr9Ppxj1BYP46YMxitxSTdqsQXislzvf4QNufPz9pThULAGF0qK3uFo4f8wyFaRUhOpbeMyVQIAhQCtcOH9/2P3dPKvqUBYAh4F+eT+jY5wnSVmq4XZKJSVAFgcKx00uaf3b3uDnlSR0APukpzebc038Dan6cED3Hbg6m5MkI/DxPHa/4TZefvjt3qTXpAsDhlpYHgdyXCEkpYLcDU/IGAnebHz0//PyECR8lRQDYd/l0ltE88y8EWd8AAUCvliIePxHHc7Of7LsPKgvP965zplT9+6oxN9sSNgAcaK9daOAnbARJmcnuA/aTffdDf/K8qyZF1/XQzQWTzyZcADjS1vYokPc6gd7MEj8mppHKSQGuywy4PdT9WLo+/Z2ECQBH2izPEJrz6+qyElw4eQwet/Nq/QdBsXjgIQ3+y8jXXH1MR75oyKsAKvI1/XG4YFIh7vrK15FiMrE7kilmyk0BZmcBHOm/E+1+23NZhqz/Uvq8eqVPUNzW+Scg78d7P1iLPe+/GRK88I/piEAw9DENYjzSY2Hnbbxche//1/PsrmSKOfwDrpypz/yF3eMYm5GS/riS51a06+1IW9dfgDE/7mhqwN4P1kaAfLTHoYCnIoCnIgJN/+NL50rYXckUM/jnBMEfrHRj2mMOn/VlTQaA4jbL8wS5PwSAqtKTg+AKg3wk8JSGhpxSGhL4/r8jzGM67PG18xZMLGR3JlPM4CdhKuJp+szH+3xtz2sqABxt73qSIO/JgXTmysXyUWEbAJsQikkLKApvoOC4ocAPDwjBkAcHhGDIQ2cAVFAGMOP6RUMaSNjPxPwZz3MLgX9AZn3Bkw5v+0810QZwuKXlQcpn/Y6Qax+2tuJcxHr9qqd4FN3W//hKCbDlOYKAT5k6fqTMo2j+YgYJCwKqgH9AJkPe8zZ3Y21m6mRZBwzJmgEcsVyZy3Fj3g6eyNPd0QZrV0dY8PKn00H4AWDqEmDVkxSEu/baSOm/sDQ/fBYCUBBCBjMAJia5lZMCzMkWB38/qDqSos9+Z1vjo0WqDADn28+nE9/YjwkMacF/r6s4FwK2oeBROvJ4RbcB9zxxLTWPlP5H0+gXHJTGF86AOT2D3alMysEv4b0B6sWxrp+n9QZq16+tW56qugDQQ6e8SIhp1vC/110sR6RW/o7LwNldI4857wvAXY8TRYEf3thYtGAxu1OZVAf/kc7VaHGdAAEW6TnX71TVBnCkpeUhgox/CfXcQP0/Uj/+gZcIUkwUsz839P2LHwA8TqD4raFgR98eELoNYOb1LAAIdg/ejcy+s8i0l8DsqoHJ0wCDvwt6vwMA4Nenw6fPgytlCpymmbBlLIE9bSECXCqDXwL8g20WPH70Tt3Nu7457cTuaMsW9UjAT3pKs/XuuZUcMY6Y1edy9mHNI/eC5wMRgkD/Y04HPPBzYMZNI89z6G88Tm6kijT6BT9+/sO9GDthEqM7jLLsJzDWsgV5vQfB8W5R7+U5E7qyV6BjzJdgzbgpKeCfLRF+nvpwpPNnaHYdC/EcrUdq1rxvjt/XF9cqgMEz/Teh4AeAK5XnBcB/rY4f8FNs+x+KxnMjj/W573FYuIrInvIHP87Ky2fwh7uZrUewsPJRzKt+DPndO0XD3581uJDfvRPzqr+PhRcfRY61mMEvEv7+xmoUUndv1EOFowoAxV3180DNow5VrAuZ/o8cyRfcyu/3Ah/9N4/WEKun3fNjDnNXkKha+YePLwh+XDSfpf+hZPLUY+6lH2BOzY+Q1lch23HTnBWYU/PvmHvpBzB56hn8AuCnQXNlOJAn3qpeMiN+GYA/93nC6TmQq5WJYf9qK84JAG9kK7/XCWz8eQCWK0O7BwgB7lutQ9EtRIYMIEQD4PzFGO2zJOu//O7tWHDxa8i2HVcMlmzbcSy4+DXkd29PiGumpPMPe5jCGXS/iUsAKG6ru5mjaatG/SCBAOoqzwvKAEI9dtmAD9cE0NsyNAhwOuCLP9djykIuauCHn7do/g3M7oNU2PQCiuqegS6g/KrWuoATRXXPoLDpT9p2fqPyzj9suuzDb12+aUHMAwAh+U+HG83QVHsJXrcrqrH8ji7gg58FYLcMPbbeCDz0nB4TZkNEyh8+CzGmpGLqrDmM+quaUf8cJratjfl5J7a9iRn1v2bwh3f+4KyYEMKviWkA+KS5cjahqfeHy4RqL5yVZSx/byvFB0/54Rq2bKLRBDzyf40YOx2yZADT58yHTq9nWT+AwuYXUdC5MW4gFXRuQGHzi5q6ZjF3/sFnAYA+tLbupqkxCwBGfcETkdbtv9b/H/303a4GHh+s8cEzLBNNzQAefd6I3IlEAOSjNzz2DwBi6T8AjOnejYmtr8e9HBNbX8eY7t2auGbxcP7ghXMIIXodz/9bTALA8YbjJlDz1yO97vKwDCDasfxt1TzWP+OD3zusJTmH4P7VBkGt/KM3PAKzWACAyV2P6fXPqqY80+t/hVRPg+rhvy5uzh/0F45+8zRdYlA8ABDT9AcJMWaGe01Xeyt6LR2jwCZ9LH9+IQnZ7JA3hUhq9Bt4TAhBERsBiGn1v45Jg5/whsE+TL/yXNLBL9T5h3AJUlBeg/sUDwCUz3ww0mtqL5yNKuUf/jg1A3joV3qs/IkeuhAx7sKBgMiehqHnnThtJswZyT0BKK9nH7LsJ1VXriz7SeT17GfOHwb+wSCgI19VNAAc7dycQalulbj0P7oVe6Ys5PDdvxkx6zZdyHOd3e3Hvr96EKmVP9x5Zy1M9vSfYlLr31Rbukmtr6lqwzg1OX+QuwGg94udKShqMhDBzZ/niDHiFt0158VkAKFdn9MBd3xLj1se1YVM+z19FDv/6MX5A/5RUn4ILsN1C5Yk9Y6E2dZjMDurVFs+s7MK2dZj6M26Lf7XSkHnjwb+/jWtSSbh+24HsF+RAICA6Z5In9zldKDlyuWoVuzJHk/wxaf1mDAndILSdIHHx8950NvGjwr28OXEQ7U9DJw32RsA87u2aqCMm+MeAHJSgFlZ6nP+YYvm361cACCGiN9AbUV50AQg8RnA9XdzWPljA4zmUO0PQPE6H4rf8YIPyLNUeM6YfIydMDlp4ed4N3J6D6m+nDm9R8DxbvBxmkqcbVQGfioj/Ff/eIcibQAnLDszCdXPj1j/D5v+j97oZzQDX1yjxwM/Cw2/tZ3i7SfcOLw2FPzSxxrMWrAkqd0/03EGHO/RRKDKcJQlFPyQHX4AwBIx7QCCMwA+MHc+IYaI16DmQpnolH/CHIIvPm1A9vjQh7/wiR87/+CF2yEG8pHnCvXa6xYmeQCwn9ZMWbPsJ2HNvDku8HNEXvipMvCDEGKkcM4GUCZvAKCpc3Qcwu5wyAcCqLt4XjCkhAA3P6rDnd/SgwvRyO91Abv/7MHZXaEa+qSl/MODw2D9P0l3yDS5ajQTAEyumpjuDJqdAszKlB9+hZx/8N3UH7hO9gCgIxnTyMBFG+Vn4+UqeAYnAIV3/YwxBA+sCZ7VN1QtlTw+/rUH3U28rMAPqXakmDDturnXehmS8Gequ0EzASDV3QAi5+cP81yWQvBTBeEfOCBHOMErBwsOABS+6yNdi8vnhaX/s27ncN9/GpCaEfIz4vj7Phx60wvePxTmtBwCvbH/W6KgVz8vCbpwBKAUThuFp2+09P9aBjFj3gLo9Hokswz+Hu2UNRCbsmYZten8g2UAnSV7AOBgnhjpNZdGNAAO330X+MIP9Vj25dCDeuwWis2/8eBK6dBlxAgHPPKbVMy6VVhxKQ/sfdmFo++5wwai69j4f+j4Pu2UNQbDlLONQJFGnX+QVYIZwrkWnAF4CiIHgPAZwLQl3KjwVx0N4LXvuEbADwCTr+cEww8AhAM+/z0TOB3CrhQ0e+FSMGlJVJPwK17nH3YqCmQpUAVAZrjrYmlrGZwANNoSXaFSfp8H2PeSFyVb/aPW8W2dFDwPcCIGLtu7eAT8dNQMgBDChgADCHBm6HmrRsqaxpw/XEC85r3psgcAQnSmcM/XnC+L2PhW81kAtk49MvP7r3J7DY+PnvPAUh+qoe/a4+7mADY968SSB4whg8DwCOhxUhx4zRk2/Z80fRbSMjKTPgD49dnQ+60aKWuWpuCPVZ0/xPEz5A8AMIQdBHCpvDTi7ruePuCNx9yYd5cOAR9QtssPv1dYt96Fg36cP+Ab8XepewPMXrQ0qcf/D8idWohUd71GyjpV9u8sK5Gcf+DYRIkMIMJLBzKASMty9fVQnNzkj9h9J2Ys//CAEPz+0QLC7EVLGP0AXKaZyO49opGyztAE/PFz/oFJQTAK/Ryy7A3ocvahqbYm6nX5wy0VHipQBE8bDoZ8dPhZA+Bw2TKWJWVZs4xAURQj/IotT8s+nz9q55dwHWQJAH02K3ieHxU2qct0S1tEhEYsw4y581EwcTKjH4AjYxF4LkX15eS5FDgyFsnr/JAOf5OzOObOT2WGX7YAMGbcBMxdcqOMwItZRCTSjkBDs5C8gnF44rk/MvKvKsCZ0Zt9p+rL2Zu9HAHOHPVxoh3bPxr8WnN+0W0AkfSfz7+MkuID6LV0BtfERyk/DflBgq5H+NpPuAswvO0g6EFewTgsuf0uGFNTGflBsoz5EnK796m+jHLAXxTFrL54Ob9S8IsKAJEuml6vx00r7mU0aVDWrNvgNBfB7LykyvK5zEWwZt0aVQ9AthGYqQD8cW3tl+Hacuz2ZwIIWiY8rtrSNU/4AaLZyT47RRn41VnnpxAzYpIFACYAQE/OF2DLvFF15bJl3YyenM9HB3+mVPj9mqzzi8kMhAcAtmdWwv+rL3wGvM6sGvh5nRn1U56W/Hmig9+HYsuaEPDToW1YYuC/2qVNI/h+NM5PRUYAlgEwDcptmoorhc+opjxXCn8Ot6lQep0/M7plvEI7fzibDQ9/JN+mYa08UuCAaPhZAGAaoa4x96Nt/L/GvRyt4/8VXWPuixv8Iwf50FF6rwQ6f1g2o4NfUu5/VbL1AjAljpomPwFdwI78jvjsENw59qtonvyEpHsu2wjMyFRi9V71Or9U+EUFAKZkEkH91F/Ar8/G+JbY7hTcOuG7aJ70I8nOP0MR55cOP1UQfkQJPwsATGHVPOlHcJtmoPDKc+AUXo2H15lRP/UX6MpbpSL4tej84qIBawNgCt8mkLcKFfPehz1TuUlD9swbUTHv/bjAH6BeHO58KqHq/GJCAMsAmCLKnToVVbNfR273Hoxvfk22pcRdpplonfh9dOdKH0EaLfxHOlejxXUiYZxfbG2ABQAmwerOvRfdufcg0/opxli2Ibv3kOiqAa8zoSfnLnTn3Q9r1i2IaoSfIvBrt84vpSmA9QIwiRSBPetW2LNuBeG9SO87iwzbKZicNUjxNMDg64Iu4OiHTJcOnyEPnpQpcJqL4MhcCkfaAtCr04+juaeymPNH5fwsA2CKWpQzwp6xDPYYLyqSxZw/audnAYBJk2LOL4/zswDAxOBPVOenlAUAJgZ/Ujo/VWocQAJtiFndXo3ShtKE/GyJ+FM550+wfn4qvlogrhcgQW6orWe2orG7EQu/vgC6gX3JGWyq/JnJnF+U84ttE0i6kYDt1nZ8VvcZmnqasLt8D8ut1Zz2G5SCnzl/0gaAHWd3DC5h/uHJD+FwOxhpKoV/ugLwIwr4lXZ+OqrzU0XgT7oA0Ofpw/6KA4O/O9wOfPDZh4y2JIGfCk2/k8D5kzIA7Du/D26fe8jf9pzfg6buJkZdsjj/KC6bbM6fdAEgwAew89yukH9fe/QtRl6yOL/YNfw06fwKjAPQ+lyAY5eOweKwhHyutL4UJVdKsHQq2zA0Xso0AtMzksv5Marzxwb+pMoAtpZuC/v820ffgZ/3MxITCP5kdX7KAsBQnW8+j9rO2rCvaeppwq5zuxmNzPk1Wudn4wBG1ZYz2wS97sOT62Fz2RmVGoB/YBkv5vwh4Gf7AgQ7ezNK6ksEvbbP04cPPvuAkakZ+I8z548C/qQIANvLtg/ZgjyS9l7Yi8buRgCJP9pWy/CHXsCTOb9YCQ4AWtztyuay4ZPKQ+LqlTyPN468mRRD7ePxL0sh+JnzCwopyZUB7C7fA6/fK/p9ZxvP4WTdaZanK+D805jzK+z8SnYDasjefAEfdpVLb9V/6+hb/d2CbFaeLD+Vgp85v3T4xQUAjd1wh6qOoNfZKzkAtPS2YsfZnQxeFcMfzRbdiez8ST8OgFIaceCPEK0/tRFWp43l7tGk/QaVOX9E99e28ys6DkArxlPWUDbYkh+N+jx9+PuJ9xO6F0DJcygFfzTOH34dv+RxftEBQEs39+YzW2VzsH0X9qOusz5hewG0Bn+0zq8U/Fpz/oStAtRZruBcY7lsx+MpjzeK32S5vMi0fypzflU7f8IGgK2l2yLdCqJV3nQeJy5/xsiOI/zM+cXAn6TjALr7enCk+qgix1579G34Aok1W7C46QQ+aTgmH/xG5vzxd/4kng684+xO+BWCtM3ajm1l2xPmWrU62vFuxQa8W7EBNT118sCfzpxfFc6v1GQgNTdoeXwe7Dm/T1FoNpzahF6nVfMNgN6AFy+eeR1uvwd+3o8XS19Hr9sq+ZhKwa+c8yNhnZ9ShcYBqP2m3n/xIOxuZafyOr1OvPfp3zUNPwHw9oX1aHa0Dn6uXrcVfyl9A4GrC6KIOVaG5pw/xLuT0PkTqgrAUz5m6fn+ioOo7azT7LU63PgpjjaNnEN/qacW6yo2iDpWhgadH1HAn0jOn1AB4GTdabT2tsUs2LxRvFaT16nR3hIW8k8ajgluFMwwaNP5KXP+xAsAcg78EaLypgs4XvOppq6RO+DBX0rfgDcQfnbkuooNuBShUTBDc/38yeb8SdQNWN1+CRUtF2N+3rVH18EX8GnmOr1Z/ne0Otojvm6wUdBjjSn8zPnlcn4FdwcmKvy5RYZJP1LUbmvH1qvtDuQqDWr9ebDhKE60lAj+bL1uK1488wb81D/kWjPnTxznFx0A1Ah/h70zrqn4+pMbB6ccqxX+K7ZGvFexUfRnu9RTi3UXNigOP3N++Z0/aaYDby3bgcDVjT7jIZfPjXeOv6fa6+P0ufCXM2/AJ3G/g4FGwQw9UMicXxPOnzTLgjs9Tuy7sD/u5Thw8RPUdNSq8hq9fu49dDgtUR3jcs8FReBnzh9f59d8ANhzfj+cXlfcy0Epxd8Oq2+24J66T3CqrSyqY9w2YS5+f8e3mfMnoPNrOgAE+AC2nd2hmvJUtFzE0erjqilPbW89PqjcEjX8/2/592HU6WWFnzm/OpxfUgBQy3DWY5c+RafdoqqgtPbYOviurkAcz+vT5+vrb8GPYp9DpeBnzh8j56cKjANQ01j2j2M88EeIOmwd+PjM1rheFwrg1bJ3YXF1M+dPVuenCT4d+HxzBWo6LquybBtPf4wuR3fczr+jdj9KO8pVBz9zfvU5v2YDwOY4DfwRov5uwb/H5dxV3ZexoXKr6uBnzh9750/YcQDNvS34rPaUqst4sPIQqttrYnpOu9eBl0rXIkB5VcGvTuePbPFadv6EHgewpVTcRp/xUH+3YOxmC1JQ/LXsbXS7e+MDv2WNppx/8Pkkd35JASCeDVx2twMHLh7SRKC62FqJI9VHY3JdttbsRXnnxbjAX2x5Gs3Oo5pyfsqcX1oAiHfr/85ze+DxeTSTraw9ug4ev1fR63KhqxqbqnfEDf4mZzFzflU6f4JNB/YFfNh+bpeWaivotFuwqWSLYse3emx4qfQt8BLq/XdMnKcI/Mz51eD8Cbg78KGqo+jp64HWtKlk87VuQRmvCU95vFT2Nqwe8fsW3jnxevxx+feY8ye584sPAHHcwG6zCgf+CJHb58baY+tkvyabqnfigqVKEvx/WP5dGDjm/Mnu/JqpApxpOIsrXQ3Qqg5VFaOq9ZJsxyvvrMSWy3tUA7/2nB8J7fwUCi4LHo9/WnX/a98bxWtH1gKURn0tely9+GvZ26K7Qj83eT7+sPx7zPkjOWWiOL9SG4PEWlcsDThTfxZaV2VrFT6pKo7qGAHK48XStbB5xO19sHzSfPz+ju/CwOkkwO8PC7+qnV8IwOJCeRSvis3YlYRbD+Dj0q2yb/QZL7117F24o+jG3FC1DVXdl0XD/793SoW/f4RfrOGHuC09QsNNMerWP6MmBWHdn45Mr6nQwEJDGbkw96d0SLkiZg5UfBRQbQDo6evBocqjSBRZ7F3YWLJZ0ntL2y9g2+X9MYe/2XU0/s5PRcIv9nl6LWugQt8bK/gFBkoavoDaDADbzu7W1LLbQrTp9GbR6xh0uXrw8tl3RNX75YH/WHI4v4AyxRN+wc4vsSKgygDg8Xmw49weJJo8fi/WHn1XRL0/gD+feRMOb19Cw8+cP/bOr+oAsP/iIcU3+oyXDlcfRWVrtaDXvn9xS8RdepjzS3D+iEp85xcdAGLV7QdKsbl0OxJVlFK8cugNAOG7BU+3ncOu2oMxgT9Avcnj/EHlSlTn1/R6ACdqT6G5pwWJrOr2GhyoODzq8x3OLrx69l3BX2T08K9OHuenNKGdX/PrAXx8ZhuSQW8dfy9kt6Cf9+OFkjfQ53PGDP4W14mkcf5IACeL86syAFxqv4zy5oqkCABdjm6sP/XRiL+vq/gIddaGhIU/3s6vVvhj7fyqDAAfaXzYr5TP227rHPz9s9ZS7L1yRNB775h4PX5/53eY8zPnT4z1ADrtFhRf+jSpAkB/t+A6AEBbXwdePfueYPj/sPy7MEoY28+cP9GdX1wuIPgOGtiVF1SZn1vKdiLAB5BsOlx9DCsX3I0P63bA5XcnJPw0yqW7mfOLhJ8qEACUnPfv9Liwq3wfklXP7nweqROymPOHc/4Eg5+qAH7VVAF2X9gPp9eZtAHA7XTCa3clpPOzOn/snV9T4wB4nseW0h1IdrktNlCeMudndf6Ywa+KAFB86dMhLeHJKj7Aw9PjiBn8SFLnB3N+dQWAj5Jk4I8QeXr7wPsDMXH+mK3kozLnp3GCP7bOr9DuwHL/u9Bciaq2S4z8wfuFwmWxMednzh8T+AExvQAKSMl187Uqn8ONW/Jmsdb+BKrzqxX+uAaAlt42nKg9zYgfphWzluBP9/xAc84fzmHV5/wiAE1Q5497APi4dLukXW0SHf5XH3kSRp2BOb+izq88/PF0fqr2AGB3O7D3wkFGfAzgZ86fXM6vWDegnAMAd5zbG9UKuQx+4c7PWvtj7/xUI/CLzgDkgN/H+7G1bBejnjk/c/44wx+XKsChyqPo6utm5EcJP099KO5cw+r8rM4f4rBUvQFgExv4Iwv8o63hx5w/2Z1fqXEAJPqb/kz9OdR2XmHwKwQ/c37m/KquAmws2crgZ87PnF8Fzj+gmPUCNHQ1oaS+jMGvkPOz1v7YO78qWvvpyA+i2DiAaILAppJtore1ZvBry/k9Lh6WZjd6On3wuXl43Tx4nkJvIDCadEjP1iMn34DssQYQEkfnpwJTdw06v1jCYlIF6HFaceDiYQZ/gtX5fR4eVaftqC61o7bcgd5OH4TEeGMKh3HTUjGpyITrlmZg6lwzOB2JXZ0/CviDn3Pa/Cg/ahdE3vCnCQGW/UOWrHV+xccBSNXWst3wJthGn8ns/B1NHpzY1YWyw71w94lfx9Hr4dFQ6URDpRPHt3UhM0+PZXfn4saVOTBn6DTj/Lvf7MSF4w5pdW8dwbJ/yIyb88csAHj9Xmw7u5vBnwDO7+j1Yf8H7Ti9rwc8L191ztblx4EPOnBsWxc+/2g+blqZO6zXSV3ODwBVpxyS4Q+T/cvg/CqbDry34hCsLhuDX+POX3HSik0vNsHlUG7lZndfADteb8OlUgce+slEpJp1qnR+d18Au17vjD38Mjr/YCYi9IVSFvyglOKjM9sZ/DI6f6xb+3meYvsbLXj3t/WKwh+s6hIHXn/6Cuw9vsGSRdXaH6XzD39+3zsW2Hv8snxW+Vr7KVS3PfjJujNo7G5m8GvA+UOt5MMHKD78YwOOb7dEbzUi1dHowdu/aoDbyY/i/AJ6Cqj8/fy15/pQdsgWW/gVcP6YBIANSTbwJ5Gcn1KK9S80oPyYNW7Xs6PBg4/+3DyqucXa+b3uAHa81qlAMJTX+cX0tisWAC511OJs43kGvwadHwAOberAuaPWuF/XylMOlOzvkdX5KaT18x98vwu9Hb7YwS/B+alaNgbZVLKNwa9B5weAqjM27P97u2qu7953OtFn88vm/BDp/ABFQ6Ubp3dbYwe/ws6vaADotHfhUNUxBr8Gnd/tDODjvzZDTYM23c4AjmyyxM35/T6K7a90yHxNlHR+BaYDi5kMuLlsJ/xJsNHniqLEG+G399022Lqkp7mTikyYd0smxk1LhSlNB5+Hh9XiQ0OVE+eP2+C0SbsvSvZbsfyhMTBl6BRz/tHee2RDN7pavIrdR9H280uFX1QAGIwCEXb5dXnd2HEu8Tf6XD5zMV5JwBF+n+2RtlhL7jgjHnh8AmYsSAtZroV3ZuHebxbgk/WdOLalS7Sb+jw8Svb34vYv54V2foR3fvGV5f7nW2s9+HRbb2zgj6Hzi68CCJz5s/P8ATg8fQkP/2tfewopeg3X+UNM7Plkfceo+xOG04wFafi3P8wYFf6B0xlSONzzzwX4yo8ngEhYX+LsYVvM6vwAEPBTbHu5A3wg8jXhOBId/FHX+RWeDixEAZ7Hx2d2MPi1UOcfduyeDi/OSejymzLbjG88U4gUExcW/mAtvDMbt30xT3zbUpMH7fUexev8Azq+pefq+SJr5g0mhdsEIDv8sgeAYzUn0WptZ/BrzPkB4PS+HtHun5qmw9d+Ohl6AxEM/8B5VzySj/Rs8SPRq0scijt/f7DxonhTj6AyzVqahpxxBuncy+z8cdsXYMPpLQx+DdX5B37lAxQlB8TX/b/w9bHIyNWLhh8ADEaCZfdk45P1ltDBxcwhd7wRueOMyB1vQN54I3ILDBgzyRh1nT9S4OB5YNvLHQj4BaT+OoK7/ikXJ7ZKbSeQ1/kVWw8gUg3nQksVKlqrGfwinV8p+CFiMY/acofose05BUYsuydHEvwDz827NRNVJQ7kjjP2Az7ecBV4I9Iyw7T20+icP9x7KYCTO3rRfMkt6DosW5mJvAmGoUOWBbMvb2s/lRAGZMsANiTowJ9Edv4BXTxpF/3Zbrkv99oiHiLgD1b+pBQ89rtpkGtWH5UB/p42Hw6t7xJ0DdKzdbjjoRyAAj5PdIME5HP+OEwHbultx7Gazxj8GnP+AVWeEje5RacnWLg8S7Lzj/ZCpUf4RTw2Bba/2iEY5ru/lTfY+On18DLBL4Pz0xgHgI9KdyDA8wx+jTk/AHQ2e9BrETfwZ9q8NJgz9JKdX+75/FQm+M/st6L+gkvQNZixyIw5t6QPvt8vMQOQ3flFFiPqAODw9GFX+QEGvwadHwAaqpyiP+PMxWkJ5/y2Lj8OvCss9TekEqz8zpjB8W8ABDUYqsn5ZQsA287uhcvnZvBDm+v2N1aKDwBTZpsTyvkBYOfrHfC4hGWxKx7JRXa+fsjx5VwiLVbwiwoAoXoBfLwfm8t2M/g16PwDaq51ifqcOj3BhGmpCeP8AFBebEPNGWGBcPLsVCxdmTXCvankGrD8zh+zcQCHqo6j025h8Gt0xx6eApYmcdu05xYYodOThHH+Pqsfe98WlvrrjQT3PZYfcsFStTh/TPcFWH96K4Nfo85PAVg7vKJbr/MmGAU7v9MWgKXZA5cj0J9eU0BnIDBn6pA3wYiMHH18nD9Iu9+0wGUXNkNx+cM5yB1vkBF+qhD8MRgHUNp4HjUddUkPf7HlaW3u1Uf7ewDEKjPPMCpkTkcAlSftqCnrw5UKJxwRBheZM3SYNMuE6fPNmHtLBjJz9co7f9CDqlMOXDwhbGnvCUUpuHFVtgacP0a7A284vY3Bb3kaTc5izTn/wIusFvEr22aGGPprtXjxyXoLyott8HmFZxROewDVJQ5Ulziw550OXLc0Hbd/ORcTZ5qUc/6BhU9ELO2tNxDc/3g+CDeKc2sUfskZQENXE07UlTD4Q8CvBecfkK1b/MIfaVm6oOJSHN3chUMbLPB5ohsHQnmg8qQDVaccmH9nJu755/zBc8nt/ADF/nUWOHqFpf63P5iNMRONCQe/qAAQnABsLNmu6Y0+75q1BK88shpGnV5W+LXi/NEEgBRTP5QeVwAbX2hG1WmHrN8NpcC5wzbUlTvx4E/Go3COSXb4a8+5UHZI2PDncdNTcPMD2QkJPyBhOnCv04Y9FYcZ/DF2fioJfnrt+RAvcljFVwGMqQQ+D493f9MoO/zBsnf7se7ZJpw/ZpMVfq+bx47XOgQxo9P3p/79i30osy6/EvBTJQPA5rLd8Pq9DP7RANWA8w884+kTn7ZzOoKNLzSj/qJT8e8rEKD46M9tOH/UJgv8AHDw792wdgoLfLd+ORtjpxghdvVercAvOgB4/V5sKdujSfi/cN0y5vzDDiR05FuwzhzslTR7MJq2ga0vt6O11h01/A0X3SjZK2zVo7GFRtz6xWyIXb1XFfArtTHIvovF6HH2ahL+lx/+qUT4/Qnn/AP/97rFB4ARKXkM5PdSfPxiG/w+Khl+n1f40t6cjuD+x/Ix/HaR1/mhIPxU/gBAQbFeg11/A/AbJDv/mhDwB6FPRcJPKSgN795KOn9wccV02cVbliYvjm3ujozNKDuJHv6wG91twho9b74/E+OmG8PAL20jzvDf2ujwD90PiY4e7CWUSzAVJ2rPoL6rMangH32EX7hUKzz8kcMsJDp/+Gwk1J+lzGALJ0KA8dNTkT/JiLQsPXQ6gj6bH5ZmL5pr3FGf79NtvVi2MjtobwAaJuO59ktzjRsndwpL/cdMMvQv8hEWfqUqATRMrVLazAnZAsD6U1sZ/GEhE+D8CsIf6T6gUuKRQJnSdbjjK3lY9LksmIcs5XXtBO4+HueOWHF4Yzf6rNK21va6eZzc1YvlD+cJhj/gp9j+Sqeg2XqEA+57LB+6oEVOVQ8/ja4UgqsAZU0XmPOr2PnpqM4/+ns5XfTXevy0VPzgD9Nw6wO5o8JPKZBi5rBsZQ5++MJUzFholny+0oO2Iev0h4MfAI5+3IPORmG9Vjf+QxYmFqXEBH7E2fnFtwFoZOCPcs5Po3J+qhD8Upx/oFx6PYnqWk+ebcK/PjcFmXn60W9POjJb+NpTEzHtemlBwN7tR/1FlyD42xu8OL65V9Bxc8cZcOcjORLhp7GHP0wjpKLjAJjza9/5B8qliyIApGXq8PB/TIQxlRMM/8DzegPBgz8ZD3OGtBSk5kxfRPgDPLD9FWFLexMCrHpsDAxGog34BT2fZAEgGvgD1IvDnU8ljfMPPK8zSA8AKx4ZE2JPAOFLd5uzdFfr8uLVWOUOCz8F8Nn2HrReFjbb8YZ7MjFlTmqM4YeCzk+TKwBEC/+RztVocR1PGucfeD7VLM2BzRk6LFqRLRn+gUeL78pEiln8LdhW5wlqBxiJZHerF0c2CNvVJytfjxWP5kQNP40F/Aq0CWg+AKyYtQR/ffg/o4T/RFI5/yDImdICwPQFadAbSVTwA4DeyKHohjTx35ufoqfDFxJCSoEdr3bC7xUAAgFWfX8MjKlcdPBHmQjEw/lFBwApgMUC/lclbtE9OvyJ7/zXAoC073ToDD1p8A+8oXCutE01h4/nHzj2mb1WNFwUtkjtohUZmDbfpH74RT5PeeqVPQCk6PU08eFPDucfUHqWtAwgK98gC/wAMHZyiqQy9FkDI45ttfhx8H1hexxm5Opx1zdyZYSfKgO/FOcnRPBkDcEWoOc4L4CUxIU/cUb4CYEfAHIKpO1oa0rXyQI/gBBdiMLkcQVGHPvsQRu8Aic4EQ7Y9L/tsvXl27sC4uDngQ9+3RHenXUEX/1Znjj4+6OGQ/YAAELtaggAyjm/dPjVNsJPCPwARd44o6TvYMhAnCjgpwBSzNJ6IgIhJgaJWZvfZvHDZvHH7T6mFGi8GL6XYrRu2nDw9/9FeAYguArg8flbmPNru84/vBC546UFALczEDX817JVaQFg5Nu0u0KVLNWGIUup81bZA0Baamozq/Nru84/vNqQnqMfssaf4ADg4KN2fjqYykubkag3cgz+kPBT8DxqZQ8AXp+/jDl/Yjh/8POTZopvhe8IuZmIOOcfnk2IlTGVDD0bZfAPVgBAqmUPAHnppubEgj95nT/YhicWiQ8ALTXuqJ1/QL0dPkn3RXqOnsFPQz9HCHdJ9gCg50znEwV+RAF/Qjh/0Aul9MM317iDVhOS5vwD72it9Ui6NzLzdEmRAIiFHwB0lFbJHgCWFk44p9fpNA8/FdrllsjOH6Qps81Xu/WEy+vmUXHCHpXzD/ylqVr8ztJ6I+kfi5AcCYAo+Cml3t5eVMoeAH57/5oek0FfpWX4JS/gmYDOP3BsjgOKFosfjluyzwoahfMDgL3Hj7pyl+hzFxSmgOMY/CE/PUHJsyvq3bIHAAAw6vRHE8L5xa7hl3DOP/QWmntLhuhr3VTtwoXjdsnODwAle4cu7iFUk2alhPI+Bj8A8DgmKpsS8+Jss3l3V1/fd5jzy+f8GNX5YwM/AMxako6MXD3s3eIGxuxbZ8HMRWnXZvQJdH4A6G7z4dNtPZLuk5mLzSHhX7giA1PnmxCGGsgzwXfk/uU7XumCzSK8R4PjgK+uGRO2NISIg58C4DmyW7EAcOPCqQcaD/UEvH6/Tk3w89SH4s414Vv7JTq/UvCrwfkHb0YdwQ2fz8LhDV2irrvN4sNHf2rFI09OGLK8WKSR6z4vxZa/tAubsTdMpnQdJl+duz/8uNlj9cgaqx/2lPBJvJSKCQ5DGyCGzo4UIAJMnpOCyN+OcPjBU0dqa4qoLF1UFeC3d6zpSTXo96kN/tFW8mF1fkG3V39wvzcnxOo+kXXpTB8+/H0L3E5ekPO7HAF8+NsWSY1/ALDgc+ngdESge8cGfnmTfYnwgwIE255YVeNRLAD0VwMyPtQC/KzOLxx+gCItW4eb78uR9B1eOtOHV35aj7JDNvhHLMHV/7vXzaP0oA2v/rQRdeddks7D6QiW3JMZGdAQM+iUhJ/GHf4BHuh6secWPRXrrvnjNn5wrPclt89nViv8rM4vDv4B3fpALs4csMLRK36SjM3ix9a/tmPvW52YMteE3HEGGIwELgePjgYPWi574PdFh8qiu9KRPdYQpfMjweAfLFN7dqBgB9AkLqiKLfCzK551pBlT3mfOnxjOH3yaFDOHf3ysIKrv1e3kUX26Dye296L4ox6c3mtFQ6U7avhT0zjc/mCODM5PFYCfxgn+a7/wFOseW1oielilpCXBJo/J+JOO41QHP6vzS4d/QLOWpuOGL2RBbbr323lIz9ap0PnlywHEOz8d+C/Ag3tJUrVKypu2fPul8owU4wHm/Inh/MO16jtjJS/VpYQWfyED825Ll835Aa3DP+wXio/XLK6/ErMAAACT8nJ+LXYuN3N+FTk/HX0+v05P8MiTE1BQGP8FoGYtNWPlt8fI5vwjv/Z4wY+onX/Qv3T8c1JPKzkA7PjeS4eyTKkHNev8EX0hcZ2f0sj+kpquw7f+exImXxe/TGDe7Wn48v8pAOHkc35twx/iF0I3rV7QfC7mAQAACvOynxLSFqA654/o/ont/EKbpFLTdfjGLyZi0YrMmILPcQR3fDUHD/xwLHQ65vyhnP/qX3wcDM9Eda2jefPW7750Osdsektrzh9+lF9yO//w5w1Gggd+UICH/mO8pNWDxCp/khH/9MtxuOPB7CFDYdXs/FRx+Ed5CcWff7qorjqa6x31Yv9LJkx/8lBt5T96/L48rTi/UvCrup9fhPOHombuzemYsciME9t7cWJbj+SlvEZT7jgDbvrHLCxckYHhSaWanV+e7cEF9fMPv9vqaWras9Fe96hDeslHh53zH7y92ep0fWUI/EVL8OrXlHF+NcKvdueHWIjoyGPr9ASFc01YujILOeMM8Lp42HsCoBJjQWoah1nLzFjxaB7u/pcxGD89ZcRinyM/rrgNuhSH/+r/Svf1wWUXfiEIB9z8pQxJzk8BSnj69dUL6i5Eyy+BTFry+2+utzgcXwWA5TMX47WvPYUUvfzOr8a0X+3OT6OAP5IDe908GirdaKx0oavFi65WH9wOHgE/RSDQvwW50cQhxcwhPVuHjFw9CgqNmFiUivzJBhCOKFKumDm/2E07aHTOf/WUf129uPGHcnAr235fN06Y8NihK3W3LJty/SQl4GfOHz/nD3drG1I4zFhoxoyFZggeoksFI6mI80MO+KnQKyRjnR8AT2lFdiDwpFzcypYBAMC3//7LpS985cnjGSlpBjnhZ84vv/PTyJXlyO+nopCUBr/Mzh/yKmjG+amdcvplTy28UqXKAAAAdZaGb0/JnfgGRzhZ4FfO+UO8W6Tzj24CVNXOHwl+Qbd2LOBXwPmjhl9x5w/dVUOBAA3gK08tadwqJ6+ybw8+bcyUN1vs7c/L5fxqhF97/fzinF8V8At6PsbwQ0n4aTj4QSj9idzwK5IBDKipt/31iVljv6NG5x/xfub8zPnV6/wAxa9WL278pRKcKhYAAKDb2fFKjin/MfXU+aN3flbnZ3X+mNX5AVCe/uapG5p+rhSjigYAAOgLtP3OzBWsZs7PnJ85v0jnB9asXtT4WyX5VDwAAIDd3/YfZpL3vxynJ8z5mfMz54/k/NRPgMefXNT0htJsxiQAAIDN1/DlVC73nWOW/0pnzs+cP57OHyl0x9X5Ke3hKXnkZzc07osFlzELAACwu/0bMy2uS+sBLGbOH1/nVw38MXZ+QfDHyfl5npbxeu7BNQsaamPFJBfLALCy4N0aH029FQQvDvBFFYQfUfbzh6NYfbP6NOr8Ms7qEw4/wjs/je0IPwpQUP7FsTm6W2IJf8wzgGC9U7dsJUBeIQSFzPmZ88fO+SO8N8bOTynqwdPHVy9p2h0PDrl4BYBvTju1O7XPdD2h9PeUwsucnzl/bJyfqsP5KfUCeJ4Q77x4wR/XDCBYb9XfOkMX8P0aBA8D4Jjzx8L5KcK3wzHnV8T5KXgKrEcAP1+9tPFyvNlTRQAYrBbULL2ecuRpgH6VEKKX4vystV/F8MettT+C88emtd8PYANA/+fJRU3n1cKcqgLAgN5vWjrZ6yH/DkK/RQgpYM7PnF+7zk/bKMe9zRHDSz+df7lRbaypMgAM6NXTSwypOdy9FHiYEPoAgCzm/Mz51e/81EqBrRxH1md48vdI2bGHBYBhWn9+rtGZZrqNUNxNQe4A6DICksKcXzz8kcrFnF8c/JRSDwg5RYFiypN9TkPasWevr/BqgSvNBIDhWlu3PFVPHHN5nhQBdBYPzCI8CkFoJqXIBKEZlJJMQmAMGwCY8yeX84dx/1DvpTz1EkJsFLAD1AYKGwitByHVlOcv6QhXbe0mFc+uqHeDiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJiYmJKab6/9P/q0erPBOGAAAAAElFTkSuQmCC'

$TrayIconBase64 = $AppIconBase64   # same .ico: it also holds the small sizes

# ######################################################################
#                           END OF EDIT ME
# ######################################################################


# ======================================================================
#  BUILT-IN LANGUAGE (English only; other languages come from the GitHub repo)
# ======================================================================
$BuiltinLang = [ordered]@{}

$BuiltinLang['en'] = @'
{
  "_name": "English",
  "choose_image": "Choose an image...",
  "paste": "Paste",
  "copy": "Copy",
  "save_as": "Save as...",
  "no_image": "No image",
  "drop_hint": "Choose, paste or drop an image here",
  "image_info": "{0} x {1} px   |   Image: {2}   |   Base64: {3}",
  "size_b": "{0} B",
  "size_kb": "{0} KB",
  "size_mb": "{0} MB",
  "truncated": "display truncated: Copy and Save as use the full text",
  "bad_image": "Unknown image format.",
  "no_clipboard_image": "There is no image in the clipboard.",
  "filter_images": "Images",
  "filter_text": "Text file",
  "loading": "Opening the image...",
  "saving": "Saving the file...",
  "opt_prefix": "Add the data:image/... prefix (HTML, CSS)",
  "opt_after_output": "Minimize after copying or saving",
  "settings": "Settings",
  "close": "Close",
  "ok": "OK",
  "yes": "Yes",
  "no": "No",
  "browse": "Browse...",
  "open_folder": "Open folder",
  "tray_show": "Show window",
  "tray_quit": "Quit",
  "first_title": "First launch",
  "first_intro": "Choose where the program should live and how it should behave.",
  "first_folder": "Install folder",
  "lbl_language": "Language",
  "lbl_theme": "Theme",
  "opt_autostart": "Start with Windows",
  "opt_startmenu": "Start menu shortcut",
  "opt_desktop": "Desktop shortcut",
  "opt_tray": "Minimize to the system tray",
  "opt_delete_old": "Delete the old file after copying",
  "opt_minimize": "Minimize the window (taskbar)",
  "opt_close_after": "Close the app after the main action starts",
  "btn_install": "Install in this folder",
  "btn_stay": "Stay in the current folder",
  "risky_warning": "Warning: this folder is not recommended for a program.",
  "risky_confirm": "This folder is not recommended. Are you sure?",
  "exists_confirm": "The program already exists in this folder. Replace it?",
  "install_failed": "Installation failed: {0}",
  "action_failed": "The operation failed: {0}",
  "settings_title": "Settings",
  "updates": "Updates",
  "upd_author": "Author: {0}",
  "upd_kind_script": "Type: script (.ps1)",
  "upd_kind_exe": "Type: program (.exe)",
  "upd_startup": "Check for updates at startup",
  "upd_check": "Check for updates",
  "upd_manual": "Manual update",
  "upd_ask": "Version {0} is available. Update automatically now?",
  "upd_latest": "You already have the latest version.",
  "upd_error": "Unable to check for updates: {0}",
  "upd_downloading": "Downloading the update...",
  "upd_failed": "Update failed: {0}",
  "upd_done": "The program has been updated to version {0}.",
  "upd_no_asset": "The release has no file named {0}.",
  "upd_bad_link": "The download link is not a GitHub link.",
  "upd_bad_hash": "The checksum does not match.",
  "upd_bad_file": "The downloaded file is not valid.",
  "icon_warning": "The {0} could not be loaded: {1} The default icon is used.",
  "icon_app": "app icon",
  "icon_tray": "tray icon",
  "icon_not_base64": "the text is not valid base64.",
  "icon_is_png": "it is a PNG image, an .ico file is required.",
  "icon_unreadable": "the icon cannot be read.",
  "refresh": "Refresh list",
  "dl_running": "Downloading...",
  "dl_failed": "Download failed: {0}"
}
'@

# ======================================================================
#  BUILT-IN THEME (dark and lime; other themes come from the GitHub repo)
#  'dark' is the internal code used by the framework; _name is the displayed name.
#  The classic dark theme of the template is themes\dark-classic.json.
# ======================================================================
$BuiltinTheme = [ordered]@{}

$BuiltinTheme['dark'] = @'
{
  "_name": "Base64-Poshverter",
  "Back": "#1E1E1E",
  "Panel": "#252526",
  "Control": "#333337",
  "ControlHover": "#3E3E44",
  "Text": "#F1F1F1",
  "Muted": "#A0A0A0",
  "Accent": "#A3E635",
  "AccentText": "#1A2E05",
  "Border": "#4A4A50",
  "Warning": "#FF6B6B",
  "DarkTitleBar": true,
  "FontName": "Segoe UI",
  "FontSize": 9.5
}
'@


# ######################################################################
#                              FRAMEWORK
# ######################################################################

# ---------------------------------------------------------------- Host
$ProcessPath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
$IsExe = @('powershell', 'pwsh', 'powershell_ise') -notcontains [System.IO.Path]::GetFileNameWithoutExtension($ProcessPath)
$IsIse = $Host.Name -like '*ISE*'
if ($IsExe) { $SelfPath = $ProcessPath } else { $SelfPath = $PSCommandPath }
if (-not $SelfPath) { $SelfPath = Join-Path (Get-Location).Path "$AppName.ps1" }   # unsaved script
$PowerShellExe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"

# Command line arguments used to start a .ps1 copy of the app
function Get-ScriptArguments([string]$Path) {
    '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -STA -File "{0}" -Relaunched' -f $Path
}

# Start a copy of the app (.ps1 or .exe)
function Start-App([string]$Path, [switch]$AfterUpdate) {
    $extra = ''
    if ($AfterUpdate) { $extra = '-Updated' }
    $dir = Split-Path -Parent $Path
    if ([System.IO.Path]::GetExtension($Path) -eq '.ps1') {
        Start-Process -FilePath $PowerShellExe -ArgumentList "$(Get-ScriptArguments $Path) $extra" -WorkingDirectory $dir -WindowStyle Hidden
    } elseif ($extra) {
        Start-Process -FilePath $Path -ArgumentList $extra -WorkingDirectory $dir
    } else {
        Start-Process -FilePath $Path -WorkingDirectory $dir
    }
}

# Relaunch once without a visible console
if (-not $Relaunched -and -not $IsIse -and -not $IsExe) {
    Start-App -Path $SelfPath -AfterUpdate:$Updated
    exit
}

# ---------------------------------------------------------------- Assemblies and native helpers
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ('TemplateNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class TemplateNative {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hWnd, int attr, ref int value, int size);
    [DllImport("kernel32.dll")] public static extern bool SetProcessWorkingSetSize(IntPtr process, IntPtr min, IntPtr max);
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SetCurrentProcessExplicitAppUserModelID(string appId);
}
'@
}

[void][TemplateNative]::SetProcessDPIAware()
[void][TemplateNative]::SetCurrentProcessExplicitAppUserModelID($AppName)   # own taskbar icon for .ps1
[System.Windows.Forms.Application]::EnableVisualStyles()
try { [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false) } catch { }

$graphics = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero)
$DpiScale = $graphics.DpiX / 96.0
$graphics.Dispose()

# Scale a 96-DPI value to the system DPI
function S([double]$Value) { [int][math]::Round($Value * $DpiScale) }

# Load a rarely used assembly on first use only
$script:LoadedAssemblies = @{}
function Import-LazyAssembly([string]$Name) {
    if (-not $script:LoadedAssemblies[$Name]) {
        Add-Type -AssemblyName $Name
        $script:LoadedAssemblies[$Name] = $true
    }
}

function Invoke-TrimMemory {
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
    [GC]::Collect()
    $process = [System.Diagnostics.Process]::GetCurrentProcess()
    [void][TemplateNative]::SetProcessWorkingSetSize($process.Handle, [IntPtr](-1), [IntPtr](-1))
    $process.Dispose()
}
Set-Alias -Name TrimMemory -Value Invoke-TrimMemory

# Run a script block once after a delay
function Start-Delayed([int]$Milliseconds, [scriptblock]$Action) {
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = $Milliseconds
    $timer.Tag = $Action
    $timer.Add_Tick({ $this.Stop(); $todo = $this.Tag; $this.Dispose(); & $todo })
    $timer.Start()
}

# Periodic timers: register them here so they slow down while the window is hidden
$script:AppTimers = New-Object System.Collections.Generic.List[object]
function Register-AppTimer([int]$ActiveMs, [int]$HiddenMs, [scriptblock]$OnTick) {
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = $ActiveMs
    $timer.Tag = @{ Active = $ActiveMs; Hidden = $HiddenMs }
    $timer.Add_Tick($OnTick)
    $timer.Start()
    $script:AppTimers.Add($timer)
    return $timer
}

function Set-TimerPace([bool]$Hidden) {
    foreach ($timer in $script:AppTimers) {
        if ($Hidden) { $timer.Interval = $timer.Tag.Hidden } else { $timer.Interval = $timer.Tag.Active }
    }
}

# ---------------------------------------------------------------- Files and data folder
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Json([string]$Path) {
    [System.IO.File]::ReadAllText($Path, $Utf8) | ConvertFrom-Json
}

function Write-TextFile([string]$Path, [string]$Text) {
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8)
}

function Get-Sha256([string]$Path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = [System.IO.File]::OpenRead($Path)
    try { ([BitConverter]::ToString($sha.ComputeHash($stream))) -replace '-', '' }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Set-DataDir([string]$ProgramDir) {
    $script:DataDir    = Join-Path $ProgramDir $DataFolderName
    $script:ConfigPath = Join-Path $script:DataDir 'config.json'
    $script:IconPath   = Join-Path $script:DataDir "$AppName.ico"
    $script:CleanupPath = Join-Path $script:DataDir 'cleanup.json'
    $script:RemotePath  = Join-Path $script:DataDir 'remote.json'
}

# Original copy of a shipped file, kept to tell user edits from old defaults
function Get-ResourcePath([string]$Folder, [string]$Code, [switch]$Base) {
    $dir = Join-Path $script:DataDir $Folder
    if ($Base) { $dir = Join-Path $dir '.base' }
    Join-Path $dir "$Code.json"
}

function ConvertTo-JsonText($Object) {
    # PowerShell 5.1 escapes ' & < > : restore them so the file stays easy to edit
    $json = $Object | ConvertTo-Json
    [regex]::Replace($json, '(?<!\\)((?:\\\\)*)\\u00(27|26|3c|3e)', {
        param($m) $m.Groups[1].Value + [char][Convert]::ToInt32($m.Groups[2].Value, 16)
    })
}

# Install or update a file key by key: user edits are kept, untouched values follow the new version
function Update-ResourceFile([string]$Folder, [string]$Code, [string]$NewText) {
    $file = Get-ResourcePath $Folder $Code
    $baseFile = Get-ResourcePath $Folder $Code -Base
    [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $baseFile))
    $normal = { param($t) ([string]$t).Replace("`r`n", "`n").Trim() }
    $new = $NewText | ConvertFrom-Json

    $baseText = $null
    if (Test-Path -LiteralPath $baseFile) { $baseText = [System.IO.File]::ReadAllText($baseFile, $Utf8) }

    if (-not (Test-Path -LiteralPath $file)) {
        Write-TextFile $file $NewText
    } elseif ($null -eq $baseText -or (& $normal $baseText) -cne (& $normal $NewText)) {
        $currentText = [System.IO.File]::ReadAllText($file, $Utf8)
        if ($null -ne $baseText -and (& $normal $currentText) -ceq (& $normal $baseText)) {
            Write-TextFile $file $NewText   # never edited
        } else {
            try {
                $current = $currentText | ConvertFrom-Json
                $base = $null
                if ($baseText) { $base = $baseText | ConvertFrom-Json }
                $changed = $false
                foreach ($prop in $new.PSObject.Properties) {
                    $mine = $current.PSObject.Properties[$prop.Name]
                    if ($null -eq $mine) {
                        $current | Add-Member -MemberType NoteProperty -Name $prop.Name -Value $prop.Value
                        $changed = $true
                    } elseif ($base -and $base.PSObject.Properties[$prop.Name] -and
                              [string]$mine.Value -ceq [string]$base.PSObject.Properties[$prop.Name].Value -and
                              [string]$mine.Value -cne [string]$prop.Value) {
                        $mine.Value = $prop.Value
                        $changed = $true
                    }
                }
                if ($changed) { Write-TextFile $file (ConvertTo-JsonText $current) }
            } catch { return }   # corrupt user file: left untouched
        }
    }
    Write-TextFile $baseFile $NewText
}

# Create the data folders and the built-in files. User edits are never overwritten.
function Initialize-DataFiles {
    foreach ($set in @(@{ Folder = 'lang'; Data = $BuiltinLang }, @{ Folder = 'themes'; Data = $BuiltinTheme })) {
        [void][System.IO.Directory]::CreateDirectory((Join-Path $script:DataDir $set.Folder))
        foreach ($code in $set.Data.Keys) { Update-ResourceFile $set.Folder $code $set.Data[$code] }
    }
}

# Merge a JSON object over a base table; only valid values are taken
function Merge-Table($Base, $Json, [string]$DefaultName) {
    $table = @{}
    foreach ($key in $Base.Keys) { $table[$key] = $Base[$key] }
    $table['_name'] = $DefaultName
    foreach ($key in @($table.Keys)) {
        $prop = $Json.PSObject.Properties[$key]
        if ($null -eq $prop) { continue }
        $value = $prop.Value
        $valid = switch ($key) {
            'DarkTitleBar' { $value -is [bool] }
            'FontSize'     { ($value -is [int] -or $value -is [long] -or $value -is [double] -or $value -is [decimal]) -and $value -ge 7 -and $value -le 14 }
            default {
                if ($value -isnot [string] -or -not $value.Trim()) { $false }
                elseif ($Base[$key] -is [string] -and $Base[$key].StartsWith('#')) { $value -match '^#[0-9A-Fa-f]{6}$' }
                else { $true }
            }
        }
        if ($valid) { $table[$key] = $value }
    }
    return $table
}

function ConvertTo-Table($Json) {
    $table = @{}
    foreach ($prop in $Json.PSObject.Properties) { $table[$prop.Name] = $prop.Value }
    return $table
}

# Load every <data>\<folder>\*.json. $Fallback is the built-in entry used for missing keys.
function Import-Tables([string]$Folder, $Builtin, [string]$Fallback) {
    $base = ConvertTo-Table ($Builtin[$Fallback] | ConvertFrom-Json)
    $result = [ordered]@{}
    $path = Join-Path $script:DataDir $Folder
    if (Test-Path -LiteralPath $path) {
        foreach ($file in (Get-ChildItem -LiteralPath $path -Filter '*.json' -File | Sort-Object Name)) {
            try {
                $json = Read-Json $file.FullName
                if ($json -isnot [System.Management.Automation.PSCustomObject]) { continue }
                $code = $file.BaseName.ToLowerInvariant()
                $result[$code] = Merge-Table $base $json $code
            } catch { }   # corrupt file: ignored
        }
    }
    if ($result.Count -eq 0) {   # nothing on disk yet: use the built-ins in memory
        foreach ($code in $Builtin.Keys) { $result[$code] = Merge-Table $base ($Builtin[$code] | ConvertFrom-Json) $code }
    }
    if (-not $result.Contains($Fallback)) { $result[$Fallback] = $base }
    return $result
}

function Import-Resources {
    $script:Languages = Import-Tables 'lang' $BuiltinLang 'en'
    $script:Themes    = Import-Tables 'themes' $BuiltinTheme 'dark'
}

# Translated text. Optional values fill {0}, {1}...
function T([string]$Key, [object[]]$Values) {
    $text = $script:Strings[$Key]
    if ($null -eq $text) { return $Key }
    if ($Values) {
        try { return ($text -f $Values) } catch { return $text }   # bad braces in an edited file
    }
    return $text
}

# Apply the current language and theme ($script:Strings and $script:Pal)
function Set-Theme {
    $script:Strings = $script:Languages[$script:Cfg.Lang]
    $theme = $script:Themes[$script:Cfg.Theme]
    $pal = @{}
    foreach ($key in $theme.Keys) {
        $value = $theme[$key]
        if ($value -is [string] -and $value -match '^#[0-9A-Fa-f]{6}$') { $pal[$key] = [System.Drawing.ColorTranslator]::FromHtml($value) }
        else { $pal[$key] = $value }
    }
    $script:Pal = $pal
    $script:UiFont    = New-Object System.Drawing.Font([string]$pal.FontName, [single]$pal.FontSize)
    $script:TitleFont = New-Object System.Drawing.Font([string]$pal.FontName, [single]($pal.FontSize + 4), [System.Drawing.FontStyle]::Bold)
}

# ---------------------------------------------------------------- Configuration
function Get-DefaultLanguage {
    if ($DefaultLang -and $script:Languages.Contains($DefaultLang)) { return $DefaultLang }
    $ui = [System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName
    if ($script:Languages.Contains($ui)) { return $ui }
    return 'en'
}

function Import-Config {
    $theme = 'dark'
    if ($script:Themes.Contains($DefaultTheme)) { $theme = $DefaultTheme }
    $config = [ordered]@{ Lang = (Get-DefaultLanguage); Theme = $theme }
    foreach ($key in $DefaultOptions.Keys) { $config[$key] = $DefaultOptions[$key] }

    if (Test-Path -LiteralPath $script:ConfigPath) {
        try {
            $json = Read-Json $script:ConfigPath
            foreach ($key in @($config.Keys)) {
                $prop = $json.PSObject.Properties[$key]
                if ($null -eq $prop -or $null -eq $prop.Value) { continue }
                $value = $prop.Value
                if ($key -eq 'Lang')      { if ($script:Languages.Contains([string]$value)) { $config[$key] = [string]$value } }
                elseif ($key -eq 'Theme') { if ($script:Themes.Contains([string]$value)) { $config[$key] = [string]$value } }
                elseif ($config[$key] -is [bool])   { if ($value -is [bool]) { $config[$key] = $value } }
                elseif ($config[$key] -is [int])    { if ($value -is [int] -or $value -is [long]) { $config[$key] = [int]$value } }
                elseif ($config[$key] -is [string]) { if ($value -is [string]) { $config[$key] = $value } }
            }
        } catch { }   # corrupt file: defaults
    }
    $script:Cfg = $config
}
Set-Alias -Name Load-Config -Value Import-Config

# Nothing is written before the first-launch window is completed ($script:CanSave)
function Save-Config {
    if (-not $script:CanSave) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        Write-TextFile $script:ConfigPath ($script:Cfg | ConvertTo-Json)
    } catch {
        [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn)
    }
}

# ---------------------------------------------------------------- Icons
$script:IconWarnings = New-Object System.Collections.Generic.List[string]

# Returns @{ Icon; Bytes } or $null. Adds a warning when the base64 text is unusable.
function ConvertFrom-IconBase64([string]$Base64, [string]$Label, [System.Drawing.Size]$Size) {
    $clean = ($Base64 -replace '^\s*data:[^,]*,', '') -replace '\s', ''
    if (-not $clean) { return $null }
    $reason = $null
    try { $bytes = [Convert]::FromBase64String($clean) } catch { $reason = T 'icon_not_base64' }
    if (-not $reason) {
        if ($bytes.Length -ge 4 -and $bytes[0] -eq 0x89 -and $bytes[1] -eq 0x50 -and $bytes[2] -eq 0x4E -and $bytes[3] -eq 0x47) {
            $reason = T 'icon_is_png'
        } elseif ($bytes.Length -lt 22 -or $bytes[0] -ne 0 -or $bytes[1] -ne 0 -or $bytes[2] -ne 1 -or $bytes[3] -ne 0) {
            $reason = T 'icon_unreadable'
        } else {
            try {
                $stream = New-Object System.IO.MemoryStream(, $bytes)
                $icon = New-Object System.Drawing.Icon($stream, $Size)
                return @{ Icon = $icon; Bytes = $bytes }
            } catch { $reason = T 'icon_unreadable' }
        }
    }
    $script:IconWarnings.Add((T 'icon_warning' $Label, $reason))
    return $null
}

function Import-Icons {
    $script:IconWarnings.Clear()
    $app = ConvertFrom-IconBase64 $AppIconBase64 (T 'icon_app') ([System.Windows.Forms.SystemInformation]::IconSize)
    $tray = ConvertFrom-IconBase64 $TrayIconBase64 (T 'icon_tray') ([System.Windows.Forms.SystemInformation]::SmallIconSize)
    $script:AppIconBytes = $null
    if ($app) {
        $script:AppIcon = $app.Icon
        $script:AppIconBytes = $app.Bytes
    } elseif ($IsExe) {
        $script:AppIcon = [System.Drawing.Icon]::ExtractAssociatedIcon($SelfPath)   # ps2exe -iconFile
    } else {
        $script:AppIcon = [System.Drawing.SystemIcons]::Application
    }
    if ($tray) { $script:TrayIcon = $tray.Icon } else { $script:TrayIcon = $script:AppIcon }
}

# Write the .ico used by the shortcuts
function Save-IconFile {
    if (-not $script:AppIconBytes) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        [System.IO.File]::WriteAllBytes($script:IconPath, $script:AppIconBytes)
    } catch { }
}

# ---------------------------------------------------------------- Languages and themes from GitHub
$script:Remote = @{ lang = @(); themes = @(); SyncedVersion = '' }

function Test-ResourceCode([string]$Code) { $Code -match '^[A-Za-z0-9_-]{1,32}$' }

# Cached list of the files available in the repository
function Import-RemoteList {
    $script:Remote = @{ lang = @(); themes = @(); SyncedVersion = '' }
    if (-not (Test-Path -LiteralPath $script:RemotePath)) { return }
    try {
        $json = Read-Json $script:RemotePath
        foreach ($folder in 'lang', 'themes') {
            $script:Remote[$folder] = @($json.$folder | Where-Object { Test-ResourceCode $_ })
        }
        $script:Remote.SyncedVersion = [string]$json.SyncedVersion
    } catch { }
}

function Save-RemoteList {
    if (-not $script:CanSave) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        Write-TextFile $script:RemotePath ($script:Remote | ConvertTo-Json)
    } catch { }
}

# Download several texts in parallel; a failed download gives $null
function Get-RemoteTexts([string[]]$Urls) {
    $client = New-HttpClient 10
    try {
        $tasks = @(foreach ($url in $Urls) { $client.GetStringAsync($url) })
        try { $null = Wait-Task ([System.Threading.Tasks.Task]::WhenAll([System.Threading.Tasks.Task[]]$tasks)) (T 'dl_running') } catch { }
        $texts = @(foreach ($task in $tasks) {
            if ($task.Status -eq 'RanToCompletion') { $task.Result } else { $null }
        })
        return , $texts
    } finally { $client.Dispose() }
}

# Read the repository folders; returns $false when GitHub cannot be reached
function Update-RemoteList {
    $folders = 'lang', 'themes'
    $urls = foreach ($folder in $folders) { "https://api.github.com/repos/$GithubOwner/$GithubRepo/contents/$($folder)?ref=$GithubBranch" }
    $texts = Get-RemoteTexts $urls
    $ok = $true
    for ($i = 0; $i -lt $folders.Count; $i++) {
        if (-not $texts[$i]) { $ok = $false; continue }
        try {
            $items = $texts[$i] | ConvertFrom-Json
            $script:Remote[$folders[$i]] = @($items | Where-Object { $_.type -eq 'file' -and $_.name -like '*.json' } |
                ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.name).ToLowerInvariant() } |
                Where-Object { Test-ResourceCode $_ })
        } catch { $ok = $false }
    }
    return $ok
}

# Download and install (or merge) the given files; returns $true when all succeeded
function Install-Resources([string]$Folder, [string[]]$Codes) {
    if (-not $Codes) { return $true }
    $urls = foreach ($code in $Codes) { "https://raw.githubusercontent.com/$GithubOwner/$GithubRepo/$GithubBranch/$Folder/$code.json" }
    $texts = Get-RemoteTexts $urls
    $ok = $true
    for ($i = 0; $i -lt $Codes.Count; $i++) {
        try {
            if (-not $texts[$i]) { throw 'no data' }
            $text = $texts[$i].TrimStart([char]0xFEFF)
            if (($text | ConvertFrom-Json) -isnot [System.Management.Automation.PSCustomObject]) { throw 'not an object' }
            Update-ResourceFile $Folder $Codes[$i] $text
        } catch { $ok = $false }
    }
    return $ok
}

# Codes of the files previously downloaded from GitHub
function Get-DownloadedCodes([string]$Folder, $Builtin) {
    $dir = Join-Path (Join-Path $script:DataDir $Folder) '.base'
    if (-not (Test-Path -LiteralPath $dir)) { return }
    Get-ChildItem -LiteralPath $dir -Filter '*.json' -File | ForEach-Object { $_.BaseName } |
        Where-Object { -not $Builtin.Contains($_) -and (Test-Path -LiteralPath (Get-ResourcePath $Folder $_)) }
}

# Refresh the remote list and update the downloaded files
function Sync-Resources([switch]$ShowErrors) {
    $ok = Update-RemoteList
    foreach ($set in @(@{ Folder = 'lang'; Builtin = $BuiltinLang }, @{ Folder = 'themes'; Builtin = $BuiltinTheme })) {
        $codes = @(Get-DownloadedCodes $set.Folder $set.Builtin | Where-Object { $script:Remote[$set.Folder] -contains $_ })
        if (-not (Install-Resources $set.Folder $codes)) { $ok = $false }
    }
    if ($ok) { $script:Remote.SyncedVersion = $Version }
    Save-RemoteList
    if (-not $ok -and $ShowErrors) { [void](Show-Msg (T 'dl_failed' 'GitHub') -Warn) }
}

# Installed entries plus the downloadable ones (marked with an arrow)
function Get-Choices([string]$Folder, $Installed) {
    $choices = [ordered]@{}
    foreach ($code in $Installed.Keys) { $choices[$code] = $Installed[$code] }
    foreach ($code in $script:Remote[$Folder]) {
        if ($choices.Contains($code)) { continue }
        $name = $code
        if ($Folder -eq 'lang') {
            try { $name = [System.Globalization.CultureInfo]::GetCultureInfo($code).NativeName } catch { }
        }
        $name = $name.Substring(0, 1).ToUpper() + $name.Substring(1)
        $choices[$code] = @{ _name = "$name  $([char]0x2193)" }
    }
    return $choices
}

# ---------------------------------------------------------------- UI factories
function New-BaseForm([string]$Title, [int]$Width, [int]$Height) {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $Title
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
    $form.ClientSize = New-Object System.Drawing.Size((S $Width), (S $Height))
    $form.FormBorderStyle = 'FixedSingle'
    $form.MaximizeBox = $false
    $form.StartPosition = 'CenterScreen'
    $form.BackColor = $script:Pal.Back
    $form.ForeColor = $script:Pal.Text
    $form.Font = $script:UiFont
    $form.Icon = $script:AppIcon
    $form.Add_HandleCreated({
        if ($script:Pal.DarkTitleBar) {
            $on = 1
            if ([TemplateNative]::DwmSetWindowAttribute($this.Handle, 20, [ref]$on, 4) -ne 0) {
                [void][TemplateNative]::DwmSetWindowAttribute($this.Handle, 19, [ref]$on, 4)
            }
        }
    })
    $form.Add_Shown({
        if ($script:NeedRestore) {   # first window after a hidden relaunch
            $script:NeedRestore = $false
            [void][TemplateNative]::ShowWindow($this.Handle, 9)   # SW_RESTORE
            [void][TemplateNative]::SetForegroundWindow($this.Handle)
        }
    })
    return $form
}

# Common placement for every control (values are 96-DPI units)
function Add-Control($Parent, $Control, [int]$X, [int]$Y, [int]$Width, [int]$Height) {
    $Control.Location = New-Object System.Drawing.Point((S $X), (S $Y))
    $Control.Size = New-Object System.Drawing.Size((S $Width), (S $Height))
    $Parent.Controls.Add($Control)
    return $Control
}

function New-Zone($Parent, [int]$X, [int]$Y, [int]$Width, [int]$Height) {
    $zone = New-Object System.Windows.Forms.Panel
    $zone.BackColor = $script:Pal.Panel
    Add-Control $Parent $zone $X $Y $Width $Height
}

function New-Label($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [int]$Height = 22, [switch]$Muted, [switch]$Title) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.UseMnemonic = $false
    $label.AutoEllipsis = $true
    if ($Muted) { $label.ForeColor = $script:Pal.Muted }
    if ($Title) { $label.Font = $script:TitleFont; $label.ForeColor = $script:Pal.Text }
    Add-Control $Parent $label $X $Y $Width $Height
}

function New-Btn($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [int]$Height, [scriptblock]$OnClick, [switch]$Primary) {
    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Text
    $button.UseMnemonic = $false
    $button.FlatStyle = 'Flat'
    $button.FlatAppearance.BorderColor = $script:Pal.Border
    if ($Primary) {
        $button.BackColor = $script:Pal.Accent
        $button.ForeColor = $script:Pal.AccentText
    } else {
        $button.BackColor = $script:Pal.Control
        $button.ForeColor = $script:Pal.Text
        $button.FlatAppearance.MouseOverBackColor = $script:Pal.ControlHover
    }
    if ($OnClick) { $button.Add_Click($OnClick) }
    Add-Control $Parent $button $X $Y $Width $Height
}

function New-Check($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [bool]$Checked) {
    $check = New-Object System.Windows.Forms.CheckBox
    $check.Text = $Text
    $check.UseMnemonic = $false
    $check.Checked = $Checked
    $check.ForeColor = $script:Pal.Text
    Add-Control $Parent $check $X $Y $Width 24
}

function New-CloseBtn($Form, $Parent, [int]$X, [int]$Y, [int]$Width = 96) {
    $button = New-Btn $Parent (T 'close') $X $Y $Width 30 { $this.FindForm().Close() }
    $Form.CancelButton = $button
    return $button
}

function New-TextBox($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [switch]$ReadOnly) {
    $box = New-Object System.Windows.Forms.TextBox
    $box.Text = $Text
    $box.ReadOnly = [bool]$ReadOnly
    $box.BorderStyle = 'FixedSingle'
    $box.BackColor = $script:Pal.Control
    $box.ForeColor = $script:Pal.Text
    Add-Control $Parent $box $X $Y $Width 24
}

# Combo filled from a table of tables (uses the _name of each entry); Tag holds the codes
function New-Combo($Parent, $Table, [string]$Selected, [int]$X, [int]$Y, [int]$Width) {
    $combo = New-Object System.Windows.Forms.ComboBox
    $combo.DropDownStyle = 'DropDownList'
    $combo.FlatStyle = 'Flat'
    $combo.BackColor = $script:Pal.Control
    $combo.ForeColor = $script:Pal.Text
    $codes = @($Table.Keys)
    foreach ($code in $codes) { [void]$combo.Items.Add([string]$Table[$code]['_name']) }
    $combo.Tag = $codes
    $combo.SelectedIndex = [array]::IndexOf($codes, $Selected)
    Add-Control $Parent $combo $X $Y $Width 24
}

function Show-Dialog($Form) {
    if ($script:MainForm -and $script:MainForm.Visible) { $Form.StartPosition = 'CenterParent' }
    [void]$Form.ShowDialog()
}

# Themed message box. With -YesNo, returns $true when the user picks Yes.
function Show-Msg([string]$Text, [switch]$YesNo, [switch]$Warn) {
    $form = New-BaseForm $AppName 400 160
    $form.MinimizeBox = $false
    $label = New-Object System.Windows.Forms.Label
    $label.UseMnemonic = $false
    $label.Text = $Text
    $label.AutoSize = $true
    $label.MaximumSize = New-Object System.Drawing.Size((S 368), 0)
    $label.Location = New-Object System.Drawing.Point((S 16), (S 18))
    if ($Warn) { $label.ForeColor = $script:Pal.Warning }
    $form.Controls.Add($label)
    $top = [int][math]::Ceiling($label.PreferredHeight / $DpiScale) + 36
    $form.ClientSize = New-Object System.Drawing.Size((S 400), (S ($top + 46)))
    if ($YesNo) {
        $yes = New-Btn $form (T 'yes') 184 $top 96 30 -Primary
        $yes.DialogResult = 'Yes'
        $no = New-Btn $form (T 'no') 288 $top 96 30
        $no.DialogResult = 'No'
        $form.AcceptButton = $yes
        $form.CancelButton = $no
    } else {
        $ok = New-Btn $form (T 'ok') 288 $top 96 30 -Primary
        $ok.DialogResult = 'OK'
        $form.AcceptButton = $ok
        $form.CancelButton = $ok
    }
    Show-Dialog $form
    $answer = $form.DialogResult -eq 'Yes'
    $form.Dispose()
    return $answer
}

# Close every window, main window last
function Stop-App {
    $script:Reopen = $false
    $forms = @([System.Windows.Forms.Application]::OpenForms)
    [array]::Reverse($forms)
    foreach ($form in $forms) { $form.Close() }
}

function Open-ProgramFolder {
    Start-Process -FilePath 'explorer.exe' -ArgumentList ('/select,"{0}"' -f $SelfPath)
}

# ---------------------------------------------------------------- Windows integration
function Set-Shortcut([string]$LinkPath, [string]$Program) {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($LinkPath)
    if ([System.IO.Path]::GetExtension($Program) -eq '.ps1') {
        $link.TargetPath = $PowerShellExe
        $link.Arguments = Get-ScriptArguments $Program
        $link.WindowStyle = 7   # minimized: no console flash
    } else {
        $link.TargetPath = $Program
        $link.Arguments = ''
    }
    $link.WorkingDirectory = Split-Path -Parent $Program
    if (Test-Path -LiteralPath $script:IconPath) { $link.IconLocation = "$($script:IconPath),0" }
    $link.Save()
    [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
}

# Write the enabled autostart value and shortcuts; -RemoveDisabled also deletes the others
function Update-Integration([string]$Program, [switch]$RemoveDisabled) {
    try {
        Save-IconFile
        $runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
        if ($script:Cfg.AutoStart) {
            if ([System.IO.Path]::GetExtension($Program) -eq '.ps1') {
                $command = '"{0}" {1}' -f $PowerShellExe, (Get-ScriptArguments $Program)
            } else {
                $command = '"{0}"' -f $Program
            }
            if (-not (Test-Path $runKey)) { $null = New-Item -Path $runKey -Force }
            $null = New-ItemProperty -Path $runKey -Name $RunValueName -Value $command -PropertyType String -Force -ErrorAction Stop
        } elseif ($RemoveDisabled) {
            Remove-ItemProperty -Path $runKey -Name $RunValueName -ErrorAction SilentlyContinue
        }

        $links = @(
            @{ On = $script:Cfg.StartMenuShortcut; Path = Join-Path ([Environment]::GetFolderPath('Programs')) "$StartMenuName.lnk" }
            @{ On = $script:Cfg.DesktopShortcut; Path = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) "$DesktopName.lnk" }
        )
        foreach ($link in $links) {
            if ($link.On) { Set-Shortcut $link.Path $Program }
            elseif ($RemoveDisabled -and (Test-Path -LiteralPath $link.Path)) { Remove-Item -LiteralPath $link.Path -Force -ErrorAction Stop }
        }
    } catch {
        [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn)
    }
}

# ---------------------------------------------------------------- First launch and install
function Test-RiskyFolder([string]$Folder) {
    try { $full = [System.IO.Path]::GetFullPath($Folder).TrimEnd('\') } catch { return $true }
    $under = { param($root) $root -and ($full -eq $root.TrimEnd('\') -or $full.StartsWith($root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) }

    foreach ($safe in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramW6432, $env:ProgramData)) {
        if (& $under $safe) { return $false }
    }
    if ($full -eq [System.IO.Path]::GetPathRoot($full + '\').TrimEnd('\')) { return $true }
    if ((& $under $env:SystemRoot) -or (& $under ([System.IO.Path]::GetTempPath()))) { return $true }

    $exact = @('UserProfile', 'DesktopDirectory', 'MyDocuments', 'MyPictures', 'MyVideos', 'MyMusic') |
        ForEach-Object { [Environment]::GetFolderPath($_) }
    $exact += Join-Path $env:USERPROFILE 'Downloads'
    foreach ($path in $exact) {
        if ($path -and $full -eq $path.TrimEnd('\')) { return $true }
    }
    if (Test-Path -LiteralPath $full) {
        $others = @(Get-ChildItem -LiteralPath $full -File -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -ne $SelfPath })
        if ($others.Count -ge 5) { return $true }
    }
    return $false
}

# Copy the program, prepare its data, apply the options and start it. Returns $true on success.
function Install-App([string]$Folder, [bool]$DeleteOld, [string]$Lang) {
    try {
        $Folder = [System.IO.Path]::GetFullPath($Folder)
        [void][System.IO.Directory]::CreateDirectory($Folder)
        $target = Join-Path $Folder ($AppName + [System.IO.Path]::GetExtension($SelfPath))
        if ($target -ne $SelfPath) {
            if ((Test-Path -LiteralPath $target) -and -not (Show-Msg (T 'exists_confirm') -YesNo)) { return $false }
            Copy-Item -LiteralPath $SelfPath -Destination $target -Force -ErrorAction Stop
            if ((Get-Sha256 $target) -ne (Get-Sha256 $SelfPath)) { throw (T 'upd_bad_hash') }
        }
        Set-DataDir $Folder
        Initialize-DataFiles
        $script:CanSave = $true
        Use-Language $Lang
        Save-Config
        $script:Remote.SyncedVersion = $Version
        Save-RemoteList
        Update-Integration -Program $target -RemoveDisabled
        if ($DeleteOld -and $target -ne $SelfPath) {
            $info = @{ Path = $SelfPath; Hash = (Get-Sha256 $SelfPath) }
            Write-TextFile $script:CleanupPath ($info | ConvertTo-Json)
        }
        Start-App -Path $target
        return $true
    } catch {
        $script:CanSave = $false
        Set-DataDir (Split-Path -Parent $SelfPath)
        [void](Show-Msg (T 'install_failed' $_.Exception.Message) -Warn)
        return $false
    }
}

# Switch to a language, downloading it first if needed (stays in English on failure)
function Use-Language([string]$Code) {
    Import-Resources
    if (-not $script:Languages.Contains($Code)) {
        if (Install-Resources 'lang' @($Code)) { Import-Resources }
    }
    if ($script:Languages.Contains($Code)) { $script:Cfg.Lang = $Code }
    else { [void](Show-Msg (T 'dl_failed' $Code) -Warn) }
}

# Returns @{ Result = 'stay' | 'installed' | 'cancel'; Lang }. The installer is always in English.
function Show-FirstLaunch {
    $current = Split-Path -Parent $SelfPath
    $default = $current
    if (Test-RiskyFolder $current) { $default = Join-Path $env:USERPROFILE $AppName }
    $script:Cfg.Lang = 'en'
    Set-Theme
    $null = Update-RemoteList   # offline: only English is offered

    $choices = Get-Choices 'lang' $script:Languages
    $lang = [System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName
    if (-not $choices.Contains($lang)) { $lang = 'en' }
    $state = @{ Result = 'cancel'; Lang = $lang; Boxes = @{} }

    $form = New-BaseForm "$AppName - $(T 'first_title')" 480 420
    [void](New-Label $form (T 'first_intro') 16 12 448 40)
    [void](New-Label $form (T 'first_folder') 16 56 448)
    $state.Text = New-TextBox $form $default 16 80 336
    [void](New-Btn $form (T 'browse') 360 78 104 28 {
        $picker = New-Object System.Windows.Forms.FolderBrowserDialog
        $picker.SelectedPath = $state.Text.Text
        if ($picker.ShowDialog() -eq 'OK') { $state.Text.Text = $picker.SelectedPath }
        $picker.Dispose()
    })
    $state.Warning = New-Label $form (T 'risky_warning') 16 108 448 36
    $state.Warning.ForeColor = $script:Pal.Warning
    $state.Warning.Visible = Test-RiskyFolder $default
    $state.Text.Add_TextChanged({ $state.Warning.Visible = Test-RiskyFolder $this.Text })

    [void](New-Label $form (T 'lbl_language') 16 150 140)
    $state.Combo = New-Combo $form $choices $lang 160 147 200

    $options = @(
        @{ Key = 'AutoStart'; Text = T 'opt_autostart' }
        @{ Key = 'StartMenuShortcut'; Text = T 'opt_startmenu' }
        @{ Key = 'DesktopShortcut'; Text = T 'opt_desktop' }
        @{ Key = 'MinToTray'; Text = T 'opt_tray' }
    )
    $y = 184
    foreach ($option in $options) {
        $state.Boxes[$option.Key] = New-Check $form $option.Text 16 $y 448 $script:Cfg[$option.Key]
        $y += 28
    }
    $state.Delete = New-Check $form (T 'opt_delete_old') 16 $y 448 $false

    # Copy the window values into the state and the config
    $state.Read = {
        $state.Folder = $state.Text.Text.Trim()
        $state.DeleteOld = $state.Delete.Checked
        $state.Lang = $state.Combo.Tag[$state.Combo.SelectedIndex]
        foreach ($key in $state.Boxes.Keys) { $script:Cfg[$key] = $state.Boxes[$key].Checked }
    }

    [void](New-Btn $form (T 'btn_install') 16 364 220 40 {
        & $state.Read
        if (-not $state.Folder) { return }
        if ((Test-RiskyFolder $state.Folder) -and -not (Show-Msg (T 'risky_confirm') -YesNo -Warn)) { return }
        if (Install-App $state.Folder $state.DeleteOld $state.Lang) {
            $state.Result = 'installed'
            $this.FindForm().Close()
        }
    } -Primary)
    [void](New-Btn $form (T 'btn_stay') 244 364 220 40 {
        & $state.Read
        $state.Result = 'stay'
        $this.FindForm().Close()
    })
    Show-Dialog $form
    $form.Dispose()
    return @{ Result = $state.Result; Lang = $state.Lang }
}

# Delete the old file left by the installer (a few retries, only if unchanged)
function Start-Cleanup {
    if (-not (Test-Path -LiteralPath $script:CleanupPath)) { return }
    try { $info = Read-Json $script:CleanupPath } catch { $info = $null }
    $valid = $info -and $info.Path -and $info.Hash -and
        (@('.ps1', '.exe') -contains [System.IO.Path]::GetExtension([string]$info.Path)) -and
        ([string]$info.Path -ne $SelfPath)
    if (-not $valid) { Remove-Item -LiteralPath $script:CleanupPath -Force -ErrorAction SilentlyContinue; return }

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 2000
    $timer.Tag = @{ Path = [string]$info.Path; Hash = [string]$info.Hash; Tries = 0 }
    $timer.Add_Tick({
        $job = $this.Tag
        $job.Tries++
        $done = $false
        try {
            if (-not (Test-Path -LiteralPath $job.Path)) { $done = $true }
            elseif ((Get-Sha256 $job.Path) -ne $job.Hash) { $done = $true }   # changed: keep it
            else { Remove-Item -LiteralPath $job.Path -Force -ErrorAction Stop; $done = $true }
        } catch { }
        if ($done -or $job.Tries -ge 8) {
            $this.Stop(); $this.Dispose()
            Remove-Item -LiteralPath $script:CleanupPath -Force -ErrorAction SilentlyContinue
        }
    })
    $timer.Start()
}

# ---------------------------------------------------------------- Updates
$script:Check = $null   # pending check: @{ Task; Client; Silent; Timer }

function New-HttpClient([int]$TimeoutSeconds) {
    Import-LazyAssembly 'System.Net.Http'
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
    $client = New-Object System.Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds($TimeoutSeconds)
    $client.DefaultRequestHeaders.Add('User-Agent', $AppName)
    return $client
}

function ConvertTo-Version([string]$Text) {
    if ($Text -notmatch '^\s*[vV]?(\d+)\.(\d+)\.(\d+)\s*$') { return $null }
    New-Object System.Version([int]$Matches[1], [int]$Matches[2], [int]$Matches[3])
}

# Asynchronous check of the latest GitHub release
function Start-UpdateCheck([switch]$Silent) {
    if ($script:Check) {
        if (-not $Silent) { $script:Check.Silent = $false }
        return
    }
    try {
        $client = New-HttpClient 10
        $task = $client.GetStringAsync("https://api.github.com/repos/$GithubOwner/$GithubRepo/releases/latest")
    } catch {
        if (-not $Silent) { [void](Show-Msg (T 'upd_error' $_.Exception.Message) -Warn) }
        return
    }
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 250
    $script:Check = @{ Task = $task; Client = $client; Silent = [bool]$Silent; Timer = $timer }
    $timer.Add_Tick({ if ($script:Check -and $script:Check.Task.IsCompleted) { Complete-UpdateCheck } })
    $timer.Start()
}

function Complete-UpdateCheck {
    $check = $script:Check
    $script:Check = $null
    $check.Timer.Stop(); $check.Timer.Dispose()
    try {
        $release = $check.Task.GetAwaiter().GetResult() | ConvertFrom-Json
        $latest = ConvertTo-Version $release.tag_name
        if (-not $latest) { throw "Invalid tag: $($release.tag_name)" }
        if ($latest -gt (ConvertTo-Version $Version)) {
            if ($script:MainForm -and -not $script:MainForm.Visible) { Restore-MainWindow }
            if (Show-Msg (T 'upd_ask' "$latest") -YesNo) { Install-Update $release }
        } elseif (-not $check.Silent) {
            [void](Show-Msg (T 'upd_latest'))
        }
    } catch {
        if (-not $check.Silent) { [void](Show-Msg (T 'upd_error' $_.Exception.Message) -Warn) }
    } finally {
        $check.Client.Dispose()
    }
}

# Small waiting window until an async task ends, then returns its result
function Wait-Task($Task, [string]$Text) {
    $script:WaitTask = $Task
    $form = New-BaseForm $AppName 360 80
    $form.ControlBox = $false
    [void](New-Label $form $Text 16 28 328)
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 200
    $timer.Tag = $form
    $timer.Add_Tick({ if ($script:WaitTask.IsCompleted) { $this.Stop(); $this.Tag.Close() } })
    $form.Add_FormClosing({ if (-not $script:WaitTask.IsCompleted) { $_.Cancel = $true } })
    $timer.Start()
    Show-Dialog $form
    $timer.Dispose()
    $form.Dispose()
    return , ($Task.GetAwaiter().GetResult())   # keep byte[] as one object
}

# Release asset with this exact name; only GitHub links are accepted
function Get-AssetUrl($Release, [string]$Name) {
    $asset = @($Release.assets) | Where-Object { $_.name -ceq $Name } | Select-Object -First 1
    if (-not $asset) { return $null }
    $url = [string]$asset.browser_download_url
    if (-not $url.StartsWith('https://github.com/', [StringComparison]::OrdinalIgnoreCase)) { throw (T 'upd_bad_link') }
    return $url
}

# Throws when the downloaded program is not usable
function Test-Download([string]$Path) {
    if ([System.IO.Path]::GetExtension($SelfPath) -eq '.ps1') {
        $tokens = $null; $errors = $null
        $code = [System.IO.File]::ReadAllText($Path, $Utf8)
        $null = [System.Management.Automation.Language.Parser]::ParseInput($code, [ref]$tokens, [ref]$errors)
        if (-not $code.Trim() -or $errors.Count -gt 0) { throw (T 'upd_bad_file') }
    } else {
        $bytes = [System.IO.File]::ReadAllBytes($Path)
        if ($bytes.Length -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) { throw (T 'upd_bad_file') }
    }
}

# Exe: a hidden helper waits for this process to exit, swaps the files and restarts
function Start-SwapHelper([string]$NewFile, [string]$BackupFile) {
    $q = { param($s) "'" + [System.Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($s) + "'" }
    $helper = @"
Wait-Process -Id $PID -Timeout 60 -ErrorAction SilentlyContinue
`$swapped = `$false
for (`$i = 0; `$i -lt 30 -and -not `$swapped; `$i++) {
    try { [System.IO.File]::Replace($(& $q $NewFile), $(& $q $SelfPath), $(& $q $BackupFile)); `$swapped = `$true }
    catch { Start-Sleep -Milliseconds 500 }
}
if (`$swapped) { Start-Process -FilePath $(& $q $SelfPath) -ArgumentList '-Updated' }
else { Start-Process -FilePath $(& $q $SelfPath) }
"@
    $encoded = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($helper))
    Start-Process -FilePath $PowerShellExe -ArgumentList "-NoProfile -WindowStyle Hidden -EncodedCommand $encoded" -WindowStyle Hidden
}

function Install-Update($Release) {
    $client = $null
    $newFile = "$SelfPath.new"
    try {
        $assetName = $AppName + [System.IO.Path]::GetExtension($SelfPath)
        $url = Get-AssetUrl $Release $assetName
        if (-not $url) { throw (T 'upd_no_asset' $assetName) }
        $client = New-HttpClient 120
        $bytes = Wait-Task $client.GetByteArrayAsync($url) (T 'upd_downloading')
        [System.IO.File]::WriteAllBytes($newFile, $bytes)

        $hashUrl = Get-AssetUrl $Release "$assetName.sha256"
        if ($hashUrl) {
            $hashText = Wait-Task $client.GetStringAsync($hashUrl) (T 'upd_downloading')
            if ($hashText -notmatch '\b[0-9A-Fa-f]{64}\b' -or $Matches[0] -ne (Get-Sha256 $newFile)) { throw (T 'upd_bad_hash') }
        }
        Test-Download $newFile

        $backup = "$SelfPath.bak"
        if ($IsExe) {
            Start-SwapHelper $newFile $backup
        } else {
            [System.IO.File]::Replace($newFile, $SelfPath, $backup)
            Start-App -Path $SelfPath -AfterUpdate
        }
        Stop-App
    } catch {
        Remove-Item -LiteralPath $newFile -Force -ErrorAction SilentlyContinue
        [void](Show-Msg (T 'upd_failed' $_.Exception.Message) -Warn)
    } finally {
        if ($client) { $client.Dispose() }
    }
}

function Show-Updates {
    $form = New-BaseForm "$AppName - $(T 'updates')" 440 320
    [void](New-Label $form "$AppName v$Version" 16 12 408 30 -Title)
    [void](New-Label $form (T 'upd_author' $Author) 16 48 408)
    $link = New-Object System.Windows.Forms.LinkLabel
    $link.Text = $RepoUrl
    $link.LinkColor = $script:Pal.Text
    $link.ActiveLinkColor = $script:Pal.Accent
    $link.Add_LinkClicked({ Start-Process $RepoUrl })
    [void](Add-Control $form $link 16 72 408 22)
    if ($IsExe) { $kind = T 'upd_kind_exe' } else { $kind = T 'upd_kind_script' }
    [void](New-Label $form $kind 16 98 408 -Muted)
    [void](New-TextBox $form $SelfPath 16 124 272 -ReadOnly)
    [void](New-Btn $form (T 'open_folder') 296 122 128 28 { Open-ProgramFolder })
    $startup = New-Check $form (T 'upd_startup') 16 162 408 $script:Cfg.CheckUpdates
    $startup.Add_CheckedChanged({ $script:Cfg.CheckUpdates = $this.Checked; Save-Config })
    [void](New-Btn $form (T 'upd_check') 16 202 200 36 { Start-UpdateCheck } -Primary)
    [void](New-Btn $form (T 'upd_manual') 224 202 200 36 { Start-Process "$RepoUrl/releases" })
    [void](New-CloseBtn $form $form 328 274)
    Show-Dialog $form
    $form.Dispose()
}

# ---------------------------------------------------------------- Settings
function Show-Settings {
    $form = New-BaseForm "$AppName - $(T 'settings_title')" 440 412
    $ui = @{ Reopen = $false }

    # Zone 1: language and theme
    $zone = New-Zone $form 12 12 416 82
    [void](New-Label $zone (T 'lbl_language') 12 15 140)
    $langCombo = New-Combo $zone (Get-Choices 'lang' $script:Languages) $script:Cfg.Lang 160 12 204
    [void](New-Label $zone (T 'lbl_theme') 12 49 140)
    $themeCombo = New-Combo $zone (Get-Choices 'themes' $script:Themes) $script:Cfg.Theme 160 46 204
    $langCombo.Add_SelectedIndexChanged({
        Use-Language $this.Tag[$this.SelectedIndex]
        Save-Config; $ui.Reopen = $true; $this.FindForm().Close()
    })
    $themeCombo.Add_SelectedIndexChanged({
        $code = $this.Tag[$this.SelectedIndex]
        if (-not $script:Themes.Contains($code)) {
            if (Install-Resources 'themes' @($code)) { Import-Resources }
        }
        if ($script:Themes.Contains($code)) { $script:Cfg.Theme = $code }
        else { [void](Show-Msg (T 'dl_failed' $code) -Warn) }
        Save-Config; $ui.Reopen = $true; $this.FindForm().Close()
    })
    $refresh = New-Btn $zone ([string][char]0xE72C) 374 26 30 30 {
        Sync-Resources -ShowErrors
        Import-Resources   # also picks up files added by hand
        if (-not $script:Languages.Contains($script:Cfg.Lang)) { $script:Cfg.Lang = 'en' }
        if (-not $script:Themes.Contains($script:Cfg.Theme)) { $script:Cfg.Theme = 'dark' }
        $ui.Reopen = $true; $this.FindForm().Close()
    }
    $refresh.Font = New-Object System.Drawing.Font('Segoe MDL2 Assets', 10)
    $tip = New-Object System.Windows.Forms.ToolTip
    $tip.SetToolTip($refresh, (T 'refresh'))

    # Zone 2: converter option and program folder
    $zone = New-Zone $form 12 104 416 68
    $after = New-Check $zone (T 'opt_after_output') 12 12 192 $script:Cfg.MinimizeAfterOutput
    $after.Height = S 44   # room for two lines
    $after.Add_CheckedChanged({ $script:Cfg.MinimizeAfterOutput = $this.Checked; Save-Config })
    [void](New-Btn $zone (T 'open_folder') 212 12 192 44 { Open-ProgramFolder })

    # Zone 3: options
    $zone = New-Zone $form 12 182 416 172
    $rows = @(
        @{ Key = 'AutoStart'; Text = T 'opt_autostart' }
        @{ Key = 'StartMenuShortcut'; Text = T 'opt_startmenu' }
        @{ Key = 'DesktopShortcut'; Text = T 'opt_desktop' }
        @{ Key = 'MinToTray'; Text = T 'opt_tray' }
        @{ Key = 'MinimizeWindow'; Text = T 'opt_minimize' }
        @{ Key = 'CloseAfterStart'; Text = T 'opt_close_after' }
    )
    $y = 8
    foreach ($row in $rows) {
        $box = New-Check $zone $row.Text 12 $y 392 $script:Cfg[$row.Key]
        $box.Tag = $row.Key
        $ui[$row.Key] = $box
        $y += 26
        $box.Add_CheckedChanged({
            $key = [string]$this.Tag
            $script:Cfg[$key] = $this.Checked
            Save-Config
            if (@('AutoStart', 'StartMenuShortcut', 'DesktopShortcut') -contains $key) {
                Update-Integration -Program $SelfPath -RemoveDisabled
            }
            if ($key -eq 'MinToTray') {
                $ui.MinimizeWindow.Enabled = -not $this.Checked
                if ($script:Tray) { $script:Tray.Visible = $this.Checked }
            }
        })
    }
    $ui.MinimizeWindow.Enabled = -not $script:Cfg.MinToTray

    # Zone 4: footer
    [void](New-Label $form "$AppName v$Version" 12 375 204 -Muted)
    [void](New-Btn $form (T 'updates') 220 370 108 30 { Show-Updates })
    [void](New-CloseBtn $form $form 332 370)

    Show-Dialog $form
    $tip.Dispose()
    $form.Dispose()
    TrimMemory
    if ($ui.Reopen -and $script:MainForm) {   # apply language / theme: reopen the windows
        $script:Reopen = $true
        $script:ReopenSettings = $true
        $script:MainForm.Close()
    }
}

# ---------------------------------------------------------------- Main window plumbing
function Restore-MainWindow {
    $script:MainForm.Show()
    $script:MainForm.WindowState = 'Normal'
    $script:MainForm.Activate()
    [void][TemplateNative]::SetForegroundWindow($script:MainForm.Handle)
    Set-TimerPace $false
}

function New-TrayIcon {
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    $show = $menu.Items.Add((T 'tray_show'))
    $show.Add_Click({ Restore-MainWindow })
    $quit = $menu.Items.Add((T 'tray_quit'))
    $quit.Add_Click({ Stop-App })
    $tray = New-Object System.Windows.Forms.NotifyIcon
    $tray.Icon = $script:TrayIcon
    $tray.Text = $AppName.Substring(0, [math]::Min(63, $AppName.Length))
    $tray.ContextMenuStrip = $menu
    $tray.Add_DoubleClick({ Restore-MainWindow })
    $tray.Visible = $script:Cfg.MinToTray
    return $tray
}

# Call this when your main action has started: close, else tray, else minimize
function Invoke-AfterStart {
    if ($script:Cfg.CloseAfterStart) { Stop-App }
    elseif ($script:Cfg.MinToTray -or $script:Cfg.MinimizeWindow) { $script:MainForm.WindowState = 'Minimized' }
}

# Actions done once, when the first main window is shown
function Invoke-Startup {
    foreach ($warning in $script:IconWarnings) { [void](Show-Msg $warning -Warn) }
    if ($Updated) { [void](Show-Msg (T 'upd_done' $Version)) }
    Start-Cleanup
    Start-Delayed 4000 { TrimMemory }
    if ($script:Cfg.CheckUpdates -and -not $Updated) { Start-UpdateCheck -Silent }
}

# Show the main window until it closes; reopens after a language or theme change
function Start-MainLoop {
    $script:StartupDone = $false
    do {
        $script:Reopen = $false
        Set-Theme
        $script:MainForm = New-MainWindow
        $script:Tray = New-TrayIcon
        $script:MainForm.Add_Resize({
            if ($this.WindowState -eq 'Minimized') {
                if ($script:Cfg.MinToTray) { $this.Hide() }
                Set-TimerPace $true
                TrimMemory
            } else {
                Set-TimerPace $false
            }
        })
        $script:MainForm.Add_Shown({
            if (-not $script:StartupDone) {
                $script:StartupDone = $true
                Invoke-Startup
            } elseif ($script:ReopenSettings) {
                $script:ReopenSettings = $false
                Show-Settings
            }
        })
        [System.Windows.Forms.Application]::Run($script:MainForm)
        $script:Tray.Visible = $false
        $script:Tray.Dispose()
        $script:MainForm.Dispose()
        $script:MainForm = $null
    } while ($script:Reopen)
    if ($script:Check) { $script:Check.Timer.Stop(); $script:Check.Client.Dispose(); $script:Check = $null }
    foreach ($timer in $script:AppTimers) { $timer.Stop(); $timer.Dispose() }
    $script:AppTimers.Clear()
}

# ---------------------------------------------------------------- Startup
function Start-Framework {
    $script:NeedRestore = [bool]$Relaunched -and -not $IsExe
    $script:MainForm = $null
    $script:Tray = $null
    $script:ReopenSettings = $false

    Set-DataDir (Split-Path -Parent $SelfPath)
    $firstLaunch = -not $IsIse -and -not $Updated -and -not (Test-Path -LiteralPath $script:ConfigPath)
    $script:CanSave = -not $firstLaunch

    if (-not $firstLaunch) { try { Initialize-DataFiles } catch { } }   # read-only folder: built-ins
    Import-Resources
    Import-RemoteList
    Import-Config
    Set-Theme
    Import-Icons

    if ($firstLaunch) {
        $choice = Show-FirstLaunch
        if ($choice.Result -ne 'stay') { return }
        $script:CanSave = $true
        try { Initialize-DataFiles } catch { [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn) }
        Use-Language $choice.Lang
        Set-Theme
        Import-Icons
        Save-Config
        $script:Remote.SyncedVersion = $Version
        Save-RemoteList
        Update-Integration -Program $SelfPath -RemoveDisabled
    } else {
        if (-not (Test-Path -LiteralPath $script:ConfigPath)) { Save-Config }
        Save-IconFile
        if (-not $IsIse) { Update-Integration -Program $SelfPath }   # follow a moved file
        # New program version: update the downloaded files (retried next start on failure)
        if ($script:Remote.SyncedVersion -ne $Version) {
            if (@(Get-DownloadedCodes 'lang' $BuiltinLang) + @(Get-DownloadedCodes 'themes' $BuiltinTheme)) {
                Sync-Resources
                Import-Resources
                Set-Theme
            } else {
                $script:Remote.SyncedVersion = $Version
                Save-RemoteList
            }
        }
    }
    Start-MainLoop
}


# ######################################################################
#                          YOUR APP STARTS HERE
#  Image to base64 converter. New-MainWindow must return the form.
#  New text: add the key to the English block above and to lang\*.json in the repo.
# ######################################################################

# Loaded image. Kept outside the window, which is rebuilt after a language or theme change.
$script:Doc = @{ Image = $null; Stream = $null; Size = 0; Base64 = ''; Mime = ''; Name = 'image' }
$script:Ui = @{}              # controls of the main window
$script:DropPath = $null      # file waiting to be opened after a drop
$DisplayLimit = 20000         # characters shown in the text box, to keep the window responsive

function Format-Size([long]$Bytes) {
    if ($Bytes -ge 1MB) { return T 'size_mb' ('{0:N2}' -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return T 'size_kb' ('{0:N2}' -f ($Bytes / 1KB)) }
    return T 'size_b' "$Bytes"
}

# MIME type of the real content, whatever the file extension is
function Get-ImageMime([System.Drawing.Image]$Image, [byte[]]$Bytes) {
    if ($Bytes[0] -eq 0 -and $Bytes[1] -eq 0 -and $Bytes[2] -eq 1 -and $Bytes[3] -eq 0) { return 'image/x-icon' }   # .ico
    foreach ($codec in [System.Drawing.Imaging.ImageCodecInfo]::GetImageDecoders()) {
        if ($codec.FormatID -eq $Image.RawFormat.Guid) { return $codec.MimeType }
    }
    return 'image/png'
}

# 'data:image/...;base64,' when the option is on, else an empty string
function Get-OutputPrefix {
    if ($script:Cfg.DataUriPrefix -and $script:Doc.Base64) { return "data:$($script:Doc.Mime);base64," }
    return ''
}

function Get-OutputText { (Get-OutputPrefix) + $script:Doc.Base64 }

# Wait for an async task; the waiting window only appears when it is slow
function Wait-ShortTask($Task, [string]$Text) {
    [void][System.Threading.Tasks.Task]::WaitAny([System.Threading.Tasks.Task[]]@($Task), 200)
    if (-not $Task.IsCompleted) { $null = Wait-Task $Task $Text }
    $null = $Task.GetAwaiter().GetResult()   # throws when the task failed
}

function Read-FileBytes([string]$Path) {
    $file = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite, 81920, $true)
    $memory = New-Object System.IO.MemoryStream
    try {
        Wait-ShortTask $file.CopyToAsync($memory) (T 'loading')
        return , $memory.ToArray()   # keep byte[] as one object
    } finally { $file.Dispose(); $memory.Dispose() }
}

function Write-FileText([string]$Path, [string]$Text) {
    $bytes = $Utf8.GetBytes($Text)
    $file = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None, 81920, $true)
    try { Wait-ShortTask $file.WriteAsync($bytes, 0, $bytes.Length) (T 'saving') }
    finally { $file.Dispose() }
}

# Show the current image and its base64 text in the main window
function Update-MainWindow {
    $doc = $script:Doc
    $ui = $script:Ui
    $loaded = $null -ne $doc.Image
    $ui.Preview.Image = $doc.Image
    $ui.Hint.Visible = -not $loaded
    $ui.Copy.Enabled = $loaded
    $ui.Save.Enabled = $loaded
    if (-not $loaded) { $ui.Info.Text = T 'no_image'; $ui.Output.Text = ''; return }

    $prefix = Get-OutputPrefix
    $ui.Info.Text = T 'image_info' $doc.Image.Width, $doc.Image.Height, (Format-Size $doc.Size), (Format-Size ($prefix.Length + $doc.Base64.Length))
    if ($doc.Base64.Length -gt $DisplayLimit) {
        $ui.Output.Text = $prefix + $doc.Base64.Substring(0, $DisplayLimit) + "`r`n[... $(T 'truncated')]"
    } else {
        $ui.Output.Text = $prefix + $doc.Base64
    }
}

# Replace the current image. The previous one is kept when the bytes are not an image.
function Set-Document([byte[]]$Bytes, [string]$Name) {
    $stream = New-Object System.IO.MemoryStream(, $Bytes)   # must stay open as long as the image is used
    try { $image = [System.Drawing.Image]::FromStream($stream) }
    catch {
        $stream.Dispose()
        [void](Show-Msg (T 'bad_image') -Warn)
        return
    }
    $old = $script:Doc
    $script:Doc = @{
        Image  = $image
        Stream = $stream
        Size   = $Bytes.Length
        Base64 = [Convert]::ToBase64String($Bytes)
        Mime   = Get-ImageMime $image $Bytes
        Name   = $Name
    }
    Update-MainWindow
    if ($old.Image) { $old.Image.Dispose(); $old.Stream.Dispose() }
}

function Open-ImageFile([string]$Path) {
    try {
        $bytes = Read-FileBytes $Path
        Set-Document $bytes ([System.IO.Path]::GetFileNameWithoutExtension($Path))
    } catch { [void](Show-Msg (T 'action_failed' $_.Exception.GetBaseException().Message) -Warn) }
}

function Select-ImageFile {
    $picker = New-Object System.Windows.Forms.OpenFileDialog
    $picker.Filter = "$(T 'filter_images')|*.png;*.jpg;*.jpeg;*.gif;*.bmp;*.ico"
    $picked = $picker.ShowDialog() -eq 'OK'
    $path = $picker.FileName
    $picker.Dispose()
    if ($picked) { Open-ImageFile $path }
}

function Import-ClipboardImage {
    try {
        $image = [System.Windows.Forms.Clipboard]::GetImage()
        if (-not $image) { [void](Show-Msg (T 'no_clipboard_image')); return }
        $memory = New-Object System.IO.MemoryStream
        try {
            $image.Save($memory, [System.Drawing.Imaging.ImageFormat]::Png)
            Set-Document $memory.ToArray() 'capture'
        } finally { $image.Dispose(); $memory.Dispose() }
    } catch { [void](Show-Msg (T 'action_failed' $_.Exception.GetBaseException().Message) -Warn) }
}

function Copy-Output {
    try { [System.Windows.Forms.Clipboard]::SetText((Get-OutputText)) }
    catch { [void](Show-Msg (T 'action_failed' $_.Exception.GetBaseException().Message) -Warn); return }
    Complete-Output
}

function Save-Output {
    $picker = New-Object System.Windows.Forms.SaveFileDialog
    $picker.Filter = "$(T 'filter_text') (*.txt)|*.txt"
    $picker.FileName = "$($script:Doc.Name)-base64img.txt"
    $picked = $picker.ShowDialog() -eq 'OK'
    $path = $picker.FileName
    $picker.Dispose()
    if (-not $picked) { return }
    try { Write-FileText $path (Get-OutputText) }
    catch { [void](Show-Msg (T 'action_failed' $_.Exception.GetBaseException().Message) -Warn); return }
    Complete-Output
}

# After a successful copy or save. Nothing happens unless the user turned an option on.
function Complete-Output {
    $cfg = $script:Cfg
    if ($cfg.CloseAfterStart -or $cfg.MinimizeAfterOutput) {
        Invoke-AfterStart   # closes, or minimizes when a minimize option is on
        if (-not $cfg.CloseAfterStart) { $script:MainForm.WindowState = 'Minimized' }
    } elseif ($cfg.MinimizeWindow -and -not $cfg.MinToTray) {
        Invoke-AfterStart
    }
}

function New-MainWindow {
    $form = New-BaseForm $AppName 600 548
    $ui = @{}
    $script:Ui = $ui

    [void](New-Btn $form (T 'choose_image') 12 12 190 30 { Select-ImageFile } -Primary)
    [void](New-Btn $form (T 'paste') 210 12 110 30 { Import-ClipboardImage })
    [void](New-Btn $form (T 'settings') 468 12 120 30 { Show-Settings })

    $preview = New-Object System.Windows.Forms.PictureBox
    $preview.SizeMode = 'Zoom'
    $preview.BorderStyle = 'FixedSingle'
    $preview.BackColor = $script:Pal.Panel
    $ui.Preview = Add-Control $form $preview 12 52 576 230
    $ui.Hint = New-Label $preview (T 'drop_hint') 10 90 554 48 -Muted
    $ui.Hint.TextAlign = 'MiddleCenter'

    $ui.Info = New-Label $form '' 12 290 576
    $ui.Output = New-TextBox $form '' 12 316 576 -ReadOnly
    $ui.Output.Multiline = $true
    $ui.Output.ScrollBars = 'Vertical'
    $ui.Output.Height = S 150

    $prefix = New-Check $form (T 'opt_prefix') 12 474 576 $script:Cfg.DataUriPrefix
    $prefix.Add_CheckedChanged({
        $script:Cfg.DataUriPrefix = $this.Checked
        Save-Config
        Update-MainWindow
    })
    $ui.Copy = New-Btn $form (T 'copy') 12 506 130 30 { Copy-Output } -Primary
    $ui.Save = New-Btn $form (T 'save_as') 150 506 170 30 { Save-Output }

    # Drop an image file anywhere on the window. CanFocus is false while a dialog is open.
    $form.AllowDrop = $true
    $form.Add_DragEnter({
        if ($this.CanFocus -and $_.Data.GetDataPresent([System.Windows.Forms.DataFormats]::FileDrop)) { $_.Effect = 'Copy' }
        else { $_.Effect = 'None' }
    })
    $form.Add_DragDrop({
        $files = @($_.Data.GetData([System.Windows.Forms.DataFormats]::FileDrop))
        if (-not $files -or -not $this.CanFocus) { return }
        $script:DropPath = [string]$files[0]
        [void]$this.Activate()
        Start-Delayed 1 { Open-ImageFile $script:DropPath }   # let the source window (Explorer) finish first
    })

    Update-MainWindow
    return $form
}

Start-Framework
