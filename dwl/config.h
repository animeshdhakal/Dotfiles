/* Taken from https://github.com/djpohly/dwl/issues/466 */
#define COLOR(hex)    { ((hex >> 24) & 0xFF) / 255.0f, \
                        ((hex >> 16) & 0xFF) / 255.0f, \
                        ((hex >> 8) & 0xFF) / 255.0f, \
                        (hex & 0xFF) / 255.0f }
/* appearance */
static const int sloppyfocus               = 1;  /* focus follows mouse */
static const int bypass_surface_visibility = 0;  /* 1 means idle inhibitors will disable idle tracking even if it's surface isn't visible  */
static const unsigned int borderpx         = 1;  /* border pixel of windows */
static const unsigned int snap             = 32; /* snap pixel */
static const float rootcolor[]             = COLOR(0x24283bff);
static const float bordercolor[]           = COLOR(0x414868ff);
static const float focuscolor[]            = COLOR(0x7aa2f7ff);
static const float resizecolor[]           = COLOR(0xe0af68ff);
static const float urgentcolor[]           = COLOR(0xf7768eff);
/* This conforms to the xdg-protocol. Set the alpha to zero to restore the old behavior */
static const float fullscreen_bg[]         = {0.0f, 0.0f, 0.0f, 1.0f}; /* You can also use glsl colors */

/* tagging - TAGCOUNT must be no greater than 31 */
#define TAGCOUNT (10)

/* logging */
static int log_level = WLR_ERROR;

static const Rule rules[] = {
	/* app_id             title       tags mask     isfloating   monitor */
	{ "clip-menu",        NULL,       0,            1,           -1 },
	{ "Gimp_EXAMPLE",     NULL,       0,            1,           -1 }, /* Start on currently visible tags floating, not tiled */
	{ "firefox_EXAMPLE",  NULL,       1 << 8,       0,           -1 }, /* Start on ONLY tag "9" */
    /* default/example rule: can be changed but cannot be eliminated; at least one rule must exist */
};

/* layout(s) */
static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[]=",      tile },
	{ "><>",      NULL },    /* no layout function means floating behavior */
	{ "[M]",      monocle },
};

/* monitors */
/* (x=-1, y=-1) is reserved as an "autoconfigure" monitor position indicator
 * WARNING: negative values other than (-1, -1) cause problems with Xwayland clients due to
 * https://gitlab.freedesktop.org/xorg/xserver/-/issues/899 */
static const MonitorRule monrules[] = {
   /* name        mfact  nmaster scale layout       rotate/reflect                x    y
    * example of a HiDPI laptop monitor:
    { "eDP-1",    0.5f,  1,      2,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   -1,  -1 }, */
	{ "DP-2",     0.50f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   0,     0 },
	{ "eDP-1",    0.50f, 1,      2,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   1920,  0 },
	{ NULL,       0.50f, 1,      1,    &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL,   -1,   -1 },
	/* default monitor rule: can be changed but cannot be eliminated; at least one monitor rule must exist */
};

/* keyboard */
static const struct xkb_rule_names xkb_rules = {
	/* can specify fields: rules, model, layout, variant, options */
	/* example:
	.options = "ctrl:nocaps",
	*/
	.options = NULL,
};

static const int repeat_rate = 25;
static const int repeat_delay = 600;

/* Trackpad */
static const int tap_to_click = 1;
static const int tap_and_drag = 1;
static const int drag_lock = 1;
static const int natural_scrolling = 0;
static const int disable_while_typing = 1;
static const int left_handed = 0;
static const int middle_button_emulation = 0;
/* You can choose between:
LIBINPUT_CONFIG_SCROLL_NO_SCROLL
LIBINPUT_CONFIG_SCROLL_2FG
LIBINPUT_CONFIG_SCROLL_EDGE
LIBINPUT_CONFIG_SCROLL_ON_BUTTON_DOWN
*/
static const enum libinput_config_scroll_method scroll_method = LIBINPUT_CONFIG_SCROLL_2FG;

