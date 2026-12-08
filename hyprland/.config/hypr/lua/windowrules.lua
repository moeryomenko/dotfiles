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

-- screepy capture overlay: show without an opening animation
hl.layer_rule({
	name = "screepy",
	match = { namespace = "^screepy" },
	no_anim = true,
})

hl.workspace_rule({ workspace = "w[1-10]" })
