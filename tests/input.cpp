#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <deque>
#include <map>
#include <string>
#include <utility>
#include <vector>
enum class MouseButtonId { Left, Right };
using SDL_FingerID = long;
enum { SDL_FINGERDOWN, SDL_FINGERMOTION, SDL_FINGERUP };
struct SDL_TouchFingerEvent {
	int type;
	long fingerId;
	float x, y;
};
struct {
	void* window;
	struct {
		int x = 0, y = 0, w = 640, h = 480;
	} draw_rect_px;
	struct {
		int render_width_px = 640, render_height_px = 480;
		bool width_was_doubled = false, height_was_doubled = false;
	} draw;
} sdl;
int rotate_deg = 0;
int window_w = 640, window_h = 480, drawable_h = 480;
bool rotated()
{
	return rotate_deg == 90 || rotate_deg == 270;
}
void SDL_GetWindowSize(void*, int* w, int* h)
{
	*w = window_w;
	*h = window_h;
}
void SDL_GetWindowSizeInPixels(void*, int* w, int* h)
{
	*w = window_w;
	*h = drawable_h;
}
bool SDL_GetRelativeMouseMode()
{
	return true;
}
unsigned ticks = 100, reads = 0;
unsigned SDL_GetTicks()
{
	return ticks;
}
unsigned MOUSEDOS_GetReadCount()
{
	return reads;
}
std::string MOUSEDOS_TraceReport()
{
	return "";
}
void CAPTURE_RequestRawScreenshot() {}
uint64_t SDL_GetTicks64()
{
	return ticks;
}
using SDL_GameController = int;
using KBD_KEYS           = int;
constexpr int KBD_NONE   = 0;
enum { KBD_space = 40, KBD_s, KBD_c, KBD_p, KBD_v };
constexpr int MemPageSize = 4096;
std::vector<uint8_t> ram(10 * 1024 * 1024);
uint8_t* MemBase = ram.data();
size_t MEM_TotalPages() { return ram.size() / MemPageSize; }
enum SDL_GameControllerAxis {
	SDL_CONTROLLER_AXIS_LEFTX,
	SDL_CONTROLLER_AXIS_LEFTY,
	SDL_CONTROLLER_AXIS_RIGHTX,
	SDL_CONTROLLER_AXIS_RIGHTY,
	SDL_CONTROLLER_AXIS_TRIGGERLEFT,
	SDL_CONTROLLER_AXIS_TRIGGERRIGHT
};
int axes[6] = {};
int SDL_GameControllerGetAxis(SDL_GameController*, SDL_GameControllerAxis axis)
{
	return axes[axis];
}
std::vector<int> released_keys;
std::vector<int> pressed_keys;
void KEYBOARD_AddKey(int key, bool down)
{
	(down ? pressed_keys : released_keys).push_back(key);
}
uint32_t touch_release_at = 0;
float gx = 100, gy = 100, dragged = 0;
bool right = false, left = false, menu = false;
std::vector<std::pair<int, int>> clicks;
void MOUSE_EventMoved(float dx, float dy, int, int)
{
	if (right) {
		dragged += dx;
	}
	gx = std::clamp(gx + dx, 0.f, 639.f);
	gy = std::clamp(gy + dy, 0.f, 479.f);
}
void MOUSE_EventButton(MouseButtonId id, bool down)
{
	if (id == MouseButtonId::Right) {
		right = down;
		return;
	}
	left = down;
	if (down) {
		clicks.emplace_back(gx, gy);
		if (menu) {
			gx += 50;
			gy += 30;
		}
	}
}
bool attached = true;
bool SDL_GameControllerGetAttached(SDL_GameController*)
{
	return attached;
}
void SDL_GameControllerClose(SDL_GameController*) {}
void pad_open() {}
#include "backend.inc"
static void check_s2()
{
	// Sparse fixture containing no game code or saves. The packed view can
	// move on load. Bad guest addresses must not turn into host addresses.
	constexpr uint32_t root = 0x401000, map = 0x500000, view = 0x701000;
	const auto write32 = [](size_t offset, uint32_t value) {
		for (int i = 0; i < 4; ++i) ram.at(offset+i) = uint8_t(value >> (8*i));
	};
	s2_touch_enabled = true;
	assert(!s2_state().view);
	const char version[] = "Die Siedler II Gold Edition V1.51.";
	memcpy(&ram[0x2f3617], version, sizeof(version));
	ram[0x37a928] = 1;
	write32(0x3998c0, root);
	write32(root, 0x2f8010);
	write32(root + 0x33, map);
	write32(map, 0x33796c);
	write32(map + 0x1f, view);
	write32(view + 0x50, 0x30ca4c);
	write32(view + 0x89, 0x30ca48);
	write32(view + 0x98, 0x30ca64);
	for (auto offset : {0x3998c0u, root+0x33, map+0x1f, view+0x50, 0x2f3617u}) {
		auto saved = std::vector<uint8_t>(ram.begin()+offset, ram.begin()+offset+4);
		write32(offset, 0xfffffff0);
		assert(!s2_state().view);
		std::copy(saved.begin(), saved.end(), ram.begin()+offset);
	}
	auto& plots = ram[view + 0x86];
	plots = 0x80;
	assert(s2_state().view == view && !s2_state().building);
	ram[view + 0x87] = 4;
	assert(s2_state().names && !s2_state().status);
	ram[view + 0x87] = 8;
	assert(!s2_state().names && s2_state().status);
	ram[0x37a928] = 2;
	ram[0x384282] = 1;
	assert(s2_state().fast && s2_state().paused);
	ram[0x384282] = 3;
	assert(!s2_state().view);
	ram[0x384282] = 0;
	const auto pulses = [](size_t count) {
		assert(pressed_keys == std::vector<int>(count, KBD_space));
		assert(pressed_keys == released_keys);
		pressed_keys.clear();
		released_keys.clear();
	};
	for (bool on : {false, true}) {
		for (unsigned duration : {90, 349, 350, 1500}) {
			plots = on;
			s2_help.begin();
			pulses(on ? 0 : 1);
			plots = 1;
			ticks += duration;
			s2_help.end(false);
			pulses(on == (duration < 350) ? 1 : 0);
		}
	}
	plots = 0;
	s2_help.begin();
	ticks += 420;
	s2_help.end(false);
	pulses(1);
	plots = 1; // delayed acceptance
	s2_help.tick();
	s2_help.tick();
	pulses(1);
	plots = 0;
	s2_help.begin();
	ticks += 500;
	s2_help.end(false);
	ticks += 700;
	plots = 1; // stale response
	s2_help.tick();
	pulses(1);
	plots = 0;
	s2_help.begin();
	plots = 1;
	release_touch_buttons();
	assert(!s2_help.down);
	pulses(2);
	plots = 0;
	s2_help.begin();
	plots = 1;
	write32(0x3998c0, 0); // now in menu
	ticks += 700;
	s2_help.end(false);
	pulses(1);
	s2_touch_enabled = false;
	puts("OK: S2-Schalter, ungültige Zeiger, Bauhilfe kurz/lang, verzögert, Abbruch, Menü");
}
void step(int ms)
{
	while (ms--) {
		++ticks;
		if (ticks % 70 == 0) {
			++reads;
		}
		tstick_tick();
		direct_tick();
	}
}
void finger(int type, int x, int y, int id = 1)
{
	direct_handle({type, id, x / 640.f, y / 480.f}, x, y);
}
void tap(int x, int y)
{
	finger(SDL_FINGERDOWN, x, y);
	finger(SDL_FINGERUP, x, y);
}
static void check_window_and_edge()
{
	rotate_deg = 90;
	window_w = 1032;
	drawable_h = 2186;
	sdl.draw_rect_px = {405, 0, 1376, 1032};
	direct.offset_x = 8;
	direct.offset_y = -16;
	direct.top_assist = 30;
	// Touch reports are normalized against a logical size that can
	// change on focus loss even when the drawable stays the same.
	for (const int height : {2272, 2186, 2186, 2272}) {
		window_h = height;
		for (int col = 0; col < drawable_h; ++col) {
			float x = 0, y = 0;
			touch_to_pixels(0.5f, float(col) / window_h, x, y);
			assert(std::abs(x - col) < 0.001f && y == 516);
		}
		auto jump = [](float screen_y, int action) {
			direct_jump_to(1 - screen_y / window_w, 629.f / window_h, action);
			const auto j = direct.jumps.front();
			direct.jumps.pop_front();
			assert(std::abs(j.tx - 108) < 0.2f);
			return j.ty;
		};
		// Target the close box at (108,8) in a 640x480 game.
		assert(std::abs(jump(63, 1) - 8) < 0.2f);
		assert(std::abs(jump(63, 2) - 47 / 2.15f) < 0.01f);
		assert(std::abs(jump(63, 0) - 47 / 2.15f) < 0.01f);
		direct.g = DirectTouch::Gesture::Fine;
		assert(std::abs(jump(63, 0) - 8) < 0.2f);
		direct.g = DirectTouch::Gesture::None;
		float previous = 0;
		for (int y = 0; y < window_w; ++y) {
			const auto current = jump(float(y), 1);
			assert(current >= previous && current - previous < 1.f);
			if (y >= 160) assert(std::abs(current - (y-16)/2.15f) < 0.01f);
			previous = current;
		}
	}
	direct = {};
	window_w = 640;
	drawable_h = window_h = 480;
	rotate_deg = 0;
	sdl.draw_rect_px = {0, 0, 640, 480};
	puts("OK: logical window changes, side panels, top edge, fine aim, drags");
}
int main()
{
	check_window_and_edge();
	check_s2();
	direct.enabled = true;
	menu           = true;
	tap(200, 150);
	step(95);
	tap(300, 220);
	step(500);
	assert(clicks.size() == 2 && clicks[0] == std::make_pair(200, 150) &&
	       clicks[1] == std::make_pair(300, 220));
	menu = false;
	for (int wait : {0, 210}) {
		dragged = 0;
		finger(SDL_FINGERDOWN, 100, 100);
		step(10);
		finger(SDL_FINGERMOTION, 138, 100);
		step(wait);
		finger(SDL_FINGERUP, 138, 100);
		step(500);
		assert(dragged == 19 && !right && clicks.size() == 2);
	}
	dragged = 0;
	finger(SDL_FINGERDOWN, 100, 100, 1);
	finger(SDL_FINGERDOWN, 120, 100, 2);
	finger(SDL_FINGERMOTION, 180, 100, 2);
	finger(SDL_FINGERUP, 180, 100, 2);
	finger(SDL_FINGERUP, 100, 100, 1);
	step(500);
	assert(dragged == 15 && !right && clicks.size() == 2);
	tstick.down = true;
	tstick.x    = 140;
	step(300);
	assert(right);
	finger(SDL_FINGERDOWN, 100, 100);
	step(700);
	finger(SDL_FINGERUP, 100, 100);
	step(500);
	assert(clicks.size() == 3 && clicks.back() == std::make_pair(100, 100));
	assert(right); // thumb still held: scrolling resumes after the click
	tstick_release();
	tstick.down                      = false;
	SDL_GameController controller    = 1;
	padl.pad                         = &controller;
	axes[SDL_CONTROLLER_AXIS_RIGHTX] = 32767;
	pad_tick();
	++ticks;
	pad_tick();
	assert(right);
	padl.pressed[3] = 11;
	padl.dpad_dx    = 1;
	padl.view_held  = true;
	padl.enabled    = true;
	attached        = false;
	pad_refresh();
	assert(!padl.pad);
	assert(!right && !padl.scroll_right && !padl.dpad_dx && !padl.view_held);
	assert(padl.pressed.empty() && released_keys.back() == 11);
	tap(80, 90);
	release_jolla_inputs();
	step(500);
	assert(!left && !right && clicks.size() == 3 && !direct_busy());
	puts("OK: Folgetipps, kurzer Wisch mit und ohne Wartezeit, Feinsteuerung mit Rand-Stick, Kishi-Freigabe, Fokusverlust");
}