/* You can choose between:
LIBINPUT_CONFIG_CLICK_METHOD_NONE
LIBINPUT_CONFIG_CLICK_METHOD_BUTTON_AREAS
LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER
*/
static const enum libinput_config_click_method click_method = LIBINPUT_CONFIG_CLICK_METHOD_BUTTON_AREAS;

/* You can choose between:
LIBINPUT_CONFIG_SEND_EVENTS_ENABLED
LIBINPUT_CONFIG_SEND_EVENTS_DISABLED
LIBINPUT_CONFIG_SEND_EVENTS_DISABLED_ON_EXTERNAL_MOUSE
*/
static const uint32_t send_events_mode = LIBINPUT_CONFIG_SEND_EVENTS_ENABLED;

/* You can choose between:
LIBINPUT_CONFIG_ACCEL_PROFILE_FLAT
LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE
*/
static const enum libinput_config_accel_profile accel_profile = LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE;
static const double accel_speed = 0.0;

/* You can choose between:
LIBINPUT_CONFIG_TAP_MAP_LRM -- 1/2/3 finger tap maps to left/right/middle
LIBINPUT_CONFIG_TAP_MAP_LMR -- 1/2/3 finger tap maps to left/middle/right
*/
static const enum libinput_config_tap_button_map button_map = LIBINPUT_CONFIG_TAP_MAP_LRM;

/* If you want to use the windows key for MODKEY, use WLR_MODIFIER_LOGO */
#ifndef MODKEY
#define MODKEY WLR_MODIFIER_LOGO
#endif

static Monitor *
tagtargetmon(unsigned int mask)
{
	Monitor *mon;
	Monitor *laptop = NULL;
	Monitor *ext = NULL;
	int is_ext = (mask & ((1u << 5) - 1)) == 0;

	wl_list_for_each(mon, &mons, link) {
		if (!mon->wlr_output->enabled)
			continue;
		if (strstr(mon->wlr_output->name, "eDP-1"))
			laptop = mon;
		else if (!ext)
			ext = mon;
	}
	if (is_ext)
		return ext ? ext : (laptop ? laptop : selmon);
	return laptop ? laptop : (ext ? ext : selmon);
}

static void
monview(const Arg *arg)
{
	Monitor *target = tagtargetmon(arg->ui);
	if (!target)
		return;
	if (target != selmon)
		selmon = target;
	if ((arg->ui & TAGMASK) != selmon->tagset[selmon->seltags]) {
		selmon->seltags ^= 1;
		selmon->tagset[selmon->seltags] = arg->ui & TAGMASK;
	}
	focusclient(focustop(selmon), 1);
	arrange(selmon);
	printstatus();
}

static void
montag(const Arg *arg)
{
	Client *cur = focustop(selmon);
	Monitor *target = tagtargetmon(arg->ui);
	if (!cur || !target || (arg->ui & TAGMASK) == 0)
		return;
	if (target != selmon) {
		setmon(cur, target, arg->ui & TAGMASK);
		printstatus();
	} else {
		tag(arg);
	}
}

static void
movestack(const Arg *arg)
{
	Client *cur = focustop(selmon);
	Client *target = NULL;
	struct wl_list *pos;
	struct wl_list *after_cur;
	struct wl_list *after_target;

	if (!cur || cur->isfloating || cur->isfullscreen)
		return;

	pos = (arg->i > 0) ? cur->link.next : cur->link.prev;
	while (pos != &cur->link) {
		if (pos != &clients) {
			Client *cand = wl_container_of(pos, cand, link);
			if (VISIBLEON(cand, selmon) && !cand->isfloating && !cand->isfullscreen) {
				target = cand;
				break;
			}
		}
		pos = (arg->i > 0) ? pos->next : pos->prev;
	}
	if (!target || target == cur)
		return;

	after_cur = cur->link.prev;
	after_target = target->link.prev;
	if (after_target == &cur->link) {
		wl_list_remove(&target->link);
		wl_list_insert(after_cur, &target->link);
	} else if (after_cur == &target->link) {
		wl_list_remove(&cur->link);
		wl_list_insert(after_target, &cur->link);
	} else {
		wl_list_remove(&cur->link);
		wl_list_remove(&target->link);
		wl_list_insert(after_target, &cur->link);
		wl_list_insert(after_cur, &target->link);
	}
	arrange(selmon);
}

