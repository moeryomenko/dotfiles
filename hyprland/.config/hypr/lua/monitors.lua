hl.monitor({ output = "DP-1", mode = "2560x1440@120", vrr = true, position = "0x0", scale = "auto", bitdepth = 10 })
hl.monitor({ output = "DP-2", mode = "2560x1440@100", vrr = true, position = "0x-1440", scale = "auto", bitdepth = 10 })
hl.monitor({ output = "HDMI-A-1", mode = "1280x720", vrr = true, position = "-1280x0", scale = "auto" })

hl.workspace_rule({ default = true, workspace = "1", monitor = "DP-1" })
hl.workspace_rule({ default = true, workspace = "10", monitor = "DP-2" })
hl.workspace_rule({ default = true, workspace = "9", monitor = "HDMI-A-1" })
