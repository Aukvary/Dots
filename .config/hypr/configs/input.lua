hl.config({
	input = {
		kb_layout = "us,ru",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:win_space_toggle",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = -0.6,

		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

hl.gesture({
	fingers = 3,
	direction = "down",
	action = function()
		hl.dispatch(hl.dsp.exec_cmd("fuzzel"))
	end,
})

hl.gesture({
	fingers = 3,
	direction = "up",
	action = function()
		hl.dispatch(hl.dsp.exec_cmd([[area=$(slurp) && grim -g "$area" - | wl-copy -t image/png]]))
	end,
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})
