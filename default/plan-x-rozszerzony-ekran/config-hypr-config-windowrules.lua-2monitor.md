-- Second Monitor (COSMIC PC via Moonlight)
hl.window_rule({
    match            = { class = "^(com\\.moonlight_stream\\.Moonlight)$" },
    workspace        = 5,
    fullscreen_state = 2,
    sync_fullscreen  = true,
    opacity          = "1.0 override",
})
