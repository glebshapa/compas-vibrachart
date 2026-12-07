plugin.define({
    id = "glebshapa.vibrachart",
    name = "VibraChart",
    version = "1.1.0",
    api_min = 19,
})

-- ============================================================================
-- VibraChart — Personal Top Ranking for CompásOS "Top Rated" Tracks
--
-- Builds a total ranking of your Top Rated tracks ("С высокой оценкой",
-- 3–5 stars) via smart pairwise comparisons:
--   1. Incremental binary insertion (~N log2 N questions) with optional soft
--      star-rating prior and pause/resume after every single answer.
--   2. Configurable balance between confidence and question count
--      (Fast / Balanced / Thorough) with targeted transitivity verification.
--   3. Cycle / non-transitivity detection (A > B > C > A) via BFS + Tarjan SCC
--      with explicit manual ordering through native plugin.show_order_editor().
--   4. On-demand short calibration sessions (10–20 comparisons) using
--      stratified full-chart pair selection across all rank zones.
--   5. Direct drag-and-drop chart editing (overlapping 24-track windows and
--      quick jump-to-rank), one-tap sync for newly rated / unranked tracks,
--      inline audio preview, M3U playlist export, and automatic SD backup.
-- ============================================================================

-- ---- Localization (RU / EN via API 19 plugin.tr) ---------------------------

