@echo off
setlocal

REM ============================================================================
REM  build.bat - paint_tool
REM  NOTE: keep this file ASCII-only. cmd.exe parses .bat in the OEM codepage,
REM        so multi-byte (e.g. Chinese) comments corrupt tokenization.
REM ============================================================================

REM ===== toolchain (fixed absolute paths) =====
set CXX=D:\gcc\ucrt64\bin\g++.exe

set VK_HEADERS=D:\code\warehouse\Vulkan-Headers-1.4.359\include
set VK_HPP=D:\code\warehouse\Vulkan-Hpp-1.4.359
set IMGUI=D:\code\warehouse\imgui-1.92.9b
set OPENCV=D:\code\warehouse\opencv-5.x
set OPENCV_BUILD=%OPENCV%\build_mingw
set OPENCV_INSTALL=%OPENCV_BUILD%\install

REM ===== sources (layered) =====
REM   core     : config / json / journal   - no UI, no graphics deps
REM   platform : Win32 file dialog
REM   paint    : canvas + brush geometry   - OpenCV only
REM   ui       : reusable ImGui widgets
REM   render   : Vulkan setup + frame orchestration + UI layout
set SRC_APP=src\main.cpp src\render\Renderer.cpp src\render\VulkanContext.cpp
set SRC_CORE=src\core\Json.cpp src\core\AppConfig.cpp src\core\Journal.cpp
set SRC_PLATFORM=src\platform\FileDialog.cpp
set SRC_PAINT=src\paint\PaintCanvas.cpp src\paint\Brush.cpp
set SRC_UI=src\ui\Widgets.cpp
set SRC_IMGUI="%IMGUI%\imgui.cpp" "%IMGUI%\imgui_draw.cpp" "%IMGUI%\imgui_tables.cpp" "%IMGUI%\imgui_widgets.cpp" "%IMGUI%\backends\imgui_impl_win32.cpp" "%IMGUI%\backends\imgui_impl_vulkan.cpp"

set SRC=%SRC_APP% %SRC_CORE% %SRC_PLATFORM% %SRC_PAINT% %SRC_UI% %SRC_IMGUI%

REM ===== compile + link =====
REM NOT linked against vulkan-1.lib (runtime dynamic loading). OpenCV linked statically.
"%CXX%" -std=c++20 -O2 -Wall -Wno-init-list-lifetime -Wno-array-bounds -DIMGUI_IMPL_VULKAN_NO_PROTOTYPES ^
    -Isrc -I"%IMGUI%" -I"%IMGUI%\backends" -I"%VK_HEADERS%" -I"%VK_HPP%" ^
    -I"%OPENCV_INSTALL%\include" ^
    -L"%OPENCV_BUILD%\lib" -L"%OPENCV_BUILD%\3rdparty\lib" ^
    -o paint_tool.exe %SRC% ^
    -lopencv_imgcodecs510 -lopencv_imgproc510 -lopencv_geometry510 -lopencv_flann510 -lopencv_core510 ^
    -llibpng -llibjpeg-turbo -llibtiff -llibwebp -llibopenjp2 -lzlib -llibclapack -llibharfbuzz ^
    -static-libgcc -lgdi32 -luser32 -ldwmapi -lcomdlg32 -lole32

if errorlevel 1 ( echo [ERROR] build failed & exit /b 1 )
echo [OK] paint_tool.exe built
