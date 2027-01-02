#define HEX_COLOR(hex)				\
	{ .red   = ((hex >> 24) & 0xff) * 257,	\
	  .green = ((hex >> 16) & 0xff) * 257,	\
	  .blue  = ((hex >> 8) & 0xff) * 257,	\
	  .alpha = (hex & 0xff) * 257 }

// use ipc functionality
static bool ipc = false;
// initially hide all bars
static bool hidden = false;
// initially draw all bars at the bottom
static bool bottom = false;
// only show bar on this output (NULL or "" = all monitors)
static char *only_output = "eDP-1";
// hide vacant tags
static bool hide_vacant = true;
// vertical pixel padding above and below text
static uint32_t vertical_padding = 10;
// allow in-line color commands in status text
static bool status_commands = true;
// center title text
static bool center_title = false;
// use title space as status text element
static bool custom_title = true;
// title color use active colors
static bool active_color_title = false;
// scale (matches eDP-1 scale 2 for sharp HiDPI text)
static uint32_t buffer_scale = 2;
// font
static char *fontstr = "JetBrainsMono Nerd Font Propo:size=10:weight=medium";
// tag names
static char *tags_names[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" };

// set 16-bit colors for bar (monochrome, blends with j604 notch)
static pixman_color_t active_fg_color = HEX_COLOR(0x000000ff);
static pixman_color_t active_bg_color = HEX_COLOR(0xe5e5e5ff);
static pixman_color_t occupied_fg_color = HEX_COLOR(0xd4d4d4ff);
static pixman_color_t occupied_bg_color = HEX_COLOR(0x1f1f1fff);
static pixman_color_t inactive_fg_color = HEX_COLOR(0x666666ff);
static pixman_color_t inactive_bg_color = HEX_COLOR(0x000000ff);
static pixman_color_t urgent_fg_color = HEX_COLOR(0x000000ff);
static pixman_color_t urgent_bg_color = HEX_COLOR(0xf5f5f5ff);
static pixman_color_t middle_bg_color = HEX_COLOR(0x000000ff);
static pixman_color_t middle_bg_color_selected = HEX_COLOR(0x000000ff);