local T = {
    ru = {
        ["VibraChart"] = "VibraChart — Топ треков",
        ["VibraChart Top"] = "Топ любимых треков",
        ["Top Rated"] = "С высокой оценкой",
        ["Build Top (%d unranked, ~%d duels)"] = "Построить топ (%d треков, ~%d вопр.)",
        ["Continue Top (%d left, ~%d duels)"] = "Продолжить топ (осталось %d, ~%d вопр.)",
        ["Rank %d new tracks (~%d duels)"] = "Оценить новые треки: %d (~%d вопр.)",
        ["Top complete! %d tracks • Confidence %d%%"] = "Топ готов: %d треков • Уверенность %d%%",
        ["Play Top from #1"] = "▶ Слушать Топ с #1",
        ["Edit Top (drag & drop)"] = "↕ Редактировать топ",
        ["Edit Top"] = "Редактировать топ",
        ["Edit Top #%d–#%d"] = "Топ #%d–#%d",
        ["Need at least 2 ranked tracks to edit"] = "Для редактирования нужно минимум 2 трека в топе",
        ["↗ Move a track to any position..."] = "↗ Переместить трек на любую позицию...",
        ["↕ #%d–#%d  •  %s … %s"] = "↕ #%d–#%d  •  %s … %s",
        ["Pick track to move"] = "Выберите трек для перемещения",
        ["Move #%d: %s"] = "Переместить #%d: %s",
        ["⬆ Move to #1 (top)"] = "⬆ В начало топа (#1)",
        ["⬇ Move to #%d (bottom)"] = "⬇ В самый конец (#%d)",
        ["↕ Drag nearby (#%d–#%d)"] = "↕ Перетащить рядом (#%d–#%d)",
        ["📍 Pick exact rank in Top..."] = "📍 Выбрать позицию в топе...",
        ["Move \"%s\" to which rank?"] = "Куда: «%s»?",
        ["Moved: #%d → #%d"] = "Перемещено: #%d → #%d",
        ["Order updated"] = "Порядок обновлён",
        ["Drag nearby (#%d–#%d)"] = "Перетащить рядом (#%d–#%d)",
        ["Move to another position..."] = "Переместить на позицию...",
        ["Check unranked tracks"] = "🔍 Проверить неоценённые треки",
        ["Calibrate Top (%d duels)"] = "⟳ Калибровка топа (%d вопр.)",
        ["Settings, Export & Backup"] = "⚙ Настройки, экспорт и бэкап",
        ["All tracks are already ranked!"] = "Все треки уже в топе!",
        ["Found %d new tracks to rank"] = "Найдено новых треков для оценки: %d",
        ["No Top Rated tracks found (3★+)"] = "Не найдено треков с оценкой от %d★",
        ["Scanning Top Rated library..."] = "Поиск треков «С высокой оценкой»...",
        ["Scanned %d / %d tracks..."] = "Проверено %d / %d треков...",
        ["Database read failed: %s"] = "Не удалось прочитать БД: %s",
        ["Rank 1 track (~%d duels)"] = "Оценить 1 трек (~%d вопр.)",
        ["Quick session (%d duels)"] = "Короткая сессия (%d вопр.)",
        ["Rank all (%d tracks, ~%d duels)"] = "Оценить все (%d треков, ~%d вопр.)",
        ["Choose session length"] = "Выберите размер сессии",
        ["Duel • %d/%d (Track %d/%d)"] = "Сравнение • %d/%d (Трек %d/%d)",
        ["Duel • %d/%d"] = "Сравнение • %d/%d",
        ["Duel • Step %d (~%d left)"] = "Сравнение • Шаг %d (~%d ост.)",
        ["Verify • Checking position"] = "Проверка • Уточнение позиции",
        ["Calibration • %d/%d"] = "Калибровка • %d/%d",
        ["Session complete"] = "Сессия завершена",
        ["Press Back to return to your updated Top"] = "Нажмите Назад, чтобы вернуться к обновлённому топу",
        ["Start another calibration (%d duels)"] = "⟳ Ещё калибровка (%d вопр.)",
        ["Continue ranking (%d tracks left)"] = "★ Продолжить оценку (осталось %d)",
        ["▶ Preview A (or hold track A)"] = "▶ Послушать A (или удержать A)",
        ["▶ Preview B (or hold track B)"] = "▶ Послушать B (или удержать B)",
        ["⏸ Pause A"] = "⏸ Пауза A",
        ["⏸ Pause B"] = "⏸ Пауза B",
        ["↶ Undo last answer"] = "↶ Отменить прошлый ответ",
        ["⏭ Defer this track for later"] = "⏭ Отложить трек на потом",
        ["⏭ Skip this pair"] = "⏭ Пропустить пару",
        ["⏹ Pause & save progress"] = "⏹ Пауза и сохранить",
        ["Progress saved"] = "Прогресс сохранён",
        ["Last answer undone"] = "Последний ответ отменён",
        ["Track deferred"] = "Трек отложен на потом",
        ["Swapped #%d ↔ #%d"] = "Перестановка: #%d ↔ #%d",
        ["Placed #%d: %s"] = "Позиция #%d: %s",
        ["Session paused: %d duels done, %d tracks left"] = "Сессия завершена: %d сравн., осталось треков: %d",
        ["Top built! %d tracks • Confidence %d%%"] = "Топ сформирован! %d треков • Уверенность %d%%",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Калибровка: %d сравн., %d совпад., %d измен. (Увер. %d%%)",
        ["Uncertainty detected (%d tracks)"] = "Неопределённость (%d треков)",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Конфликт: %s. Расставьте эти треки от лучшего к худшему.",
        ["Reorder tracks (drag & drop)..."] = "↕ Расставить порядок (перетаскивание)...",
        ["Reorder tracks (step by step)..."] = "↕ Расставить порядок (по одному)...",
        ["✓ Apply order & continue"] = "✓ Применить порядок и продолжить",
        ["Preview: #%d %s"] = "▶ Послушать: #%d %s",
        ["Order updated — tap Apply"] = "Порядок обновлён — нажмите «Применить»",
        ["Conflict resolved!"] = "Неопределённость устранена!",
        ["Pick #%d of %d (best remaining)"] = "Выберите #%d из %d (лучший)",
        ["Manual order"] = "Расставьте: лучший сверху",
        ["Drag grip on the left, then press Back"] = "Тяните за левую ручку, затем Назад",
        ["Need at least 3 ranked tracks to calibrate"] = "Для калибровки нужно минимум 3 трека в топе",
        ["← Previous page (%d–%d)"] = "← Предыдущая страница (%d–%d)",
        ["→ Next page (%d–%d)"] = "→ Следующая страница (%d–%d)",
        ["Page %d/%d"] = "Стр. %d/%d",
        ["Play from #%d"] = "Играть с #%d",
        ["Re-rank this track"] = "Переоценить трек (встроить заново)",
        ["Fine-tune nearby (±3)"] = "Подправить рядом (±3 соседа)",
        ["Track duel history"] = "История сравнений трека",
        ["Exclude from Top"] = "Исключить из топа",
        ["Track excluded from Top"] = "Трек исключён из топа",
        ["Track queued for re-ranking"] = "Переоценка трека...",
        ["Track Stats"] = "Статистика трека",
        ["Fine-tune #%d–#%d"] = "Правка #%d–#%d",
        ["Manual tweak saved"] = "Порядок обновлён",
        ["VibraChart Settings"] = "Настройки VibraChart",
        ["Min star rating: %d★+"] = "Мин. оценка: %d★ и выше",
        ["Accuracy mode: %s"] = "Точность: %s",
        ["Fast (min questions)"] = "Быстрый (минимум вопросов)",
        ["Balanced"] = "Сбалансированный",
        ["Thorough (high confidence)"] = "Точный (высокая уверенность)",
        ["Star-rating prior"] = "Учитывать звёзды при старте",
        ["Calibration size: %d duels"] = "Калибровка: %d сравнений",
        ["Preview seek: %s"] = "Старт предпрослушивания: %s",
        ["Start (0%)"] = "С начала (0%)",
        ["Track source: %s"] = "Источник треков: %s",
        ["Playlist: %s"] = "Плейлист: %s",
        ["Export Top to .m3u playlist"] = "💾 Экспорт топа в плейлист .m3u",
        ["Save backup to SD card"] = "💾 Сохранить бэкап на SD-карту",
        ["Restore backup from SD card"] = "📂 Восстановить бэкап с SD-карты",
        ["Excluded tracks (%d)"] = "Исключённые треки (%d)",
        ["About & Statistics"] = "ℹ Статистика и справка",
        ["Reset ranking data..."] = "🗑 Сбросить весь топ...",
        ["Reset all VibraChart rankings and history?"] = "Сбросить весь топ и историю сравнений?",
        ["Reset"] = "Сбросить",
        ["Ranking data reset"] = "Данные топа сброшены",
        ["Exported %d tracks to %s"] = "Экспортировано %d треков в %s",
        ["Export failed: %s"] = "Ошибка экспорта: %s",
        ["Backup saved to SD card"] = "Бэкап сохранён на SD-карту",
        ["Backup failed: %s"] = "Ошибка бэкапа: %s",
        ["Backup restored (%d ranked tracks)"] = "Бэкап восстановлен (%d треков в топе)",
        ["No backup file found on SD card"] = "Файл бэкапа на SD-карте не найден",
        ["Restore backup from SD card? Current data will be replaced."] = "Восстановить бэкап с SD? Текущий топ будет заменён.",
        ["Restore"] = "Восстановить",
        ["Restore excluded track"] = "Вернуть в список для оценки",
        ["No excluded tracks"] = "Нет исключённых треков",
        ["Track restored to unranked queue"] = "Трек возвращён в очередь оценки",
        ["Select source"] = "Выберите источник треков",
        ["Top Rated (database)"] = "С высокой оценкой (библиотека)",
        ["No .m3u playlists found"] = "Плейлисты .m3u не найдены",
        ["Source changed — syncing..."] = "Источник изменён — синхронизация...",
        ["Nothing to play yet"] = "В топе пока нет треков",
        ["Unknown Artist"] = "Неизвестный исполнитель",
        ["Untitled"] = "Без названия",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Побед: %d  |  Поражений: %d  |  Рейтинг: %d",
        ["Rank: #%d of %d  |  Stars: %s"] = "Позиция: #%d из %d  |  Оценка: %s",
        ["Direct comparisons (%d):"] = "Прямые сравнения (%d):",
        ["No direct comparisons recorded yet."] = "Прямых сравнений пока нет.",
        ["beat"] = "победил",
        ["lost to"] = "уступил",
        ["manual"] = "вручную",
        ["calib"] = "калибр.",
        ["verify"] = "проверка",
        ["insert"] = "вставка",
        ["Syncing..."] = "Синхронизация...",
        ["Already scanning library"] = "Сканирование уже выполняется",
        ["Scan cancelled"] = "Сканирование прервано",
        ["Top Rated (%d★+)"] = "С высокой оценкой (%d★+)",
        ["Source: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n• Tap A or B to pick the better track.\n• Hold A or B (or tap Preview) to listen right on the comparison screen.\n• Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n• Run Calibration anytime to refine pairs evenly across the entire Top.\n• Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n• Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] =
            "Источник: %s\nВ топе: %d  |  Не оценено: %d  |  Исключено: %d\nВсего сравнений: %d  |  Разрешено конфликтов: %d\nУверенность топа: %d%%\nПоследняя калибровка: %s\n\nКак пользоваться:\n• Нажмите на трек A или B, чтобы выбрать лучший.\n• Удерживайте A или B (или нажмите «Послушать»), чтобы включить трек прямо на экране сравнения.\n• Нажмите «Редактировать топ» (или удерживайте любой трек), чтобы перетаскивать треки или перенести на любую позицию.\n• Калибровку можно запускать вручную в любой момент — она проверяет пары по всему топу равномерно.\n• При цикле (A > B > C > A) откроется экран ручной расстановки.\n• Бэкап сохраняется на SD (.plugins/VibraChart/backup.vcb).",
        ["never"] = "не проводилась",
    },
}

local function has_cap(name)
    return type(plugin.has_capability) == "function" and plugin.has_capability(name) == true
end

local function tr(s)
    if type(plugin.tr) == "function" then
        return plugin.tr(s, T)
    end
    return s
end

local function trf(s, ...)
    return string.format(tr(s), ...)
end

-- ---- Small Utilities -------------------------------------------------------

local function now_ts()
    return os.time()
end

local function clamp(x, lo, hi)
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end

local function utf8_truncate(s, max_bytes)
    s = tostring(s or "")
    if #s <= max_bytes then return s end
    if max_bytes <= 3 then return string.sub(s, 1, max_bytes) end
    local target = max_bytes - 3
    -- Walk back to a valid UTF-8 character boundary.
    local pos = target
    while pos > 0 do
        local b = string.byte(s, pos)
        if b < 0x80 or b >= 0xC0 then
            -- If it's a lead byte (>= 0xC0), check if full codepoint fits in target.
            if b >= 0xC0 then
                local seq_len = (b >= 0xF0 and 4) or (b >= 0xE0 and 3) or 2
                if pos + seq_len - 1 <= target then
                    pos = pos + seq_len - 1
                else
                    pos = pos - 1
                end
            end
            break
        end
        pos = pos - 1
    end
    if pos <= 0 then return "..." end
    return string.sub(s, 1, pos) .. "..."
end

local function sanitize_tsv(s)
    s = tostring(s or "")
    return (s:gsub("[\t\r\n]", " "))
end

local function stars_str(n)
    n = clamp(math.floor(tonumber(n) or 0), 0, 5)
    if n <= 0 then return "—" end
    return string.rep("★", n)
end

local function basename_no_ext(path)
    if not path or path == "" then return "" end
    local base = path:match("([^/\\]+)$") or path
    return (base:gsub("%.[^%.]+$", ""))
end

local function pair_key(a, b)
    if a < b then return a .. ":" .. b end
    return b .. ":" .. a
end

local function copy_array(arr)
    local out = {}
    for i = 1, #arr do out[i] = arr[i] end
    return out
end

-- ---- Constants -------------------------------------------------------------

local TAGCACHE_MAGIC = 0x54434810
local TAGCACHE_INDEXED_MAGIC = 0x54434811
local MASTER_HEADER_SIZE = 24
local INDEX_ENTRY_SIZE = 96
local FLAG_DELETED = 0x0001
local TAGCACHE_MAX_ENTRIES = 524288
local SYNC_THRESHOLD_SLOTS = 4000
local ASYNC_CHUNK_SLOTS = 2048

local PAGE_SIZE = 100
local MAX_PLAYLIST_TRACKS = 500
local MAX_ORDER_EDITOR_ITEMS = 24
local MAX_UNDO = 10
local EDGE_SHARD_TARGET_BYTES = 180000
local EXPORT_PLAYLIST_NAME = "VibraChart Top"

-- ---- Persistent State & Defaults -------------------------------------------

local function default_settings()
    return {
        min_stars = 3,              -- 3, 4, or 5
        accuracy = "balanced",      -- "fast" | "balanced" | "strict"
        star_prior = true,          -- soft initial pivot from star rating
        calib_count = 15,           -- 10, 15, or 20
        preview_offset_pct = 25,    -- 0, 25, or 35
        source_mode = "top_rated",  -- "top_rated" | "playlist"
        source_playlist = "",       -- .m3u path when source_mode == "playlist"
    }
end

local State = {
    version = 1,
    settings = default_settings(),
    tracks = {},           -- [id_str] = { id, path, title, artist, album, stars, elo, wins, losses, last_ts }
    path_to_id = {},       -- [path] = id_str
    ranked = {},           -- array of id_str (1 = best)
    unranked = {},         -- array of id_str
    excluded = {},         -- [id_str] = true
    archived = {},         -- [id_str] = true (temporarily missing / lowered below min_stars)
    edges = {},            -- [pair_key] = { w, l, ts, kind, n, flips }
    insertion = nil,       -- { track_id, lo, hi, step }
    stats = {
        total_duels = 0,
        conflicts_resolved = 0,
        last_calib_ts = 0,
        last_sync_ts = 0,
        last_tagcache_sig = "",
    },
    loaded = false,
}

-- Ephemeral runtime/session state (not persisted directly)
local Runtime = {
    hub_handle = nil,
    hub_page = 1,
    editor_handle = nil,
    move_handle = nil,
    move_page = 1,
    duel_handle = nil,
    conflict_handle = nil,
    picker_handle = nil,
    cover_cache = {},          -- [song_id_num] = bmp_path | false
    cover_pending = {},        -- [song_id_num] = true
    duel_token = 0,
    session = nil,             -- active duel/calibration session
    conflict = nil,            -- active cycle resolution state
    manual_tweak = nil,        -- { start_idx, end_idx, ids, proposed }
    preview_path = nil,
    preview_pending_seek = nil,-- { path, pct }
    scan_job = nil,            -- async chunked tagcache scan state
    undo_stack = {},           -- stack of snapshots within active session
    refresh_timer = nil,       -- lightweight watcher to refresh underlying screen on Back
}

-- ---- Track Helpers ---------------------------------------------------------

local function track_title(id)
    local t = State.tracks[id]
    if not t then return "#" .. tostring(id) end
    if t.title and t.title ~= "" then return t.title end
    local base = basename_no_ext(t.path)
    return base ~= "" and base or tr("Untitled")
end

local function track_artist(id)
    local t = State.tracks[id]
    if not t or not t.artist or t.artist == "" then return tr("Unknown Artist") end
    return t.artist
end

local function track_short_label(id, max_bytes)
    local title = track_title(id)
    local artist = track_artist(id)
    local s = title
    if artist ~= "" and artist ~= tr("Unknown Artist") then
        s = title .. " — " .. artist
    end
    return utf8_truncate(s, max_bytes or 110)
end

local function initial_elo_for_stars(stars)
    if stars >= 5 then return 1560 end
    if stars == 4 then return 1500 end
    if stars == 3 then return 1440 end
    return 1500
end

local function make_rank_map(ranked)
    local map = {}
    for i = 1, #ranked do
        map[ranked[i]] = i
    end
    return map
end

-- ============================================================================
-- SECTION 1: Graph, Tarjan SCC & Cycle Resolution
-- ============================================================================

local Graph = {}

function Graph.get_edge(a, b)
    return State.edges[pair_key(a, b)]
end

function Graph.record_edge(winner, loser, kind, ts)
    if winner == loser then return nil, false end
    ts = ts or now_ts()
    kind = kind or "insert"
    local k = pair_key(winner, loser)
    local existing = State.edges[k]
    local flipped = false
    if not existing then
        State.edges[k] = {
            w = winner,
            l = loser,
            ts = ts,
            kind = kind,
            n = 1,
            flips = 0,
        }
    elseif existing.w == winner then
        existing.ts = ts
        existing.n = (existing.n or 1) + 1
        if kind == "manual" or existing.kind ~= "manual" then
            existing.kind = kind
        end
    else
        flipped = true
        existing.w = winner
        existing.l = loser
        existing.ts = ts
        existing.kind = kind
        existing.n = 1
        existing.flips = (existing.flips or 0) + 1
    end
    return State.edges[k], flipped
end

function Graph.clear_track_edges(track_id)
    local to_del = {}
    for k, e in pairs(State.edges) do
        if e.w == track_id or e.l == track_id then
            to_del[#to_del + 1] = k
        end
    end
    for i = 1, #to_del do
        State.edges[to_del[i]] = nil
    end
end

-- Builds adjacency list limited to a set of allowed nodes (or all ranked nodes).
function Graph.build_adj(allowed_set)
    local adj = {}
    for id in pairs(allowed_set) do
        adj[id] = {}
    end
    for _, e in pairs(State.edges) do
        if allowed_set[e.w] and allowed_set[e.l] then
            local list = adj[e.w]
            list[#list + 1] = e.l
        end
    end
    return adj
end

-- Shortest directed path from `src` to `dst` in `adj` (BFS).
-- Returns array { src, ..., dst } or nil if unreachable.
function Graph.shortest_path(adj, src, dst)
    if src == dst then return { src } end
    local queue = { src }
    local head = 1
    local prev = { [src] = false }
    while head <= #queue do
        local cur = queue[head]
        head = head + 1
        local nexts = adj[cur]
        if nexts then
            for i = 1, #nexts do
                local nxt = nexts[i]
                if prev[nxt] == nil then
                    prev[nxt] = cur
                    if nxt == dst then
                        local rev = {}
                        local p = dst
                        while p do
                            rev[#rev + 1] = p
                            p = prev[p]
                        end
                        local path = {}
                        for j = #rev, 1, -1 do
                            path[#path + 1] = rev[j]
                        end
                        return path
                    end
                    queue[#queue + 1] = nxt
                end
            end
        end
    end
    return nil
end

-- Iterative-safe Tarjan's Strongly Connected Components over `nodes` and `adj`.
-- Returns array of components (each component is an array of node IDs).
function Graph.tarjan_scc(nodes, adj)
    local index = 0
    local indices = {}
    local lowlink = {}
    local on_stack = {}
    local stack = {}
    local sccs = {}

    local function strongconnect(v)
        index = index + 1
        indices[v] = index
        lowlink[v] = index
        stack[#stack + 1] = v
        on_stack[v] = true

        local neighbors = adj[v]
        if neighbors then
            for i = 1, #neighbors do
                local w = neighbors[i]
                if not indices[w] then
                    strongconnect(w)
                    if lowlink[w] < lowlink[v] then
                        lowlink[v] = lowlink[w]
                    end
                elseif on_stack[w] then
                    if indices[w] < lowlink[v] then
                        lowlink[v] = indices[w]
                    end
                end
            end
        end

        if lowlink[v] == indices[v] then
            local comp = {}
            while true do
                local w = stack[#stack]
                stack[#stack] = nil
                on_stack[w] = false
                comp[#comp + 1] = w
                if w == v then break end
            end
            sccs[#sccs + 1] = comp
        end
    end

    for i = 1, #nodes do
        local v = nodes[i]
        if not indices[v] then
            strongconnect(v)
        end
    end
    return sccs
end

-- Detects if adding/flipping edge `winner -> loser` created a cycle involving
-- `winner` and `loser` among `ranked`.
-- Returns nil if acyclic, or { nodes = {...}, cycle = { loser, ..., winner, loser } }.
function Graph.detect_conflict(winner, loser, ranked)
    local rank_map = make_rank_map(ranked)
    local rw = rank_map[winner]
    local rl = rank_map[loser]
    if not rw or not rl then return nil end

    local lo = math.min(rw, rl)
    local hi = math.max(rw, rl)

    -- First check inside the local rank window [lo..hi] (covers 99% of cycles fast);
    -- if not found there, check the full ranked graph to catch cross-range cycles.
    local function find_in_subset(sub_nodes)
        local allowed = {}
        for i = 1, #sub_nodes do allowed[sub_nodes[i]] = true end
        local adj = Graph.build_adj(allowed)
        local path = Graph.shortest_path(adj, loser, winner)
        if not path or #path < 2 then return nil end

        local cycle = copy_array(path)
        cycle[#cycle + 1] = loser

        -- Find full SCC containing winner & loser so resolution leaves no hidden cycle.
        local sccs = Graph.tarjan_scc(sub_nodes, adj)
        local target_scc = nil
        for i = 1, #sccs do
            local comp = sccs[i]
            if #comp >= 2 then
                for j = 1, #comp do
                    if comp[j] == winner then
                        target_scc = comp
                        break
                    end
                end
                if target_scc then break end
            end
        end

        local nodes
        if target_scc and #target_scc <= 8 then
            nodes = target_scc
        else
            -- Keep conflict manageable for the user: resolve shortest cycle first.
            nodes = copy_array(path)
        end
        table.sort(nodes, function(a, b)
            return (rank_map[a] or 0) < (rank_map[b] or 0)
        end)
        return {
            nodes = nodes,
            cycle = cycle,
            trigger_winner = winner,
            trigger_loser = loser,
        }
    end

    local window = {}
    for i = lo, hi do window[#window + 1] = ranked[i] end
    local res = find_in_subset(window)
    if res then return res end

    -- Fallback: check full ranked set only if #ranked <= 600.
    if #ranked <= 600 and (lo > 1 or hi < #ranked) then
        return find_in_subset(ranked)
    end
    return nil
end

-- Kahn's topological sort over a slice `slice_nodes` using `adj`, breaking ties
-- by `preferred_pos[id]` (smaller = earlier). Returns sorted array if DAG, or nil.
function Graph.topo_sort(slice_nodes, adj, preferred_pos)
    local indeg = {}
    for i = 1, #slice_nodes do
        indeg[slice_nodes[i]] = 0
    end
    for i = 1, #slice_nodes do
        local u = slice_nodes[i]
        local nexts = adj[u]
        if nexts then
            for j = 1, #nexts do
                local v = nexts[j]
                if indeg[v] ~= nil then
                    indeg[v] = indeg[v] + 1
                end
            end
        end
    end

    local ready = {}
    for i = 1, #slice_nodes do
        local u = slice_nodes[i]
        if indeg[u] == 0 then
            ready[#ready + 1] = u
        end
    end

    local result = {}
    while #ready > 0 do
        table.sort(ready, function(a, b)
            return (preferred_pos[a] or 0) < (preferred_pos[b] or 0)
        end)
        local u = table.remove(ready, 1)
        result[#result + 1] = u
        local nexts = adj[u]
        if nexts then
            for j = 1, #nexts do
                local v = nexts[j]
                if indeg[v] ~= nil then
                    indeg[v] = indeg[v] - 1
                    if indeg[v] == 0 then
                        ready[#ready + 1] = v
                    end
                end
            end
        end
    end

    if #result ~= #slice_nodes then
        return nil
    end
    return result
end

-- ============================================================================
-- SECTION 2: Ranking Engine (Binary Insertion, Verification, Calibration)
-- ============================================================================

local Engine = {}

function Engine.update_elo(winner, loser)
    local tw = State.tracks[winner]
    local tl = State.tracks[loser]
    if not tw or not tl then return end
    local rw = tw.elo or initial_elo_for_stars(tw.stars or 3)
    local rl = tl.elo or initial_elo_for_stars(tl.stars or 3)
    local expected_w = 1.0 / (1.0 + 10.0 ^ ((rl - rw) / 400.0))
    local k = 28.0
    tw.elo = math.floor(rw + k * (1.0 - expected_w) + 0.5)
    tl.elo = math.floor(rl + k * (0.0 - (1.0 - expected_w)) + 0.5)
    tw.wins = (tw.wins or 0) + 1
    tl.losses = (tl.losses or 0) + 1
    local t = now_ts()
    tw.last_ts = t
    tl.last_ts = t
end

function Engine.estimate_comparisons_for_new(current_ranked_count, unranked_count, insertion)
    local total = 0
    local k = current_ranked_count
    local rem_unranked = unranked_count
    if insertion and insertion.lo and insertion.hi then
        local span = math.max(1, insertion.hi - insertion.lo)
        if span > 1 then
            total = total + math.ceil(math.log(span, 2))
        end
        k = k + 1
        rem_unranked = math.max(0, rem_unranked - 1)
    end
    for _ = 1, rem_unranked do
        if k > 0 then
            total = total + math.ceil(math.log(k + 1, 2))
        end
        k = k + 1
    end
    if State.settings.accuracy == "balanced" then
        total = math.floor(total * 1.12 + 0.5)
    elseif State.settings.accuracy == "strict" then
        total = math.floor(total * 1.25 + 0.5)
    end
    return total
end

function Engine.compute_confidence()
    local n = #State.ranked
    if n <= 1 then return n == 1 and 100 or 0 end
    local now = now_ts()
    local weighted_sum = 0.0
    local weight_total = 0.0
    for i = 1, n - 1 do
        local a = State.ranked[i]
        local b = State.ranked[i + 1]
        local w = 1.0
        local e = Graph.get_edge(a, b)
        local conf
        if e and e.w == a then
            if e.kind == "manual" or (e.n or 1) >= 2 then
                conf = 1.0
            elseif (e.flips or 0) > 0 then
                conf = 0.72
            else
                conf = 0.88
                -- Bonus if a distance-2 edge also confirms this neighborhood.
                if i > 1 then
                    local e2 = Graph.get_edge(State.ranked[i - 1], b)
                    if e2 and e2.w == State.ranked[i - 1] then conf = 0.96 end
                end
                if conf < 0.95 and i + 2 <= n then
                    local e3 = Graph.get_edge(a, State.ranked[i + 2])
                    if e3 and e3.w == a then conf = 0.96 end
                end
            end
            local age_days = math.max(0, (now - (e.ts or now)) / 86400.0)
            if age_days > 21 then
                local decay = clamp(1.0 - (age_days - 21) / 180.0, 0.78, 1.0)
                conf = conf * decay
            end
        elseif e and e.w == b then
            -- Reversed edge (should not persist after resolution)
            conf = 0.30
        else
            conf = 0.58
        end
        weighted_sum = weighted_sum + w * conf
        weight_total = weight_total + w
    end
    if weight_total <= 0 then return 100 end
    return clamp(math.floor((weighted_sum / weight_total) * 100.0 + 0.5), 0, 100)
end

-- Computes the pivot index for binary insertion.
-- Uses soft Star Prior on step 0 (clamped to [25%, 75%] of [lo, hi]) so worst
-- case stays optimal while matching star buckets finishes ~1 step sooner.
function Engine.pick_insertion_pivot(ins)
    local lo, hi = ins.lo, ins.hi
    local std_mid = (lo + hi) // 2
    if ins.step == 0 and State.settings.star_prior and (hi - lo) >= 6 then
        local t = State.tracks[ins.track_id]
        local stars = t and t.stars or 0
        if stars >= 3 then
            local matching = {}
            for i = lo, hi - 1 do
                local rt = State.tracks[State.ranked[i]]
                if rt and rt.stars == stars then
                    matching[#matching + 1] = i
                end
            end
            local target
            if #matching >= 2 then
                target = matching[(#matching + 1) // 2]
            else
                local frac = (stars >= 5 and 0.25) or (stars == 4 and 0.50) or 0.75
                target = lo + math.floor((hi - lo) * frac)
            end
            local min_p = lo + math.floor((hi - lo) * 0.25)
            local max_p = lo + math.floor((hi - lo) * 0.75)
            if max_p >= hi then max_p = hi - 1 end
            if min_p < lo then min_p = lo end
            if min_p <= max_p then
                return clamp(target, min_p, max_p)
            end
        end
    end
    return std_mid
end

-- Decides whether to schedule 1 targeted transitivity verification after
-- inserting `track_id` at `pos` in `State.ranked`.
function Engine.maybe_make_verification_pair(track_id, pos)
    local mode = State.settings.accuracy or "balanced"
    if mode == "fast" then return nil end
    local n = #State.ranked
    if n < 4 then return nil end

    local should_verify = false
    if mode == "strict" then
        should_verify = (pos <= math.max(5, math.ceil(n * 0.50)))
    else
        -- Balanced: verify top 20% placements OR notable star-rating surprises.
        local top_cut = math.max(3, math.ceil(n * 0.20))
        if pos <= top_cut then
            should_verify = true
        else
            local t = State.tracks[track_id]
            local stars = t and t.stars or 0
            if stars >= 5 and pos >= math.floor(n * 0.75) then
                should_verify = true
            elseif stars == 3 and pos <= math.ceil(n * 0.30) then
                should_verify = true
            end
        end
    end

    if not should_verify then return nil end

    -- Prefer distance-2 neighbor above (`pos - 2`), else below (`pos + 2`),
    -- because immediate neighbors (`pos - 1`, `pos + 1`) were already directly
    -- compared during binary insertion.
    local candidates = {}
    if pos - 2 >= 1 then candidates[#candidates + 1] = State.ranked[pos - 2] end
    if pos + 2 <= n then candidates[#candidates + 1] = State.ranked[pos + 2] end
    for i = 1, #candidates do
        local opp = candidates[i]
        if not Graph.get_edge(track_id, opp) then
            return { a = track_id, b = opp, kind = "verify" }
        end
    end
    return nil
end

-- Picks the most informative pair for a calibration duel, stratified evenly
-- across ALL zones of the chart (top, middle, bottom) with zero top-heavy bias.
function Engine.pick_calibration_pair(asked_pairs, seen_counts, zone_counts)
    local n = #State.ranked
    if n < 2 then return nil end
    asked_pairs = asked_pairs or {}
    seen_counts = seen_counts or {}
    zone_counts = zone_counts or {}

    local now = now_ts()
    local max_dist = math.min(6, n - 1)
    local num_zones = math.min(5, math.max(1, math.floor(n / 4)))

    local function find_best_in_range(i_lo, i_hi)
        local best_score = -1
        local best_a, best_b = nil, nil
        for i = i_lo, i_hi do
            local id_a = State.ranked[i]
            local ta = State.tracks[id_a]
            local stars_a = ta and ta.stars or 3
            local seen_a = seen_counts[id_a] or 0

            local j_max = math.min(n, i + max_dist)
            for j = i + 1, j_max do
                local id_b = State.ranked[j]
                local pk = pair_key(id_a, id_b)
                if not asked_pairs[pk] then
                    local tb = State.tracks[id_b]
                    local stars_b = tb and tb.stars or 3
                    local dist = j - i
                    local dist_w = 1.0 / (dist ^ 0.75)

                    local e = Graph.get_edge(id_a, id_b)
                    local unc, age_days
                    if not e then
                        unc = 1.45
                        age_days = 14.0
                    else
                        age_days = math.max(0.0, (now - (e.ts or now)) / 86400.0)
                        unc = 1.0 / (1.0 + 0.45 * (e.n or 1)) + 0.35 * math.min(e.flips or 0, 3)
                        if e.kind == "manual" and age_days < 14 then
                            unc = unc * 0.45
                        end
                    end
                    local staleness = 1.0 + math.min(age_days / 14.0, 2.0)
                    local star_tension = (stars_b > stars_a) and 1.25 or 1.0
                    local variety = 1.0 / (1.0 + 0.85 * (seen_a + (seen_counts[id_b] or 0)))
                    local jitter = 0.85 + math.random() * 0.30

                    local score = dist_w * unc * staleness * star_tension * variety * jitter
                    if score > best_score then
                        best_score = score
                        best_a = id_a
                        best_b = id_b
                    end
                end
            end
        end
        return best_a, best_b, best_score
    end

    -- Build zones covering [1 .. n-1] and sort by least-sampled first (random tie-break)
    -- so every part of the chart gets equal calibration coverage in unpredictable order.
    local zones = {}
    for z = 1, num_zones do
        local z_lo = math.floor((z - 1) * (n - 1) / num_zones) + 1
        local z_hi = math.floor(z * (n - 1) / num_zones)
        if z_hi < z_lo then z_hi = z_lo end
        if z_lo <= n - 1 then
            zones[#zones + 1] = {
                id = z,
                lo = z_lo,
                hi = math.min(n - 1, z_hi),
                cnt = zone_counts[z] or 0,
                tie = math.random(),
            }
        end
    end
    table.sort(zones, function(a, b)
        if a.cnt ~= b.cnt then return a.cnt < b.cnt end
        return a.tie < b.tie
    end)

    local best_a, best_b, chosen_zone = nil, nil, nil
    for k = 1, #zones do
        local z = zones[k]
        local a, b = find_best_in_range(z.lo, z.hi)
        if a and b then
            best_a, best_b, chosen_zone = a, b, z.id
            break
        end
    end

    if not best_a then return nil end
    -- Randomize A/B display side so the user cannot guess which track is ranked higher!
    if math.random() < 0.5 then
        best_a, best_b = best_b, best_a
    end
    return { a = best_a, b = best_b, kind = "calibrate", zone = chosen_zone }
end

-- Applies an explicit user-chosen order `ordered_ids` (best -> worst) to resolve
-- a conflict or perform a local manual tweak. Eliminates all cycles inside
-- `ordered_ids` and splices cleanly back into `State.ranked`.
function Engine.apply_manual_order(ordered_ids)
    local m = #ordered_ids
    if m < 2 then return true end
    local ts = now_ts()

    -- 1. Overwrite every pairwise edge within ordered_ids with clean manual order.
    for i = 1, m - 1 do
        for j = i + 1, m do
            local k = pair_key(ordered_ids[i], ordered_ids[j])
            local existing = State.edges[k]
            local prev_n = (existing and existing.w == ordered_ids[i]) and (existing.n or 1) or 1
            State.edges[k] = {
                w = ordered_ids[i],
                l = ordered_ids[j],
                ts = ts,
                kind = "manual",
                n = math.max(prev_n, 2),
                flips = existing and (existing.flips or 0) or 0,
            }
        end
    end

    -- 2. Collect exact rank slots currently occupied by ordered_ids and splice them in.
    local in_set = {}
    for i = 1, m do in_set[ordered_ids[i]] = true end

    local slots = {}
    for idx = 1, #State.ranked do
        if in_set[State.ranked[idx]] then
            slots[#slots + 1] = idx
        end
    end
    if #slots == m then
        for i = 1, m do
            State.ranked[slots[i]] = ordered_ids[i]
        end

        -- 3. Bounded topological consistency pass over [slots[1]..slots[m]] so
        --    no intermediate unaffected track violates the new manual edges.
        local lo, hi = slots[1], slots[m]
        local slice = {}
        local allowed = {}
        local pref = {}
        for idx = lo, hi do
            local id = State.ranked[idx]
            slice[#slice + 1] = id
            allowed[id] = true
            pref[id] = idx
        end
        local adj = Graph.build_adj(allowed)
        local topo = Graph.topo_sort(slice, adj, pref)
        if topo then
            for i = 1, #topo do
                State.ranked[lo + i - 1] = topo[i]
            end
        end
    end

    -- 4. Keep Elo gently monotonic across the resolved block.
    local elos = {}
    for i = 1, m do
        local t = State.tracks[ordered_ids[i]]
        elos[i] = (t and t.elo) or 1500
    end
    table.sort(elos, function(a, b) return a > b end)
    for i = 1, m do
        local t = State.tracks[ordered_ids[i]]
        if t then
            t.elo = elos[i]
            t.last_ts = ts
        end
    end

    return true
end

-- Ensures no existing edge touching any track in `moved_set` contradicts the
-- current `State.ranked` order (prevents phantom cycles after manual edits).
function Engine.sync_track_edges_to_ranks(moved_set)
    local rm = make_rank_map(State.ranked)
    local ts = now_ts()
    for _, e in pairs(State.edges) do
        if moved_set[e.w] or moved_set[e.l] then
            local rw = rm[e.w]
            local rl = rm[e.l]
            if rw and rl and rw > rl then
                e.w, e.l = e.l, e.w
                e.kind = "manual"
                e.n = math.max(e.n or 1, 2)
                e.ts = ts
            end
        end
    end
end

local function record_manual_anchor(winner, loser, ts)
    if not winner or not loser or winner == loser then return end
    local k = pair_key(winner, loser)
    local existing = State.edges[k]
    local prev_n = (existing and existing.w == winner) and (existing.n or 1) or 1
    State.edges[k] = {
        w = winner,
        l = loser,
        ts = ts,
        kind = "manual",
        n = math.max(prev_n, 2),
        flips = existing and (existing.flips or 0) or 0,
    }
end

-- Applies a manual drag-and-drop reorder to a contiguous slice `State.ranked[lo..hi]`.
-- Unlike conflict resolution, only records edges for crossed pairs and moved tracks'
-- immediate neighbors so editing a 24-track window never bloats the edge graph.
-- Returns true if the order actually changed, false otherwise.
function Engine.apply_manual_slice_order(lo, hi, ordered_ids)
    local n = #State.ranked
    if lo < 1 or hi > n or lo >= hi then return false end
    local m = hi - lo + 1
    if type(ordered_ids) ~= "table" or #ordered_ids ~= m then return false end

    local old_pos = {}
    for i = 1, m do
        old_pos[State.ranked[lo + i - 1]] = i
    end
    local seen = {}
    local changed = false
    for i = 1, m do
        local id = ordered_ids[i]
        if not old_pos[id] or seen[id] then return false end
        seen[id] = true
        if old_pos[id] ~= i then changed = true end
    end
    if not changed then return false end

    local ts = now_ts()
    local moved_set = {}
    local min_m, max_m = m, 1
    for i = 1, m do
        local id = ordered_ids[i]
        State.ranked[lo + i - 1] = id
        if old_pos[id] ~= i then
            moved_set[id] = true
            if i < min_m then min_m = i end
            if i > max_m then max_m = i end
        end
    end

    -- Record clean manual edges for every pair whose relative order inverted.
    for i = 1, m - 1 do
        local a = ordered_ids[i]
        local pa = old_pos[a]
        for j = i + 1, m do
            local b = ordered_ids[j]
            if pa > old_pos[b] then
                record_manual_anchor(a, b, ts)
            end
        end
    end

    -- Anchor immediate neighbors of every moved track so confidence reflects the edit.
    for i = 1, m do
        local id = ordered_ids[i]
        if moved_set[id] then
            local abs_pos = lo + i - 1
            if abs_pos > 1 then
                record_manual_anchor(State.ranked[abs_pos - 1], id, ts)
            end
            if abs_pos < n then
                record_manual_anchor(id, State.ranked[abs_pos + 1], ts)
            end
        end
    end

    Engine.sync_track_edges_to_ranks(moved_set)

    -- Keep Elo gently monotonic across the affected span.
    if min_m <= max_m then
        local elos = {}
        for i = min_m, max_m do
            local t = State.tracks[ordered_ids[i]]
            elos[#elos + 1] = (t and t.elo) or 1500
        end
        table.sort(elos, function(a, b) return a > b end)
        for i = min_m, max_m do
            local t = State.tracks[ordered_ids[i]]
            if t then
                t.elo = elos[i - min_m + 1]
                t.last_ts = ts
            end
        end
    end

    return true
end

-- Moves a single track directly to `target_rank` (1..#State.ranked), updating
-- immediate neighbor anchors and keeping all existing edges consistent.
-- Returns `moved, old_rank, new_rank`.
function Engine.move_track_to_rank(track_id, target_rank)
    local n = #State.ranked
    if n < 2 then return false, nil, nil end
    local old_pos = nil
    for i = 1, n do
        if State.ranked[i] == track_id then
            old_pos = i
            break
        end
    end
    if not old_pos then return false, nil, nil end
    local new_pos = clamp(math.floor(target_rank or old_pos), 1, n)
    if new_pos == old_pos then return false, old_pos, new_pos end

    table.remove(State.ranked, old_pos)
    table.insert(State.ranked, new_pos, track_id)

    local ts = now_ts()
    if new_pos > 1 then
        record_manual_anchor(State.ranked[new_pos - 1], track_id, ts)
    end
    if new_pos < n then
        record_manual_anchor(track_id, State.ranked[new_pos + 1], ts)
    end
    Engine.sync_track_edges_to_ranks({ [track_id] = true })

    -- Smoothly interpolate Elo between new neighbors.
    local t = State.tracks[track_id]
    if t then
        local above = new_pos > 1 and State.tracks[State.ranked[new_pos - 1]] or nil
        local below = new_pos < n and State.tracks[State.ranked[new_pos + 1]] or nil
        if above and below then
            t.elo = math.floor(((above.elo or 1500) + (below.elo or 1500)) / 2 + 0.5)
        elseif below then
            t.elo = (below.elo or 1500) + 15
        elseif above then
            t.elo = (above.elo or 1500) - 15
        end
        t.last_ts = ts
    end

    return true, old_pos, new_pos
end

-- Snapshot / Restore helpers for single-step Undo inside an active session.
function Engine.take_undo_snapshot()
    local ins_copy = nil
    if State.insertion then
        ins_copy = {
            track_id = State.insertion.track_id,
            lo = State.insertion.lo,
            hi = State.insertion.hi,
            step = State.insertion.step,
        }
    end
    local edges_copy = {}
    for k, e in pairs(State.edges) do
        edges_copy[k] = { w = e.w, l = e.l, ts = e.ts, kind = e.kind, n = e.n, flips = e.flips }
    end
    local track_stats = {}
    for id, t in pairs(State.tracks) do
        track_stats[id] = { elo = t.elo, wins = t.wins, losses = t.losses, last_ts = t.last_ts }
    end
    local zone_copy = nil
    if Runtime.session and Runtime.session.zone_counts then
        zone_copy = {}
        for z, cnt in pairs(Runtime.session.zone_counts) do zone_copy[z] = cnt end
    end
    return {
        ranked = copy_array(State.ranked),
        unranked = copy_array(State.unranked),
        insertion = ins_copy,
        edges = edges_copy,
        track_stats = track_stats,
        total_duels = State.stats.total_duels,
        session_done = Runtime.session and Runtime.session.done or 0,
        session_confirmed = Runtime.session and Runtime.session.confirmed or 0,
        session_changed = Runtime.session and Runtime.session.changed or 0,
        zone_counts = zone_copy,
        pending_verify = Runtime.session and Runtime.session.pending_verify or nil,
        current_pair = Runtime.session and Runtime.session.current_pair or nil,
    }
end

function Engine.restore_undo_snapshot(snap)
    State.ranked = snap.ranked
    State.unranked = snap.unranked
    State.insertion = snap.insertion
    State.edges = snap.edges
    for id, st in pairs(snap.track_stats) do
        local t = State.tracks[id]
        if t then
            t.elo = st.elo
            t.wins = st.wins
            t.losses = st.losses
            t.last_ts = st.last_ts
        end
    end
    State.stats.total_duels = snap.total_duels
    if Runtime.session then
        Runtime.session.done = snap.session_done
        Runtime.session.confirmed = snap.session_confirmed
        Runtime.session.changed = snap.session_changed
        if snap.zone_counts then
            Runtime.session.zone_counts = snap.zone_counts
        end
        Runtime.session.pending_verify = snap.pending_verify
        Runtime.session.current_pair = snap.current_pair
    end
end

-- Advances the session to produce the next pair `{ a, b, kind }`, or returns nil
-- when the session is finished.
function Engine.next_pair(session)
    if not session then return nil end

    -- 1. Pending transitivity verification takes immediate priority.
    if session.pending_verify then
        local p = session.pending_verify
        session.pending_verify = nil
        session.current_pair = p
        return p
    end

    -- 2. Budget check (for fixed-length sessions or calibration).
    if session.limit and session.done >= session.limit then
        session.current_pair = nil
        return nil
    end

    if session.mode == "calibrate" then
        session.zone_counts = session.zone_counts or {}
        local p = Engine.pick_calibration_pair(session.asked_pairs, session.seen_counts, session.zone_counts)
        session.current_pair = p
        return p
    end

    -- 3. Insertion mode ("build" / "single_track" / "batch").
    while true do
        if not State.insertion then
            if session.stop_after_one_track and session.tracks_inserted >= 1 then
                session.current_pair = nil
                return nil
            end
            if #State.unranked == 0 then
                session.current_pair = nil
                return nil
            end
            local next_id = State.unranked[1]
            if #State.ranked == 0 then
                -- First track goes straight to #1 without asking!
                State.ranked[1] = next_id
                table.remove(State.unranked, 1)
                session.tracks_inserted = (session.tracks_inserted or 0) + 1
            else
                State.insertion = {
                    track_id = next_id,
                    lo = 1,
                    hi = #State.ranked + 1,
                    step = 0,
                }
            end
        end

        if State.insertion then
            local ins = State.insertion
            -- Guard against stale insertion bounds if ranked shrank.
            ins.lo = clamp(ins.lo, 1, #State.ranked + 1)
            ins.hi = clamp(ins.hi, ins.lo, #State.ranked + 1)
            if ins.lo >= ins.hi then
                local pos = ins.lo
                local tid = ins.track_id
                table.insert(State.ranked, pos, tid)
                for i = 1, #State.unranked do
                    if State.unranked[i] == tid then
                        table.remove(State.unranked, i)
                        break
                    end
                end
                State.insertion = nil
                session.tracks_inserted = (session.tracks_inserted or 0) + 1
                session.last_placed = { id = tid, pos = pos }
                local verify = Engine.maybe_make_verification_pair(tid, pos)
                if verify then
                    session.current_pair = verify
                    return verify
                end
            else
                local mid = Engine.pick_insertion_pivot(ins)
                ins.last_mid = mid
                local opp = State.ranked[mid]
                -- Randomize top/bottom position? In insertion mode keep A = new track
                -- or alternate? Keeping A = Track being ranked (or randomizing in calibration)
                -- feels super clear because user immediately knows which song they are placing!
                local p = { a = ins.track_id, b = opp, kind = "insert", mid = mid }
                session.current_pair = p
                return p
            end
        end
    end
end

-- Submits the user's answer for `session.current_pair`: `choice` is "a" or "b".
-- Returns a result descriptor:
--   { status = "ok", placed = { id, pos } | nil, swapped = { i, j } | nil }
--   { status = "conflict", conflict = {...} }
function Engine.submit_answer(session, choice)
    local p = session and session.current_pair
    if not p then return { status = "ok" } end

    -- Save undo snapshot before mutating state.
    local snap = Engine.take_undo_snapshot()
    Runtime.undo_stack[#Runtime.undo_stack + 1] = snap
    if #Runtime.undo_stack > MAX_UNDO then
        table.remove(Runtime.undo_stack, 1)
    end

    local winner = (choice == "a") and p.a or p.b
    local loser  = (choice == "a") and p.b or p.a

    Graph.record_edge(winner, loser, p.kind, now_ts())
    Engine.update_elo(winner, loser)
    State.stats.total_duels = (State.stats.total_duels or 0) + 1
    session.done = (session.done or 0) + 1

    if p.kind == "insert" and State.insertion then
        local ins = State.insertion
        local mid = p.mid or ins.last_mid or ((ins.lo + ins.hi) // 2)
        if winner == ins.track_id then
            ins.hi = mid
        else
            ins.lo = mid + 1
        end
        ins.step = (ins.step or 0) + 1

        local placed = nil
        if ins.lo >= ins.hi then
            local pos = ins.lo
            local tid = ins.track_id
            table.insert(State.ranked, pos, tid)
            for i = 1, #State.unranked do
                if State.unranked[i] == tid then
                    table.remove(State.unranked, i)
                    break
                end
            end
            State.insertion = nil
            session.tracks_inserted = (session.tracks_inserted or 0) + 1
            placed = { id = tid, pos = pos }
            local verify = Engine.maybe_make_verification_pair(tid, pos)
            if verify then
                session.pending_verify = verify
            end
        end
        session.current_pair = nil
        return { status = "ok", placed = placed }
    end

    -- Verification or Calibration comparison between two already-ranked tracks.
    if session.asked_pairs then
        session.asked_pairs[pair_key(p.a, p.b)] = true
    end
    if session.seen_counts then
        session.seen_counts[p.a] = (session.seen_counts[p.a] or 0) + 1
        session.seen_counts[p.b] = (session.seen_counts[p.b] or 0) + 1
    end
    if p.zone and session.zone_counts then
        session.zone_counts[p.zone] = (session.zone_counts[p.zone] or 0) + 1
    end

    local rank_map = make_rank_map(State.ranked)
    local rw = rank_map[winner]
    local rl = rank_map[loser]
    session.current_pair = nil

    if rw and rl and rw < rl then
        -- User confirmed existing order!
        session.confirmed = (session.confirmed or 0) + 1
        return { status = "ok", confirmed = true }
    end

    if rw and rl and rw > rl then
        -- Contradiction with current order!
        local conflict = Graph.detect_conflict(winner, loser, State.ranked)
        if conflict and #conflict.nodes >= 3 then
            conflict.proposed = copy_array(conflict.nodes)
            return { status = "conflict", conflict = conflict }
        elseif rw == rl + 1 then
            -- Clean adjacent swap (2 tracks, no larger cycle).
            State.ranked[rl], State.ranked[rw] = State.ranked[rw], State.ranked[rl]
            session.changed = (session.changed or 0) + 1
            return { status = "ok", swapped = { rl, rw } }
        else
            -- Non-adjacent reversal without a detected intermediate path:
            -- treat the contiguous slice [rl..rw] (if small) as an explicit conflict
            -- so user clarifies cleanly instead of jumping blindly.
            local slice = {}
            for i = rl, rw do slice[#slice + 1] = State.ranked[i] end
            if #slice <= MAX_ORDER_EDITOR_ITEMS then
                local pseudo_cycle = copy_array(slice)
                pseudo_cycle[#pseudo_cycle + 1] = slice[1]
                return {
                    status = "conflict",
                    conflict = {
                        nodes = slice,
                        cycle = pseudo_cycle,
                        proposed = copy_array(slice),
                        trigger_winner = winner,
                        trigger_loser = loser,
                    },
                }
            else
                -- Fallback for very wide jump: bubble winner just above loser.
                table.remove(State.ranked, rw)
                table.insert(State.ranked, rl, winner)
                session.changed = (session.changed or 0) + 1
                return { status = "ok", swapped = { rl, rw } }
            end
        end
    end

    return { status = "ok" }
end

-- ============================================================================
-- SECTION 3: Library & Tagcache Provider ("С высокой оценкой" + .m3u fallback)
-- ============================================================================

local Tagcache = {}

function Tagcache.decode_stars(stored)
    if not stored or stored <= 0 then return 0 end
    if stored >= 5 then return 1 end
    return 6 - stored
end

function Tagcache.candidate_dirs()
    local dirs = {}
    if type(plugin.sd_root) == "function" then
        local sd = plugin.sd_root()
        if sd and sd ~= "" then
            dirs[#dirs + 1] = sd .. "/.compas"
        end
    end
    dirs[#dirs + 1] = "./.compas"
    return dirs
end

function Tagcache.locate_master_file()
    local dirs = Tagcache.candidate_dirs()
    for i = 1, #dirs do
        local dir = dirs[i]
        local gen = 0
        local gf = io.open(dir .. "/tagcache.gen", "rb")
        if gf then
            local txt = gf:read(64)
            gf:close()
            local parsed = tonumber(txt and txt:match("^%s*(%d+)%s*$"))
            if parsed and parsed > 0 then gen = parsed end
        end

        local candidates = {}
        if gen > 0 then
            candidates[#candidates + 1] = { path = dir .. "/database_idx.tcd.g" .. gen, gen = gen }
        end
        candidates[#candidates + 1] = { path = dir .. "/database_idx.tcd", gen = 0 }

        for j = 1, #candidates do
            local c = candidates[j]
            local f = io.open(c.path, "rb")
            if f then
                local size = f:seek("end")
                f:seek("set", 0)
                local hdr = f:read(MASTER_HEADER_SIZE)
                f:close()
                if hdr and #hdr == MASTER_HEADER_SIZE then
                    local magic, datasize, entry_count, serial, commitid, dirty =
                        string.unpack("<i4i4i4i4i4i4", hdr)
                    local valid_magic = (magic == TAGCACHE_MAGIC or magic == TAGCACHE_INDEXED_MAGIC)
                    local expected_bytes = entry_count * INDEX_ENTRY_SIZE
                    if valid_magic and dirty == 0
                        and entry_count >= 0 and entry_count <= TAGCACHE_MAX_ENTRIES
                        and (datasize == 0 or datasize == expected_bytes)
                        and size and size >= MASTER_HEADER_SIZE + expected_bytes
                    then
                        return {
                            path = c.path,
                            gen = c.gen,
                            entry_count = entry_count,
                            serial = serial,
                            commitid = commitid,
                            sig = string.format("%d:%d:%d:%d", c.gen, entry_count, serial, commitid),
                        }
                    end
                end
            end
        end
    end
    return nil, "tagcache index not found or unsupported format"
end

-- Scans `[start_slot .. end_slot]` (0-based, inclusive) of an open master file
-- handle `f` and appends `{ id = slot + 1, stars = stars }` to `out_hits`.
function Tagcache.scan_chunk(f, start_slot, end_slot, min_stars, out_hits)
    local count = end_slot - start_slot + 1
    if count <= 0 then return true end
    local offset = MASTER_HEADER_SIZE + start_slot * INDEX_ENTRY_SIZE
    if not f:seek("set", offset) then return false end
    local bytes = f:read(count * INDEX_ENTRY_SIZE)
    if not bytes or #bytes < count * INDEX_ENTRY_SIZE then return false end

    local decode = Tagcache.decode_stars
    for i = 0, count - 1 do
        local base = i * INDEX_ENTRY_SIZE
        -- tag_rating = index 16 -> byte offset 64 (1-based pos 65)
        -- flag       = index 23 -> byte offset 92 (1-based pos 93)
        local rating_stored = string.unpack("<i4", bytes, base + 65)
        if rating_stored > 0 then
            local flag = string.unpack("<i4", bytes, base + 93)
            if (flag & FLAG_DELETED) == 0 then
                local stars = decode(rating_stored)
                if stars >= min_stars then
                    out_hits[#out_hits + 1] = {
                        id = start_slot + i + 1,
                        stars = stars,
                    }
                end
            end
        end
    end
    return true
end

-- Resolves `{ id, stars }` hits via official `plugin.library_get_song(id)`.
function Tagcache.resolve_hits(hits)
    local songs = {}
    for i = 1, #hits do
        local h = hits[i]
        local row = plugin.library_get_song and plugin.library_get_song(h.id) or nil
        if row and row.path and row.path ~= "" then
            songs[#songs + 1] = {
                id = tostring(row.id or h.id),
                num_id = row.id or h.id,
                path = row.path,
                title = row.title or "",
                artist = row.artist or "",
                album = row.album or "",
                stars = h.stars or 3,
            }
        end
    end
    return songs
end

-- Loads songs from an .m3u playlist (fallback / optional source mode).
function Tagcache.load_playlist_songs(m3u_path)
    if not m3u_path or m3u_path == "" or type(plugin.playlist_read) ~= "function" then
        return nil, "playlist unavailable"
    end
    local paths = plugin.playlist_read(m3u_path)
    if not paths then return nil, "could not read playlist" end
    local songs = {}
    local seen = {}
    for i = 1, #paths do
        local p = paths[i]
        if p and p ~= "" and not seen[p] then
            seen[p] = true
            local meta = (has_cap("library.track_metadata") and type(plugin.get_track_metadata) == "function")
                and plugin.get_track_metadata(p) or nil
            local id_str
            if meta and meta.id then
                id_str = tostring(meta.id)
            else
                id_str = "p_" .. (type(plugin.md5) == "function" and plugin.md5(p):sub(1, 12) or tostring(i))
            end
            songs[#songs + 1] = {
                id = id_str,
                num_id = meta and meta.id or nil,
                path = p,
                title = (meta and meta.title and meta.title ~= "") and meta.title or basename_no_ext(p),
                artist = (meta and meta.artist) or "",
                album = (meta and meta.album) or "",
                stars = 5,
            }
        end
    end
    return songs
end

-- Syncs a freshly fetched list of `source_songs` into `State`.
-- Returns `{ added = N, removed = M, total = K }`.
function Engine.sync_source_songs(source_songs, sig)
    local present = {}
    local added_ids = {}

    for i = 1, #source_songs do
        local s = source_songs[i]
        local id = tostring(s.id)
        -- If track previously existed under a different ID with the same path,
        -- preserve its canonical ID only if the new ID is absent (handles DB rebuilds).
        if not State.tracks[id] and s.path and State.path_to_id[s.path] then
            local old_id = State.path_to_id[s.path]
            if State.tracks[old_id] and not present[old_id] then
                id = old_id
            end
        end

        present[id] = true
        local existing = State.tracks[id]
        if existing then
            existing.path = s.path
            existing.title = s.title
            existing.artist = s.artist
            existing.album = s.album
            existing.stars = s.stars
            existing.num_id = s.num_id or existing.num_id
            State.path_to_id[s.path] = id
            if State.archived[id] then
                -- Returned to Top Rated! Re-enable in unranked if not ranked/excluded.
                State.archived[id] = nil
                local rm = make_rank_map(State.ranked)
                if not rm[id] and not State.excluded[id] then
                    local in_un = false
                    for j = 1, #State.unranked do
                        if State.unranked[j] == id then in_un = true; break end
                    end
                    if not in_un then
                        added_ids[#added_ids + 1] = id
                    end
                end
            end
        else
            State.tracks[id] = {
                id = id,
                num_id = s.num_id,
                path = s.path,
                title = s.title,
                artist = s.artist,
                album = s.album,
                stars = s.stars,
                elo = initial_elo_for_stars(s.stars),
                wins = 0,
                losses = 0,
                last_ts = 0,
            }
            if s.path and s.path ~= "" then
                State.path_to_id[s.path] = id
            end
            if not State.excluded[id] then
                added_ids[#added_ids + 1] = id
            end
        end
    end

    -- Sort newly added tracks by star rating DESC, then title ASC so favorites enter first.
    table.sort(added_ids, function(a, b)
        local ta, tb = State.tracks[a], State.tracks[b]
        local sa, sb = ta and ta.stars or 0, tb and tb.stars or 0
        if sa ~= sb then return sa > sb end
        return track_title(a) < track_title(b)
    end)
    for i = 1, #added_ids do
        State.unranked[#State.unranked + 1] = added_ids[i]
    end

    -- Soft-archive tracks that dropped out of Top Rated (or deleted from SD).
    local removed = 0
    local new_ranked = {}
    for i = 1, #State.ranked do
        local id = State.ranked[i]
        if present[id] and not State.excluded[id] then
            new_ranked[#new_ranked + 1] = id
        else
            if not State.excluded[id] then
                State.archived[id] = true
                removed = removed + 1
            end
        end
    end
    State.ranked = new_ranked

    local new_unranked = {}
    local seen_un = {}
    for i = 1, #State.unranked do
        local id = State.unranked[i]
        if present[id] and not State.excluded[id] and not seen_un[id] then
            seen_un[id] = true
            new_unranked[#new_unranked + 1] = id
        elseif not present[id] and not State.excluded[id] then
            State.archived[id] = true
            removed = removed + 1
        end
    end
    State.unranked = new_unranked

    -- If current mid-insertion track disappeared, clear insertion cleanly.
    if State.insertion and (not present[State.insertion.track_id] or State.excluded[State.insertion.track_id]) then
        State.insertion = nil
    end

    State.stats.last_sync_ts = now_ts()
    if sig then State.stats.last_tagcache_sig = sig end

    return {
        added = #added_ids,
        removed = removed,
        total = #State.ranked + #State.unranked,
    }
end

-- ============================================================================
-- SECTION 4: Persistence (plugin.storage + SD Backup + M3U Export)
-- ============================================================================

local Storage = {}

function Storage.encode_ranks_tsv()
    local lines = {}
    local rm = make_rank_map(State.ranked)

    local function push_track(id, bucket)
        local t = State.tracks[id]
        if not t then return end
        lines[#lines + 1] = table.concat({
            sanitize_tsv(id),
            bucket,
            tostring(t.num_id or ""),
            tostring(t.stars or 0),
            tostring(t.elo or 1500),
            tostring(t.wins or 0),
            tostring(t.losses or 0),
            tostring(t.last_ts or 0),
            sanitize_tsv(t.title or ""),
            sanitize_tsv(t.artist or ""),
            sanitize_tsv(t.album or ""),
            sanitize_tsv(t.path or ""),
        }, "\t")
    end

    for i = 1, #State.ranked do push_track(State.ranked[i], "R") end
    for i = 1, #State.unranked do push_track(State.unranked[i], "U") end
    for id in pairs(State.excluded) do
        if State.excluded[id] and not rm[id] then push_track(id, "X") end
    end
    for id in pairs(State.archived) do
        if State.archived[id] and not rm[id] and not State.excluded[id] then push_track(id, "A") end
    end
    return table.concat(lines, "\n")
end

function Storage.decode_ranks_tsv(text)
    State.tracks = {}
    State.path_to_id = {}
    State.ranked = {}
    State.unranked = {}
    State.excluded = {}
    State.archived = {}
    if not text or text == "" then return end

    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line ~= "" then
            local fields = {}
            local start = 1
            while true do
                local tab = line:find("\t", start, true)
                if not tab then
                    fields[#fields + 1] = line:sub(start)
                    break
                end
                fields[#fields + 1] = line:sub(start, tab - 1)
                start = tab + 1
            end
            local id = fields[1]
            local bucket = fields[2]
            if id and id ~= "" and bucket then
                local path = fields[12] or ""
                State.tracks[id] = {
                    id = id,
                    num_id = tonumber(fields[3]),
                    stars = tonumber(fields[4]) or 0,
                    elo = tonumber(fields[5]) or 1500,
                    wins = tonumber(fields[6]) or 0,
                    losses = tonumber(fields[7]) or 0,
                    last_ts = tonumber(fields[8]) or 0,
                    title = fields[9] or "",
                    artist = fields[10] or "",
                    album = fields[11] or "",
                    path = path,
                }
                if path ~= "" then State.path_to_id[path] = id end
                if bucket == "R" then
                    State.ranked[#State.ranked + 1] = id
                elseif bucket == "U" then
                    State.unranked[#State.unranked + 1] = id
                elseif bucket == "X" then
                    State.excluded[id] = true
                elseif bucket == "A" then
                    State.archived[id] = true
                end
            end
        end
    end
end

local KIND_TO_CODE = { insert = "I", verify = "V", calibrate = "C", manual = "M" }
local CODE_TO_KIND = { I = "insert", V = "verify", C = "calibrate", M = "manual" }

function Storage.encode_edges_shards()
    local shards = {}
    local cur = {}
    local cur_bytes = 0
    for _, e in pairs(State.edges) do
        local line = string.format("%s\t%s\t%d\t%s\t%d\t%d",
            sanitize_tsv(e.w), sanitize_tsv(e.l),
            math.floor(e.ts or 0),
            KIND_TO_CODE[e.kind] or "I",
            math.floor(e.n or 1),
            math.floor(e.flips or 0))
        if cur_bytes + #line + 1 > EDGE_SHARD_TARGET_BYTES and #cur > 0 then
            shards[#shards + 1] = table.concat(cur, "\n")
            cur = {}
            cur_bytes = 0
        end
        cur[#cur + 1] = line
        cur_bytes = cur_bytes + #line + 1
    end
    if #cur > 0 or #shards == 0 then
        shards[#shards + 1] = table.concat(cur, "\n")
    end
    return shards
end

function Storage.decode_edges_text(text)
    if not text or text == "" then return end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line ~= "" then
            local w, l, ts, code, n, flips =
                line:match("^([^\t]+)\t([^\t]+)\t(%d+)\t([A-Z])\t(%d+)\t(%d+)$")
            if w and l then
                State.edges[pair_key(w, l)] = {
                    w = w,
                    l = l,
                    ts = tonumber(ts) or 0,
                    kind = CODE_TO_KIND[code] or "insert",
                    n = tonumber(n) or 1,
                    flips = tonumber(flips) or 0,
                }
            end
        end
    end
end

local function split_lines_into_shards(text, target_bytes)
    if not text or text == "" then return { "" } end
    if #text <= target_bytes then return { text } end
    local shards = {}
    local cur = {}
    local cur_bytes = 0
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if cur_bytes + #line + 1 > target_bytes and #cur > 0 then
            shards[#shards + 1] = table.concat(cur, "\n")
            cur = {}
            cur_bytes = 0
        end
        cur[#cur + 1] = line
        cur_bytes = cur_bytes + #line + 1
    end
    if #cur > 0 or #shards == 0 then
        shards[#shards + 1] = table.concat(cur, "\n")
    end
    return shards
end

local function cleanup_extra_shards(prefix, keep_count)
    if type(plugin.storage.list) ~= "function" then return end
    local keys = plugin.storage.list(prefix)
    if not keys then return end
    local pat = "^" .. prefix .. "(%d+)$"
    for i = 1, #keys do
        local idx = tonumber(keys[i]:match(pat))
        if idx and idx > keep_count then
            plugin.storage.delete(keys[i])
        end
    end
end

function Storage.save()
    if not plugin.storage or type(plugin.storage.set) ~= "function" then return false end
    local edge_shards = Storage.encode_edges_shards()
    local rank_shards = split_lines_into_shards(Storage.encode_ranks_tsv(), EDGE_SHARD_TARGET_BYTES)
    local meta = {
        v = State.version,
        settings = State.settings,
        stats = State.stats,
        insertion = State.insertion,
        rank_shards = #rank_shards,
        edge_shards = #edge_shards,
    }
    local meta_json = plugin.json_encode(meta)
    if not meta_json then return false end

    local ok = plugin.storage.set("meta_v1", meta_json)
    for i = 1, #rank_shards do
        ok = plugin.storage.set("ranks_v1_" .. i, rank_shards[i]) and ok
    end
    for i = 1, #edge_shards do
        ok = plugin.storage.set("edges_v1_" .. i, edge_shards[i]) and ok
    end
    cleanup_extra_shards("ranks_v1_", #rank_shards)
    cleanup_extra_shards("edges_v1_", #edge_shards)
    return ok
end

function Storage.load()
    if State.loaded then return true end
    State.loaded = true
    if not plugin.storage or type(plugin.storage.get) ~= "function" then return false end

    local meta_json = plugin.storage.get("meta_v1")
    if not meta_json or meta_json == "" then return false end
    local meta = plugin.json_decode(meta_json)
    if type(meta) ~= "table" then return false end

    local def = default_settings()
    if type(meta.settings) == "table" then
        for k, v in pairs(def) do
            if meta.settings[k] ~= nil then
                State.settings[k] = meta.settings[k]
            else
                State.settings[k] = v
            end
        end
    end
    if type(meta.stats) == "table" then
        for k, v in pairs(meta.stats) do State.stats[k] = v end
    end
    if type(meta.insertion) == "table" and meta.insertion.track_id then
        State.insertion = meta.insertion
    else
        State.insertion = nil
    end

    local rank_shards_n = tonumber(meta.rank_shards)
    if rank_shards_n and rank_shards_n >= 1 then
        local parts = {}
        for i = 1, rank_shards_n do
            local s = plugin.storage.get("ranks_v1_" .. i)
            if s and s ~= "" then parts[#parts + 1] = s end
        end
        Storage.decode_ranks_tsv(table.concat(parts, "\n"))
    else
        local ranks_tsv = plugin.storage.get("ranks_v1")
        if ranks_tsv then
            Storage.decode_ranks_tsv(ranks_tsv)
        end
    end

    State.edges = {}
    local shard_count = tonumber(meta.edge_shards) or 1
    for i = 1, shard_count do
        local s = plugin.storage.get("edges_v1_" .. i)
        if s then Storage.decode_edges_text(s) end
    end
    if #State.ranked > 0 then
        Storage.auto_backup_sd(true)
    end
    return true
end

function Storage.backup_path()
    local sd = type(plugin.sd_root) == "function" and plugin.sd_root() or "."
    return sd .. "/.plugins/VibraChart/backup.vcb"
end

function Storage.backup_exists()
    local f = io.open(Storage.backup_path(), "rb")
    if f then
        f:close()
        return true
    end
    return false
end

function Storage.auto_backup_sd(only_if_missing)
    if #State.ranked == 0 then return false end
    if only_if_missing and Storage.backup_exists() then return false end
    local ok, res = pcall(Storage.save_sd_backup)
    return ok and res == true
end

function Storage.save_sd_backup()
    local sd = type(plugin.sd_root) == "function" and plugin.sd_root() or "."
    local dir = sd .. "/.plugins/VibraChart"
    if type(plugin.mkdir) == "function" then
        plugin.mkdir(dir)
    end
    local path = Storage.backup_path()
    local tmp = path .. ".tmp"
    local f, err = io.open(tmp, "wb")
    if not f then return false, err or "cannot open file" end

    local meta_json = plugin.json_encode({
        v = State.version,
        settings = State.settings,
        stats = State.stats,
        insertion = State.insertion,
    })
    local ranks_tsv = Storage.encode_ranks_tsv()
    local edges_all = table.concat(Storage.encode_edges_shards(), "\n")

    local payload = "VIBRACHART_BACKUP_V1\n"
        .. "[META]\n" .. (meta_json or "{}") .. "\n"
        .. "[RANKS]\n" .. ranks_tsv .. "\n"
        .. "[EDGES]\n" .. edges_all .. "\n[END]\n"

    local ok, werr = f:write(payload)
    f:close()
    if not ok then
        os.remove(tmp)
        return false, werr or "write failed"
    end
    os.remove(path)
    local rok, rerr = os.rename(tmp, path)
    if not rok then
        os.remove(tmp)
        return false, rerr or "rename failed"
    end
    return true, path
end

function Storage.restore_sd_backup()
    local path = Storage.backup_path()
    local f = io.open(path, "rb")
    if not f then return false, "not_found" end
    local content = f:read("*a")
    f:close()
    if not content or not content:match("^VIBRACHART_BACKUP_V1\n") then
        return false, "invalid backup format"
    end
    local meta_str = content:match("\n%[META%]\n(.-)\n%[RANKS%]\n")
    local ranks_str = content:match("\n%[RANKS%]\n(.-)\n%[EDGES%]\n")
    local edges_str = content:match("\n%[EDGES%]\n(.-)\n%[END%]\n")
    if not meta_str or not ranks_str or not edges_str then
        return false, "corrupt backup sections"
    end
    local meta = plugin.json_decode(meta_str)
    if type(meta) ~= "table" then return false, "invalid meta json" end

    State.settings = default_settings()
    if type(meta.settings) == "table" then
        for k, v in pairs(meta.settings) do State.settings[k] = v end
    end
    State.stats = meta.stats or State.stats
    State.insertion = (type(meta.insertion) == "table" and meta.insertion.track_id) and meta.insertion or nil
    Storage.decode_ranks_tsv(ranks_str)
    State.edges = {}
    Storage.decode_edges_text(edges_str)
    Storage.save()
    return true, #State.ranked
end

function Storage.export_m3u()
    if not has_cap("filesystem.playlists") or type(plugin.playlist_create) ~= "function" then
        return false, "playlist API unavailable"
    end
    if #State.ranked == 0 then
        return false, "no ranked tracks"
    end

    -- Remove previous exported playlist with the same name so order is exact.
    local existing = plugin.playlist_list and plugin.playlist_list() or nil
    if existing then
        local target_suffix = "/" .. EXPORT_PLAYLIST_NAME .. ".m3u"
        for i = 1, #existing do
            local p = existing[i]
            if p:sub(-#target_suffix) == target_suffix then
                plugin.playlist_delete(p)
                break
            end
        end
    end

    local first_t = State.tracks[State.ranked[1]]
    if not first_t or not first_t.path or first_t.path == "" then
        return false, "missing track path"
    end
    local m3u_path, err = plugin.playlist_create(EXPORT_PLAYLIST_NAME, first_t.path)
    if not m3u_path then
        return false, err or "create failed"
    end
    local count = 1
    for i = 2, #State.ranked do
        local t = State.tracks[State.ranked[i]]
        if t and t.path and t.path ~= "" then
            if plugin.playlist_add(m3u_path, t.path) then
                count = count + 1
            end
        end
    end
    return true, count, EXPORT_PLAYLIST_NAME .. ".m3u"
end

function Storage.reset_all()
    State.tracks = {}
    State.path_to_id = {}
    State.ranked = {}
    State.unranked = {}
    State.excluded = {}
    State.archived = {}
    State.edges = {}
    State.insertion = nil
    State.stats = {
        total_duels = 0,
        conflicts_resolved = 0,
        last_calib_ts = 0,
        last_sync_ts = 0,
        last_tagcache_sig = "",
    }
    Runtime.session = nil
    Runtime.conflict = nil
    Runtime.undo_stack = {}
    Storage.save()
end

-- ============================================================================
-- SECTION 5: Playback Preview & Album Cover Loader
-- ============================================================================

local Playback = {}

function Playback.is_previewing(path)
    if not path or not Runtime.preview_path then return false end
    if Runtime.preview_path ~= path then return false end
    local cur = type(plugin.get_current_track_path) == "function" and plugin.get_current_track_path() or nil
    local playing = type(plugin.is_playing) == "function" and plugin.is_playing() or false
    return cur == path and playing
end

function Playback.toggle_preview(track_id, on_ui_refresh)
    local t = State.tracks[track_id]
    if not t or not t.path or t.path == "" then return end

    local cur = type(plugin.get_current_track_path) == "function" and plugin.get_current_track_path() or nil
    if cur == t.path and Runtime.preview_path == t.path then
        if type(plugin.toggle_pause) == "function" then
            plugin.toggle_pause()
        end
        if on_ui_refresh then on_ui_refresh() end
        return
    end

    Runtime.preview_path = t.path
    local pct = State.settings.preview_offset_pct or 0
    if pct > 0 then
        Runtime.preview_pending_seek = { path = t.path, pct = pct }
    else
        Runtime.preview_pending_seek = nil
    end

    if type(plugin.play_file) == "function" then
        if has_cap("playback.stay_on_screen") then
            plugin.play_file(t.path, { open_player = false })
        else
            plugin.play_file(t.path)
        end
    end
    if on_ui_refresh then on_ui_refresh() end
end

function Playback.stop_if_previewing()
    if not Runtime.preview_path then return end
    local cur = type(plugin.get_current_track_path) == "function" and plugin.get_current_track_path() or nil
    if cur == Runtime.preview_path and type(plugin.is_playing) == "function" and plugin.is_playing() then
        if type(plugin.toggle_pause) == "function" then
            plugin.toggle_pause()
        end
    end
    Runtime.preview_path = nil
    Runtime.preview_pending_seek = nil
end

local function request_cover(track_id, on_loaded)
    if not has_cap("library.album_cover") or type(plugin.library_album_cover_async) ~= "function" then
        return nil
    end
    local t = State.tracks[track_id]
    local num_id = t and tonumber(t.num_id or t.id) or nil
    if not num_id then return nil end

    local cached = Runtime.cover_cache[num_id]
    if cached ~= nil then
        return cached or nil
    end
    if Runtime.cover_pending[num_id] then return nil end

    Runtime.cover_pending[num_id] = true
    local ok = plugin.library_album_cover_async(num_id, 72, function(bmp_path)
        Runtime.cover_pending[num_id] = nil
        Runtime.cover_cache[num_id] = bmp_path or false
        if bmp_path and on_loaded then
            on_loaded(num_id, bmp_path)
        end
    end)
    if not ok then
        Runtime.cover_pending[num_id] = nil
    end
    return nil
end

-- ============================================================================
-- SECTION 6: UI Screens (Hub, Duel, Conflict Resolver, Settings)
-- ============================================================================

local UI = {}

-- Forward declarations
local show_hub
local show_duel_screen
local show_conflict_screen
local show_session_summary
local show_settings_screen
local show_edit_top_screen
local open_edit_top
local open_move_track_picker
local play_top_from

local function toast(msg, ms)
    if type(plugin.show_toast) == "function" then
        plugin.show_toast(utf8_truncate(msg, 150), ms or 3000)
    end
end

local function is_list_showing(handle)
    if not handle then return false end
    if type(plugin.is_list_showing) == "function" then
        return plugin.is_list_showing(handle)
    end
    return true
end

local function clear_refresh_watcher()
    if Runtime.refresh_timer and type(plugin.clear_interval) == "function" then
        plugin.clear_interval(Runtime.refresh_timer)
    end
    Runtime.refresh_timer = nil
end

-- Watches for a covered list screen (`target_handle_fn()`) to return to the
-- front (when user presses Back from show_order_editor or a child screen),
-- then invokes `on_visible()` once and clears itself.
local function watch_screen_return(target_handle_fn, on_visible)
    clear_refresh_watcher()
    if type(plugin.set_interval) ~= "function" then return end
    local ticks = 0
    Runtime.refresh_timer = plugin.set_interval(1, function()
        ticks = ticks + 1
        local h = target_handle_fn()
        if h and is_list_showing(h) then
            clear_refresh_watcher()
            on_visible()
        elseif ticks >= 90 then
            clear_refresh_watcher()
        end
    end)
end

-- Runs sync with Top Rated (or configured .m3u playlist), chunking asynchronously
-- when the database is large (> 4000 songs) to respect the 2s Lua budget.
function UI.run_sync(interactive, on_complete)
    if Runtime.scan_job then
        if interactive then toast(tr("Already scanning library")) end
        return
    end

    -- Mode 1: Playlist source
    if State.settings.source_mode == "playlist" and State.settings.source_playlist ~= "" then
        local songs, err = Tagcache.load_playlist_songs(State.settings.source_playlist)
        if not songs then
            if interactive then toast(trf("Database read failed: %s", tostring(err))) end
            if on_complete then on_complete(nil, err) end
            return
        end
        local res = Engine.sync_source_songs(songs, "m3u:" .. State.settings.source_playlist)
        Storage.save()
        if on_complete then on_complete(res) end
        return
    end

    -- Mode 2: Official future API (if firmware advertises library.ratings)
    if has_cap("library.ratings") and type(plugin.library_get_top_rated) == "function" then
        local rows = plugin.library_get_top_rated(State.settings.min_stars)
        if type(rows) == "table" then
            local songs = {}
            for i = 1, #rows do
                local r = rows[i]
                songs[#songs + 1] = {
                    id = tostring(r.id),
                    num_id = r.id,
                    path = r.path or "",
                    title = r.title or "",
                    artist = r.artist or "",
                    album = r.album or "",
                    stars = r.stars or r.rating or State.settings.min_stars,
                }
            end
            local res = Engine.sync_source_songs(songs, "api:" .. #songs)
            Storage.save()
            if on_complete then on_complete(res) end
            return
        end
    end

    -- Mode 3: Stock CompásOS v1.3.0 read-only tagcache index reader
    local info, err = Tagcache.locate_master_file()
    if not info then
        if interactive then toast(trf("Database read failed: %s", tostring(err))) end
        if on_complete then on_complete(nil, err) end
        return
    end

    local min_stars = State.settings.min_stars or 3

    -- Fast synchronous path for libraries up to 4000 tracks (< 15 ms).
    if info.entry_count <= SYNC_THRESHOLD_SLOTS then
        local f, ferr = io.open(info.path, "rb")
        if not f then
            if interactive then toast(trf("Database read failed: %s", tostring(ferr))) end
            if on_complete then on_complete(nil, ferr) end
            return
        end
        local hits = {}
        local ok = Tagcache.scan_chunk(f, 0, info.entry_count - 1, min_stars, hits)
        f:close()
        if not ok then
            if interactive then toast(trf("Database read failed: %s", "read error")) end
            if on_complete then on_complete(nil, "read error") end
            return
        end
        local songs = Tagcache.resolve_hits(hits)
        local res = Engine.sync_source_songs(songs, info.sig)
        Storage.save()
        if on_complete then on_complete(res) end
        return
    end

    -- Large library (> 4000 tracks): chunked scan via 1s interval + progress card.
    local prog_handle = nil
    if has_cap("ui.progress") and type(plugin.show_progress) == "function" then
        prog_handle = plugin.show_progress(tr("VibraChart"), tr("Scanning Top Rated library..."), 0)
    elseif interactive then
        toast(tr("Scanning Top Rated library..."))
    end

    local job = {
        path = info.path,
        sig = info.sig,
        total = info.entry_count,
        cursor = 0,
        hits = {},
        min_stars = min_stars,
        prog_handle = prog_handle,
        timer = nil,
        on_complete = on_complete,
    }
    Runtime.scan_job = job

    local function finish_job(ok, fail_err)
        if job.timer and type(plugin.clear_interval) == "function" then
            plugin.clear_interval(job.timer)
        end
        if job.prog_handle and type(plugin.close_progress) == "function" then
            plugin.close_progress(job.prog_handle)
        end
        Runtime.scan_job = nil
        if not ok then
            if interactive then toast(trf("Database read failed: %s", tostring(fail_err))) end
            if job.on_complete then job.on_complete(nil, fail_err) end
            return
        end
        local songs = Tagcache.resolve_hits(job.hits)
        local res = Engine.sync_source_songs(songs, job.sig)
        Storage.save()
        if job.on_complete then job.on_complete(res) end
    end

    local function step_job()
        local f = io.open(job.path, "rb")
        if not f then
            finish_job(false, "cannot open index")
            return
        end
        local end_slot = math.min(job.total - 1, job.cursor + ASYNC_CHUNK_SLOTS - 1)
        local ok = Tagcache.scan_chunk(f, job.cursor, end_slot, job.min_stars, job.hits)
        f:close()
        if not ok then
            finish_job(false, "chunk read error")
            return
        end
        job.cursor = end_slot + 1
        if job.prog_handle and type(plugin.update_progress) == "function" then
            local frac = job.total > 0 and (job.cursor / job.total) or 1.0
            plugin.update_progress(job.prog_handle,
                trf("Scanned %d / %d tracks...", job.cursor, job.total),
                clamp(frac, 0.0, 1.0))
        end
        if job.cursor >= job.total then
            finish_job(true)
        end
    end

    -- Run first chunk immediately for snappy feedback.
    step_job()
    if Runtime.scan_job == job and type(plugin.set_interval) == "function" then
        job.timer = plugin.set_interval(1, step_job)
    elseif Runtime.scan_job == job then
        while Runtime.scan_job == job do step_job() end
    end
end

-- Starts a ranking or calibration session and opens the duel screen.
local function start_session(opts)
    Runtime.undo_stack = {}
    Runtime.session = {
        mode = opts.mode or "build",      -- "build" | "calibrate"
        limit = opts.limit,               -- optional comparison budget
        stop_after_one_track = opts.stop_after_one_track == true,
        done = 0,
        confirmed = 0,
        changed = 0,
        tracks_inserted = 0,
        tracks_target = #State.unranked,
        est_total = opts.limit or Engine.estimate_comparisons_for_new(#State.ranked, #State.unranked, State.insertion),
        asked_pairs = {},
        seen_counts = {},
        zone_counts = {},
        pending_verify = nil,
        current_pair = nil,
    }

    local pair = Engine.next_pair(Runtime.session)
    if not pair then
        Storage.save()
        if Runtime.session.mode == "build" then
            toast(trf("Top built! %d tracks • Confidence %d%%", #State.ranked, Engine.compute_confidence()))
        else
            toast(tr("Need at least 3 ranked tracks to calibrate"))
        end
        Runtime.session = nil
        show_hub(true)
        return
    end
    -- Keep Hub fresh when the user later presses Back out of the duel screen.
    if Runtime.hub_handle then
        watch_screen_return(function() return Runtime.hub_handle end, function()
            Playback.stop_if_previewing()
            show_hub(true, false)
        end)
    end
    show_duel_screen(Runtime.duel_handle ~= nil and is_list_showing(Runtime.duel_handle))
end

local function offer_build_session()
    local rem = #State.unranked
    if rem == 0 and not State.insertion then
        toast(tr("All tracks are already ranked!"))
        return
    end
    local est_all = Engine.estimate_comparisons_for_new(#State.ranked, rem, State.insertion)
    local est_one = Engine.estimate_comparisons_for_new(#State.ranked, 1, State.insertion)

    -- If total work is small (<= 20 duels), jump straight in without extra dialog!
    if est_all <= 20 or not has_cap("ui.menu") or type(plugin.show_menu) ~= "function" then
        start_session({ mode = "build" })
        return
    end

    local batch = State.settings.calib_count or 15
    local menu_items = {
        trf("Rank 1 track (~%d duels)", math.max(1, est_one)),
        trf("Quick session (%d duels)", batch),
        trf("Rank all (%d tracks, ~%d duels)", rem, est_all),
    }
    plugin.show_menu(tr("Choose session length"), menu_items, function(idx)
        if idx == 1 then
            start_session({ mode = "build", stop_after_one_track = true })
        elseif idx == 2 then
            start_session({ mode = "build", limit = batch })
        elseif idx == 3 then
            start_session({ mode = "build" })
        end
    end)
end

-- ---- Step-by-step fallback order picker (for > 24 tracks or without show_order_editor) ----

local function open_step_order_picker(remaining, chosen, on_done)
    if #remaining <= 1 then
        if #remaining == 1 then chosen[#chosen + 1] = remaining[1] end
        on_done(chosen)
        return
    end
    local total = #remaining + #chosen
    local title = trf("Pick #%d of %d (best remaining)", #chosen + 1, total)
    local rows = {}
    for i = 1, #remaining do
        rows[i] = utf8_truncate(track_short_label(remaining[i], 140), 150)
    end
    local opts = { reset_scroll = true }
    if Runtime.picker_handle and is_list_showing(Runtime.picker_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.picker_handle
    end
    Runtime.picker_handle = plugin.show_list(title, rows, function(idx)
        local picked = remaining[idx]
        if not picked then return end
        local next_rem = {}
        for i = 1, #remaining do
            if i ~= idx then next_rem[#next_rem + 1] = remaining[i] end
        end
        chosen[#chosen + 1] = picked
        open_step_order_picker(next_rem, chosen, on_done)
    end, opts)
end

-- ---- Conflict / Uncertainty Resolution Screen (A > B > C > A) --------------

local function format_cycle_summary(cycle)
    local names = {}
    for i = 1, #cycle do
        names[#names + 1] = utf8_truncate(track_title(cycle[i]), 24)
    end
    return table.concat(names, " > ")
end

local function open_order_editor_for_ids(title, ids, on_changed)
    if has_cap("ui.order_editor") and type(plugin.show_order_editor) == "function"
        and #ids >= 1 and #ids <= MAX_ORDER_EDITOR_ITEMS
    then
        local items = {}
        for i = 1, #ids do
            local id = ids[i]
            local t = State.tracks[id]
            local st = stars_str(t and t.stars or 0)
            local lbl = track_short_label(id, 98) .. " [" .. st .. "]"
            items[i] = {
                key = tostring(id),
                label = utf8_truncate(lbl, 118),
                visible = true,
            }
        end
        plugin.show_order_editor(utf8_truncate(title, 120), items, function(updated)
            local ordered = {}
            for i = 1, #updated do
                ordered[i] = updated[i].key
            end
            on_changed(ordered)
        end)
        return true
    end
    return false
end

show_session_summary = function(summary_text)
    local ranked_n = #State.ranked
    local unranked_n = #State.unranked
    local calib_len = State.settings.calib_count or 15
    local wrap_ok = has_cap("ui.list_wrap")

    local rows = {}
    local actions = {}

    rows[#rows + 1] = {
        label = utf8_truncate(summary_text, wrap_ok and 480 or 150),
        wrap = wrap_ok or nil,
        text_size = "small",
    }
    actions[#actions + 1] = function()
        toast(tr("Press Back to return to your updated Top"))
    end

    if ranked_n > 0 then
        rows[#rows + 1] = { label = tr("Play Top from #1") }
        actions[#actions + 1] = function() play_top_from(1) end
    end

    if unranked_n > 0 or State.insertion ~= nil then
        rows[#rows + 1] = { label = trf("Continue ranking (%d tracks left)", unranked_n) }
        actions[#actions + 1] = function()
            offer_build_session()
        end
    elseif ranked_n >= 3 then
        rows[#rows + 1] = { label = trf("Start another calibration (%d duels)", calib_len) }
        actions[#actions + 1] = function()
            start_session({ mode = "calibrate", limit = calib_len })
        end
    end

    rows[#rows + 1] = {
        label = tr("Press Back to return to your updated Top"),
        text_size = "small",
    }
    actions[#actions + 1] = function()
        toast(tr("Press Back to return to your updated Top"))
    end

    local opts = { reset_scroll = true }
    if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.duel_handle
    end
    Runtime.duel_handle = plugin.show_list(tr("Session complete"), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)

    -- Refresh Hub automatically as soon as user presses Back.
    if Runtime.hub_handle then
        watch_screen_return(function() return Runtime.hub_handle end, function()
            show_hub(true, false)
        end)
    end
end

show_conflict_screen = function(in_place)
    local c = Runtime.conflict
    if not c then return end

    local title = trf("Uncertainty detected (%d tracks)", #c.nodes)
    local rows = {}
    local actions = {}

    local wrap_ok = has_cap("ui.list_wrap")
    rows[#rows + 1] = {
        label = utf8_truncate(trf("Conflict: %s. Reorder these tracks from best to worst.",
            format_cycle_summary(c.cycle)), wrap_ok and 480 or 150),
        wrap = wrap_ok or nil,
        text_size = "small",
    }
    actions[#actions + 1] = function()
        toast(tr("Drag grip on the left, then press Back"))
    end

    local use_native_editor = has_cap("ui.order_editor")
        and type(plugin.show_order_editor) == "function"
        and #c.nodes <= MAX_ORDER_EDITOR_ITEMS

    rows[#rows + 1] = {
        label = use_native_editor
            and tr("Reorder tracks (drag & drop)...")
            or tr("Reorder tracks (step by step)..."),
        text_size = "medium",
    }
    actions[#actions + 1] = function()
        if use_native_editor then
            open_order_editor_for_ids(tr("Manual order"), c.proposed, function(ordered)
                c.proposed = ordered
                toast(tr("Order updated — tap Apply"), 2000)
            end)
            -- Auto-refresh conflict screen in-place when user presses Back from order editor!
            watch_screen_return(function() return Runtime.duel_handle end, function()
                if Runtime.conflict then show_conflict_screen(true) end
            end)
        else
            Runtime.picker_handle = nil
            open_step_order_picker(copy_array(c.proposed), {}, function(ordered)
                c.proposed = ordered
                Runtime.picker_handle = nil
                show_conflict_screen(false)
            end)
        end
    end

    rows[#rows + 1] = {
        label = tr("✓ Apply order & continue"),
        text_size = "medium",
    }
    actions[#actions + 1] = function()
        Playback.stop_if_previewing()
        Engine.apply_manual_order(c.proposed)
        State.stats.conflicts_resolved = (State.stats.conflicts_resolved or 0) + 1
        if Runtime.session then
            Runtime.session.changed = (Runtime.session.changed or 0) + 1
        end
        Runtime.conflict = nil
        Runtime.conflict_handle = nil
        Storage.save()
        Storage.auto_backup_sd(false)
        toast(tr("Conflict resolved!"))

        if Runtime.session then
            local next_p = Engine.next_pair(Runtime.session)
            if next_p then
                show_duel_screen(true)
            else
                local s = Runtime.session
                Runtime.session = nil
                local summary
                if s.mode == "calibrate" then
                    State.stats.last_calib_ts = now_ts()
                    Storage.save()
                    summary = trf("Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)",
                        s.done, s.confirmed, s.changed, Engine.compute_confidence())
                elseif #State.unranked == 0 and not State.insertion then
                    summary = trf("Top built! %d tracks • Confidence %d%%",
                        #State.ranked, Engine.compute_confidence())
                else
                    summary = trf("Session paused: %d duels done, %d tracks left",
                        s.done, #State.unranked)
                end
                show_session_summary(summary)
            end
        else
            show_hub(false)
        end
    end

    -- Previewable list of the proposed order so user can listen & verify!
    for i = 1, #c.proposed do
        local id = c.proposed[i]
        local t = State.tracks[id]
        local icon = request_cover(id, function()
            if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and Runtime.conflict then
                show_conflict_screen(true)
            end
        end)
        local playing = t and Playback.is_previewing(t.path)
        local prefix = playing and "⏸ " or "▶ "
        rows[#rows + 1] = {
            label = utf8_truncate(string.format("%s#%d  %s [%s]",
                prefix, i, track_short_label(id, 95), stars_str(t and t.stars or 0)), 150),
            icon = icon,
        }
        actions[#actions + 1] = function()
            Playback.toggle_preview(id, function()
                if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and Runtime.conflict then
                    show_conflict_screen(true)
                end
            end)
        end
    end

    local opts = { reset_scroll = not in_place }
    if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.duel_handle
    end
    Runtime.duel_handle = plugin.show_list(title, rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)
    Runtime.conflict_handle = Runtime.duel_handle
end

-- ---- Duel / Comparison Screen (A vs B) -------------------------------------

local function format_track_card(side_tag, id)
    local t = State.tracks[id]
    local title = track_title(id)
    local artist = track_artist(id)
    local album = (t and t.album and t.album ~= "") and (" — " .. t.album) or ""
    local st = stars_str(t and t.stars or 0)
    if has_cap("ui.list_wrap") then
        return utf8_truncate(string.format("%s  %s\n%s%s  [%s]", side_tag, title, artist, album, st), 480)
    end
    return utf8_truncate(string.format("%s %s — %s [%s]", side_tag, title, artist, st), 150)
end

show_duel_screen = function(in_place)
    local s = Runtime.session
    if not s or not s.current_pair then
        show_hub(false)
        return
    end
    local p = s.current_pair
    Runtime.duel_token = Runtime.duel_token + 1
    local my_token = Runtime.duel_token

    local title
    if p.kind == "verify" then
        title = tr("Verify • Checking position")
    elseif s.mode == "calibrate" then
        title = trf("Calibration • %d/%d", s.done + 1, s.limit or (State.settings.calib_count or 15))
    elseif s.limit then
        title = trf("Duel • %d/%d", s.done + 1, s.limit)
    else
        local rem = Engine.estimate_comparisons_for_new(#State.ranked, #State.unranked, State.insertion)
        if s.tracks_target > 0 then
            local cur_track_num = math.min(s.tracks_target, (s.tracks_inserted or 0) + 1)
            title = trf("Duel • %d/%d (Track %d/%d)", s.done + 1, math.max(s.done + 1, s.done + rem), cur_track_num, s.tracks_target)
        else
            title = trf("Duel • Step %d (~%d left)", s.done + 1, rem)
        end
    end

    local function on_cover_ready()
        if my_token == Runtime.duel_token and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) then
            show_duel_screen(true)
        end
    end

    local icon_a = request_cover(p.a, on_cover_ready)
    local icon_b = request_cover(p.b, on_cover_ready)
    local ta = State.tracks[p.a]
    local tb = State.tracks[p.b]
    local wrap_ok = has_cap("ui.list_wrap")

    local rows = {}
    local actions = {}

    -- Row 1: Track A (tap = A wins; hold = preview A)
    rows[#rows + 1] = {
        label = format_track_card("▲ A:", p.a),
        icon = icon_a,
        wrap = wrap_ok or nil,
    }
    actions[#actions + 1] = "pick_a"

    -- Row 2: Track B (tap = B wins; hold = preview B)
    rows[#rows + 1] = {
        label = format_track_card("▼ B:", p.b),
        icon = icon_b,
        wrap = wrap_ok or nil,
    }
    actions[#actions + 1] = "pick_b"

    -- Row 3: Preview A
    rows[#rows + 1] = {
        label = (ta and Playback.is_previewing(ta.path)) and tr("⏸ Pause A") or tr("▶ Preview A (or hold track A)"),
        text_size = "small",
    }
    actions[#actions + 1] = "preview_a"

    -- Row 4: Preview B
    rows[#rows + 1] = {
        label = (tb and Playback.is_previewing(tb.path)) and tr("⏸ Pause B") or tr("▶ Preview B (or hold track B)"),
        text_size = "small",
    }
    actions[#actions + 1] = "preview_b"

    -- Row 5: Undo (only when available)
    if #Runtime.undo_stack > 0 then
        rows[#rows + 1] = {
            label = tr("↶ Undo last answer"),
            text_size = "small",
        }
        actions[#actions + 1] = "undo"
    end

    -- Row 6: Defer track / Skip pair
    rows[#rows + 1] = {
        label = (p.kind == "insert") and tr("⏭ Defer this track for later") or tr("⏭ Skip this pair"),
        text_size = "small",
    }
    actions[#actions + 1] = "skip"

    -- Row 7: Pause & Save
    rows[#rows + 1] = {
        label = tr("⏹ Pause & save progress"),
        text_size = "small",
    }
    actions[#actions + 1] = "pause"

    local function handle_pick(side)
        local res = Engine.submit_answer(s, side)
        Storage.save()

        if res.status == "conflict" and res.conflict then
            Runtime.conflict = res.conflict
            show_conflict_screen(false)
            return
        end

        if res.placed then
            toast(trf("Placed #%d: %s", res.placed.pos, utf8_truncate(track_title(res.placed.id), 40)), 1800)
        elseif res.swapped then
            toast(trf("Swapped #%d ↔ #%d", res.swapped[1], res.swapped[2]), 1800)
        end

        local next_p = Engine.next_pair(s)
        if not next_p then
            Playback.stop_if_previewing()
            local summary
            if s.mode == "calibrate" then
                State.stats.last_calib_ts = now_ts()
                Storage.save()
                Storage.auto_backup_sd(false)
                summary = trf("Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)",
                    s.done, s.confirmed, s.changed, Engine.compute_confidence())
            elseif #State.unranked == 0 and not State.insertion then
                Storage.save()
                Storage.auto_backup_sd(false)
                summary = trf("Top built! %d tracks • Confidence %d%%",
                    #State.ranked, Engine.compute_confidence())
            else
                Storage.save()
                Storage.auto_backup_sd(false)
                summary = trf("Session paused: %d duels done, %d tracks left",
                    s.done, #State.unranked)
            end
            Runtime.session = nil
            show_session_summary(summary)
            return
        end

        show_duel_screen(true)
    end

    local function on_select(idx)
        local act = actions[idx]
        if act == "pick_a" then
            handle_pick("a")
        elseif act == "pick_b" then
            handle_pick("b")
        elseif act == "preview_a" then
            Playback.toggle_preview(p.a, function()
                if my_token == Runtime.duel_token and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) then
                    show_duel_screen(true)
                end
            end)
        elseif act == "preview_b" then
            Playback.toggle_preview(p.b, function()
                if my_token == Runtime.duel_token and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) then
                    show_duel_screen(true)
                end
            end)
        elseif act == "undo" then
            local snap = table.remove(Runtime.undo_stack)
            if snap then
                Engine.restore_undo_snapshot(snap)
                Storage.save()
                toast(tr("Last answer undone"), 1600)
                show_duel_screen(true)
            end
        elseif act == "skip" then
            if p.kind == "insert" and State.insertion then
                -- Move current track to back of unranked queue.
                local tid = State.insertion.track_id
                State.insertion = nil
                for i = 1, #State.unranked do
                    if State.unranked[i] == tid then
                        table.remove(State.unranked, i)
                        State.unranked[#State.unranked + 1] = tid
                        break
                    end
                end
                Storage.save()
                toast(tr("Track deferred"), 1600)
            elseif p.kind == "calibrate" and s.asked_pairs then
                s.asked_pairs[pair_key(p.a, p.b)] = true
            end
            s.current_pair = nil
            local next_p = Engine.next_pair(s)
            if next_p then
                show_duel_screen(true)
            else
                local done_n = s.done or 0
                Runtime.session = nil
                show_session_summary(trf("Session paused: %d duels done, %d tracks left", done_n, #State.unranked))
            end
        elseif act == "pause" then
            Playback.stop_if_previewing()
            Storage.save()
            Storage.auto_backup_sd(false)
            toast(tr("Progress saved"), 2000)
            local done_n = s.done or 0
            Runtime.session = nil
            show_session_summary(trf("Session paused: %d duels done, %d tracks left", done_n, #State.unranked))
        end
    end

    local opts = { reset_scroll = true }
    if in_place and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.duel_handle
    end
    if has_cap("ui.list_hold") then
        opts.on_hold = function(idx)
            local act = actions[idx]
            if act == "pick_a" then
                Playback.toggle_preview(p.a, function()
                    if my_token == Runtime.duel_token and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) then
                        show_duel_screen(true)
                    end
                end)
            elseif act == "pick_b" then
                Playback.toggle_preview(p.b, function()
                    if my_token == Runtime.duel_token and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) then
                        show_duel_screen(true)
                    end
                end)
            end
        end
    end

    Runtime.duel_handle = plugin.show_list(utf8_truncate(title, 120), rows, on_select, opts)
end

-- ---- Track Detail / History & Local Fine-Tune ------------------------------

local function show_track_history(track_id)
    local t = State.tracks[track_id]
    if not t then return end
    local rm = make_rank_map(State.ranked)
    local rank = rm[track_id] or 0

    local lines = {
        track_title(track_id),
        track_artist(track_id) .. ((t.album and t.album ~= "") and (" — " .. t.album) or ""),
        "",
        trf("Rank: #%d of %d  |  Stars: %s", rank, #State.ranked, stars_str(t.stars)),
        trf("Wins: %d  |  Losses: %d  |  Score: %d", t.wins or 0, t.losses or 0, t.elo or 1500),
        "",
    }

    local comps = {}
    for _, e in pairs(State.edges) do
        if e.w == track_id or e.l == track_id then
            comps[#comps + 1] = e
        end
    end
    table.sort(comps, function(a, b) return (a.ts or 0) > (b.ts or 0) end)

    lines[#lines + 1] = trf("Direct comparisons (%d):", #comps)
    if #comps == 0 then
        lines[#lines + 1] = tr("No direct comparisons recorded yet.")
    else
        for i = 1, math.min(#comps, 80) do
            local e = comps[i]
            local won = (e.w == track_id)
            local opp = won and e.l or e.w
            local verb = won and tr("beat") or tr("lost to")
            local tag = tr(e.kind == "calibrate" and "calib" or e.kind or "insert")
            lines[#lines + 1] = string.format("• %s %s (%s)", verb, track_short_label(opp, 60), tag)
        end
    end

    if type(plugin.show_text_view) == "function" then
        plugin.show_text_view(tr("Track Stats"), table.concat(lines, "\n"))
    else
        toast(trf("Rank: #%d of %d  |  Stars: %s", rank, #State.ranked, stars_str(t.stars)))
    end
end

local function centered_drag_range(rank_idx)
    local n = #State.ranked
    if n <= 0 then return 1, 0 end
    if n <= MAX_ORDER_EDITOR_ITEMS then return 1, n end
    local half = math.floor((MAX_ORDER_EDITOR_ITEMS - 1) / 2)
    local lo = rank_idx - half
    local hi = lo + MAX_ORDER_EDITOR_ITEMS - 1
    if lo < 1 then
        lo = 1
        hi = MAX_ORDER_EDITOR_ITEMS
    elseif hi > n then
        hi = n
        lo = math.max(1, n - MAX_ORDER_EDITOR_ITEMS + 1)
    end
    return lo, hi
end

local function compute_edit_windows(n)
    local windows = {}
    if n < 2 then return windows end
    if n <= MAX_ORDER_EDITOR_ITEMS then
        windows[1] = { lo = 1, hi = n }
        return windows
    end
    local step = MAX_ORDER_EDITOR_ITEMS - 4 -- 20-track step with 4-track overlap across boundaries
    local lo = 1
    while lo <= n do
        local hi = math.min(n, lo + MAX_ORDER_EDITOR_ITEMS - 1)
        windows[#windows + 1] = { lo = lo, hi = hi }
        if hi >= n then break end
        lo = lo + step
    end
    return windows
end

local function arm_hub_refresh_on_return()
    if Runtime.hub_handle then
        watch_screen_return(function() return Runtime.hub_handle end, function()
            show_hub(true, false)
        end)
    end
end

local function drag_edit_window(lo, hi, return_target)
    local n = #State.ranked
    if n < 2 then
        toast(tr("Need at least 2 ranked tracks to edit"))
        return
    end
    lo = clamp(lo, 1, n)
    hi = clamp(hi, lo, math.min(n, lo + MAX_ORDER_EDITOR_ITEMS - 1))
    if hi <= lo then return end

    local ids = {}
    for i = lo, hi do ids[#ids + 1] = State.ranked[i] end

    local title = trf("Edit Top #%d–#%d", lo, hi)
    local opened = open_order_editor_for_ids(title, ids, function(ordered)
        if Engine.apply_manual_slice_order(lo, hi, ordered) then
            Storage.save()
            Storage.auto_backup_sd(false)
            toast(tr("Order updated"), 1500)
        end
    end)
    if opened then
        if return_target == "move" and Runtime.move_handle then
            watch_screen_return(function() return Runtime.move_handle end, function()
                open_move_track_picker(Runtime.move_page, true)
            end)
        elseif return_target == "editor" and Runtime.editor_handle then
            watch_screen_return(function() return Runtime.editor_handle end, function()
                show_edit_top_screen(true)
            end)
        else
            arm_hub_refresh_on_return()
        end
    else
        Runtime.picker_handle = nil
        open_step_order_picker(copy_array(ids), {}, function(ordered)
            if Engine.apply_manual_slice_order(lo, hi, ordered) then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(tr("Order updated"), 1500)
            end
            Runtime.picker_handle = nil
            if return_target == "move" then
                open_move_track_picker(Runtime.move_page, false)
            elseif return_target == "editor" then
                show_edit_top_screen(false)
            else
                show_hub(false)
            end
        end)
    end
end

local function open_move_destination_picker(track_id, page, in_place, return_target)
    local n = #State.ranked
    if n < 2 then return end
    local rm = make_rank_map(State.ranked)
    local cur_rank = rm[track_id]
    if not cur_rank then return end

    local total_pages = math.max(1, math.ceil(n / PAGE_SIZE))
    page = clamp(page or math.ceil(cur_rank / PAGE_SIZE), 1, total_pages)
    local page_start = (page - 1) * PAGE_SIZE + 1
    local page_end = math.min(n, page * PAGE_SIZE)

    local rows = {}
    local actions = {}

    if page > 1 then
        local prev_start = (page - 2) * PAGE_SIZE + 1
        local prev_end = (page - 1) * PAGE_SIZE
        rows[#rows + 1] = {
            label = trf("← Previous page (%d–%d)", prev_start, prev_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_destination_picker(track_id, page - 1, true, return_target)
        end
    end

    for i = page_start, page_end do
        local id = State.ranked[i]
        local marker = (id == track_id) and "● " or ""
        rows[#rows + 1] = {
            label = utf8_truncate(string.format("%s#%d  %s", marker, i, track_short_label(id, 110)), 150),
        }
        actions[#actions + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, i)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d → #%d", old_r, new_r), 2000)
            end
            open_move_destination_picker(track_id, math.ceil((new_r or i) / PAGE_SIZE), true, return_target)
        end
    end

    if page < total_pages then
        local next_start = page * PAGE_SIZE + 1
        local next_end = math.min(n, (page + 1) * PAGE_SIZE)
        rows[#rows + 1] = {
            label = trf("→ Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_destination_picker(track_id, page + 1, true, return_target)
        end
    end

    local title = trf("Move \"%s\" to which rank?", utf8_truncate(track_title(track_id), 45))
    if total_pages > 1 then
        title = title .. " • " .. trf("Page %d/%d", page, total_pages)
    end

    local opts = { reset_scroll = true }
    if in_place and Runtime.move_handle and is_list_showing(Runtime.move_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.move_handle
    end
    Runtime.move_handle = plugin.show_list(utf8_truncate(title, 120), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)

    if return_target == "editor" and Runtime.editor_handle then
        watch_screen_return(function() return Runtime.editor_handle end, function()
            show_edit_top_screen(true)
        end)
    else
        arm_hub_refresh_on_return()
    end
end

local function open_move_track_actions(track_id, return_target)
    local n = #State.ranked
    local rm = make_rank_map(State.ranked)
    local rank_idx = rm[track_id]
    if not rank_idx or n < 2 then return end

    local lo, hi = centered_drag_range(rank_idx)
    local items = {}
    local cbs = {}

    local function refresh_after_direct_move()
        if Runtime.move_handle and is_list_showing(Runtime.move_handle) then
            open_move_track_picker(Runtime.move_page, true)
        elseif Runtime.editor_handle and is_list_showing(Runtime.editor_handle) then
            show_edit_top_screen(true)
        elseif Runtime.hub_handle and is_list_showing(Runtime.hub_handle) then
            show_hub(true, false)
        end
    end

    if return_target ~= "hub_menu" then
        items[#items + 1] = trf("↕ Drag nearby (#%d–#%d)", lo, hi)
        cbs[#cbs + 1] = function()
            local drag_ret = (Runtime.move_handle and is_list_showing(Runtime.move_handle)) and "move"
                or (return_target == "editor" and "editor" or "hub")
            drag_edit_window(lo, hi, drag_ret)
        end
    end

    if rank_idx > 1 then
        items[#items + 1] = tr("⬆ Move to #1 (top)")
        cbs[#cbs + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, 1)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d → #%d", old_r, new_r), 2000)
                refresh_after_direct_move()
            end
        end
    end

    if rank_idx < n then
        items[#items + 1] = trf("⬇ Move to #%d (bottom)", n)
        cbs[#cbs + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, n)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d → #%d", old_r, new_r), 2000)
                refresh_after_direct_move()
            end
        end
    end

    items[#items + 1] = tr("📍 Pick exact rank in Top...")
    cbs[#cbs + 1] = function()
        local replace_move = Runtime.move_handle ~= nil and is_list_showing(Runtime.move_handle)
        open_move_destination_picker(track_id, math.ceil(rank_idx / PAGE_SIZE), replace_move,
            return_target == "editor" and "editor" or "hub")
    end

    local title = utf8_truncate(trf("Move #%d: %s", rank_idx, track_title(track_id)), 100)
    if has_cap("ui.menu") and type(plugin.show_menu) == "function" then
        plugin.show_menu(title, items, function(choice)
            local fn = cbs[choice]
            if fn then fn() end
        end)
    else
        open_move_destination_picker(track_id, math.ceil(rank_idx / PAGE_SIZE), false,
            return_target == "editor" and "editor" or "hub")
    end
end

open_move_track_picker = function(page, in_place)
    local n = #State.ranked
    if n < 2 then return end
    local total_pages = math.max(1, math.ceil(n / PAGE_SIZE))
    Runtime.move_page = clamp(page or Runtime.move_page or 1, 1, total_pages)
    local page_start = (Runtime.move_page - 1) * PAGE_SIZE + 1
    local page_end = math.min(n, Runtime.move_page * PAGE_SIZE)

    local rows = {}
    local actions = {}

    if Runtime.move_page > 1 then
        local prev_start = (Runtime.move_page - 2) * PAGE_SIZE + 1
        local prev_end = (Runtime.move_page - 1) * PAGE_SIZE
        rows[#rows + 1] = {
            label = trf("← Previous page (%d–%d)", prev_start, prev_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_track_picker(Runtime.move_page - 1, true)
        end
    end

    for i = page_start, page_end do
        local id = State.ranked[i]
        local t = State.tracks[id]
        rows[#rows + 1] = {
            label = utf8_truncate(string.format("#%d  %s  [%s]",
                i, track_short_label(id, 105), stars_str(t and t.stars or 0)), 150),
        }
        actions[#actions + 1] = function()
            open_move_track_actions(id, "editor")
        end
    end

    if Runtime.move_page < total_pages then
        local next_start = Runtime.move_page * PAGE_SIZE + 1
        local next_end = math.min(n, (Runtime.move_page + 1) * PAGE_SIZE)
        rows[#rows + 1] = {
            label = trf("→ Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_track_picker(Runtime.move_page + 1, true)
        end
    end

    local title = tr("Pick track to move")
    if total_pages > 1 then
        title = title .. " • " .. trf("Page %d/%d", Runtime.move_page, total_pages)
    end

    local opts = { reset_scroll = true }
    if in_place and Runtime.move_handle and is_list_showing(Runtime.move_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.move_handle
    end
    Runtime.move_handle = plugin.show_list(utf8_truncate(title, 120), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)

    if Runtime.editor_handle then
        watch_screen_return(function() return Runtime.editor_handle end, function()
            show_edit_top_screen(true)
        end)
    else
        arm_hub_refresh_on_return()
    end
end

show_edit_top_screen = function(in_place)
    local n = #State.ranked
    if n < 2 then
        toast(tr("Need at least 2 ranked tracks to edit"))
        return
    end

    local rows = {}
    local actions = {}

    rows[#rows + 1] = { label = tr("↗ Move a track to any position...") }
    actions[#actions + 1] = function()
        Runtime.move_handle = nil
        open_move_track_picker(1, false)
    end

    local windows = compute_edit_windows(n)
    for i = 1, #windows do
        local w = windows[i]
        local first_title = utf8_truncate(track_title(State.ranked[w.lo]), 34)
        local last_title = utf8_truncate(track_title(State.ranked[w.hi]), 34)
        rows[#rows + 1] = {
            label = utf8_truncate(trf("↕ #%d–#%d  •  %s … %s", w.lo, w.hi, first_title, last_title), 150),
        }
        actions[#actions + 1] = function()
            drag_edit_window(w.lo, w.hi, "editor")
        end
    end

    local opts = { reset_scroll = not in_place }
    if in_place and Runtime.editor_handle and is_list_showing(Runtime.editor_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.editor_handle
    end
    Runtime.editor_handle = plugin.show_list(tr("Edit Top"), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)

    arm_hub_refresh_on_return()
end

open_edit_top = function()
    local n = #State.ranked
    if n < 2 then
        toast(tr("Need at least 2 ranked tracks to edit"))
        return
    end
    if n <= MAX_ORDER_EDITOR_ITEMS and has_cap("ui.order_editor") and type(plugin.show_order_editor) == "function" then
        drag_edit_window(1, n, "hub")
        return
    end
    Runtime.editor_handle = nil
    show_edit_top_screen(false)
end

local function rerank_single_track(track_id)
    local rm = make_rank_map(State.ranked)
    local idx = rm[track_id]
    if idx then
        table.remove(State.ranked, idx)
    end
    Graph.clear_track_edges(track_id)
    -- Put at front of unranked so it is evaluated immediately.
    for i = 1, #State.unranked do
        if State.unranked[i] == track_id then
            table.remove(State.unranked, i)
            break
        end
    end
    table.insert(State.unranked, 1, track_id)
    State.insertion = nil
    Storage.save()
    toast(tr("Track queued for re-ranking"), 1500)
    start_session({ mode = "build", stop_after_one_track = true })
end

play_top_from = function(start_rank)
    if #State.ranked == 0 then
        toast(tr("Nothing to play yet"))
        return
    end
    local paths = {}
    local start_idx = clamp(start_rank or 1, 1, #State.ranked)
    -- play_list supports up to 500 entries; slice starting around start_idx if > 500.
    local slice_start = 1
    local rel_start = start_idx
    if #State.ranked > MAX_PLAYLIST_TRACKS then
        slice_start = start_idx
        rel_start = 1
    end
    local slice_end = math.min(#State.ranked, slice_start + MAX_PLAYLIST_TRACKS - 1)
    for i = slice_start, slice_end do
        local t = State.tracks[State.ranked[i]]
        if t and t.path and t.path ~= "" then
            paths[#paths + 1] = t.path
        end
    end
    if #paths == 0 then
        toast(tr("Nothing to play yet"))
        return
    end
    Runtime.preview_path = nil
    Runtime.preview_pending_seek = nil
    plugin.play_list(paths, clamp(rel_start, 1, #paths))
end

local function open_track_context_menu(rank_idx)
    local id = State.ranked[rank_idx]
    if not id then return end
    if not has_cap("ui.menu") or type(plugin.show_menu) ~= "function" then
        play_top_from(rank_idx)
        return
    end
    local lo, hi = centered_drag_range(rank_idx)
    local items = {
        trf("Play from #%d", rank_idx),
        trf("Drag nearby (#%d–#%d)", lo, hi),
        tr("Move to another position..."),
        tr("Re-rank this track"),
        tr("Track duel history"),
        tr("Exclude from Top"),
    }
    plugin.show_menu(utf8_truncate("#" .. rank_idx .. " " .. track_title(id), 100), items, function(choice)
        if choice == 1 then
            play_top_from(rank_idx)
        elseif choice == 2 then
            drag_edit_window(lo, hi, "hub")
        elseif choice == 3 then
            open_move_track_actions(id, "hub_menu")
        elseif choice == 4 then
            rerank_single_track(id)
        elseif choice == 5 then
            show_track_history(id)
        elseif choice == 6 then
            State.excluded[id] = true
            local rm = make_rank_map(State.ranked)
            if rm[id] then table.remove(State.ranked, rm[id]) end
            Storage.save()
            Storage.auto_backup_sd(false)
            toast(tr("Track excluded from Top"))
            show_hub(true)
        end
    end)
end

-- ---- Settings, Source Chooser, Excluded List & Stats -----------------------

local function accuracy_label(mode)
    if mode == "fast" then return tr("Fast (min questions)") end
    if mode == "strict" then return tr("Thorough (high confidence)") end
    return tr("Balanced")
end

local function preview_offset_label(pct)
    if (pct or 0) <= 0 then return tr("Start (0%)") end
    return tostring(pct) .. "%"
end

local function source_label()
    if State.settings.source_mode == "playlist" and State.settings.source_playlist ~= "" then
        return trf("Playlist: %s", basename_no_ext(State.settings.source_playlist))
    end
    return trf("Top Rated (%d★+)", State.settings.min_stars or 3)
end

local function show_excluded_list()
    local ids = {}
    for id, ex in pairs(State.excluded) do
        if ex and State.tracks[id] then ids[#ids + 1] = id end
    end
    if #ids == 0 then
        toast(tr("No excluded tracks"))
        return
    end
    table.sort(ids, function(a, b) return track_title(a) < track_title(b) end)
    local rows = {}
    for i = 1, #ids do
        rows[i] = utf8_truncate(track_short_label(ids[i], 140), 150)
    end
    plugin.show_list(trf("Excluded tracks (%d)", #ids), rows, function(idx)
        local id = ids[idx]
        if not id then return end
        State.excluded[id] = nil
        State.unranked[#State.unranked + 1] = id
        Storage.save()
        toast(tr("Track restored to unranked queue"))
        show_settings_screen(true)
    end)
end

local function show_source_chooser()
    local items = { tr("Top Rated (database)") }
    local map = { { mode = "top_rated", path = "" } }

    if has_cap("filesystem.playlists") and type(plugin.playlist_list) == "function" then
        local pls = plugin.playlist_list()
        if pls then
            for i = 1, #pls do
                local p = pls[i]
                items[#items + 1] = trf("Playlist: %s", basename_no_ext(p))
                map[#map + 1] = { mode = "playlist", path = p }
                if #items >= 60 then break end
            end
        end
    end

    local selected = 1
    for i = 1, #map do
        if map[i].mode == State.settings.source_mode and map[i].path == (State.settings.source_playlist or "") then
            selected = i
            break
        end
    end

    local function apply_choice(idx)
        local chosen = map[idx]
        if not chosen then return end
        State.settings.source_mode = chosen.mode
        State.settings.source_playlist = chosen.path
        Storage.save()
        toast(tr("Source changed — syncing..."))
        UI.run_sync(true, function()
            show_settings_screen(true)
        end)
    end

    if has_cap("ui.menu") and type(plugin.show_menu) == "function" then
        plugin.show_menu(tr("Select source"), items, apply_choice, { selected = selected })
    else
        plugin.show_list(tr("Select source"), items, apply_choice, { selected = selected })
    end
end

local function show_about_stats()
    local excl_count = 0
    for _, v in pairs(State.excluded) do if v then excl_count = excl_count + 1 end end
    local last_cal = (State.stats.last_calib_ts and State.stats.last_calib_ts > 0)
        and os.date("%Y-%m-%d", State.stats.last_calib_ts) or tr("never")

    local body = trf(
        "Source: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n• Tap A or B to pick the better track.\n• Hold A or B (or tap Preview) to listen right on the comparison screen.\n• Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n• Run Calibration anytime to refine pairs evenly across the entire Top.\n• Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n• Backups are saved to SD (.plugins/VibraChart/backup.vcb).",
        source_label(),
        #State.ranked, #State.unranked, excl_count,
        State.stats.total_duels or 0,
        State.stats.conflicts_resolved or 0,
        Engine.compute_confidence(),
        last_cal
    )
    if type(plugin.show_text_view) == "function" then
        plugin.show_text_view(tr("About & Statistics"), body)
    else
        toast(trf("Top complete! %d tracks • Confidence %d%%", #State.ranked, Engine.compute_confidence()))
    end
end

show_settings_screen = function(update_only)
    local excl_count = 0
    for _, v in pairs(State.excluded) do if v then excl_count = excl_count + 1 end end

    local items = {
        {
            type = "row",
            label = utf8_truncate(trf("Track source: %s", source_label()), 92),
            on_select = show_source_chooser,
        },
        {
            type = "row",
            label = utf8_truncate(trf("Min star rating: %d★+", State.settings.min_stars or 3), 92),
            on_select = function()
                local next_map = { [3] = 4, [4] = 5, [5] = 3 }
                State.settings.min_stars = next_map[State.settings.min_stars or 3] or 3
                Storage.save()
                UI.run_sync(true, function()
                    show_settings_screen(true)
                end)
            end,
        },
        {
            type = "row",
            label = utf8_truncate(trf("Accuracy mode: %s", accuracy_label(State.settings.accuracy)), 92),
            on_select = function()
                local next_map = { fast = "balanced", balanced = "strict", strict = "fast" }
                State.settings.accuracy = next_map[State.settings.accuracy or "balanced"] or "balanced"
                Storage.save()
                show_settings_screen(true)
            end,
        },
        {
            type = "toggle",
            label = utf8_truncate(tr("Star-rating prior"), 92),
            value = State.settings.star_prior == true,
            on_change = function(v)
                State.settings.star_prior = (v == true)
                Storage.save()
            end,
        },
        {
            type = "row",
            label = utf8_truncate(trf("Calibration size: %d duels", State.settings.calib_count or 15), 92),
            on_select = function()
                local next_map = { [10] = 15, [15] = 20, [20] = 10 }
                State.settings.calib_count = next_map[State.settings.calib_count or 15] or 15
                Storage.save()
                show_settings_screen(true)
            end,
        },
        {
            type = "row",
            label = utf8_truncate(trf("Preview seek: %s", preview_offset_label(State.settings.preview_offset_pct)), 92),
            on_select = function()
                local next_map = { [0] = 25, [25] = 35, [35] = 0 }
                State.settings.preview_offset_pct = next_map[State.settings.preview_offset_pct or 25] or 0
                Storage.save()
                show_settings_screen(true)
            end,
        },
        {
            type = "row",
            label = utf8_truncate(tr("Export Top to .m3u playlist"), 92),
            on_select = function()
                local ok, cnt_or_err, name = Storage.export_m3u()
                if ok then
                    toast(trf("Exported %d tracks to %s", cnt_or_err, name), 3500)
                else
                    toast(trf("Export failed: %s", tostring(cnt_or_err)), 3500)
                end
            end,
        },
        {
            type = "row",
            label = utf8_truncate(tr("Save backup to SD card"), 92),
            on_select = function()
                local ok, err = Storage.save_sd_backup()
                if ok then
                    toast(tr("Backup saved to SD card"), 3000)
                else
                    toast(trf("Backup failed: %s", tostring(err)), 3500)
                end
            end,
        },
        {
            type = "row",
            label = utf8_truncate(tr("Restore backup from SD card"), 92),
            on_select = function()
                local function do_restore()
                    local ok, count_or_err = Storage.restore_sd_backup()
                    if ok then
                        toast(trf("Backup restored (%d ranked tracks)", count_or_err), 3500)
                        show_settings_screen(true)
                    elseif count_or_err == "not_found" then
                        toast(tr("No backup file found on SD card"), 3000)
                    else
                        toast(trf("Backup failed: %s", tostring(count_or_err)), 3500)
                    end
                end
                if has_cap("ui.confirmation") and type(plugin.show_confirmation) == "function" then
                    plugin.show_confirmation(
                        tr("Restore backup from SD card? Current data will be replaced."),
                        tr("Restore"),
                        do_restore
                    )
                else
                    do_restore()
                end
            end,
        },
        {
            type = "row",
            label = utf8_truncate(trf("Excluded tracks (%d)", excl_count), 92),
            on_select = show_excluded_list,
        },
        {
            type = "row",
            label = utf8_truncate(tr("About & Statistics"), 92),
            on_select = show_about_stats,
        },
        {
            type = "row",
            label = utf8_truncate(tr("Reset ranking data..."), 92),
            on_select = function()
                local function do_reset()
                    Storage.reset_all()
                    toast(tr("Ranking data reset"))
                    show_settings_screen(true)
                end
                if has_cap("ui.confirmation") and type(plugin.show_confirmation) == "function" then
                    plugin.show_confirmation(
                        tr("Reset all VibraChart rankings and history?"),
                        tr("Reset"),
                        do_reset
                    )
                else
                    do_reset()
                end
            end,
        },
    }

    plugin.show_settings_list(tr("VibraChart Settings"), items, update_only and { update = true } or nil)
end

-- ---- Main Hub Screen (Actions + Ranked Top List) ---------------------------

show_hub = function(in_place, reset_scroll)
    Storage.load()

    local ranked_n = #State.ranked
    local unranked_n = #State.unranked
    local conf = Engine.compute_confidence()
    local calib_len = State.settings.calib_count or 15
    local est_duels = Engine.estimate_comparisons_for_new(ranked_n, unranked_n, State.insertion)

    local rows = {}
    local actions = {}
    local row_rank_idx = {}

    -- 1. Context-aware Primary CTA Banner
    if unranked_n > 0 or State.insertion ~= nil then
        local label
        if ranked_n == 0 then
            label = trf("Build Top (%d unranked, ~%d duels)", unranked_n, est_duels)
        elseif State.insertion ~= nil then
            label = trf("Continue Top (%d left, ~%d duels)", unranked_n, est_duels)
        else
            label = trf("Rank %d new tracks (~%d duels)", unranked_n, est_duels)
        end
        rows[#rows + 1] = { label = utf8_truncate("★ " .. label, 150) }
        actions[#actions + 1] = offer_build_session
    elseif ranked_n > 0 then
        rows[#rows + 1] = {
            label = utf8_truncate("✓ " .. trf("Top complete! %d tracks • Confidence %d%%", ranked_n, conf), 150),
        }
        actions[#actions + 1] = show_about_stats
    else
        rows[#rows + 1] = {
            label = utf8_truncate(trf("No Top Rated tracks found (3★+)", State.settings.min_stars or 3), 150),
        }
        actions[#actions + 1] = function()
            UI.run_sync(true, function(res)
                if res then show_hub(true, true) end
            end)
        end
    end

    -- 2. Play Top from #1
    if ranked_n > 0 then
        rows[#rows + 1] = { label = tr("Play Top from #1") }
        actions[#actions + 1] = function() play_top_from(1) end
    end

    -- 3. Manual drag-and-drop Top editor (available once >= 2 tracks ranked)
    if ranked_n >= 2 then
        rows[#rows + 1] = { label = tr("Edit Top (drag & drop)") }
        actions[#actions + 1] = open_edit_top
    end

    -- 3. Dedicated "Check unranked tracks" button (always visible!)
    rows[#rows + 1] = { label = tr("Check unranked tracks") }
    actions[#actions + 1] = function()
        UI.run_sync(true, function(res)
            if not res then return end
            if #State.unranked > 0 or State.insertion ~= nil then
                if res.added > 0 then
                    toast(trf("Found %d new tracks to rank", res.added), 2500)
                end
                show_hub(true, true)
                offer_build_session()
            elseif res.total == 0 then
                toast(trf("No Top Rated tracks found (3★+)", State.settings.min_stars or 3), 3000)
                show_hub(true, true)
            else
                toast(tr("All tracks are already ranked!"), 2500)
                show_hub(true, false)
            end
        end)
    end

    -- 4. Short Calibration button (available once >= 3 tracks ranked)
    if ranked_n >= 3 then
        rows[#rows + 1] = { label = trf("Calibrate Top (%d duels)", calib_len) }
        actions[#actions + 1] = function()
            start_session({ mode = "calibrate", limit = calib_len })
        end
    end

    -- 5. Settings, Export & Backup
    rows[#rows + 1] = { label = tr("Settings, Export & Backup") }
    actions[#actions + 1] = function() show_settings_screen(false) end

    -- 6. Ranked Top tracks (paginated by PAGE_SIZE = 100 to stay well within 500 rows)
    local total_pages = math.max(1, math.ceil(ranked_n / PAGE_SIZE))
    Runtime.hub_page = clamp(Runtime.hub_page or 1, 1, total_pages)
    local page_start = (Runtime.hub_page - 1) * PAGE_SIZE + 1
    local page_end = math.min(ranked_n, Runtime.hub_page * PAGE_SIZE)

    if Runtime.hub_page > 1 then
        local prev_start = (Runtime.hub_page - 2) * PAGE_SIZE + 1
        local prev_end = (Runtime.hub_page - 1) * PAGE_SIZE
        rows[#rows + 1] = {
            label = trf("← Previous page (%d–%d)", prev_start, prev_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            Runtime.hub_page = Runtime.hub_page - 1
            show_hub(true, true)
        end
    end

    for i = page_start, page_end do
        local id = State.ranked[i]
        local t = State.tracks[id]
        local label = utf8_truncate(string.format("#%d  %s  [%s]",
            i, track_short_label(id, 105), stars_str(t and t.stars or 0)), 150)
        rows[#rows + 1] = { label = label }
        local row_idx = #rows
        row_rank_idx[row_idx] = i
        actions[row_idx] = function()
            play_top_from(i)
        end
    end

    if Runtime.hub_page < total_pages then
        local next_start = Runtime.hub_page * PAGE_SIZE + 1
        local next_end = math.min(ranked_n, (Runtime.hub_page + 1) * PAGE_SIZE)
        rows[#rows + 1] = {
            label = trf("→ Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            Runtime.hub_page = Runtime.hub_page + 1
            show_hub(true, true)
        end
    end

    local title = tr("VibraChart Top")
    if total_pages > 1 then
        title = title .. " • " .. trf("Page %d/%d", Runtime.hub_page, total_pages)
    end

    local opts = {}
    if in_place and Runtime.hub_handle and is_list_showing(Runtime.hub_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.hub_handle
        if reset_scroll and has_cap("ui.list_scroll_reset") then
            opts.reset_scroll = true
        end
    end
    if has_cap("ui.list_hold") then
        opts.on_hold = function(idx)
            local r = row_rank_idx[idx]
            if r then open_track_context_menu(r) end
        end
    end

    Runtime.hub_handle = plugin.show_list(utf8_truncate(title, 120), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)
end

-- Entry point when user opens VibraChart from the Music menu.
local function on_open_plugin()
    Storage.load()
    Runtime.hub_page = 1

    -- Auto-sync on first open, or whenever the tagcache signature changed (fast check).
    local need_sync = (#State.ranked == 0 and #State.unranked == 0)
    if not need_sync and State.settings.source_mode == "top_rated" then
        local info = Tagcache.locate_master_file()
        if info and info.sig ~= State.stats.last_tagcache_sig then
            need_sync = true
        end
    end

    if need_sync then
        UI.run_sync(false, function()
            show_hub(Runtime.hub_handle ~= nil and is_list_showing(Runtime.hub_handle), true)
        end)
        -- If async scan started, still show current hub immediately while progress card runs.
        if Runtime.scan_job then
            show_hub(false)
        end
    else
        show_hub(false)
    end
end

-- ============================================================================
-- SECTION 7: Registration & Events
-- ============================================================================

if type(plugin.on) == "function" then
    plugin.on("track_started", function(_, _, _, duration_seconds)
        local pending = Runtime.preview_pending_seek
        if not pending then return end
        local cur = type(plugin.get_current_track_path) == "function" and plugin.get_current_track_path() or nil
        if cur == pending.path then
            Runtime.preview_pending_seek = nil
            if duration_seconds and duration_seconds > 20 and type(plugin.seek) == "function" then
                plugin.seek(math.floor(duration_seconds * pending.pct / 100))
            end
        end
    end)
end

if type(plugin.register_list_item) == "function" then
    plugin.register_list_item("music", tr("VibraChart"), on_open_plugin)
end

-- Test harness export hook (inert on CompásOS where plugin._export is nil).
if type(plugin._export) == "function" then
    plugin._export({
        State = State,
        Runtime = Runtime,
        Graph = Graph,
        Engine = Engine,
        Tagcache = Tagcache,
        Storage = Storage,
        Playback = Playback,
        UI = UI,
        on_open_plugin = on_open_plugin,
        show_hub = show_hub,
        show_duel_screen = show_duel_screen,
        show_conflict_screen = show_conflict_screen,
        show_settings_screen = show_settings_screen,
        show_edit_top_screen = show_edit_top_screen,
        open_edit_top = open_edit_top,
        compute_edit_windows = compute_edit_windows,
        start_session = start_session,
        utf8_truncate = utf8_truncate,
        pair_key = pair_key,
    })
end
