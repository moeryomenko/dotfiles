hl.window_rule({
	name = "zathura-rules",
	match = { class = "^(org.pwmt.zathura)$" },
	scrolling_width = 1,
})

hl.window_rule({
	name = "telegram",
	match = { class = "^(org.telegram.desktop)$" },
	scrolling_width = 0.25,
})

hl.window_rule({
	name = "nordend",
	match = { class = "^nordend$" },
	float = true,
	size = "monitor_w*0.5 monitor_h*0.6",
	center = true,
})

hl.window_rule({
	name = "strata",
	match = { class = "io.github.lgse.Strata" },
	float = true,
	size = "monitor_w*0.8 monitor_h*0.8",
	center = true,
})

-- screepy capture overlay: show without an opening animation
hl.layer_rule({
	name = "screepy",
	match = { namespace = "^screepy" },
	no_anim = true,
})

hl.workspace_rule({ workspace = "w[1-10]" })