static void
focusdir(const Arg *arg)
{
	Client *sel = focustop(selmon);
	Client *target = NULL;
	struct wl_list *pos;
	enum wlr_direction dir = (arg->i > 0) ? WLR_DIRECTION_RIGHT : WLR_DIRECTION_LEFT;
	struct wlr_output *adj;

	if (sel && !sel->isfullscreen) {
		pos = (arg->i > 0) ? sel->link.next : sel->link.prev;
		while (pos != &clients && pos != &sel->link) {
			Client *cand = wl_container_of(pos, cand, link);
			if (VISIBLEON(cand, selmon)) {
				target = cand;
				break;
			}
			pos = (arg->i > 0) ? pos->next : pos->prev;
		}
	}
	if (target) {
		focusclient(target, 1);
		return;
	}
	if (selmon && wlr_output_layout_get(output_layout, selmon->wlr_output)) {
		adj = wlr_output_layout_adjacent_output(output_layout, dir,
				selmon->wlr_output, selmon->m.x, selmon->m.y);
		if (adj && adj->data && ((Monitor *)adj->data)->wlr_output->enabled) {
			selmon = adj->data;
			focusclient(focustop(selmon), 1);
			printstatus();
			return;
		}
	}
	if (sel)
		focusstack(arg);
}

static void
setresizemode(int enable)
{
	resizing = enable;
	focusclient(focustop(selmon), 0);
}

static void
toggleresize(const Arg *arg)
{
	setresizemode(!resizing);
}

static void
exitresize(const Arg *arg)
{
	setresizemode(0);
}

#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                    KEY,            monview,         {.ui = 1 << TAG} }, \
	{ MODKEY|WLR_MODIFIER_SHIFT, KEY,            montag,          {.ui = 1 << TAG} }

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* commands */
static const char *termcmd[] = { "foot", NULL };
static const char *menucmd[] = {
	"wmenu-run", "-i",
	"-f", "JetBrainsMono Nerd Font 10",
	"-N", "24283b", "-n", "a9b1d6",
	"-M", "2e3c64", "-m", "c0caf5",
	"-S", "7aa2f7", "-s", "24283b",
	NULL
};

