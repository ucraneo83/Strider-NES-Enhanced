// Headless Mesen2 runner for FF1 Ultimate: mesenh <home> <rom> <script.lua> [timeout_s]
// The FF5 Ultimate harness (test/mesenh.cpp there) plus the NES set up: a pad in
// port 1, zeroed power-on RAM, a palette (the core's default palette is all black
// without the UI). The script may use io/os and ends the run with emu.exit(code).
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <fstream>
#include <sstream>
#include <thread>
#include <chrono>
#include "Core/Shared/SettingTypes.h"

extern "C" {
void InitDll();
void InitializeEmu(const char*, void*, void*, bool, bool, bool, bool);
bool LoadRom(char*, char*);
void Pause();
void Resume();
bool IsRunning();
int32_t GetStopCode();
void Stop();
void Release();
void SetEmulationFlag(EmulationFlags, bool);
void SetDebugConfig(DebugConfig);
void SetSnesConfig(SnesConfig);
void SetGbaConfig(GbaConfig);
void SetNesConfig(NesConfig);
int32_t LoadScript(char*, char*, char*, int32_t);
void GetLog(char*, uint32_t);
}

// Mesen's default NTSC palette (ARGB)
static const uint32_t kNesPalette[64] = {
	0xFF666666, 0xFF002A88, 0xFF1412A7, 0xFF3B00A4, 0xFF5C007E, 0xFF6E0040, 0xFF6C0600, 0xFF561D00,
	0xFF333500, 0xFF0B4800, 0xFF005200, 0xFF004F08, 0xFF00404D, 0xFF000000, 0xFF000000, 0xFF000000,
	0xFFADADAD, 0xFF155FD9, 0xFF4240FF, 0xFF7527FE, 0xFFA01ACC, 0xFFB71E7B, 0xFFB53120, 0xFF994E00,
	0xFF6B6D00, 0xFF388700, 0xFF0C9300, 0xFF008F32, 0xFF007C8D, 0xFF000000, 0xFF000000, 0xFF000000,
	0xFFFFFEFF, 0xFF64B0FF, 0xFF9290FF, 0xFFC676FF, 0xFFF36AFF, 0xFFFE6ECC, 0xFFFE8170, 0xFFEA9E22,
	0xFFBCBE00, 0xFF88D800, 0xFF5CE430, 0xFF45E082, 0xFF48CDDE, 0xFF4F4F4F, 0xFF000000, 0xFF000000,
	0xFFFFFEFF, 0xFFC0DFFF, 0xFFD3D2FF, 0xFFE8C8FF, 0xFFFBC2FF, 0xFFFEC4EA, 0xFFFEC8C5, 0xFFF7D8A5,
	0xFFE4E594, 0xFFCFEF96, 0xFFBDF4AB, 0xFFB3F3CC, 0xFFB5EBF2, 0xFFB8B8B8, 0xFF000000, 0xFF000000
};

int main(int argc, char** argv) {
	if(argc < 4) { fprintf(stderr, "usage: mesenh <home> <rom> <script.lua> [timeout_s]\n"); return 2; }
	int timeout = argc > 4 ? atoi(argv[4]) : 600;
	std::ifstream f(argv[3]); std::stringstream ss; ss << f.rdbuf();
	std::string script = ss.str(), path = argv[3];
	std::string dir = path.substr(0, path.find_last_of('/') == std::string::npos ? 0 : path.find_last_of('/'));
	if(dir.empty()) dir = ".";

	InitDll();
	InitializeEmu(argv[1], nullptr, nullptr, true, true, true, true);
	Pause();
	SetEmulationFlag(EmulationFlags::ConsoleMode, true);
	DebugConfig dc = {};
	dc = DebugConfig();
	dc.ScriptAllowIoOsAccess = true;
	dc.ScriptTimeout = 100;
	SetDebugConfig(dc);
	// deterministic runs: power on with zeroed RAM (Mesen's default is random)
	SnesConfig sc = SnesConfig();
	sc.RamPowerOnState = RamState::AllZeros;
	sc.DisableFrameSkipping = true;
	sc.Port1.Type = ControllerType::SnesController;
	SetSnesConfig(sc);
	GbaConfig gc = GbaConfig();
	gc.RamPowerOnState = RamState::AllZeros;
	gc.DisableFrameSkipping = true;
	gc.SkipBootScreen = true;
	gc.Controller.Type = ControllerType::GbaController;
	SetGbaConfig(gc);
	static NesConfig nc;                          // large (palette): not on the stack
	nc = NesConfig();
	nc.RamPowerOnState = RamState::AllZeros;
	nc.AutoConfigureInput = false;
	nc.Port1.Type = ControllerType::NesController;
	nc.Region = ConsoleRegion::Ntsc;
	for(int i = 0; i < 64; i++) nc.UserPalette[i] = kNesPalette[i];
	for(int i = 0; i < 11; i++) nc.ChannelVolumes[i] = 100;
	if(getenv("OVERCLOCK")) nc.PpuExtraScanlinesBeforeNmi = atoi(getenv("OVERCLOCK"));
	SetNesConfig(nc);
	if(!LoadRom(argv[2], (char*)"")) { fprintf(stderr, "cannot load %s\n", argv[2]); return 2; }
	if(LoadScript((char*)path.c_str(), (char*)dir.c_str(), (char*)script.c_str(), -1) < 0) {
		fprintf(stderr, "cannot load script\n"); return 2;
	}
	SetEmulationFlag(EmulationFlags::MaximumSpeed, true);
	Resume();
	int result = -1;
	auto t0 = std::chrono::steady_clock::now();
	while(std::chrono::steady_clock::now() - t0 < std::chrono::seconds(timeout)) {
		std::this_thread::sleep_for(std::chrono::milliseconds(50));
		if(!IsRunning()) { result = GetStopCode(); break; }
	}
	if(getenv("MESENH_LOG")) {
		static char buf[1 << 20]; GetLog(buf, sizeof buf); fputs(buf, stderr);
	}
	Stop();
	Release();
	return result;
}
