/* REXX - sp685.cmd: SpacePenguin starten met Qt 6.8.5 van Paul Smedley  */
/*                                                                       */
/* Zet dit bestand naast spacepenguin.exe en start het vanuit CMD:       */
/*    sp685            gewoon starten, zonder meldingen in het venster  */
/*    sp685 log        met meldingen (ook console.log van websites)     */
/*                                                                       */
/* Let op: GEEN --single-process. Daarmee draait alles in een proces en  */
/* in een thread, en wordt alles traag met hoge CPU.                     */

qt = 'h:\usr\qt6-6.8.x'

parse source . . me
dir = filespec('drive', me) || filespec('path', me)
exe = dir || 'spacepenguin.exe'
if stream(exe, 'c', 'query exists') = '' then do
    say 'spacepenguin.exe niet gevonden in' dir
    exit 1
end

/* DLL's en tools van Pauls Qt eerst. BEGINLIBPATH via een echte SET,   */
/* anders werkt de kernel het zoekpad voor DLL's niet bij.               */
'@SET BEGINLIBPATH=' || qt || '\bin;' || qt || '\lib;%BEGINLIBPATH%'
'@SET PATH=' || qt || '\bin;%PATH%'

/* Alleen de DLL's uit dit zoekpad. Zonder LIBPATHSTRICT hergebruikt OS/2 */
/* een al geladen QT6CORE.DLL enz. van een andere Qt (6.8.3 <-> 6.8.5).  */
'@SET LIBPATHSTRICT=T'

/* Oude instellingen voor QtWebEngine 6.2.6 weg. Via value() en niet via  */
/* SET: CMD.EXE weigert een tweede '=' in de waarde (SYS1003).           */
env = 'OS2ENVIRONMENT'
call value 'QTWEBENGINE_CHROMIUM_FLAGS', '', env
call value 'QT_LOGGING_RULES', 'qt.text.font.db=false', env

if translate(arg(1)) = 'LOG' then do
    call value 'SPACEPENGUIN_JS_CONSOLE', '1', env
    '@"' || exe || '"'
end
else do
    call value 'SPACEPENGUIN_JS_CONSOLE', '', env
    '@"' || exe || '" >nul 2>&1'
end
exit rc