static const Key keys[] = {
	/* modifier                                   key                             function          argument */
	/* Core (mirrors Sway) */
	{ MODKEY,                                     XKB_KEY_Return,                 spawn,            {.v = termcmd} },
	{ MODKEY,                                     XKB_KEY_space,                  spawn,            {.v = menucmd} },
	{ MODKEY,                                     XKB_KEY_q,                      killclient,       {0} },
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_e,                      quit,             {0} },

	/* Keyboard pointer (wl-kbptr) */
	{ MODKEY,                                     XKB_KEY_u,                      spawn,            SHCMD("$HOME/.local/bin/wl-kbptr") },
	{ MODKEY,                                     XKB_KEY_i,                      spawn,            SHCMD("$HOME/.local/bin/wl-kbptr -o modes=scroll") },

	/* Focus & tiling (mirrors Sway h/j/k/l + arrows) */
	{ MODKEY,                                     XKB_KEY_h,                      focusdir,         {.i = -1} },
	{ MODKEY,                                     XKB_KEY_k,                      focusstack,       {.i = -1} },
	{ MODKEY,                                     XKB_KEY_j,                      focusstack,       {.i = +1} },
	{ MODKEY,                                     XKB_KEY_l,                      focusdir,         {.i = +1} },
	{ MODKEY,                                     XKB_KEY_Left,                   focusdir,         {.i = -1} },
	{ MODKEY,                                     XKB_KEY_Up,                     focusstack,       {.i = -1} },
	{ MODKEY,                                     XKB_KEY_Down,                   focusstack,       {.i = +1} },
	{ MODKEY,                                     XKB_KEY_Right,                  focusdir,         {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_h,                      movestack,        {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_k,                      movestack,        {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_j,                      movestack,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_l,                      movestack,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_Left,                   movestack,        {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_Up,                     movestack,        {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_Down,                   movestack,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_Right,                  movestack,        {.i = +1} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_Return,                 zoom,             {0} },
	{ MODKEY,                                     XKB_KEY_r,                      toggleresize,     {0} },

	/* Layouts & window state (mirrors Sway) */
	{ MODKEY,                                     XKB_KEY_e,                      setlayout,        {.v = &layouts[0]} }, /* tile */
	{ MODKEY,                                     XKB_KEY_w,                      setlayout,        {.v = &layouts[2]} }, /* monocle */
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_f,                      setlayout,        {.v = &layouts[1]} }, /* floating layout */
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_space,                  setlayout,        {0} },                /* previous layout */
	{ MODKEY,                                     XKB_KEY_t,                      togglefloating,   {0} },
	{ MODKEY,                                     XKB_KEY_f,                      togglefullscreen, {0} },

	/* Monitors (mirrors Sway) */
	{ MODKEY,                                     XKB_KEY_o,                      focusmon,         {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY|WLR_MODIFIER_SHIFT,                  XKB_KEY_o,                      tagmon,           {.i = WLR_DIRECTION_RIGHT} },

	/* Tags: 1-5 laptop (eDP-1), 6-0 external monitor */
	{ MODKEY,                                     XKB_KEY_Tab,                    view,             {0} },
	TAGKEYS(                                      XKB_KEY_1,                      0),
	TAGKEYS(                                      XKB_KEY_2,                      1),
	TAGKEYS(                                      XKB_KEY_3,                      2),
	TAGKEYS(                                      XKB_KEY_4,                      3),
	TAGKEYS(                                      XKB_KEY_5,                      4),
	TAGKEYS(                                      XKB_KEY_6,                      5),
	TAGKEYS(                                      XKB_KEY_7,                      6),
	TAGKEYS(                                      XKB_KEY_8,                      7),
	TAGKEYS(                                      XKB_KEY_9,                      8),
	TAGKEYS(                                      XKB_KEY_0,                      9),

	/* Clipboard history, emoji picker, shortcuts search & screenshots */
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_v,                      spawn,            SHCMD("$HOME/.local/bin/dwl-clip --toggle") },
	{ MODKEY,                                     XKB_KEY_period,                 spawn,            SHCMD("$HOME/.local/bin/dwl-emoji") },
	{ MODKEY,                                     XKB_KEY_slash,                  spawn,            SHCMD("$HOME/.local/bin/dwl-keybinds") },
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_s,                      spawn,            SHCMD("$HOME/.local/bin/dwl-shot region") },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT,XKB_KEY_s,                      spawn,            SHCMD("$HOME/.local/bin/dwl-shot full") },
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_l,                      spawn,            SHCMD("$HOME/.local/bin/dwl-lock") },
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_a,                      spawn,            SHCMD("$HOME/.local/bin/dwl-audio") },
	{ MODKEY|WLR_MODIFIER_CTRL,                   XKB_KEY_p,                      spawn,            SHCMD("$HOME/.local/bin/dwl-power") },

	/* Hardware & media keys (direct wpctl/brightnessctl, no OSD popup; instant bar refresh on volume) */
	{ 0,                                          XKB_KEY_XF86AudioRaiseVolume,   spawn,            SHCMD("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ && kill -USR1 \"$(cat ${XDG_RUNTIME_DIR:-/tmp}/dwlb-status.pid 2>/dev/null)\" 2>/dev/null || true") },
	{ 0,                                          XKB_KEY_XF86AudioLowerVolume,   spawn,            SHCMD("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && kill -USR1 \"$(cat ${XDG_RUNTIME_DIR:-/tmp}/dwlb-status.pid 2>/dev/null)\" 2>/dev/null || true") },
	{ 0,                                          XKB_KEY_XF86AudioMute,          spawn,            SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && kill -USR1 \"$(cat ${XDG_RUNTIME_DIR:-/tmp}/dwlb-status.pid 2>/dev/null)\" 2>/dev/null || true") },
	{ 0,                                          XKB_KEY_XF86AudioMicMute,       spawn,            SHCMD("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") },
	{ 0,                                          XKB_KEY_XF86MonBrightnessUp,    spawn,            SHCMD("brightnessctl -q -d apple-panel-bl set +1%") },
	{ 0,                                          XKB_KEY_XF86MonBrightnessDown,  spawn,            SHCMD("brightnessctl -q -d apple-panel-bl --min-value=6 set 1%-") },
	{ 0,                                          XKB_KEY_XF86KbdBrightnessUp,    spawn,            SHCMD("brightnessctl -q -d kbd_backlight set +10%") },
	{ 0,                                          XKB_KEY_XF86KbdBrightnessDown,  spawn,            SHCMD("brightnessctl -q -d kbd_backlight set 10%-") },
	{ 0,                                          XKB_KEY_XF86AudioPlay,          spawn,            SHCMD("playerctl play-pause") },
	{ 0,                                          XKB_KEY_XF86AudioPause,         spawn,            SHCMD("playerctl play-pause") },
	{ 0,                                          XKB_KEY_XF86AudioNext,          spawn,            SHCMD("playerctl next") },
	{ 0,                                          XKB_KEY_XF86AudioPrev,          spawn,            SHCMD("playerctl previous") },

	/* Ctrl-Alt-Backspace and Ctrl-Alt-Fx used to be handled by X server */
	{ WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT,XKB_KEY_BackSpace, quit, {0} },
	/* Ctrl-Alt-Fx is used to switch to another VT, if you don't know what a VT is
	 * do not remove them.
	 */
