cd C:/Users/sasor/Desktop/client/source_SERVER_BIN/source/src/client/Main
set PATH=.\;;%PATH%

if [%1]==[--debugger] (
	SHIFT
)

"C:/Users/sasor/Desktop/client/source_SERVER_BIN/source/bin/client/RelWithDebInfo/run_dev.exe"  
pause
