-- Comprehensive Lua 5.5.1 test suite for VibraChart CompásOS plugin.
-- Run with: lua5.5 tests/test_vibrachart.lua

local function assert_eq(actual, expected, msg)
    if actual ~= expected then
        error(string.format("%s: expected %s, got %s", msg or "assert_eq", tostring(expected), tostring(actual)), 2)
    end
end

local function assert_true(cond, msg)
    if not cond then
        error(msg or "assertion failed", 2)
    end
end

-- Minimal JSON encoder/decoder matching CompásOS plugin.json_encode/decode for tests.
local function json_encode(val)
    local t = type(val)
    if t == "nil" then return "null" end
    if t == "boolean" then return val and "true" or "false" end
    if t == "number" then
        if math.type(val) == "integer" then return tostring(val) end
        return string.format("%.10g", val)
    end
    if t == "string" then
        return '"' .. val:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t') .. '"'
    end
    if t == "table" then
        local n = #val
        local is_arr = n > 0
        if is_arr then
            for k in pairs(val) do
                if type(k) ~= "number" or k < 1 or k > n or k ~= math.floor(k) then
                    is_arr = false
                    break
                end
            end
        end
        local parts = {}
        if is_arr then
            for i = 1, n do parts[i] = json_encode(val[i]) end
            return "[" .. table.concat(parts, ",") .. "]"
        else
            for k, v in pairs(val) do
                parts[#parts + 1] = json_encode(tostring(k)) .. ":" .. json_encode(v)
            end
            return "{" .. table.concat(parts, ",") .. "}"
        end
    end
    error("unsupported json type: " .. t)
end

local function json_decode(s)
    local pos = 1
    local function skip_ws()
        pos = s:match("^%s*()", pos)
    end
    local parse_val
    local function parse_str()
        assert(s:sub(pos, pos) == '"')
        pos = pos + 1
        local out = {}
        while pos <= #s do
            local c = s:sub(pos, pos)
            if c == '"' then
                pos = pos + 1
                return table.concat(out)
            elseif c == '\\' then
                local n = s:sub(pos + 1, pos + 1)
                local map = { ['"'] = '"', ['\\'] = '\\', n = '\n', r = '\r', t = '\t' }
                out[#out + 1] = map[n] or n
                pos = pos + 2
            else
                out[#out + 1] = c
                pos = pos + 1
            end
        end
        error("unterminated string")
    end
    parse_val = function()
        skip_ws()
        local c = s:sub(pos, pos)
        if c == '"' then return parse_str() end
        if c == '{' then
            pos = pos + 1
            local obj = {}
            skip_ws()
            if s:sub(pos, pos) == '}' then pos = pos + 1; return obj end
            while true do
                skip_ws()
                local k = parse_str()
                skip_ws()
                assert(s:sub(pos, pos) == ':')
                pos = pos + 1
                obj[k] = parse_val()
                skip_ws()
                local sep = s:sub(pos, pos)
                if sep == '}' then pos = pos + 1; return obj end
                assert(sep == ',')
                pos = pos + 1
            end
        elseif c == '[' then
            pos = pos + 1
            local arr = {}
            skip_ws()
            if s:sub(pos, pos) == ']' then pos = pos + 1; return arr end
            while true do
                arr[#arr + 1] = parse_val()
                skip_ws()
                local sep = s:sub(pos, pos)
                if sep == ']' then pos = pos + 1; return arr end
                assert(sep == ',')
                pos = pos + 1
            end
        elseif s:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif s:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif s:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        else
            local num_str, nxt = s:match("^(-?%d+%.?%d*[eE]?[+-]?%d*)()", pos)
            assert(num_str and num_str ~= "", "bad json at " .. pos)
            pos = nxt
            return tonumber(num_str)
        end
    end
    return parse_val()
end

-- ---- Mock CompásOS Plugin Environment --------------------------------------

local TMP_SD = "/tmp/vibrachart_test_sd"
os.execute("rm -rf " .. TMP_SD .. " && mkdir -p " .. TMP_SD .. "/.compas " .. TMP_SD .. "/.plugins/VibraChart " .. TMP_SD .. "/Playlists")

local Mock = {
    kv = {},
    defined = nil,
    registered_items = {},
    events = {},
    intervals = {},
    next_interval_id = 1,
    next_list_handle = 1,
    list_stack = {},         -- stack of { handle, title, items, on_select, on_hold }
    max_list_stack_depth = 0,
    order_editor = nil,      -- { title, items, on_change }
    menu = nil,
    toasts = {},
    playlists = {},          -- [m3u_path] = { song_path, ... }
    library_songs = {},      -- [num_id] = { id, path, title, artist, album, album_artist }
    now_playing_path = nil,
    playing = false,
    seek_pos = 0,
    last_play_list = nil,
    progress = nil,
    caps = {
        ["ui.list"] = true,
        ["ui.list_update"] = true,
        ["ui.list_scroll_reset"] = true,
        ["ui.list_wrap"] = true,
        ["ui.list_hold"] = true,
        ["ui.list_showing"] = true,
        ["ui.menu"] = true,
        ["ui.order_editor"] = true,
        ["ui.confirmation"] = true,
        ["ui.progress"] = true,
        ["playback.stay_on_screen"] = true,
        ["library.album_cover"] = true,
        ["library.track_metadata"] = true,
        ["filesystem.playlists"] = true,
        ["i18n.tr"] = true,
    },
    lang = "ru",
    exported = nil,
}

function Mock.top_list()
    return Mock.list_stack[#Mock.list_stack]
end

function Mock.pop_screen()
    if Mock.order_editor then
        Mock.order_editor = nil
        return
    end
    if #Mock.list_stack > 0 then
        table.remove(Mock.list_stack)
    end
end

function Mock.tick_intervals()
    local copy = {}
    for id, cb in pairs(Mock.intervals) do copy[id] = cb end
    for _, cb in pairs(copy) do cb() end
end

_G.plugin = {
    define = function(info) Mock.defined = info end,
    api_version = function() return 19 end,
    has_capability = function(name) return Mock.caps[name] == true end,
    language = function() return Mock.lang end,
    tr = function(text, translations)
        local tbl = translations and translations[Mock.lang]
        if tbl and tbl[text] then return tbl[text] end
        return text
    end,
    sd_root = function() return TMP_SD end,
    mkdir = function(path) os.execute("mkdir -p '" .. path .. "'"); return true end,
    json_encode = json_encode,
    json_decode = json_decode,
    storage = {
        get = function(k, def)
            local v = Mock.kv[k]
            if v == nil then return def end
            return v
        end,
        set = function(k, v)
            assert_true(#tostring(v) <= 256 * 1024, "storage value > 256 KiB for key " .. k)
            Mock.kv[k] = tostring(v)
            return true
        end,
        delete = function(k) Mock.kv[k] = nil; return true end,
        list = function(prefix)
            local out = {}
            for k in pairs(Mock.kv) do
                if not prefix or prefix == "" or k:sub(1, #prefix) == prefix then
                    out[#out + 1] = k
                end
            end
            return out
        end,
    },
    register_list_item = function(list_id, label, on_open, opts)
        Mock.registered_items[#Mock.registered_items + 1] = {
            list_id = list_id, label = label, on_open = on_open, opts = opts
        }
    end,
    on = function(ev, cb)
        Mock.events[ev] = Mock.events[ev] or {}
        table.insert(Mock.events[ev], cb)
    end,
    set_interval = function(_, cb)
        local id = Mock.next_interval_id
        Mock.next_interval_id = id + 1
        Mock.intervals[id] = cb
        return id
    end,
    clear_interval = function(id) Mock.intervals[id] = nil end,
    show_list = function(title, items, on_select, opts)
        assert_true(#items <= 500, "show_list exceeded 500 rows: " .. #items)
        for i = 1, #items do
            local row = items[i]
            local lbl = type(row) == "table" and row.label or row
            local wrap = type(row) == "table" and row.wrap
            local limit = wrap and 511 or 159
            assert_true(#lbl <= limit, "row " .. i .. " label exceeds " .. limit .. " bytes: " .. #lbl)
            assert_true(utf8.len(lbl) ~= nil, "row " .. i .. " invalid UTF-8: " .. lbl)
        end
        opts = opts or {}
        if opts.replace then
            local top = Mock.top_list()
            if not top or top.handle ~= opts.replace or Mock.order_editor then
                return nil
            end
            local h = Mock.next_list_handle
            Mock.next_list_handle = h + 1
            top.handle = h
            top.title = title
            top.items = items
            top.on_select = on_select
            top.on_hold = opts.on_hold
            return h
        else
            local h = Mock.next_list_handle
            Mock.next_list_handle = h + 1
            Mock.list_stack[#Mock.list_stack + 1] = {
                handle = h, title = title, items = items,
                on_select = on_select, on_hold = opts.on_hold,
            }
            if #Mock.list_stack > Mock.max_list_stack_depth then
                Mock.max_list_stack_depth = #Mock.list_stack
            end
            assert_true(#Mock.list_stack <= 4, "show_list stack exceeded CompásOS max depth 4: " .. #Mock.list_stack)
            return h
        end
    end,
    is_list_showing = function(handle)
        if Mock.order_editor then return false end
        local top = Mock.top_list()
        return top ~= nil and top.handle == handle
    end,
    show_order_editor = function(title, items, on_change)
        assert_true(#items >= 1 and #items <= 24, "show_order_editor count out of 1..24: " .. #items)
        for i = 1, #items do
            assert_true(#items[i].key >= 1 and #items[i].key <= 63, "order editor key len")
            assert_true(#items[i].label <= 127, "order editor label len")
            assert_true(type(items[i].visible) == "boolean", "order editor visible bool")
        end
        Mock.order_editor = { title = title, items = items, on_change = on_change }
    end,
    show_settings_list = function(title, items, opts)
        assert_true(#items <= 24, "show_settings_list > 24 items")
        Mock.last_settings = { title = title, items = items, opts = opts }
    end,
    show_menu = function(title, items, on_select, opts)
        assert_true(#items >= 1 and #items <= 64, "show_menu count")
        Mock.menu = { title = title, items = items, on_select = on_select, opts = opts }
        return true
    end,
    show_confirmation = function(title, confirm_label, on_confirm)
        Mock.confirmation = { title = title, confirm_label = confirm_label, on_confirm = on_confirm }
        return true
    end,
    show_text_view = function(title, text)
        Mock.last_text_view = { title = title, text = text }
        return true
    end,
    show_toast = function(msg)
        Mock.toasts[#Mock.toasts + 1] = msg
    end,
    show_progress = function(title, msg, frac)
        Mock.progress = { title = title, msg = msg, frac = frac, open = true }
        return 1
    end,
    update_progress = function(_, msg, frac)
        if Mock.progress then Mock.progress.msg = msg; Mock.progress.frac = frac end
        return true
    end,
    close_progress = function()
        if Mock.progress then Mock.progress.open = false end
        return true
    end,
    library_get_song = function(id) return Mock.library_songs[id] end,
    library_album_cover_async = function(_, _, cb) cb(nil, "not_generated"); return true end,
    get_track_metadata = function(path)
        for _, s in pairs(Mock.library_songs) do
            if s.path == path then return s end
        end
        return nil
    end,
    play_file = function(path, opts)
        Mock.now_playing_path = path
        Mock.playing = true
        Mock.last_play_opts = opts
        local cbs = Mock.events["track_started"] or {}
        for i = 1, #cbs do cbs[i]("T", "A", "Al", 200, "", "") end
    end,
    play_list = function(paths, start_idx)
        assert_true(#paths <= 500, "play_list > 500")
        Mock.last_play_list = { paths = paths, start_idx = start_idx }
        Mock.now_playing_path = paths[start_idx]
        Mock.playing = true
    end,
    toggle_pause = function() Mock.playing = not Mock.playing end,
    is_playing = function() return Mock.playing end,
    get_current_track_path = function() return Mock.now_playing_path end,
    seek = function(sec) Mock.seek_pos = sec end,
    playlist_list = function()
        local out = {}
        for p in pairs(Mock.playlists) do out[#out + 1] = p end
        return #out > 0 and out or nil
    end,
    playlist_read = function(p) return Mock.playlists[p] end,
    playlist_create = function(name, first_song)
        local p = TMP_SD .. "/Playlists/" .. name .. ".m3u"
        Mock.playlists[p] = { first_song }
        return p
    end,
    playlist_add = function(p, song)
        if not Mock.playlists[p] then return nil, "missing" end
        table.insert(Mock.playlists[p], song)
        return true
    end,
    playlist_delete = function(p)
        Mock.playlists[p] = nil
        return true
    end,
    _export = function(tbl) Mock.exported = tbl end,
}

-- Load the plugin!
assert(loadfile("plugins/VibraChart/VibraChart.lua"))()
local M = assert(Mock.exported, "plugin failed to export test hooks")

-- ---- Helper: Generate binary tagcache database_idx.tcd.gN ------------------

local function write_mock_tagcache(gen, entries)
    -- entries[i] = { stars = 0..5, deleted = bool }
    local compas_dir = TMP_SD .. "/.compas"
    local gf = assert(io.open(compas_dir .. "/tagcache.gen", "wb"))
    gf:write(tostring(gen) .. "\n")
    gf:close()

    local idx_path = compas_dir .. (gen > 0 and ("/database_idx.tcd.g" .. gen) or "/database_idx.tcd")
    local f = assert(io.open(idx_path, "wb"))
    local n = #entries
    local datasize = n * 96
    -- master_header: magic, datasize, entry_count, serial, commitid, dirty
    f:write(string.pack("<i4i4i4i4i4i4", 0x54434811, datasize, n, 42, 7, 0))

    local function stars_to_stored(stars)
        if stars <= 0 then return 0 end
        if stars >= 5 then return 1 end
        return 6 - stars
    end

    local buf = {}
    for i = 1, n do
        local e = entries[i]
        local fields = {}
        for t = 0, 22 do
            if t == 16 then
                fields[#fields + 1] = stars_to_stored(e.stars or 0)
            else
                fields[#fields + 1] = 0
            end
        end
        fields[#fields + 1] = e.deleted and 1 or 0
        buf[#buf + 1] = string.pack("<" .. string.rep("i4", 24), table.unpack(fields))
        if #buf >= 500 then
            f:write(table.concat(buf))
            buf = {}
        end
    end
    if #buf > 0 then f:write(table.concat(buf)) end
    f:close()
end

local function seed_tracks(n, star_fn)
    Mock.library_songs = {}
    local songs = {}
    for i = 1, n do
        local stars = star_fn and star_fn(i) or ((i <= n * 0.3) and 5 or (i <= n * 0.65) and 4 or 3)
        local path = string.format("%s/Music/Track_%03d.flac", TMP_SD, i)
        local row = {
            id = i,
            path = path,
            title = string.format("Трек %03d", i),
            artist = "Исполнитель " .. ((i % 7) + 1),
            album = "Альбом " .. ((i % 4) + 1),
            album_artist = "Исполнитель " .. ((i % 7) + 1),
        }
        Mock.library_songs[i] = row
        songs[i] = {
            id = tostring(i),
            num_id = i,
            path = path,
            title = row.title,
            artist = row.artist,
            album = row.album,
            stars = stars,
        }
    end
    return songs
end

-- ============================================================================
-- TEST 1: Registration, define(), and UTF-8 safe truncation
-- ============================================================================
print("[1/12] Testing plugin.define, registration & UTF-8 truncation...")
assert_eq(Mock.defined.id, "glebshapa.vibrachart", "plugin id")
assert_eq(Mock.defined.api_min, 19, "api_min")
assert_eq(#Mock.registered_items, 1, "music entry registered")
assert_eq(Mock.registered_items[1].list_id, "music", "registered in music menu")

local cyr = "Очень длинное русское название композиции с кириллицей и эмодзи ★★★★★ для проверки"
for lim = 5, 60 do
    local cut = M.utf8_truncate(cyr, lim)
    assert_true(#cut <= lim, "utf8_truncate byte len <= " .. lim)
    assert_true(utf8.len(cut) ~= nil, "utf8_truncate produced invalid UTF-8 at lim=" .. lim)
end

-- ============================================================================
-- TEST 2: Binary Insertion Accuracy & Efficiency (N = 20, 50, 150)
-- ============================================================================
print("[2/12] Testing binary insertion accuracy & question budget (N=20, 50, 150)...")
math.randomseed(12345)

local function run_oracle_build(n, accuracy_mode, star_prior)
    M.Storage.reset_all()
    M.State.settings.accuracy = accuracy_mode
    M.State.settings.star_prior = star_prior

    -- Ground truth: track with smaller numeric ID is strictly better (1 > 2 > ... > n).
    local songs = seed_tracks(n)
    -- Shuffle input order so unranked doesn't accidentally match ground truth!
    for i = #songs, 2, -1 do
        local j = math.random(i)
        songs[i], songs[j] = songs[j], songs[i]
    end
    M.Engine.sync_source_songs(songs, "test:" .. n)

    local session = {
        mode = "build",
        done = 0, confirmed = 0, changed = 0,
        tracks_inserted = 0, tracks_target = #M.State.unranked,
        asked_pairs = {}, seen_counts = {},
    }
    M.Runtime.session = session

    local p = M.Engine.next_pair(session)
    while p do
        local na, nb = tonumber(p.a), tonumber(p.b)
        local choice = (na < nb) and "a" or "b"
        local res = M.Engine.submit_answer(session, choice)
        assert_eq(res.status, "ok", "consistent oracle should never create conflict")
        p = M.Engine.next_pair(session)
    end

    assert_eq(#M.State.ranked, n, "all tracks ranked")
    assert_eq(#M.State.unranked, 0, "no tracks left unranked")
    for i = 1, n do
        assert_eq(tonumber(M.State.ranked[i]), i, "exact rank at #" .. i)
    end
    local conf = M.Engine.compute_confidence()
    assert_true(conf >= 88, "confidence should be >= 88%, got " .. conf)
    return session.done, conf
end

local q20_fast, c20_fast = run_oracle_build(20, "fast", true)
local q50_fast, _ = run_oracle_build(50, "fast", true)
local q50_bal, c50_bal = run_oracle_build(50, "balanced", true)
local q150_fast, _ = run_oracle_build(150, "fast", true)
local q150_noprior, _ = run_oracle_build(150, "fast", false)
print(string.format("      N=20 fast: %d duels (conf %d%%) | N=50 fast: %d, balanced: %d (conf %d%%) | N=150 fast+prior: %d vs no-prior: %d",
    q20_fast, c20_fast, q50_fast, q50_bal, c50_bal, q150_fast, q150_noprior))
assert_true(q50_fast <= 245, "N=50 fast should be near N log2 N (~220), got " .. q50_fast)
assert_true(q50_bal > q50_fast and q50_bal <= 285, "N=50 balanced should add ~10-15% verification duels, got " .. q50_bal)
assert_true(q150_fast < q150_noprior, "star prior should save comparisons when stars correlate with taste")
assert_true(c50_bal >= c20_fast, "balanced mode should yield high confidence")

-- ============================================================================
-- TEST 3: Incremental Addition (+5 new tracks) & Pause/Resume Mid-Insertion & Undo
-- ============================================================================
print("[3/12] Testing incremental new tracks, pause/resume mid-insertion & Undo...")
run_oracle_build(100, "fast", false)
local songs_105 = seed_tracks(105)
local sync_res = M.Engine.sync_source_songs(songs_105, "test:105")
assert_eq(sync_res.added, 5, "5 new tracks added")
assert_eq(#M.State.ranked, 100, "100 existing ranks kept")
assert_eq(#M.State.unranked, 5, "5 unranked queued")

-- Start inserting track #101, pause after 3 duels, persist, reload from scratch, resume!
local sess = {
    mode = "build", stop_after_one_track = true,
    done = 0, confirmed = 0, changed = 0, tracks_inserted = 0,
    asked_pairs = {}, seen_counts = {},
}
M.Runtime.session = sess
M.Runtime.undo_stack = {}
for step = 1, 3 do
    local p = assert(M.Engine.next_pair(sess))
    local choice = (tonumber(p.a) < tonumber(p.b)) and "a" or "b"
    M.Engine.submit_answer(sess, choice)
end
assert_true(M.State.insertion ~= nil, "mid-insertion state should be active")
local saved_lo, saved_hi = M.State.insertion.lo, M.State.insertion.hi
assert_true(M.Storage.save(), "save mid-insertion")

-- Test Undo right before reload!
local wrong_p = assert(M.Engine.next_pair(sess))
local wrong_choice = (tonumber(wrong_p.a) < tonumber(wrong_p.b)) and "b" or "a" -- deliberate misclick!
M.Engine.submit_answer(sess, wrong_choice)
local snap = table.remove(M.Runtime.undo_stack)
M.Engine.restore_undo_snapshot(snap)
assert_eq(M.State.insertion.lo, saved_lo, "undo restored lo")
assert_eq(M.State.insertion.hi, saved_hi, "undo restored hi")

-- Reload into clean memory and finish inserting that 1 track!
M.State.loaded = false
M.State.ranked = {}
M.State.unranked = {}
M.State.insertion = nil
assert_true(M.Storage.load(), "reload saved state")
assert_eq(#M.State.ranked, 100, "reloaded 100 ranked")
assert_eq(M.State.insertion.lo, saved_lo, "reloaded exact insertion.lo")
assert_eq(M.State.insertion.hi, saved_hi, "reloaded exact insertion.hi")

local resume_duels = 0
local p2 = M.Engine.next_pair(sess)
while p2 do
    resume_duels = resume_duels + 1
    local choice = (tonumber(p2.a) < tonumber(p2.b)) and "a" or "b"
    M.Engine.submit_answer(sess, choice)
    p2 = M.Engine.next_pair(sess)
end
assert_true(3 + resume_duels <= 8, "inserting 1 track into Top-100 should take <= 8 duels, got " .. (3 + resume_duels))
assert_eq(#M.State.ranked, 101, "101 ranked after resuming")
assert_eq(#M.State.unranked, 4, "4 unranked remaining")

-- Remove track #50 (lowered below 3★), verify soft archive and restore!
local songs_without_50 = {}
for i = 1, #songs_105 do
    if songs_105[i].num_id ~= 50 then songs_without_50[#songs_without_50 + 1] = songs_105[i] end
end
local rem_res = M.Engine.sync_source_songs(songs_without_50, "test:no50")
assert_eq(rem_res.removed, 1, "1 removed track")
assert_true(M.State.archived["50"] == true, "track 50 soft-archived")
assert_eq(#M.State.ranked, 100, "ranked shrunk to 100")

-- ============================================================================
-- TEST 4: Cycle Detection (A > B > C > A) & Native Order Editor Resolution UI
-- ============================================================================
print("[4/12] Testing cycle detection (A > B > C > A) & UI conflict resolution...")
M.Storage.reset_all()
Mock.list_stack = {}
Mock.max_list_stack_depth = 0
Mock.order_editor = nil

local s5 = seed_tracks(5)
M.Engine.sync_source_songs(s5, "test:cycle")
-- Manually establish clean order: 1 > 2 > 3 > 4 > 5 with direct edges.
M.State.ranked = { "1", "2", "3", "4", "5" }
M.State.unranked = {}
M.Graph.record_edge("1", "2", "insert", 1000)
M.Graph.record_edge("2", "3", "insert", 1000)
M.Graph.record_edge("3", "4", "insert", 1000)
M.Graph.record_edge("4", "5", "insert", 1000)

-- Open Hub (#1) and start a calibration duel specifically comparing 1 vs 3!
M.show_hub(false)
assert_eq(#Mock.list_stack, 1, "Hub at stack depth 1")
local cal_sess = {
    mode = "calibrate", limit = 2,
    done = 0, confirmed = 0, changed = 0,
    asked_pairs = {}, seen_counts = {},
    current_pair = { a = "1", b = "3", kind = "calibrate" },
}
M.Runtime.session = cal_sess
M.show_duel_screen(false)
assert_eq(#Mock.list_stack, 2, "Duel at stack depth 2")

-- User chooses B ("3" beats "1") -> creates cycle 1 -> 2 -> 3 -> 1!
Mock.top_list().on_select(2)
assert_true(M.Runtime.conflict ~= nil, "3-track cycle 1>2>3>1 MUST trigger conflict!")
assert_eq(#M.Runtime.conflict.nodes, 3, "conflict contains exactly {1, 2, 3}")
assert_eq(#Mock.list_stack, 2, "conflict replaced duel IN-PLACE (stack depth still 2!)")

-- User taps Row 2 ("Reorder tracks (drag & drop)...") -> opens native show_order_editor
Mock.top_list().on_select(2)
assert_true(Mock.order_editor ~= nil, "native show_order_editor opened")
assert_eq(#Mock.order_editor.items, 3, "order editor has 3 conflicting tracks")

-- User drags tracks into explicit order: 3 > 1 > 2
Mock.order_editor.on_change({
    { key = "3", label = "Трек 003", visible = true },
    { key = "1", label = "Трек 001", visible = true },
    { key = "2", label = "Трек 002", visible = true },
})
-- User presses Back from order editor -> watcher auto-refreshes conflict screen!
Mock.pop_screen()
Mock.tick_intervals()
assert_true(Mock.top_list().items[4].label:find("Трек 003", 1, true) ~= nil,
    "conflict screen auto-refreshed to show #1 Трек 003")

-- User taps Row 3 ("✓ Apply order & continue")
Mock.top_list().on_select(3)
assert_true(M.Runtime.conflict == nil, "conflict cleared after apply")
assert_eq(M.State.stats.conflicts_resolved, 1, "conflicts_resolved incremented")
assert_eq(M.State.ranked[1], "3", "new #1 is 3")
assert_eq(M.State.ranked[2], "1", "new #2 is 1")
assert_eq(M.State.ranked[3], "2", "new #3 is 2")
assert_eq(M.State.ranked[4], "4", "untouched #4 is 4")
assert_eq(M.State.ranked[5], "5", "untouched #5 is 5")
assert_eq(#Mock.list_stack, 2, "resumed duel IN-PLACE (stack depth STILL 2!)")

-- Verify ZERO cycles remain in the entire graph!
local all_set = { ["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true, ["5"] = true }
local sccs = M.Graph.tarjan_scc(M.State.ranked, M.Graph.build_adj(all_set))
for i = 1, #sccs do
    assert_eq(#sccs[i], 1, "no cycles should remain after conflict resolution")
end

-- ============================================================================
-- TEST 5: Mixed Close+Distant Calibration, 5-Track Sort & Anomaly Hunter
-- ============================================================================
print("[5/12] Testing close+distant calibration, 5-track sort, anomalies & noisy stress test...")
run_oracle_build(100, "balanced", true)

-- Verify calibration reminders are completely removed AND "Play Top from #1" removed from Hub!
assert_true(M.Engine.calibration_due == nil, "calibration_due reminder logic must be removed")
M.State.stats.last_calib_ts = os.time() - 30 * 86400
Mock.list_stack = {}
M.show_hub(false)
local hub_items_check = Mock.top_list().items
assert_true(hub_items_check[1].label:find("Топ готов", 1, true) ~= nil,
    "Hub banner should show completed top, never a calibration reminder: " .. hub_items_check[1].label)
for i = 1, #hub_items_check do
    assert_true(hub_items_check[i].label:find("Пора откалибровать", 1, true) == nil,
        "Hub must not contain calibration reminder text")
    assert_true(hub_items_check[i].label:find("Слушать Топ с #1", 1, true) == nil,
        "Hub must not contain 'Play Top from #1' button")
end

-- Verify a 15-duel mixed calibration on 100 tracks covers ALL 5 chart zones AND includes BOTH close and distant pairs!
do
    local zone_hits = { 0, 0, 0, 0, 0 }
    local close_cnt, far_cnt = 0, 0
    local s_cov = {
        mode = "calibrate", calib_style = "mixed", limit = 15,
        done = 0, confirmed = 0, changed = 0,
        asked_pairs = {}, seen_counts = {}, zone_counts = {}, range_counts = {},
    }
    M.Runtime.session = s_cov
    local p = M.Engine.next_pair(s_cov)
    local cnt = 0
    while p do
        cnt = cnt + 1
        local rm = {}
        for idx, id in ipairs(M.State.ranked) do rm[id] = idx end
        local d = math.abs(rm[p.a] - rm[p.b])
        if d <= 6 then close_cnt = close_cnt + 1 else far_cnt = far_cnt + 1 end
        local z = p.zone or 1
        zone_hits[z] = zone_hits[z] + 1
        local choice = (tonumber(p.a) < tonumber(p.b)) and "a" or "b"
        M.Engine.submit_answer(s_cov, choice)
        p = M.Engine.next_pair(s_cov)
    end
    assert_eq(cnt, 15, "15 calibration duels run")
    assert_true(close_cnt >= 5, "mixed calibration should include close pairs, got " .. close_cnt)
    assert_true(far_cnt >= 4, "mixed calibration should include medium/distant pairs, got " .. far_cnt)
    for z = 1, 5 do
        assert_true(zone_hits[z] >= 2,
            string.format("zone %d should get balanced calibration duels, got %d", z, zone_hits[z]))
    end
    print(string.format("      Full-chart 100-track calibration: zones=[%d,%d,%d,%d,%d], close=%d, mid/distant=%d",
        zone_hits[1], zone_hits[2], zone_hits[3], zone_hits[4], zone_hits[5], close_cnt, far_cnt))
end

-- Verify Anomaly Hunter mode specifically catches planted Elo outlier!
do
    M.State.tracks["90"].elo = 1850 -- huge Elo outlier stuck at #90!
    local s_anom = {
        mode = "calibrate", calib_style = "anomalies", limit = 5,
        done = 0, confirmed = 0, changed = 0,
        asked_pairs = {}, seen_counts = {}, zone_counts = {}, range_counts = {},
    }
    M.Runtime.session = s_anom
    local saw_90 = false
    for _ = 1, 5 do
        local p = assert(M.Engine.next_pair(s_anom))
        if p.a == "90" or p.b == "90" then saw_90 = true end
        M.Engine.submit_answer(s_anom, (tonumber(p.a) < tonumber(p.b)) and "a" or "b")
    end
    assert_true(saw_90, "anomaly hunter must detect track #90 Elo outlier")
end

-- Verify 5-Track Calibration: pick 5 diverse tracks, drag-sort them, splice into exact slots, and handle conflict!
do
    Mock.list_stack = {}
    Mock.order_editor = nil
    M.show_hub(false)
    M.open_calibration_menu()
    assert_true(Mock.menu ~= nil and #Mock.menu.items == 3, "calibration menu has 3 modes")
    Mock.menu.on_select(2) -- "Sort 5 tracks (drag & drop)"
    assert_true(M.Runtime.group5 ~= nil and #M.Runtime.group5.proposed == 5, "5-track group picked")
    -- Check that the 5 tracks span across the chart (not just 5 adjacent tracks!)
    local rm = {}
    for idx, id in ipairs(M.State.ranked) do rm[id] = idx end
    local min_r, max_r = 999, 0
    for _, id in ipairs(M.Runtime.group5.proposed) do
        if rm[id] < min_r then min_r = rm[id] end
        if rm[id] > max_r then max_r = rm[id] end
    end
    assert_true((max_r - min_r) >= 40, "5-track group should span across distant chart zones, span=" .. (max_r - min_r))

    -- Open drag editor (row 1), sort into ground-truth order, press Back, tap Apply (row 2)!
    Mock.top_list().on_select(1)
    assert_true(Mock.order_editor ~= nil and #Mock.order_editor.items == 5, "5-track drag editor opened")
    local sorted5 = {}
    for i = 1, 5 do sorted5[i] = Mock.order_editor.items[i] end
    table.sort(sorted5, function(a, b) return tonumber(a.key) < tonumber(b.key) end)
    Mock.order_editor.on_change(sorted5)
    Mock.pop_screen()
    Mock.tick_intervals()
    Mock.top_list().on_select(2) -- Apply & next round
    assert_eq(M.Runtime.group5.rounds_done, 1, "5-track round 1 completed")
    assert_eq(M.Runtime.group5.round, 2, "advanced to round 2")
    Mock.top_list().on_select(4) -- Finish calibration
    assert_true(M.Runtime.group5 == nil, "5-track calibration finished cleanly")
end

-- Run 3 consecutive 15-duel calibration sessions with 15% noisy/contradictory user answers!
run_oracle_build(40, "balanced", true)
local total_conflicts = 0
for round = 1, 3 do
    local s = {
        mode = "calibrate", calib_style = "mixed", limit = 15,
        done = 0, confirmed = 0, changed = 0,
        asked_pairs = {}, seen_counts = {}, zone_counts = {}, range_counts = {},
    }
    M.Runtime.session = s
    local seen_pairs = {}
    local p = M.Engine.next_pair(s)
    local count = 0
    while p do
        count = count + 1
        local pk = M.pair_key(p.a, p.b)
        assert_true(not seen_pairs[pk], "calibration must not repeat a pair in same session")
        seen_pairs[pk] = true

        -- 15% chance user reverses preference!
        local true_choice = (tonumber(p.a) < tonumber(p.b)) and "a" or "b"
        local choice = (math.random() < 0.15) and (true_choice == "a" and "b" or "a") or true_choice
        local res = M.Engine.submit_answer(s, choice)
        if res.status == "conflict" then
            total_conflicts = total_conflicts + 1
            -- User resolves conflict according to ground truth!
            local resolved = {}
            for i = 1, #res.conflict.nodes do resolved[i] = res.conflict.nodes[i] end
            table.sort(resolved, function(a, b) return tonumber(a) < tonumber(b) end)
            M.Engine.apply_manual_order(resolved)
        end
        p = M.Engine.next_pair(s)
    end
    assert_eq(count, 15, "calibration ran exact 15 duels")
end
print(string.format("      3x15 noisy calibration rounds passed (%d cycles cleanly resolved)", total_conflicts))

-- ============================================================================
-- TEST 6: Binary tagcache reader (sync small DB + async chunked 5,500-track DB)
-- ============================================================================
print("[6/12] Testing binary tagcache reader (sync + async chunked 5,500 tracks)...")
M.Storage.reset_all()
M.State.settings.min_stars = 3
Mock.library_songs = {}

-- Case A: Small DB (50 tracks, gen=3)
local small_entries = {}
local expected_top = 0
for i = 1, 50 do
    local stars = (i % 6) -- 0, 1, 2, 3, 4, 5
    local del = (i == 5 or i == 11) -- deleted 5★ track must be ignored!
    small_entries[i] = { stars = stars, deleted = del }
    Mock.library_songs[i] = {
        id = i, path = TMP_SD .. "/Music/s" .. i .. ".flac",
        title = "Song " .. i, artist = "Art", album = "Alb",
    }
    if not del and stars >= 3 then expected_top = expected_top + 1 end
end
write_mock_tagcache(3, small_entries)

local sync_done = nil
M.UI.run_sync(true, function(res, err)
    assert_true(res ~= nil, "sync failed: " .. tostring(err))
    sync_done = res
end)
assert_eq(sync_done.total, expected_top, "exact Top Rated (3★+, non-deleted) count from binary tagcache")

-- Case B: Large DB (5,500 tracks -> triggers chunked async scanner + progress card!)
M.Storage.reset_all()
Mock.library_songs = {}
local big_entries = {}
local big_expected = 0
for i = 1, 5500 do
    local stars = (i % 25 == 0) and 5 or (i % 25 == 1) and 4 or (i % 25 == 2) and 3 or 0
    big_entries[i] = { stars = stars, deleted = false }
    if stars >= 3 then
        big_expected = big_expected + 1
        Mock.library_songs[i] = {
            id = i, path = TMP_SD .. "/Music/big_" .. i .. ".flac",
            title = "Big " .. i, artist = "Art", album = "Alb",
        }
    end
end
write_mock_tagcache(4, big_entries)

local async_res = nil
M.UI.run_sync(true, function(res, err)
    assert_true(res ~= nil, "async sync failed: " .. tostring(err))
    async_res = res
end)
assert_true(M.Runtime.scan_job ~= nil, "5500 tracks should use chunked async scan")
assert_true(Mock.progress and Mock.progress.open, "progress card opened for large scan")
local ticks = 0
while M.Runtime.scan_job ~= nil and ticks < 10 do
    ticks = ticks + 1
    Mock.tick_intervals()
end
assert_true(M.Runtime.scan_job == nil, "async scan completed cleanly")
assert_true(Mock.progress and not Mock.progress.open, "progress card closed on finish")
assert_eq(async_res.total, big_expected, "async chunked scan found all " .. big_expected .. " Top Rated tracks")

-- ============================================================================
-- TEST 7: Inline Preview Playback + Track-Started Auto-Seek
-- ============================================================================
print("[7/12] Testing inline preview playback (open_player=false + auto-seek)...")
M.State.settings.preview_offset_pct = 25
M.Playback.toggle_preview(M.State.unranked[1])
assert_true(Mock.playing, "preview started playing")
assert_true(Mock.last_play_opts and Mock.last_play_opts.open_player == false, "uses open_player=false")
assert_eq(Mock.seek_pos, 50, "auto-seeked to 25% of 200s = 50s on track_started")
M.Playback.toggle_preview(M.State.unranked[1])
assert_true(not Mock.playing, "second toggle pauses preview")

-- ============================================================================
-- TEST 8: SD Backup/Restore, M3U Export & Pagination (> 500 tracks)
-- ============================================================================
print("[8/12] Testing SD backup/restore, M3U export & 620-track pagination...")
M.Storage.reset_all()
local songs_620 = seed_tracks(620)
M.Engine.sync_source_songs(songs_620, "test:620")
-- Mark all 620 ranked directly to test UI pagination + M3U + backup + storage limits.
M.State.ranked = {}
for i = 1, 620 do
    M.State.ranked[i] = tostring(i)
    if i > 1 then
        M.Graph.record_edge(tostring(i - 1), tostring(i), "insert", 1700000000)
    end
end
M.State.unranked = {}

-- Hub pagination check (must never exceed 500 show_list rows!)
Mock.list_stack = {}
M.show_hub(false)
assert_true(#Mock.top_list().items <= 115, "page 1 has ~100 tracks + action rows")
-- Export M3U
local m3u_ok, m3u_cnt, m3u_name = M.Storage.export_m3u()
assert_true(m3u_ok, "M3U export succeeded")
assert_eq(m3u_cnt, 620, "M3U exported all 620 tracks in order")
local exported_paths = Mock.playlists[TMP_SD .. "/Playlists/" .. m3u_name]
assert_eq(exported_paths[1], M.State.tracks["1"].path, "M3U #1 matches ranked #1")
assert_eq(exported_paths[620], M.State.tracks["620"].path, "M3U #620 matches ranked #620")

-- SD backup & restore round-trip
local b_ok, b_err = M.Storage.save_sd_backup()
assert_true(b_ok, "SD backup saved: " .. tostring(b_err))
M.Storage.reset_all()
assert_eq(#M.State.ranked, 0, "state wiped")
local r_ok, r_cnt = M.Storage.restore_sd_backup()
assert_true(r_ok, "SD backup restored: " .. tostring(r_cnt))
assert_eq(r_cnt, 620, "restored all 620 ranked tracks")
assert_eq(M.State.ranked[1], "1", "restored #1")
assert_eq(M.State.ranked[620], "620", "restored #620")
assert_true(M.Graph.get_edge("1", "2") ~= nil, "restored comparison edges")

-- ============================================================================
-- TEST 9: Playlist Fallback Source Mode
-- ============================================================================
print("[9/12] Testing .m3u playlist fallback source mode...")
M.Storage.reset_all()
local pl_path = TMP_SD .. "/Playlists/FavoritesMix.m3u"
Mock.playlists[pl_path] = {
    M.State.tracks["1"] and M.State.tracks["1"].path or (TMP_SD .. "/Music/Track_001.flac"),
    TMP_SD .. "/Music/Track_002.flac",
    TMP_SD .. "/Music/Track_003.flac",
}
M.State.settings.source_mode = "playlist"
M.State.settings.source_playlist = pl_path
local pl_res = nil
M.UI.run_sync(true, function(res) pl_res = res end)
assert_eq(pl_res.total, 3, "playlist source loaded 3 tracks")

-- ============================================================================
-- TEST 10: Settings Screen, Track Context Menu (on_hold) & About Stats
-- ============================================================================
print("[10/12] Testing settings screen, track context menu (on_hold) & stats...")
M.Storage.reset_all()
M.State.settings.source_mode = "top_rated"
local s10 = seed_tracks(10)
M.Engine.sync_source_songs(s10, "test:10")
M.State.ranked = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10" }
M.State.unranked = {}
M.Graph.record_edge("1", "2", "insert", os.time())

Mock.list_stack = {}
M.show_hub(false)
-- Open Settings screen and validate every row label fits CompásOS 95-byte limit & no reminder setting!
M.show_settings_screen(false)
assert_true(Mock.last_settings ~= nil, "settings screen opened")
for i = 1, #Mock.last_settings.items do
    local it = Mock.last_settings.items[i]
    assert_true(#it.label <= 95, "settings row " .. i .. " label <= 95 bytes: " .. #it.label)
    assert_true(utf8.len(it.label) ~= nil, "settings row " .. i .. " valid UTF-8")
    assert_true(it.label:find("Напоминать", 1, true) == nil, "no calibration reminder row in settings")
end

-- Long-press ranked track #2 on Hub -> context menu opens
local top_hub = Mock.top_list()
-- Find row for "#2"
local row2_idx = nil
for i = 1, #top_hub.items do
    if top_hub.items[i].label:find("#2 ", 1, true) then
        row2_idx = i
        break
    end
end
assert_true(row2_idx ~= nil, "found #2 track row on Hub")
top_hub.on_hold(row2_idx)
assert_true(Mock.menu ~= nil and #Mock.menu.items == 6, "context menu opened with 6 actions")
-- Choose action 5 ("Track duel history")
Mock.menu.on_select(5)
assert_true(Mock.last_text_view ~= nil and Mock.last_text_view.text:find("Трек 002", 1, true) ~= nil,
    "track history text_view displayed")

-- ============================================================================
-- TEST 11: Manual Drag-and-Drop Editing (<=24 & >24), Jump-to-Rank & Auto-Backup
-- ============================================================================
print("[11/12] Testing manual drag-and-drop editing, jump-to-rank & auto SD backup...")

-- Case A: Small chart (10 tracks <= 24) opens native show_order_editor directly from Hub!
Mock.list_stack = {}
Mock.order_editor = nil
M.Storage.reset_all()
local s10_edit = seed_tracks(10)
M.Engine.sync_source_songs(s10_edit, "test:edit10")
M.State.ranked = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10" }
M.State.unranked = {}
for i = 1, 9 do M.Graph.record_edge(tostring(i), tostring(i + 1), "insert", 1000) end
M.Graph.record_edge("2", "8", "insert", 1000) -- will invert when #8 moves to #2!

M.show_hub(false)
local edit_row = nil
for i = 1, #Mock.top_list().items do
    if Mock.top_list().items[i].label:find("Редактировать топ", 1, true) then
        edit_row = i
        break
    end
end
assert_true(edit_row ~= nil, "Edit Top button visible on Hub")
Mock.top_list().on_select(edit_row)
assert_true(Mock.order_editor ~= nil, "<=24 chart opens native show_order_editor directly")
assert_eq(#Mock.order_editor.items, 10, "all 10 tracks loaded in drag editor")

-- Simulate dragging track #8 up to #2!
local dragged10 = {
    { key = "1", visible = true }, { key = "8", visible = true }, { key = "2", visible = true },
    { key = "3", visible = true }, { key = "4", visible = true }, { key = "5", visible = true },
    { key = "6", visible = true }, { key = "7", visible = true }, { key = "9", visible = true },
    { key = "10", visible = true },
}
Mock.order_editor.on_change(dragged10)
assert_eq(M.State.ranked[2], "8", "track #8 dragged to #2")
assert_eq(M.State.ranked[3], "2", "old #2 shifted to #3")
-- Edge 2->8 MUST have been flipped to 8->2 (no reversed edge / no cycle)!
local e28 = M.Graph.get_edge("2", "8")
assert_true(e28 ~= nil and e28.w == "8" and e28.l == "2", "contradicting edge 2->8 flipped to 8->2")
-- Verify ZERO cycles in graph!
do
    local set10 = {}
    for _, id in ipairs(M.State.ranked) do set10[id] = true end
    local sccs10 = M.Graph.tarjan_scc(M.State.ranked, M.Graph.build_adj(set10))
    for i = 1, #sccs10 do assert_eq(#sccs10[i], 1, "no cycles after drag edit") end
end
-- Press Back from order editor -> Hub auto-refreshes!
Mock.pop_screen()
Mock.tick_intervals()
assert_true(Mock.top_list().items[#Mock.top_list().items - 8].label:find("#2  Трек 008", 1, true) ~= nil,
    "Hub auto-refreshed to show #2 Трек 008")

-- Case B: Large chart (50 tracks > 24) uses overlapping 24-track drag windows + Move Track UI!
Mock.list_stack = {}
Mock.order_editor = nil
M.Storage.reset_all()
local s50_edit = seed_tracks(50)
M.Engine.sync_source_songs(s50_edit, "test:edit50")
M.State.ranked = {}
for i = 1, 50 do
    M.State.ranked[i] = tostring(i)
    if i > 1 then M.Graph.record_edge(tostring(i - 1), tostring(i), "insert", 1000) end
end
M.State.unranked = {}
M.Graph.record_edge("3", "45", "insert", 1000)

local wins50 = M.compute_edit_windows(50)
assert_eq(#wins50, 3, "50 tracks -> 3 overlapping 24-track windows")
assert_eq(wins50[1].lo, 1, "w1 lo=1"); assert_eq(wins50[1].hi, 24, "w1 hi=24")
assert_eq(wins50[2].lo, 21, "w2 lo=21 (4-track overlap)"); assert_eq(wins50[2].hi, 44, "w2 hi=44")
assert_eq(wins50[3].lo, 41, "w3 lo=41 (4-track overlap)"); assert_eq(wins50[3].hi, 50, "w3 hi=50")

M.show_hub(false)
M.open_edit_top()
assert_eq(#Mock.list_stack, 2, "Edit Top screen at depth 2")
-- Row 3 is window #21-#44
Mock.top_list().on_select(3)
assert_true(Mock.order_editor ~= nil and #Mock.order_editor.items == 24, "window #21-#44 opened 24-item drag editor")
-- Swap first two items in #21-#44 (#21 <-> #22)
local dragged24 = {}
for i = 1, 24 do dragged24[i] = { key = Mock.order_editor.items[i].key, visible = true } end
dragged24[1], dragged24[2] = dragged24[2], dragged24[1]
Mock.order_editor.on_change(dragged24)
assert_eq(M.State.ranked[21], "22", "window drag swapped #21 and #22")
assert_eq(M.State.ranked[22], "21", "window drag swapped #22 and #21")
Mock.pop_screen()
Mock.tick_intervals()
assert_true(Mock.top_list().items[3].label:find("Трек 022", 1, true) ~= nil, "Edit Top refreshed after drag")

-- Jump-to-Rank via UI: Row 1 ("Move a track to any position...") -> pick #45 -> Move to #1!
Mock.top_list().on_select(1)
assert_eq(#Mock.list_stack, 3, "Move track picker at depth 3 (within 4 limit)")
Mock.top_list().on_select(45) -- track #45
assert_true(Mock.menu ~= nil, "Move track action menu opened")
Mock.menu.on_select(2) -- "⬆ Move to #1 (top)"
assert_eq(M.State.ranked[1], "45", "track #45 jumped to #1")
assert_eq(#Mock.list_stack, 3, "stack depth stayed at 3 (refreshed in-place!)")
local e345 = M.Graph.get_edge("3", "45")
assert_true(e345 ~= nil and e345.w == "45" and e345.l == "3", "stale edge 3->45 flipped to 45->3")
Mock.pop_screen() -- back to Edit Top
Mock.tick_intervals()
Mock.pop_screen() -- back to Hub
Mock.tick_intervals()
local found_new_1 = false
for _, it in ipairs(Mock.top_list().items) do
    if it.label:find("#1  Трек 045", 1, true) then found_new_1 = true; break end
end
assert_true(found_new_1, "Hub refreshed to show #1 Трек 045")

-- Case C: Auto SD backup on load when backup.vcb does not exist yet + CRLF restore!
os.remove(M.Storage.backup_path())
assert_true(not M.Storage.backup_exists(), "backup file removed")
M.State.loaded = false
assert_true(M.Storage.load(), "reloaded state from storage")
assert_true(M.Storage.backup_exists(), "Storage.load() automatically created backup.vcb on SD card!")
-- Convert backup.vcb to Windows CRLF line endings and verify clean restore!
do
    local rf = assert(io.open(M.Storage.backup_path(), "rb"))
    local raw = rf:read("*a")
    rf:close()
    local wf = assert(io.open(M.Storage.backup_path(), "wb"))
    wf:write((raw:gsub("\n", "\r\n")))
    wf:close()
    M.Storage.reset_all()
    local rok, rcnt = M.Storage.restore_sd_backup()
    assert_true(rok and rcnt == 50, "Windows CRLF backup.vcb restored cleanly")
end

-- ============================================================================
-- TEST 12: All 13 CompásOS Languages UI & Author Credit Verification
-- ============================================================================
print("[12/12] Testing all 13 CompásOS languages (byte limits, UTF-8, author credit)...")
do
    local all_langs = { "en", "de", "es", "fi", "fr", "it", "ja", "nl", "pt", "ru", "uk", "vi", "zh_CN" }
    for _, code in ipairs(all_langs) do
        Mock.lang = code
        Mock.list_stack = {}
        M.show_hub(false)
        -- Check Settings screen byte limit (<= 95 bytes per row) & open About & Statistics!
        M.show_settings_screen(false)
        assert_true(Mock.last_settings ~= nil, "settings opened for " .. code)
        for i, it in ipairs(Mock.last_settings.items) do
            assert_true(#it.label <= 95, code .. " settings row " .. i .. " > 95B: " .. #it.label)
            assert_true(utf8.len(it.label) ~= nil, code .. " settings row " .. i .. " invalid UTF-8")
        end
        -- Trigger About & Statistics (second-to-last row in settings)
        Mock.last_text_view = nil
        Mock.last_settings.items[#Mock.last_settings.items - 1].on_select()
        assert_true(Mock.last_text_view ~= nil and Mock.last_text_view.text:find("glebshapa", 1, true) ~= nil,
            code .. " About & Statistics must credit author glebshapa")
        assert_true(Mock.last_text_view.text:find("1.2.0", 1, true) ~= nil,
            code .. " About & Statistics must include version 1.2.0")
        -- Also open Edit Top, Calibration Menu, and 5-Track Calibration screen!
        M.open_edit_top()
        M.open_calibration_menu()
        M.start_group5_calibration()
    end
    Mock.lang = "ru"
end

-- Clean up temp dir
os.execute("rm -rf " .. TMP_SD)
print("ALL 12 TEST SUITES PASSED! (Max show_list stack depth observed: " .. Mock.max_list_stack_depth .. "/4)")