#define CHVT(n) { WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT,XKB_KEY_F##n, chvt, {.ui = (n)} }
	CHVT(1), CHVT(2), CHVT(3), CHVT(4), CHVT(5), CHVT(6),
	CHVT(7), CHVT(8), CHVT(9), CHVT(10), CHVT(11), CHVT(12),
};

static const Key resizekeys[] = {
	/* modifier                  key             function     argument */
	{ 0,                         XKB_KEY_h,      setmfact,    {.f = -0.05f} },
	{ 0,                         XKB_KEY_l,      setmfact,    {.f = +0.05f} },
	{ 0,                         XKB_KEY_Left,   setmfact,    {.f = -0.05f} },
	{ 0,                         XKB_KEY_Right,  setmfact,    {.f = +0.05f} },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_h,      setmfact,    {.f = -0.01f} },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_l,      setmfact,    {.f = +0.01f} },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_Left,   setmfact,    {.f = -0.01f} },
	{ WLR_MODIFIER_SHIFT,        XKB_KEY_Right,  setmfact,    {.f = +0.01f} },
	{ 0,                         XKB_KEY_j,      incnmaster,  {.i = -1} },
	{ 0,                         XKB_KEY_k,      incnmaster,  {.i = +1} },
	{ 0,                         XKB_KEY_Down,   incnmaster,  {.i = -1} },
	{ 0,                         XKB_KEY_Up,     incnmaster,  {.i = +1} },
	{ 0,                         XKB_KEY_Return, exitresize,  {0} },
	{ 0,                         XKB_KEY_Escape, exitresize,  {0} },
	{ 0,                         XKB_KEY_q,      exitresize,  {0} },
	{ MODKEY,                    XKB_KEY_r,      exitresize,  {0} },
};

static const Button buttons[] = {
	{ MODKEY, BTN_LEFT,   moveresize,     {.ui = CurMove} },
	{ MODKEY, BTN_MIDDLE, togglefloating, {0} },
	{ MODKEY, BTN_RIGHT,  moveresize,     {.ui = CurResize} },
};

static const Axis axes[] = {
	{ 0, 0, NULL, {0} },
};
