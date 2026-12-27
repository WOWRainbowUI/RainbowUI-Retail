local addonName, ns = ...
local CCS = ns.CCS
--
-- The first two map values for frame_tl, stats_tl, and paper_tl set the corner size
-- The corner size sets the overall border thickness.
--
CCS.Themes = {
    enabled = true,
    --========================================================--
    -- Darkmoon Faire
    --========================================================--
    ["Darkmoon Faire"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = { 0.486, 0.333, 0.137, 1.0 }, -- Color behind the stats scrollframe 
        bcolor = { 0.486, 0.333, 0.137, 1.0 }, -- Border Color
        hcolor = { 0.671, 0.529, 0.263, 1.0 }, -- Highlight Color (for buttons/etc)
        ncolor = { 0.486, 0.333, 0.137, 1.0 }, -- Normal Color (for buttons/etc)
        bncolor = { 0.416, 0.173, 0.627, 1.0}, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "DarkmoonFaire\\char_frame_border.png", cx=-15,cy=23, map = {68, 68, 0.007, 0.246, 0.007, 0.245} },  -- top-left
        frame_t       = { texture = "DarkmoonFaire\\char_frame_border.png", cx=0,cy=0, map = {145, 68, 0.246, 0.754, 0.007, 0.245} },  -- top
        frame_tr      = { texture = "DarkmoonFaire\\char_frame_border.png", cx=15,cy=23, map = {68, 68, 0.754, 0.993, 0.007, 0.245} },  -- top-right
        frame_r       = { texture = "DarkmoonFaire\\char_frame_border.png", cx=0,cy=0, map = {68, 146, 0.754, 0.993, 0.245, 0.755} },  -- right
        frame_br      = { texture = "DarkmoonFaire\\char_frame_border.png", cx=15,cy=-23, map = {68, 68, 0.754, 0.993, 0.755, 0.993} },  -- bottom-right
        frame_b       = { texture = "DarkmoonFaire\\char_frame_border.png", cx=0,cy=0, map = {145, 68, 0.246, 0.754, 0.755, 0.993} },  -- bottom
        frame_bl      = { texture = "DarkmoonFaire\\char_frame_border.png", cx=-15,cy=-23, map = {68, 68, 0.007, 0.246, 0.755, 0.993} },  -- bottom-left
        frame_l       = { texture = "DarkmoonFaire\\char_frame_border.png", cx=0,cy=0, map = {68, 146, 0.007, 0.246, 0.245, 0.755} },  -- left

        -- Character Frame Images
        frame_top_img = { texture = "DarkmoonFaire\\frame_top_img.png", w = 410, h = 72.307, cx = 0, cy = -17 },
        frame_left_img = { texture = "DarkmoonFaire\\frame_left_img.png", w = 65, h = 418.438, cx = 0, cy = 0 },
        frame_right_img = { texture = "DarkmoonFaire\\frame_right_img.png", w = 65, h = 418.438, cx = 0, cy = 0 },
        frame_bg       = { texture = "DarkmoonFaire\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "DarkmoonFaire\\frame_item.png", map = nil },
        frame_check     = { texture = "DarkmoonFaire\\check.png", map = nil },
        frame_lock     = { texture = "DarkmoonFaire\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "DarkmoonFaire\\stats_border.png", cx=-3, cy=0, map = {20, 20, 0, 0.089, 0, 0.09} },
        stats_t        = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {184, 20, 0.089, 0.907, 0, 0.09} },
        stats_tr       = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {21, 20, 0.907, 1, 0, 0.09} },
        stats_r        = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {21, 182, 0.907, 1, 0.09, 0.906} },
        stats_br       = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {21, 21, 0.907, 1, 0.906, 1} },
        stats_b        = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {184, 21, 0.089, 0.907, 0.906, 1} },
        stats_bl       = { texture = "DarkmoonFaire\\stats_border.png", cx=-3, cy=0, map = {20, 21, 0, 0.089, 0.906, 1} },
        stats_l        = { texture = "DarkmoonFaire\\stats_border.png", cx=0, cy=0, map = {20, 182, 0, 0.089, 0.09, 0.906} },

        -- Stats Textures
        stats_header   = { texture = "DarkmoonFaire\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=-10, cy=10, map = {40, 40, 0, 0.152, 0, 0.153} },
        paper_t        = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=0, cy=10, map = {70, 40, 0.152, 0.418, 0, 0.153} },
        paper_tr       = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=8, cy=10, map = {40, 40, 0.848, 1, 0, 0.153} },
        paper_r        = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=8, cy=0, map = {40, 55, 0.848, 1, 0.164, 0.374} },
        paper_br       = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=8, cy=-15, map = {40, 40, 0.848, 1, 0.847, 1} },
        paper_b        = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=0, cy=-15, map = {70, 40, 0.152, 0.418, 0.847, 1} },
        paper_bl       = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=-10, cy=-15, map = {40, 40, 0, 0.152, 0.847, 1} },
        paper_l        = { texture = "DarkmoonFaire\\paperdoll_border.png", cx=-10, cy=0, map = {40, 55, 0, 0.152, 0.164, 0.374} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Alliance
    --========================================================--
    ["Alliance"] =  {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.1059, 0.1843, 0.4314, 1.0}, -- Color behind the stats scrollframe -- 2f3d64
        bcolor = {0.1059, 0.1843, 0.4314, 1.0}, -- Border Color -- 102252
        hcolor = {0.4753, 0.5365, 0.7153, 1.0}, -- Highlight Color (for buttons/etc) -- 203a86
        ncolor = {0.2847, 0.3474, 0.5451, 1.0}, -- Normal Color (for buttons/etc) --1b2f6e 
        bncolor = { 0.902, 0.784, 0.471, 1.0}, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Alliance\\char_frame_border.png", cx=-15,cy=30, map = {68, 68, 0.002, 0.237, 0.004, 0.238} },  -- top-left
        frame_t       = { texture = "Alliance\\char_frame_border.png", cx=0,cy=0, map = {289, 128, 0.237, 0.763, 0.004, 0.238} },  -- top
        frame_tr      = { texture = "Alliance\\char_frame_border.png", cx=15,cy=30, map = {129, 128, 0.763, 0.998, 0.004, 0.238} },  -- top-right
        frame_r       = { texture = "Alliance\\char_frame_border.png", cx=0,cy=0, map = {129, 286, 0.763, 0.998, 0.238, 0.762} },  -- right
        frame_br      = { texture = "Alliance\\char_frame_border.png", cx=15,cy=-25, map = {129, 130, 0.763, 0.998, 0.762, 1} },  -- bottom-right
        frame_b       = { texture = "Alliance\\char_frame_border.png", cx=0,cy=0, map = {289, 130, 0.237, 0.763, 0.762, 1} },  -- bottom
        frame_bl      = { texture = "Alliance\\char_frame_border.png", cx=-15,cy=-25, map = {129, 130, 0.002, 0.237, 0.762, 1} },  -- bottom-left
        frame_l       = { texture = "Alliance\\char_frame_border.png", cx=0,cy=0, map = {129, 286, 0.002, 0.237, 0.238, 0.762} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Alliance\\frame_top_img.png", w = 408.2366, h = 82, cx = 0, cy = -19 },
        frame_left_img = { texture = "Alliance\\frame_left_img.png", w = 60, h = 392, cx = 6, cy = 0 },
        frame_right_img ={ texture = "Alliance\\frame_right_img.png", w = 60, h = 392, cx = -6, cy = 0 },
        frame_bg       = { texture = "Alliance\\frame_bg.png", map = {720, 480, 0,1,0,1}},
        frame_item     = { texture = "Alliance\\frame_item.png", map = nil },
        frame_check     = { texture = "Alliance\\check.png", map = nil },
        frame_lock     = { texture = "Alliance\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Alliance\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.089, 0, 0.09} },
        stats_t        = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {138, 15, 0.089, 0.911, 0, 0.09} },
        stats_tr       = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {15, 15, 0.911, 1, 0, 0.09} },
        stats_r        = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {15, 136, 0.911, 1, 0.09, 0.91} },
        stats_br       = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {15, 15, 0.911, 1, 0.91, 1} },
        stats_b        = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {138, 15, 0.089, 0.911, 0.91, 1} },
        stats_bl       = { texture = "Alliance\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.089, 0.91, 1} },
        stats_l        = { texture = "Alliance\\stats_border.png", cx=0, cy=0, map = {15, 136, 0, 0.089, 0.09, 0.91} },

        -- Stats Textures
        stats_header   = { texture = "Alliance\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Alliance\\paperdoll_border.png", cx=-7, cy=12, map = {40, 40, 0, 0.168, 0, 0.167} },
        paper_t        = { texture = "Alliance\\paperdoll_border.png", cx=0, cy=0, map = {277, 70, 0.168, 0.832, 0, 0.167} },
        paper_tr       = { texture = "Alliance\\paperdoll_border.png", cx=5, cy=12, map = {70, 70, 0.832, 1, 0, 0.167}},
        paper_r        = { texture = "Alliance\\paperdoll_border.png", cx=0, cy=0, map = {70, 279, 0.832, 1, 0.167, 0.833} },
        paper_br       = { texture = "Alliance\\paperdoll_border.png", cx=5, cy=-5, map = {70, 70, 0.832, 1, 0.833, 1} },
        paper_b        = { texture = "Alliance\\paperdoll_border.png", cx=0, cy=0, map = {277, 70, 0.168, 0.832, 0.833, 1} },
        paper_bl       = { texture = "Alliance\\paperdoll_border.png", cx=-7, cy=-5, map = {70, 70, 0, 0.168, 0.833, 1} },
        paper_l        = { texture = "Alliance\\paperdoll_border.png", cx=0, cy=0, map = {70, 279, 0, 0.168, 0.167, 0.833} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Horde
    --========================================================--
    ["Horde"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {  0.3209, 0.0941, 0.1020, 1.0}, -- Color behind the stats scrollframe 932625
        bcolor = {0.4745, 0.1059, 0.1137, 1.0}, -- Border Color 791b1d
        hcolor = {0.6657, 0.2004, 0.1690, 1.0}, -- Highlight Color (for buttons/etc) -- 98011f
        ncolor = {0.5961, 0.0039, 0.1216, 1.0}, -- Normal Color (for buttons/etc) 9d2e26
        bncolor = {0.651, 0.486, 0.322, 1.0 }, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Horde\\char_frame_border.png", cx=-17,cy=25, map = {68, 68, 0, 0.263, 0, 0.269} },  -- top-left
        frame_t       = { texture = "Horde\\char_frame_border.png", cx=0,cy=0, map = {270, 150, 0.263, 0.737, 0, 0.269} },  -- top
        frame_tr      = { texture = "Horde\\char_frame_border.png", cx=17,cy=25, map = {150, 150, 0.737, 1, 0, 0.269} },  -- top-right
        frame_r       = { texture = "Horde\\char_frame_border.png", cx=0,cy=0, map = {150, 258, 0.737, 1, 0.269, 0.731} },  -- right
        frame_br      = { texture = "Horde\\char_frame_border.png", cx=17,cy=-25, map = {150, 150, 0.737, 1, 0.731, 1} },  -- bottom-right
        frame_b       = { texture = "Horde\\char_frame_border.png", cx=0,cy=0, map = {270, 150, 0.263, 0.737, 0.731, 1} },  -- bottom
        frame_bl      = { texture = "Horde\\char_frame_border.png", cx=-17,cy=-25, map = {150, 150, 0, 0.263, 0.731, 1} },  -- bottom-left
        frame_l       = { texture = "Horde\\char_frame_border.png", cx=0,cy=0, map = {150, 258, 0, 0.263, 0.269, 0.731} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Horde\\frame_top_img.png", w = 417.2088, h = 82, cx = 0, cy = -19 },
        frame_left_img = { texture = "Horde\\frame_left_img.png", w = 81, h = 398, cx = 10, cy = 0 },
        frame_right_img ={ texture = "Horde\\frame_right_img.png", w = 81, h = 398, cx = -10, cy = 0 },
        frame_bg       = { texture = "Horde\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Horde\\frame_item.png", map = nil },
        frame_check     = { texture = "Horde\\check.png", map = nil },
        frame_lock     = { texture = "Horde\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Horde\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.127, 0, 0.134} },
        stats_t        = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {293, 50, 0.127, 0.873, 0, 0.134} },
        stats_tr       = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {50, 50, 0.873, 1, 0, 0.134} },
        stats_r        = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {50, 274, 0.873, 1, 0.134, 0.866} },
        stats_br       = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {50, 50, 0.873, 1, 0.866, 1} },
        stats_b        = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {293, 50, 0.127, 0.873, 0.866, 1} },
        stats_bl       = { texture = "Horde\\stats_border.png", cx=-3, cy=0, map = {50, 50, 0, 0.127, 0.866, 1} },
        stats_l        = { texture = "Horde\\stats_border.png", cx=0, cy=0, map = {50, 274, 0, 0.127, 0.134, 0.866} },

        -- Stats Textures
        stats_header   = { texture = "Horde\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Horde\\paperdoll_border.png", cx=-7, cy=6, map = {20, 20, 0, 0.065, 0, 0.068} },
        paper_t        = { texture = "Horde\\paperdoll_border.png", cx=0, cy=0, map = {402, 30, 0.065, 0.935, 0, 0.068} },
        paper_tr       = { texture = "Horde\\paperdoll_border.png", cx=4, cy=6, map = {30, 30, 0.935, 1, 0, 0.068}},
        paper_r        = { texture = "Horde\\paperdoll_border.png", cx=0, cy=0, map = {30, 383, 0.935, 1, 0.068, 0.932} },
        paper_br       = { texture = "Horde\\paperdoll_border.png", cx=4, cy=-3, map = {30, 30, 0.935, 1, 0.932, 1} },
        paper_b        = { texture = "Horde\\paperdoll_border.png", cx=0, cy=0, map = {402, 30, 0.065, 0.935, 0.932, 1} },
        paper_bl       = { texture = "Horde\\paperdoll_border.png", cx=-7, cy=-3, map = {30, 30, 0, 0.065, 0.932, 1} },
        paper_l        = { texture = "Horde\\paperdoll_border.png", cx=0, cy=0, map = {30, 383, 0, 0.065, 0.068, 0.932} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Dusklight
    --========================================================--
    ["Dusklight"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.1451, 0.1451, 0.1451, 1.0}, -- Color behind the stats scrollframe 
        bcolor = {0.3412, 0.2235, 0, 1.0}, -- Border Color
        hcolor = {0.7255, 0.5686, 0.3843, 1.0}, -- Highlight Color (for buttons/etc)
        ncolor = {0.5725, 0.451, 0.298, 1.0}, -- Normal Color (for buttons/etc)
        --bncolor = {0.051, 0.059, 0.071, 1.0}, -- Banner Color (for Rewards)
        bncolor = {0.469, 0.404, 0.327, 1.0}, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Dusklight\\char_frame_border.png", cx=-17,cy=19, map = {55, 55, 0, 0.11, 0, 0.11} },  -- top-left
        frame_t       = { texture = "Dusklight\\char_frame_border.png", cx=0,cy=0, map = {392, 55, 0.11, 0.89, 0, 0.11} },  -- top
        frame_tr      = { texture = "Dusklight\\char_frame_border.png", cx=17,cy=19, map = {55, 55, 0.89, 1, 0, 0.11} },  -- top-right
        frame_r       = { texture = "Dusklight\\char_frame_border.png", cx=0,cy=0, map = {55, 389, 0.89, 1, 0.11, 0.89} },  -- right
        frame_br      = { texture = "Dusklight\\char_frame_border.png", cx=17,cy=-19, map = {55, 55, 0.89, 1, 0.89, 1} },  -- bottom-right
        frame_b       = { texture = "Dusklight\\char_frame_border.png", cx=0,cy=0, map = {392, 55, 0.11, 0.89, 0.89, 1} },  -- bottom
        frame_bl      = { texture = "Dusklight\\char_frame_border.png", cx=-17,cy=-19, map = {55, 55, 0, 0.11, 0.89, 1} },  -- bottom-left
        frame_l       = { texture = "Dusklight\\char_frame_border.png", cx=0,cy=0, map = {55, 389, 0, 0.11, 0.11, 0.89} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Dusklight\\frame_top_img.png", w = 408.236, h = 82, cx = 0, cy = -17 },
        frame_left_img = { texture = "Dusklight\\frame_left_img.png", w = 52, h = 403, cx = 0, cy = 0 },
        frame_right_img ={ texture = "Dusklight\\frame_right_img.png", w = 52, h = 403, cx = 0, cy = 0 },
        frame_bg       = { texture = "Dusklight\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Dusklight\\frame_item.png", map = nil },
        frame_check     = { texture = "Dusklight\\check.png", map = nil },
        frame_lock     = { texture = "Dusklight\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Dusklight\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.091, 0, 0.092} },
        stats_t        = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {315, 35, 0.091, 0.909, 0, 0.092} },
        stats_tr       = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {35, 35, 0.909, 1, 0, 0.092} },
        stats_r        = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {35, 311, 0.909, 1, 0.092, 0.908} },
        stats_br       = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {35, 35, 0.909, 1, 0.908, 1} },
        stats_b        = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {315, 35, 0.091, 0.909, 0.908, 1} },
        stats_bl       = { texture = "Dusklight\\stats_border.png", cx=-3, cy=0, map = {35, 35, 0, 0.091, 0.908, 1} },
        stats_l        = { texture = "Dusklight\\stats_border.png", cx=0, cy=0, map = {35, 311, 0, 0.091, 0.092, 0.908} },

        -- Stats Textures
        stats_header   = { texture = "Dusklight\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Dusklight\\paperdoll_border.png", cx=-7, cy=6, map = {20, 20, 0, 0.087, 0, 0.088} },
        paper_t        = { texture = "Dusklight\\paperdoll_border.png", cx=0, cy=0, map = {381, 40, 0.087, 0.913, 0, 0.088} },
        paper_tr       = { texture = "Dusklight\\paperdoll_border.png", cx=4, cy=6, map = {40, 40, 0.913, 1, 0, 0.088}},
        paper_r        = { texture = "Dusklight\\paperdoll_border.png", cx=0, cy=0, map = {40, 376, 0.913, 1, 0.088, 0.912} },
        paper_br       = { texture = "Dusklight\\paperdoll_border.png", cx=4, cy=-3, map = {40, 40, 0.913, 1, 0.912, 1} },
        paper_b        = { texture = "Dusklight\\paperdoll_border.png", cx=0, cy=0, map = {381, 40, 0.087, 0.913, 0.912, 1} },
        paper_bl       = { texture = "Dusklight\\paperdoll_border.png", cx=-7, cy=-3, map = {40, 40, 0, 0.087, 0.912, 1} },
        paper_l        = { texture = "Dusklight\\paperdoll_border.png", cx=0, cy=0, map = {40, 376, 0, 0.087, 0.088, 0.912} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- High Heavens
    --========================================================--
    ["High Heavens"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.1686, 0.2863, 0.6667, 1.0}, -- Color behind the stats scrollframe 
        bcolor = {0.1059, 0.1843, 0.4314, 1.0}, -- Border Color 
        hcolor = {0.4753, 0.5365, 0.7153, 1.0}, -- Highlight Color (for buttons/etc)
        ncolor = {0.2847, 0.3474, 0.5451, 1.0}, -- Normal Color (for buttons/etc)
        bncolor = {0.769, 0.604, 0.227, 1.0}, -- Banner Color (for Rewards)
       -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "HighHeavens\\char_frame_border.png", cx=-20,cy=28, map = {68, 68, 0, 0.268, 0, 0.271} },  -- top-left
        frame_t       = { texture = "HighHeavens\\char_frame_border.png", cx=0,cy=0, map = {234, 135, 0.268, 0.732, 0, 0.271} },  -- top
        frame_tr      = { texture = "HighHeavens\\char_frame_border.png", cx=20,cy=28, map = {135, 135, 0.732, 1, 0, 0.271} },  -- top-right
        frame_r       = { texture = "HighHeavens\\char_frame_border.png", cx=0,cy=0, map = {135, 229, 0.732, 1, 0.271, 0.729} },  -- right
        frame_br      = { texture = "HighHeavens\\char_frame_border.png", cx=20,cy=-28, map = {135, 135, 0.732, 1, 0.729, 1} },  -- bottom-right
        frame_b       = { texture = "HighHeavens\\char_frame_border.png", cx=0,cy=0, map = {234, 135, 0.268, 0.732, 0.729, 1} },  -- bottom
        frame_bl      = { texture = "HighHeavens\\char_frame_border.png", cx=-20,cy=-28, map = {135, 135, 0, 0.268, 0.729, 1} },  -- bottom-left
        frame_l       = { texture = "HighHeavens\\char_frame_border.png", cx=0,cy=0, map = {135, 229, 0, 0.268, 0.271, 0.729} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "HighHeavens\\frame_top_img.png", w = 410, h = 88.322, cx = 0, cy = -14 },
        frame_left_img = { texture = "HighHeavens\\frame_left_img.png", w = 60, h = 341.4084507, cx = 3, cy = 0 },
        frame_right_img ={ texture = "HighHeavens\\frame_right_img.png", w = 60, h = 341.4084507, cx = -3, cy = 0 },
        frame_bg       = { texture = "HighHeavens\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "HighHeavens\\frame_item.png", map = nil },
        frame_check     = { texture = "HighHeavens\\check.png", map = nil },
        frame_lock     = { texture = "HighHeavens\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "HighHeavens\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.083, 0, 0.084} },
        stats_t        = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0, 0.084} },
        stats_tr       = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0, 0.084} },
        stats_r        = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {32, 316, 0.917, 1, 0.084, 0.916} },
        stats_br       = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0.916, 1} },
        stats_b        = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0.916, 1} },
        stats_bl       = { texture = "HighHeavens\\stats_border.png", cx=-3, cy=0, map = {32, 32, 0, 0.083, 0.916, 1} },
        stats_l        = { texture = "HighHeavens\\stats_border.png", cx=0, cy=0, map = {32, 316, 0, 0.083, 0.084, 0.916} },

        -- Stats Textures
        stats_header   = { texture = "HighHeavens\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "HighHeavens\\paperdoll_border.png", cx=-5, cy=3, map = {20, 20, 0, 0.157, 0, 0.162} },
        paper_t        = { texture = "HighHeavens\\paperdoll_border.png", cx=0, cy=0, map = {319, 73, 0.157, 0.843, 0, 0.162} },
        paper_tr       = { texture = "HighHeavens\\paperdoll_border.png", cx=1, cy=3, map = {73, 73, 0.843, 1, 0, 0.162}},
        paper_r        = { texture = "HighHeavens\\paperdoll_border.png", cx=0, cy=0, map = {73, 306, 0.843, 1, 0.162, 0.838} },
        paper_br       = { texture = "HighHeavens\\paperdoll_border.png", cx=1, cy=-3, map = {73, 73, 0.843, 1, 0.838, 1} },
        paper_b        = { texture = "HighHeavens\\paperdoll_border.png", cx=0, cy=0, map = {319, 73, 0.157, 0.843, 0.838, 1} },
        paper_bl       = { texture = "HighHeavens\\paperdoll_border.png", cx=-5, cy=-3, map = {73, 73, 0, 0.157, 0.838, 1} },
        paper_l        = { texture = "HighHeavens\\paperdoll_border.png", cx=0, cy=0, map = {73, 306, 0, 0.157, 0.162, 0.838} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Fallen Sanctum (Diablo Inspired)
    --========================================================--
    ["Fallen Sanctum"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {  0.3209, 0.0941, 0.1020, 1.0}, -- Color behind the stats scrollframe 932625
        bcolor = {0.4745, 0.1059, 0.1137, 1.0}, -- Border Color 791b1d
        hcolor = {0.6657, 0.2004, 0.1690, 1.0}, -- Highlight Color (for buttons/etc) -- 98011f
        ncolor = {0.5961, 0.0039, 0.1216, 1.0}, -- Normal Color (for buttons/etc) 9d2e26
        bncolor = {  0.020, 0.024, 0.027, 1.0  }, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom   
        frame_tl      = { texture = "FallenSanctum\\char_frame_border.png", cx=-17,cy=25, map = {68, 68, 0, 0.229, 0, 0.232} },  -- top-left
        frame_t       = { texture = "FallenSanctum\\char_frame_border.png", cx=0,cy=0, map = {379, 160, 0.229, 0.771, 0, 0.232} },  -- top
        frame_tr      = { texture = "FallenSanctum\\char_frame_border.png", cx=17,cy=25, map = {160, 160, 0.771, 1, 0, 0.232} },  -- top-right
        frame_r       = { texture = "FallenSanctum\\char_frame_border.png", cx=0,cy=0, map = {160, 371, 0.771, 1, 0.232, 0.768} },  -- right
        frame_br      = { texture = "FallenSanctum\\char_frame_border.png", cx=17,cy=-25, map = {160, 160, 0.771, 1, 0.768, 1} },  -- bottom-right
        frame_b       = { texture = "FallenSanctum\\char_frame_border.png", cx=0,cy=0, map = {379, 160, 0.229, 0.771, 0.768, 1} },  -- bottom
        frame_bl      = { texture = "FallenSanctum\\char_frame_border.png", cx=-17,cy=-25, map = {160, 160, 0, 0.229, 0.768, 1} },  -- bottom-left
        frame_l       = { texture = "FallenSanctum\\char_frame_border.png", cx=0,cy=0, map = {160, 371, 0, 0.229, 0.232, 0.768} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "FallenSanctum\\frame_top_img.png", w = 410, h = 82, cx = 0, cy = -21 },
        frame_left_img = { texture = "FallenSanctum\\frame_left_img.png", w = 72, h = 403, cx = 10, cy = 0 },
        frame_right_img ={ texture = "FallenSanctum\\frame_right_img.png", w = 72, h = 403, cx = -10, cy = 0 },
        frame_bg       = { texture = "FallenSanctum\\frame_bg.png", map = {1080, 720, 0,1,0,1} },
        frame_item     = { texture = "FallenSanctum\\frame_item.png", map = nil },
        frame_check     = { texture = "FallenSanctum\\check.png", map = nil },
        frame_lock     = { texture = "FallenSanctum\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "FallenSanctum\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.119, 0, 0.118} },
        stats_t        = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {288, 45, 0.119, 0.881, 0, 0.118} },
        stats_tr       = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {45, 45, 0.881, 1, 0, 0.118} },
        stats_r        = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {45, 291, 0.881, 1, 0.118, 0.882} },
        stats_br       = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {45, 45, 0.881, 1, 0.882, 1} },
        stats_b        = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {288, 45, 0.119, 0.881, 0.882, 1} },
        stats_bl       = { texture = "FallenSanctum\\stats_border.png", cx=-3, cy=0, map = {45, 45, 0, 0.119, 0.882, 1} },
        stats_l        = { texture = "FallenSanctum\\stats_border.png", cx=0, cy=0, map = {45, 291, 0, 0.119, 0.118, 0.882} },

        -- Stats Textures
        stats_header   = { texture = "FallenSanctum\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "FallenSanctum\\paperdoll_border.png", cx=-7, cy=3, map = {20, 20, 0, 0.139, 0, 0.144} },
        paper_t        = { texture = "FallenSanctum\\paperdoll_border.png", cx=0, cy=0, map = {339, 65, 0.139, 0.861, 0, 0.144} },
        paper_tr       = { texture = "FallenSanctum\\paperdoll_border.png", cx=4, cy=3, map = {65, 65, 0.861, 1, 0, 0.144}},
        paper_r        = { texture = "FallenSanctum\\paperdoll_border.png", cx=0, cy=0, map = {65, 322, 0.861, 1, 0.144, 0.856} },
        paper_br       = { texture = "FallenSanctum\\paperdoll_border.png", cx=4, cy=-3, map = {65, 65, 0.861, 1, 0.856, 1} },
        paper_b        = { texture = "FallenSanctum\\paperdoll_border.png", cx=0, cy=0, map = {339, 65, 0.139, 0.861, 0.856, 1} },
        paper_bl       = { texture = "FallenSanctum\\paperdoll_border.png", cx=-7, cy=-3, map = {65, 65, 0, 0.139, 0.856, 1} },
        paper_l        = { texture = "FallenSanctum\\paperdoll_border.png", cx=0, cy=0, map = {65, 322, 0, 0.139, 0.144, 0.856} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },
    
    --========================================================--
    -- Explorer (Leatherbound details)
    --========================================================--
    ["Explorer"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.3843, 0.2627, 0.1961, 1.0}, -- Color behind the stats scrollframe 
        bcolor = {0.2863, 0.1961, 0.1451, 1.0}, -- Border Color
        hcolor = {0.7137, 0.4941, 0.3569, 1.0}, -- Highlight Color (for buttons/etc)
        ncolor = {0.4863, 0.3333, 0.2431, 1.0}, -- Normal Color (for buttons/etc)
        bncolor = {0.184, 0.310, 0.620, 1.0}, -- Banner Color (for Rewards)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Explorer\\char_frame_border.png", cx=-27,cy=33, map = {63, 63, 0, 0.179, 0, 0.181} },  -- top-left
        frame_t       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {450, 125, 0.179, 0.821, 0, 0.181} },  -- top
        frame_tr      = { texture = "Explorer\\char_frame_border.png", cx=27,cy=33, map = {125, 125, 0.821, 1, 0, 0.181} },  -- top-right
        frame_r       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {125, 441, 0.821, 1, 0.181, 0.819} },  -- right
        frame_br      = { texture = "Explorer\\char_frame_border.png", cx=27,cy=-30, map = {125, 125, 0.821, 1, 0.819, 1} },  -- bottom-right
        frame_b       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {450, 125, 0.179, 0.821, 0.819, 1} },  -- bottom
        frame_bl      = { texture = "Explorer\\char_frame_border.png", cx=-27,cy=-30, map = {125, 125, 0, 0.179, 0.819, 1} },  -- bottom-left
        frame_l       = { texture = "Explorer\\char_frame_border.png", cx=0,cy=0, map = {125, 441, 0, 0.179, 0.181, 0.819} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Explorer\\frame_top_img.png", w = 400, h = 93.65, cx = 0, cy = -15 },
        frame_left_img = { texture = "Explorer\\frame_left_img.png", w = 60, h = 331.2329, cx = 0, cy = 0 },
        frame_right_img ={ texture = "Explorer\\frame_right_img.png", w = 60, h = 331.2329, cx = 0, cy = 0 },
        frame_bg       = { texture = "Explorer\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Explorer\\frame_item.png", map = nil },
        frame_check     = { texture = "Explorer\\check.png", map = nil },
        frame_lock     = { texture = "Explorer\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Explorer\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.083, 0, 0.084} },
        stats_t        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0, 0.084} },
        stats_tr       = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0, 0.084} },
        stats_r        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 317, 0.917, 1, 0.084, 0.916} },
        stats_br       = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 32, 0.917, 1, 0.916, 1} },
        stats_b        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {322, 32, 0.083, 0.917, 0.916, 1} },
        stats_bl       = { texture = "Explorer\\stats_border.png", cx=-3, cy=0, map = {32, 32, 0, 0.083, 0.916, 1} },
        stats_l        = { texture = "Explorer\\stats_border.png", cx=0, cy=0, map = {32, 317, 0, 0.083, 0.084, 0.916} },

        -- Stats Textures
        stats_header   = { texture = "Explorer\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Explorer\\paperdoll_border.png", cx=-7, cy=6, map = {20, 20, 0, 0.084, 0, 0.088} },
        paper_t        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {394, 40, 0.084, 0.916, 0, 0.088} },
        paper_tr       = { texture = "Explorer\\paperdoll_border.png", cx=4, cy=6, map = {40, 40, 0.916, 1, 0, 0.088}},
        paper_r        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {40, 372, 0.916, 1, 0.088, 0.912} },
        paper_br       = { texture = "Explorer\\paperdoll_border.png", cx=4, cy=-3, map = {40, 40, 0.916, 1, 0.912, 1} },
        paper_b        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {394, 40, 0.084, 0.916, 0.912, 1} },
        paper_bl       = { texture = "Explorer\\paperdoll_border.png", cx=-7, cy=-3, map = {40, 40, 0, 0.084, 0.912, 1} },
        paper_l        = { texture = "Explorer\\paperdoll_border.png", cx=0, cy=0, map = {40, 372, 0, 0.084, 0.088, 0.912} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Hearthstone Tavern
    --========================================================--
    ["Hearthstone Tavern"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.355, 0.204, 0.118, 1.0}, -- Carved Hearthwood Brown (#5A341E)
        bcolor      = {0.453, 0.243, 0.157, 1.0}, -- Deep Tavern Timber (dark carved wood)
        ncolor      = {0.481, 0.310, 0.196, 1.0}, -- Hearth Oak Medium (neutral warm oak)
        hcolor      = {0.784, 0.404, 0.290, 1.0}, -- Lanternfire Gold (warm orange-gold highlight)
        bncolor     = {0.498, 0.847, 1.000, 1.0}, -- Frostlight Blue (icy swirl accent)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "HearthstoneTavern\\char_frame_border.png", cx=-20,cy=25, map = {65, 65, 0, 0.195, 0, 0.201} },  -- top-left
        frame_t       = { texture = "HearthstoneTavern\\char_frame_border.png", cx=0,cy=0, map = {407, 130, 0.195, 0.805, 0, 0.201} },  -- top
        frame_tr      = { texture = "HearthstoneTavern\\char_frame_border.png", cx=20,cy=25, map = {130, 130, 0.805, 1, 0, 0.201} },  -- top-right
        frame_r       = { texture = "HearthstoneTavern\\char_frame_border.png", cx=0,cy=0, map = {130, 388, 0.805, 1, 0.201, 0.799} },  -- right
        frame_br      = { texture = "HearthstoneTavern\\char_frame_border.png", cx=20,cy=-25, map = {130, 130, 0.805, 1, 0.799, 1} },  -- bottom-right
        frame_b       = { texture = "HearthstoneTavern\\char_frame_border.png", cx=0,cy=0, map = {407, 130, 0.195, 0.805, 0.799, 1} },  -- bottom
        frame_bl      = { texture = "HearthstoneTavern\\char_frame_border.png", cx=-20,cy=-25, map = {130, 130, 0, 0.195, 0.799, 1} },  -- bottom-left
        frame_l       = { texture = "HearthstoneTavern\\char_frame_border.png", cx=0,cy=0, map = {130, 388, 0, 0.195, 0.201, 0.799} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "HearthstoneTavern\\frame_top_img.png", w = 400, h = 84.294, cx = 0, cy = -20 },
        frame_left_img = { texture = "HearthstoneTavern\\frame_left_img.png", w = 60, h = 374.79, cx = 10, cy = 0 },
        frame_right_img ={ texture = "HearthstoneTavern\\frame_right_img.png", w = 60, h = 374.79, cx = -10, cy = 0 },
        frame_bg       = { texture = "HearthstoneTavern\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "HearthstoneTavern\\frame_item.png", map = nil },
        frame_check     = { texture = "HearthstoneTavern\\check.png", map = nil },
        frame_lock     = { texture = "HearthstoneTavern\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "HearthstoneTavern\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.077, 0, 0.078} },
        stats_t        = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {332, 30, 0.077, 0.923, 0, 0.078} },
        stats_tr       = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {30, 30, 0.923, 1, 0, 0.078} },
        stats_r        = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {30, 324, 0.923, 1, 0.078, 0.922} },
        stats_br       = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {30, 30, 0.923, 1, 0.922, 1} },
        stats_b        = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {332, 30, 0.077, 0.923, 0.922, 1} },
        stats_bl       = { texture = "HearthstoneTavern\\stats_border.png", cx=-3, cy=0, map = {30, 30, 0, 0.077, 0.922, 1} },
        stats_l        = { texture = "HearthstoneTavern\\stats_border.png", cx=0, cy=0, map = {30, 324, 0, 0.077, 0.078, 0.922} },

        -- Stats Textures
        stats_header   = { texture = "HearthstoneTavern\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=-10, cy=6, map = {16, 16, 0, 0.108, 0, 0.11} },
        paper_t        = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=0, cy=0, map = {362, 50, 0.108, 0.892, 0, 0.11} },
        paper_tr       = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=4, cy=6, map = {50, 50, 0.892, 1, 0, 0.11}},
        paper_r        = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=0, cy=0, map = {50, 356, 0.892, 1, 0.11, 0.89} },
        paper_br       = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=4, cy=-3, map = {50, 50, 0.892, 1, 0.89, 1} },
        paper_b        = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=0, cy=0, map = {362, 50, 0.108, 0.892, 0.89, 1} },
        paper_bl       = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=-10, cy=-3, map = {50, 50, 0, 0.108, 0.89, 1} },
        paper_l        = { texture = "HearthstoneTavern\\paperdoll_border.png", cx=0, cy=0, map = {50, 356, 0, 0.108, 0.11, 0.89} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Witcher
    --========================================================--
    ["Witcher"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.235, 0.290, 0.341, 1.0}, -- Moonlit Frost Steel (#3C4A57)
        bcolor = {0.290, 0.337, 0.388, 1.0}, -- Moonsteel Edge Grey (#4A5663)
        ncolor      = {0.353, 0.290, 0.235, 1.0}, -- Frost-Tanned Leather (#5A4A3C)
        hcolor      = {0.620, 0.659, 0.722, 1.0}, -- Aether Silver Glow (#9EA8B8)
        bncolor     = {0.776, 0.227, 0.227, 1.0}, -- Mutagen Crimson (#C63A3A)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Witcher\\char_frame_border.png", cx=-19,cy=20, map = {70, 70, 0, 0.272, 0, 0.285} },  -- top-left
        frame_t       = { texture = "Witcher\\char_frame_border.png", cx=0,cy=0, map = {311, 185, 0.272, 0.728, 0, 0.285} },  -- top
        frame_tr      = { texture = "Witcher\\char_frame_border.png", cx=19,cy=20, map = {185, 185, 0.728, 1, 0, 0.285} },  -- top-right
        frame_r       = { texture = "Witcher\\char_frame_border.png", cx=0,cy=0, map = {185, 280, 0.728, 1, 0.285, 0.715} },  -- right
        frame_br      = { texture = "Witcher\\char_frame_border.png", cx=19,cy=-20, map = {185, 185, 0.728, 1, 0.715, 1} },  -- bottom-right
        frame_b       = { texture = "Witcher\\char_frame_border.png", cx=0,cy=0, map = {311, 185, 0.272, 0.728, 0.715, 1} },  -- bottom
        frame_bl      = { texture = "Witcher\\char_frame_border.png", cx=-19,cy=-20, map = {185, 185, 0, 0.272, 0.715, 1} },  -- bottom-left
        frame_l       = { texture = "Witcher\\char_frame_border.png", cx=0,cy=0, map = {185, 280, 0, 0.272, 0.285, 0.715} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Witcher\\frame_top_img.png", w = 400, h = 76.190, cx = 0, cy = -25 },
        frame_left_img = { texture = "Witcher\\frame_left_img.png", w = 50, h = 487, cx = 0, cy = 0 },
        frame_right_img ={ texture = "Witcher\\frame_right_img.png", w = 50, h = 487, cx = 0, cy = 0 },
        frame_bg       = { texture = "Witcher\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Witcher\\frame_item.png", map = nil },
        frame_check     = { texture = "Witcher\\check.png", map = nil },
        frame_lock     = { texture = "Witcher\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Witcher\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.115, 0, 0.117} },
        stats_t        = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {302, 45, 0.115, 0.885, 0, 0.117} },
        stats_tr       = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {45, 45, 0.885, 1, 0, 0.117} },
        stats_r        = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {45, 294, 0.885, 1, 0.117, 0.883} },
        stats_br       = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {45, 45, 0.885, 1, 0.883, 1} },
        stats_b        = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {302, 45, 0.115, 0.885, 0.883, 1} },
        stats_bl       = { texture = "Witcher\\stats_border.png", cx=-3, cy=0, map = {45, 45, 0, 0.115, 0.883, 1} },
        stats_l        = { texture = "Witcher\\stats_border.png", cx=0, cy=0, map = {45, 294, 0, 0.115, 0.117, 0.883} },

        -- Stats Textures
        stats_header   = { texture = "Witcher\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Witcher\\paperdoll_border.png", cx=-10, cy=6, map = {40, 40, 0, 0.197, 0, 0.204} },
        paper_t        = { texture = "Witcher\\paperdoll_border.png", cx=0, cy=0, map = {282, 92, 0.197, 0.803, 0, 0.204} },
        paper_tr       = { texture = "Witcher\\paperdoll_border.png", cx=4, cy=6, map = {92, 92, 0.803, 1, 0, 0.204}},
        paper_r        = { texture = "Witcher\\paperdoll_border.png", cx=0, cy=0, map = {92, 268, 0.803, 1, 0.204, 0.796} },
        paper_br       = { texture = "Witcher\\paperdoll_border.png", cx=4, cy=-3, map = {92, 92, 0.803, 1, 0.796, 1} },
        paper_b        = { texture = "Witcher\\paperdoll_border.png", cx=0, cy=0, map = {282, 92, 0.197, 0.803, 0.796, 1} },
        paper_bl       = { texture = "Witcher\\paperdoll_border.png", cx=-10, cy=-3, map = {92, 92, 0, 0.197, 0.796, 1} },
        paper_l        = { texture = "Witcher\\paperdoll_border.png", cx=0, cy=0, map = {92, 268, 0, 0.197, 0.204, 0.796} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Silver
    --========================================================--
    ["Moonlit Silver"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.280, 0.305, 0.350, 1.0}, -- Moonshadow Steel (#475060)
        bcolor      = {0.300, 0.340, 0.380, 1.0}, -- Argent Edge (#4C5661)
        hcolor      = {0.650, 0.690, 0.740, 1.0}, -- Lunar Highlight (#A6B0BD)
        ncolor      = {0.420, 0.450, 0.490, 1.0}, -- Silverstone Neutral (#6B737D)
        bncolor     = {0.420, 0.520, 0.780, 1.0}, -- Moonlit Sapphire Banner (#6B85C7)

        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "MoonlitSilver\\char_frame_border.png", cx=-17,cy=20, map = {65, 65, 0, 0.175, 0, 0.179} },  -- top-left
        frame_t       = { texture = "MoonlitSilver\\char_frame_border.png", cx=0,cy=0, map = {447, 120, 0.175, 0.825, 0, 0.179} },  -- top
        frame_tr      = { texture = "MoonlitSilver\\char_frame_border.png", cx=17,cy=20, map = {120, 120, 0.825, 1, 0, 0.179} },  -- top-right
        frame_r       = { texture = "MoonlitSilver\\char_frame_border.png", cx=0,cy=0, map = {120, 429, 0.825, 1, 0.179, 0.821} },  -- right
        frame_br      = { texture = "MoonlitSilver\\char_frame_border.png", cx=17,cy=-18, map = {120, 120, 0.825, 1, 0.821, 1} },  -- bottom-right
        frame_b       = { texture = "MoonlitSilver\\char_frame_border.png", cx=0,cy=0, map = {447, 120, 0.175, 0.825, 0.821, 1} },  -- bottom
        frame_bl      = { texture = "MoonlitSilver\\char_frame_border.png", cx=-17,cy=-18, map = {120, 120, 0, 0.175, 0.821, 1} },  -- bottom-left
        frame_l       = { texture = "MoonlitSilver\\char_frame_border.png", cx=0,cy=0, map = {120, 429, 0, 0.175, 0.179, 0.821} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "MoonlitSilver\\frame_top_img.png", w = 398, h = 96, cx = 0, cy = -23 },
        frame_left_img = { texture = "MoonlitSilver\\frame_left_img.png", w = 56, h = 424, cx = 0, cy = 0 },
        frame_right_img ={ texture = "MoonlitSilver\\frame_right_img.png", w = 56, h = 424, cx = 0, cy = 0 },
        frame_bg       = { texture = "MoonlitSilver\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "MoonlitSilver\\frame_item.png", map = nil },
        frame_check     = { texture = "MoonlitSilver\\check.png", map = nil },
        frame_lock     = { texture = "MoonlitSilver\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "MoonlitSilver\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.077, 0, 0.079} },
        stats_t        = { texture = "MoonlitSilver\\stats_border.png", cx=0, cy=0, map = {331, 30, 0.077, 0.923, 0, 0.079} },
        stats_tr       = { texture = "MoonlitSilver\\stats_border.png", cx=3, cy=0, map = {30, 30, 0.923, 1, 0, 0.079} },
        stats_r        = { texture = "MoonlitSilver\\stats_border.png", cx=0, cy=0, map = {30, 321, 0.923, 1, 0.079, 0.921} },
        stats_br       = { texture = "MoonlitSilver\\stats_border.png", cx=3, cy=0, map = {30, 30, 0.923, 1, 0.921, 1} },
        stats_b        = { texture = "MoonlitSilver\\stats_border.png", cx=0, cy=0, map = {331, 30, 0.077, 0.923, 0.921, 1} },
        stats_bl       = { texture = "MoonlitSilver\\stats_border.png", cx=-3, cy=0, map = {30, 30, 0, 0.077, 0.921, 1} },
        stats_l        = { texture = "MoonlitSilver\\stats_border.png", cx=0, cy=0, map = {30, 321, 0, 0.077, 0.079, 0.921} },

        -- Stats Textures
        stats_header   = { texture = "MoonlitSilver\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "MoonlitSilver\\paperdoll_border.png", cx=-12, cy=8, map = {40, 40, 0, 0.149, 0, 0.149} },
        paper_t        = { texture = "MoonlitSilver\\paperdoll_border.png", cx=0, cy=0, map = {461, 98, 0.149, 0.851, 0, 0.149} },
        paper_tr       = { texture = "MoonlitSilver\\paperdoll_border.png", cx=8, cy=8, map = {98, 98, 0.851, 1, 0, 0.149}},
        paper_r        = { texture = "MoonlitSilver\\paperdoll_border.png", cx=0, cy=0, map = {98, 460, 0.851, 1, 0.149, 0.851} },
        paper_br       = { texture = "MoonlitSilver\\paperdoll_border.png", cx=8, cy=-8, map = {98, 98, 0.851, 1, 0.851, 1} },
        paper_b        = { texture = "MoonlitSilver\\paperdoll_border.png", cx=0, cy=0, map = {461, 98, 0.149, 0.851, 0.851, 1} },
        paper_bl       = { texture = "MoonlitSilver\\paperdoll_border.png", cx=-12, cy=-8, map = {98, 98, 0, 0.149, 0.851, 1} },
        paper_l        = { texture = "MoonlitSilver\\paperdoll_border.png", cx=0, cy=0, map = {98, 460, 0, 0.149, 0.149, 0.851} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Arcane Glass
    --========================================================--
    ["Arcane Glass"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.330, 0.285, 0.380, 1.0}, -- Frosted Aether Violet (#544963)
        bcolor      = {0.620, 0.560, 0.740, 1.0}, -- Arcane Glass Lavender (#9E8EBD)
        hcolor      = {0.780, 0.680, 0.980, 1.0}, -- Amethyst Spellglow (#C7ADF9)
        ncolor      = {0.520, 0.470, 0.620, 1.0}, -- Twilight Glass Lilac (#85789E)
        bncolor = {0.380, 0.780, 0.980, 1.0}, -- Icy Aether Blue (#61C7F9)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "ArcaneGlass\\char_frame_border.png", cx=-20,cy=27, map = {65, 65, 0, 0.26, 0, 0.264} },  -- top-left
        frame_t       = { texture = "ArcaneGlass\\char_frame_border.png", cx=0,cy=0, map = {331, 180, 0.26, 0.74, 0, 0.264} },  -- top
        frame_tr      = { texture = "ArcaneGlass\\char_frame_border.png", cx=20,cy=27, map = {180, 180, 0.74, 1, 0, 0.264} },  -- top-right
        frame_r       = { texture = "ArcaneGlass\\char_frame_border.png", cx=0,cy=0, map = {180, 323, 0.74, 1, 0.264, 0.736} },  -- right
        frame_br      = { texture = "ArcaneGlass\\char_frame_border.png", cx=20,cy=-27, map = {180, 180, 0.74, 1, 0.736, 1} },  -- bottom-right
        frame_b       = { texture = "ArcaneGlass\\char_frame_border.png", cx=0,cy=0, map = {331, 180, 0.26, 0.74, 0.736, 1} },  -- bottom
        frame_bl      = { texture = "ArcaneGlass\\char_frame_border.png", cx=-20,cy=-27, map = {180, 180, 0, 0.26, 0.736, 1} },  -- bottom-left
        frame_l       = { texture = "ArcaneGlass\\char_frame_border.png", cx=0,cy=0, map = {180, 323, 0, 0.26, 0.264, 0.736} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "ArcaneGlass\\frame_top_img.png", w = 400, h = 93.204, cx = 0, cy = -19 },
        frame_left_img = { texture = "ArcaneGlass\\frame_left_img.png", w = 57, h = 471, cx = 0, cy = 0 },
        frame_right_img ={ texture = "ArcaneGlass\\frame_right_img.png", w = 57, h = 471, cx = 0, cy = 0 },
        frame_bg       = { texture = "ArcaneGlass\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "ArcaneGlass\\frame_item.png", map = nil },
        frame_check     = { texture = "ArcaneGlass\\check.png", map = nil },
        frame_lock     = { texture = "ArcaneGlass\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "ArcaneGlass\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.104, 0, 0.105} },
        stats_t        = { texture = "ArcaneGlass\\stats_border.png", cx=0, cy=0, map = {305, 40, 0.104, 0.896, 0, 0.105} },
        stats_tr       = { texture = "ArcaneGlass\\stats_border.png", cx=1, cy=0, map = {40, 40, 0.896, 1, 0, 0.105} },
        stats_r        = { texture = "ArcaneGlass\\stats_border.png", cx=0, cy=0, map = {40, 301, 0.896, 1, 0.105, 0.895} },
        stats_br       = { texture = "ArcaneGlass\\stats_border.png", cx=1, cy=0, map = {40, 40, 0.896, 1, 0.895, 1} },
        stats_b        = { texture = "ArcaneGlass\\stats_border.png", cx=0, cy=0, map = {305, 40, 0.104, 0.896, 0.895, 1} },
        stats_bl       = { texture = "ArcaneGlass\\stats_border.png", cx=-3, cy=0, map = {40, 40, 0, 0.104, 0.895, 1} },
        stats_l        = { texture = "ArcaneGlass\\stats_border.png", cx=0, cy=0, map = {40, 301, 0, 0.104, 0.105, 0.895} },

        -- Stats Textures
        stats_header   = { texture = "ArcaneGlass\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "ArcaneGlass\\paperdoll_border.png", cx=-14, cy=7, map = {38, 38, 0, 0.16, 0, 0.166} },
        paper_t        = { texture = "ArcaneGlass\\paperdoll_border.png", cx=0, cy=0, map = {318, 75, 0.16, 0.84, 0, 0.166} },
        paper_tr       = { texture = "ArcaneGlass\\paperdoll_border.png", cx=8, cy=7, map = {75, 75, 0.84, 1, 0, 0.166}},
        paper_r        = { texture = "ArcaneGlass\\paperdoll_border.png", cx=0, cy=0, map = {75, 302, 0.84, 1, 0.166, 0.834} },
        paper_br       = { texture = "ArcaneGlass\\paperdoll_border.png", cx=8, cy=-5, map = {75, 75, 0.84, 1, 0.834, 1} },
        paper_b        = { texture = "ArcaneGlass\\paperdoll_border.png", cx=0, cy=0, map = {318, 75, 0.16, 0.84, 0.834, 1} },
        paper_bl       = { texture = "ArcaneGlass\\paperdoll_border.png", cx=-14, cy=-5, map = {75, 75, 0, 0.16, 0.834, 1} },
        paper_l        = { texture = "ArcaneGlass\\paperdoll_border.png", cx=0, cy=0, map = {75, 302, 0, 0.16, 0.166, 0.834} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Titans
    --========================================================--
    ["Titans"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.305, 0.290, 0.255, 1.0}, -- Titan Granite Dust (#4E4A41)
        bcolor      = {0.520, 0.505, 0.455, 1.0}, -- Forged Stone Alloy (#858174)
        hcolor      = {0.380, 0.820, 0.900, 1.0}, -- Titan Rune Cyan (#61D1E6)
        ncolor      = {0.430, 0.415, 0.380, 1.0}, -- Runeforge Slate (#6E6A61)
        bncolor     = {0.480, 0.900, 0.980, 1.0}, -- Heart of the Makers Blue (#7AE6FA)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "Titans\\char_frame_border.png", cx=-20,cy=23, map = {65, 65, 0, 0.222, 0, 0.224} },  -- top-left
        frame_t       = { texture = "Titans\\char_frame_border.png", cx=0,cy=0, map = {376, 150, 0.222, 0.778, 0, 0.224} },  -- top
        frame_tr      = { texture = "Titans\\char_frame_border.png", cx=25,cy=23, map = {150, 150, 0.778, 1, 0, 0.224} },  -- top-right
        frame_r       = { texture = "Titans\\char_frame_border.png", cx=0,cy=0, map = {150, 369, 0.778, 1, 0.224, 0.776} },  -- right
        frame_br      = { texture = "Titans\\char_frame_border.png", cx=25,cy=-23, map = {150, 150, 0.778, 1, 0.776, 1} },  -- bottom-right
        frame_b       = { texture = "Titans\\char_frame_border.png", cx=0,cy=0, map = {376, 150, 0.222, 0.778, 0.776, 1} },  -- bottom
        frame_bl      = { texture = "Titans\\char_frame_border.png", cx=-20,cy=-23, map = {150, 150, 0, 0.222, 0.776, 1} },  -- bottom-left
        frame_l       = { texture = "Titans\\char_frame_border.png", cx=0,cy=0, map = {150, 369, 0, 0.222, 0.224, 0.776} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "Titans\\frame_top_img.png", w = 405, h = 96, cx = 0, cy = -17 },
        frame_left_img = { texture = "Titans\\frame_left_img.png", w = 57, h = 353, cx = 0, cy = 0 },
        frame_right_img ={ texture = "Titans\\frame_right_img.png", w = 57, h = 353, cx = 0, cy = 0 },
        frame_bg       = { texture = "Titans\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "Titans\\frame_item.png", map = nil },
        frame_check     = { texture = "Titans\\check.png", map = nil },
        frame_lock     = { texture = "Titans\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "Titans\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.104, 0, 0.105} },
        stats_t        = { texture = "Titans\\stats_border.png", cx=0, cy=0, map = {305, 40, 0.104, 0.896, 0, 0.105} },
        stats_tr       = { texture = "Titans\\stats_border.png", cx=1, cy=0, map = {40, 40, 0.896, 1, 0, 0.105} },
        stats_r        = { texture = "Titans\\stats_border.png", cx=0, cy=0, map = {40, 300, 0.896, 1, 0.105, 0.895} },
        stats_br       = { texture = "Titans\\stats_border.png", cx=1, cy=0, map = {40, 40, 0.896, 1, 0.895, 1} },
        stats_b        = { texture = "Titans\\stats_border.png", cx=0, cy=0, map = {305, 40, 0.104, 0.896, 0.895, 1} },
        stats_bl       = { texture = "Titans\\stats_border.png", cx=-3, cy=0, map = {40, 40, 0, 0.104, 0.895, 1} },
        stats_l        = { texture = "Titans\\stats_border.png", cx=0, cy=0, map = {40, 300, 0, 0.104, 0.105, 0.895} },

        -- Stats Textures
        stats_header   = { texture = "Titans\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "Titans\\paperdoll_border.png", cx=-8, cy=5, map = {40, 40, 0, 0.207, 0, 0.21} },
        paper_t        = { texture = "Titans\\paperdoll_border.png", cx=0, cy=0, map = {270, 95, 0.207, 0.793, 0, 0.21} },
        paper_tr       = { texture = "Titans\\paperdoll_border.png", cx=3, cy=5, map = {95, 95, 0.793, 1, 0, 0.21}},
        paper_r        = { texture = "Titans\\paperdoll_border.png", cx=0, cy=0, map = {95, 262, 0.793, 1, 0.21, 0.79} },
        paper_br       = { texture = "Titans\\paperdoll_border.png", cx=3, cy=-5, map = {95, 95, 0.793, 1, 0.79, 1} },
        paper_b        = { texture = "Titans\\paperdoll_border.png", cx=0, cy=0, map = {270, 95, 0.207, 0.793, 0.79, 1} },
        paper_bl       = { texture = "Titans\\paperdoll_border.png", cx=-8, cy=-5, map = {95, 95, 0, 0.207, 0.79, 1} },
        paper_l        = { texture = "Titans\\paperdoll_border.png", cx=0, cy=0, map = {95, 262, 0, 0.207, 0.21, 0.79} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

    --========================================================--
    -- Old Gods
    --========================================================--
    ["Old Gods"] = {
        enabled = true,
        path = "Interface\\AddOns\\ChonkyCharacterSheet\\Themes\\",
        statbgcolor = {0.220, 0.160, 0.300, 1.0}, -- Soft Void Amethyst (#38294C)
        bcolor      = {0.180, 0.140, 0.240, 1.0}, -- Blackened Void Alloy (#2E243D)
        hcolor      = {0.560, 0.260, 0.720, 1.0}, -- Subtle Voidglow Violet (#8F43B7)
        ncolor      = {0.320, 0.280, 0.420, 1.0}, -- Voidshadow Slate (#52486B)
        bncolor     = {0.520, 0.360, 0.900, 1.0}, -- Luminous Void Indigo (#855CE6)
        -- Character Frame Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom  
        frame_tl      = { texture = "OldGods\\char_frame_border.png", cx=-22,cy=32, map = {95, 95, 0, 0.28, 0, 0.284} },  -- top-left
        frame_t       = { texture = "OldGods\\char_frame_border.png", cx=0,cy=0, map = {299, 190, 0.28, 0.72, 0, 0.284} },  -- top
        frame_tr      = { texture = "OldGods\\char_frame_border.png", cx=22,cy=32, map = {190, 190, 0.72, 1, 0, 0.284} },  -- top-right
        frame_r       = { texture = "OldGods\\char_frame_border.png", cx=0,cy=0, map = {190, 289, 0.72, 1, 0.284, 0.716} },  -- right
        frame_br      = { texture = "OldGods\\char_frame_border.png", cx=22,cy=-32, map = {190, 190, 0.72, 1, 0.716, 1} },  -- bottom-right
        frame_b       = { texture = "OldGods\\char_frame_border.png", cx=0,cy=0, map = {299, 190, 0.28, 0.72, 0.716, 1} },  -- bottom
        frame_bl      = { texture = "OldGods\\char_frame_border.png", cx=-22,cy=-32, map = {190, 190, 0, 0.28, 0.716, 1} },  -- bottom-left
        frame_l       = { texture = "OldGods\\char_frame_border.png", cx=0,cy=0, map = {190, 289, 0, 0.28, 0.284, 0.716} },  -- left

        -- Character Frame Images
        frame_top_img =  { texture = "OldGods\\frame_top_img.png", w = 400, h = 80.167, cx = 0, cy = -17 },
        frame_left_img = { texture = "OldGods\\frame_left_img.png", w = 50, h = 428.0702, cx = 0, cy = 0 },
        frame_right_img ={ texture = "OldGods\\frame_right_img.png", w = 50, h = 428.0702, cx = 0, cy = 0 },
        frame_bg       = { texture = "OldGods\\frame_bg.png", map = {720, 480, 0,1,0,1} },
        frame_item     = { texture = "OldGods\\frame_item.png", map = nil },
        frame_check     = { texture = "OldGods\\check.png", map = nil },
        frame_lock     = { texture = "OldGods\\lock.png", map = nil },

        -- Stats Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        stats_tl       = { texture = "OldGods\\stats_border.png", cx=-3, cy=0, map = {15, 15, 0, 0.118, 0, 0.118} },
        stats_t        = { texture = "OldGods\\stats_border.png", cx=0, cy=0, map = {290, 45, 0.118, 0.882, 0, 0.118} },
        stats_tr       = { texture = "OldGods\\stats_border.png", cx=1, cy=0, map = {45, 45, 0.882, 1, 0, 0.118} },
        stats_r        = { texture = "OldGods\\stats_border.png", cx=0, cy=0, map = {45, 290, 0.882, 1, 0.118, 0.882} },
        stats_br       = { texture = "OldGods\\stats_border.png", cx=1, cy=0, map = {45, 45, 0.882, 1, 0.882, 1} },
        stats_b        = { texture = "OldGods\\stats_border.png", cx=0, cy=0, map = {290, 45, 0.118, 0.882, 0.882, 1} },
        stats_bl       = { texture = "OldGods\\stats_border.png", cx=-3, cy=0, map = {45, 45, 0, 0.118, 0.882, 1} },
        stats_l        = { texture = "OldGods\\stats_border.png", cx=0, cy=0, map = {45, 290, 0, 0.118, 0.118, 0.882} },

        -- Stats Textures
        stats_header   = { texture = "OldGods\\stats_header.png", map = nil },

        -- Paperdoll Borders (8 slices)
        -- Width, Height, Left, Right, Top, Bottom        
        paper_tl       = { texture = "OldGods\\paperdoll_border.png", cx=-10, cy=6, map = {35, 35, 0, 0.15, 0, 0.155} },
        paper_t        = { texture = "OldGods\\paperdoll_border.png", cx=0, cy=0, map = {328, 70, 0.15, 0.85, 0, 0.155} },
        paper_tr       = { texture = "OldGods\\paperdoll_border.png", cx=4, cy=6, map = {70, 70, 0.85, 1, 0, 0.155}},
        paper_r        = { texture = "OldGods\\paperdoll_border.png", cx=0, cy=0, map = {70, 312, 0.85, 1, 0.155, 0.845} },
        paper_br       = { texture = "OldGods\\paperdoll_border.png", cx=4, cy=-3, map = {70, 70, 0.85, 1, 0.845, 1} },
        paper_b        = { texture = "OldGods\\paperdoll_border.png", cx=0, cy=0, map = {328, 70, 0.15, 0.85, 0.845, 1} },
        paper_bl       = { texture = "OldGods\\paperdoll_border.png", cx=-10, cy=-3, map = {70, 70, 0, 0.15, 0.845, 1} },
        paper_l        = { texture = "OldGods\\paperdoll_border.png", cx=0, cy=0, map = {70, 312, 0, 0.15, 0.155, 0.845} },

        -- Reputation + Token (shared)
        rep_header     = { texture = nil, map = nil },
        rep_bar_header = { texture = nil, map = nil },
        rep_bar_main   = { texture = nil, map = nil },
        rep_bar_rep    = { texture = nil, map = nil },
    },

}

function CCS.GetEnabledThemeList(tControl)
    local list = {}

    -- Collect enabled themes
    for name, data in pairs(CCS.Themes) do
        if type(data) == "table" and data.enabled == true then
            table.insert(list, name)
        end
    end

    table.sort(list)
	
	-- Insert "Use Theme" and "None" at the top of texture controls
    if tControl == true then
        -- In case we want to use these at a later date.
        --table.insert(list, 1, "None")
        --table.insert(list, 1, "Use Theme")
    else -- This is for the main theme selection control
        table.insert(list, 1, "None")
        table.insert(list, 1, "Custom")    
    end
	
    return list
end
