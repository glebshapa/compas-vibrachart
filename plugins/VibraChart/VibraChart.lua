plugin.define({
    id = "glebshapa.vibrachart",
    name = "VibraChart",
    version = "1.2.0",
    api_min = 19,
})

-- ============================================================================
-- VibraChart — Personal Top Ranking for CompásOS "Top Rated" Tracks
-- Author: glebshapa
--
-- Builds a total ranking of your Top Rated tracks (3-5 stars) via smart
-- pairwise comparisons:
--   1. Incremental binary insertion (~N log2 N questions) with optional soft
--      star-rating prior and pause/resume after every single answer.
--   2. Configurable balance between confidence and question count
--      (Fast / Balanced / Thorough) with targeted transitivity verification.
--   3. Cycle / non-transitivity detection (A > B > C > A) via BFS + Tarjan SCC
--      with explicit manual ordering through native plugin.show_order_editor().
--   4. On-demand calibration across the ENTIRE chart:
--        - Mixed A/B duels (close + medium + distant pairs across all zones)
--        - 5-track drag-and-drop sorting rounds (cross-chart + cycle resolver)
--        - Anomaly hunter (Elo vs rank mismatches & under-tested tracks)
--   5. Direct drag-and-drop chart editing (overlapping 24-track windows and
--      quick jump-to-rank), one-tap sync for newly rated / unranked tracks,
--      inline audio preview, M3U playlist export, and automatic SD backup.
-- ============================================================================

local PLUGIN_VERSION = "1.2.0"
local PLUGIN_AUTHOR  = "glebshapa"

-- ---- Localization (13 CompásOS languages via API 19 plugin.tr) ------------

local T = {
    de = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "5-Titel-Kalibrierung · Runde %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "5-Titel-Kalibr.: %d Runden, %d best., %d geänd. (%d%%)",
        ["About & Statistics"] = "Über & Statistik",
        ["Accuracy mode: %s"] = "Genauigkeit: %s",
        ["All tracks are already ranked!"] = "Alle Titel sind bereits gerankt!",
        ["Already scanning library"] = "Scan läuft bereits",
        ["Apply order & continue"] = "Anwenden & fortfahren",
        ["Apply order & next round"] = "Anwenden & nächste Runde",
        ["Backup failed: %s"] = "Backup fehlgeschlagen: %s",
        ["Backup restored (%d ranked tracks)"] = "Backup wiederhergestellt (%d Titel)",
        ["Backup saved to SD card"] = "Backup auf SD gespeichert",
        ["Balanced"] = "Ausgewogen",
        ["Build Top (%d unranked, ~%d duels)"] = "Top erstellen (%d offen, ~%d Duelle)",
        ["Calibrate Top"] = "Top kalibrieren",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Kalibr.: %d Duelle, %d best., %d geänd. (%d%%)",
        ["Calibration mode"] = "Kalibrierungsmodus",
        ["Calibration size: %d duels"] = "Kalibrierung: %d Duelle",
        ["Calibration · %d/%d"] = "Kalibrierung · %d/%d",
        ["Check unranked tracks"] = "Unbewertete Titel prüfen",
        ["Choose session length"] = "Sitzungslänge wählen",
        ["Conflict resolved!"] = "Konflikt gelöst!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Konflikt: %s. Ordne diese Titel vom besten zum schlechtesten.",
        ["Continue Top (%d left, ~%d duels)"] = "Top fortsetzen (%d offen, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Weiter bewerten (%d Titel offen)",
        ["Database read failed: %s"] = "Datenbankfehler: %s",
        ["Defer this track for later"] = "Titel für später zurückstellen",
        ["Direct comparisons (%d):"] = "Direkte Vergleiche (%d):",
        ["Drag grip on the left, then press Back"] = "Links ziehen, dann Zurück drücken",
        ["Drag nearby (#%d–#%d)"] = "Umgebung ziehen (#%d–#%d)",
        ["Duel · %d/%d"] = "Duell · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duell · %d/%d (Titel %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duell · Schritt %d (~%d offen)",
        ["Duels A/B: Full Top (%d)"] = "Duelle A/B: Ganzer Top (%d)",
        ["Edit Top"] = "Top bearbeiten",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Top bearbeiten (Ziehen)",
        ["Exclude from Top"] = "Aus Top ausschließen",
        ["Excluded tracks (%d)"] = "Ausgeschlossene Titel (%d)",
        ["Export Top to .m3u playlist"] = "Als .m3u-Playlist exportieren",
        ["Export failed: %s"] = "Export fehlgeschlagen: %s",
        ["Exported %d tracks to %s"] = "%d Titel nach %s exportiert",
        ["Fast (min questions)"] = "Schnell (min. Fragen)",
        ["Finish calibration"] = "Kalibrierung beenden",
        ["Found %d new tracks to rank"] = "%d neue Titel zum Bewerten gefunden",
        ["Last answer undone"] = "Letzte Antwort rückgängig",
        ["Manual order"] = "Reihenfolge: Bester oben",
        ["Min star rating: %d*+"] = "Min. Bewertung: %d*+",
        ["Move \"%s\" to which rank?"] = "Wohin mit \"%s\"?",
        ["Move #%d: %s"] = "Verschieben #%d: %s",
        ["Move a track to any position..."] = "Titel an beliebige Position verschieben...",
        ["Move to #%d (bottom)"] = "An Platz #%d (Ende)",
        ["Move to #1 (top)"] = "An Platz #1 (Anfang)",
        ["Move to another position..."] = "An andere Position verschieben...",
        ["Moved: #%d -> #%d"] = "Verschoben: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Mindestens 2 gerankte Titel nötig",
        ["Need at least 3 ranked tracks to calibrate"] = "Mindestens 3 Titel zum Kalibrieren nötig",
        ["Next page (%d–%d)"] = "Nächste Seite (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Keine Titel mit %d*+ gefunden",
        ["No backup file found on SD card"] = "Keine Backup-Datei auf SD gefunden",
        ["No direct comparisons recorded yet."] = "Noch keine direkten Vergleiche.",
        ["No excluded tracks"] = "Keine ausgeschlossenen Titel",
        ["Nothing to play yet"] = "Noch nichts zum Abspielen",
        ["Order updated"] = "Reihenfolge aktualisiert",
        ["Order updated — tap Apply"] = "Aktualisiert — auf Anwenden tippen",
        ["Page %d/%d"] = "Seite %d/%d",
        ["Pause & save progress"] = "Pausieren & speichern",
        ["Pause A"] = "Pause A",
        ["Pause B"] = "Pause B",
        ["Pick #%d of %d (best remaining)"] = "Wähle #%d von %d (bester Rest)",
        ["Pick exact rank in Top..."] = "Genaue Position im Top wählen...",
        ["Pick track to move"] = "Titel zum Verschieben wählen",
        ["Placed #%d: %s"] = "Platz #%d: %s",
        ["Play from #%d"] = "Ab #%d abspielen",
        ["Playlist: %s"] = "Playlist: %s",
        ["Press Back to return to your updated Top"] = "Zurück drücken für das aktualisierte Top",
        ["Preview A (or hold track A)"] = "Vorschau A (oder A halten)",
        ["Preview B (or hold track B)"] = "Vorschau B (oder B halten)",
        ["Preview seek: %s"] = "Vorschau-Start: %s",
        ["Previous page (%d–%d)"] = "Vorherige Seite (%d–%d)",
        ["Progress saved"] = "Fortschritt gespeichert",
        ["Quick session (%d duels)"] = "Kurze Sitzung (%d Duelle)",
        ["Rank %d new tracks (~%d duels)"] = "%d neue Titel einordnen (~%d)",
        ["Rank 1 track (~%d duels)"] = "1 Titel bewerten (~%d Duelle)",
        ["Rank all (%d tracks, ~%d duels)"] = "Alle bewerten (%d Titel, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Rang: #%d von %d  |  Sterne: %s",
        ["Ranking data reset"] = "Ranking zurückgesetzt",
        ["Re-rank this track"] = "Titel neu einordnen",
        ["Reorder %d tracks (drag & drop)..."] = "%d Titel ordnen (Ziehen)...",
        ["Reorder %d tracks (step by step)..."] = "%d Titel ordnen (Schrittweise)...",
        ["Reorder tracks (drag & drop)..."] = "Titel ordnen (Ziehen)...",
        ["Reorder tracks (step by step)..."] = "Titel ordnen (Schrittweise)...",
        ["Reset"] = "Zurücksetzen",
        ["Reset all VibraChart rankings and history?"] = "Alle VibraChart-Daten wirklich löschen?",
        ["Reset ranking data..."] = "Ranking-Daten zurücksetzen...",
        ["Restore"] = "Wiederherstellen",
        ["Restore backup from SD card"] = "Backup von SD wiederherstellen",
        ["Restore backup from SD card? Current data will be replaced."] = "Backup von SD laden? Aktuelle Daten werden ersetzt.",
        ["Round %d: %d confirmed, %d changed"] = "Runde %d: %d bestätigt, %d geändert",
        ["Save backup to SD card"] = "Backup auf SD speichern",
        ["Scanned %d / %d tracks..."] = "%d / %d Titel geprüft...",
        ["Scanning Top Rated library..."] = "Durchsuche Top-bewertete Mediathek...",
        ["Select source"] = "Quelle wählen",
        ["Session complete"] = "Sitzung abgeschlossen",
        ["Session paused: %d duels done, %d tracks left"] = "Pausiert: %d Duelle, %d Titel offen",
        ["Settings, Export & Backup"] = "Einstellungen, Export & Backup",
        ["Skip (pick other 5 tracks)"] = "Überspringen (andere 5 Titel)",
        ["Skip this pair"] = "Dieses Paar überspringen",
        ["Sort 5 tracks (drag & drop)"] = "5 Titel sortieren (Ziehen)",
        ["Source changed — syncing..."] = "Quelle geändert — synchronisiere...",
        ["Spot anomalies & distant (%d)"] = "Ausreißer & Fernduelle (%d)",
        ["Star-rating prior"] = "Sterne als Startwert",
        ["Start (0%)"] = "Anfang (0%)",
        ["Swapped #%d / #%d"] = "Getauscht: #%d / #%d",
        ["Thorough (high confidence)"] = "Gründlich (sehr genau)",
        ["Top Rated (%d*+)"] = "Top bewertet (%d*+)",
        ["Top Rated (database)"] = "Top bewertet (Mediathek)",
        ["Top built! %d tracks · Confidence %d%%"] = "Top erstellt! %d Titel · %d%% sicher",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top fertig: %d Titel · %d%% sicher",
        ["Track Stats"] = "Titelstatistik",
        ["Track deferred"] = "Titel zurückgestellt",
        ["Track duel history"] = "Duellverlauf anzeigen",
        ["Track excluded from Top"] = "Titel ausgeschlossen",
        ["Track queued for re-ranking"] = "Neubewertung startet...",
        ["Track restored to unranked queue"] = "Titel wieder in die Warteschlange gesetzt",
        ["Track source: %s"] = "Quelle: %s",
        ["Uncertainty detected (%d tracks)"] = "Widerspruch erkannt (%d Titel)",
        ["Undo last answer"] = "Letzte Antwort rückgängig",
        ["Unknown Artist"] = "Unbekannter Künstler",
        ["Untitled"] = "Ohne Titel",
        ["Verify · Checking position"] = "Prüfung · Position verifizieren",
        ["VibraChart"] = "VibraChart — Top-Titel",
        ["VibraChart Settings"] = "VibraChart Einstellungen",
        ["VibraChart Top"] = "Mein Top-Ranking",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAutor: %s\n\nQuelle: %s\nGerankt: %d  |  Offen: %d  |  Ausgeschl.: %d\nVergleiche gesamt: %d  |  Konflikte gelöst: %d\nSicherheit: %d%%\nLetzte Kalibrierung: %s\n\nSo funktioniert es:\n- Tippe auf A oder B für den besseren Titel.\n- Halte A oder B gedrückt zum Anhören.\n- Tippe auf Top bearbeiten (oder halte einen Titel) zum Ziehen oder Verschieben.\n- Kalibrierung jederzeit: nahe/ferne Duelle, 5-Titel-Sortierung oder Ausreißer.\n- Widersprüche (A > B > C > A) öffnen den manuellen Editor.\n- Backups liegen auf der SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Siege: %d  |  Niederl.: %d  |  Elo: %d",
        ["beat"] = "besiegte",
        ["calib"] = "Kalibr.",
        ["insert"] = "Einfügung",
        ["lost to"] = "verlor gegen",
        ["manual"] = "manuell",
        ["never"] = "nie",
        ["verify"] = "Prüfung",
    },
    es = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Calibración de 5 · Ronda %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Calibr. 5 pistas: %d rondas, %d conf., %d camb. (%d%%)",
        ["About & Statistics"] = "Acerca de y estadísticas",
        ["Accuracy mode: %s"] = "Precisión: %s",
        ["All tracks are already ranked!"] = "¡Todas las pistas ya están clasificadas!",
        ["Already scanning library"] = "Escaneo ya en curso",
        ["Apply order & continue"] = "Aplicar orden y continuar",
        ["Apply order & next round"] = "Aplicar y siguiente ronda",
        ["Backup failed: %s"] = "Error de copia: %s",
        ["Backup restored (%d ranked tracks)"] = "Copia restaurada (%d pistas)",
        ["Backup saved to SD card"] = "Copia guardada en SD",
        ["Balanced"] = "Equilibrado",
        ["Build Top (%d unranked, ~%d duels)"] = "Crear Top (%d sin clasificar, ~%d)",
        ["Calibrate Top"] = "Calibrar Top",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Calibr.: %d duelos, %d conf., %d camb. (%d%%)",
        ["Calibration mode"] = "Modo de calibración",
        ["Calibration size: %d duels"] = "Calibración: %d duelos",
        ["Calibration · %d/%d"] = "Calibración · %d/%d",
        ["Check unranked tracks"] = "Buscar pistas sin clasificar",
        ["Choose session length"] = "Elige duración de sesión",
        ["Conflict resolved!"] = "¡Conflicto resuelto!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Conflicto: %s. Ordena estas pistas de mejor a peor.",
        ["Continue Top (%d left, ~%d duels)"] = "Continuar Top (quedan %d, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Seguir clasificando (%d rest.)",
        ["Database read failed: %s"] = "Error al leer BD: %s",
        ["Defer this track for later"] = "Posponer esta pista",
        ["Direct comparisons (%d):"] = "Comparaciones directas (%d):",
        ["Drag grip on the left, then press Back"] = "Arrastra a la izquierda y pulsa Atrás",
        ["Drag nearby (#%d–#%d)"] = "Arrastrar cerca (#%d–#%d)",
        ["Duel · %d/%d"] = "Duelo · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duelo · %d/%d (Pista %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duelo · Paso %d (~%d rest.)",
        ["Duels A/B: Full Top (%d)"] = "Duelos A/B: Todo el Top (%d)",
        ["Edit Top"] = "Editar Top",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Editar Top (arrastrar)",
        ["Exclude from Top"] = "Excluir del Top",
        ["Excluded tracks (%d)"] = "Pistas excluidas (%d)",
        ["Export Top to .m3u playlist"] = "Exportar Top a .m3u",
        ["Export failed: %s"] = "Error al exportar: %s",
        ["Exported %d tracks to %s"] = "%d pistas exportadas a %s",
        ["Fast (min questions)"] = "Rápido (mín. preguntas)",
        ["Finish calibration"] = "Finalizar calibración",
        ["Found %d new tracks to rank"] = "Se encontraron %d pistas nuevas",
        ["Last answer undone"] = "Respuesta deshecha",
        ["Manual order"] = "Orden: mejor arriba",
        ["Min star rating: %d*+"] = "Nota mínima: %d*+",
        ["Move \"%s\" to which rank?"] = "¿A qué puesto mover \"%s\"?",
        ["Move #%d: %s"] = "Mover #%d: %s",
        ["Move a track to any position..."] = "Mover pista a cualquier posición...",
        ["Move to #%d (bottom)"] = "Mover al #%d (final)",
        ["Move to #1 (top)"] = "Mover al #1 (inicio)",
        ["Move to another position..."] = "Mover a otra posición...",
        ["Moved: #%d -> #%d"] = "Movido: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Se necesitan al menos 2 pistas",
        ["Need at least 3 ranked tracks to calibrate"] = "Se necesitan al menos 3 pistas",
        ["Next page (%d–%d)"] = "Página siguiente (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "No hay pistas con %d*+",
        ["No backup file found on SD card"] = "No se encontró copia en la SD",
        ["No direct comparisons recorded yet."] = "Sin comparaciones directas aún.",
        ["No excluded tracks"] = "No hay pistas excluidas",
        ["Nothing to play yet"] = "Nada que reproducir aún",
        ["Order updated"] = "Orden actualizado",
        ["Order updated — tap Apply"] = "Actualizado — pulsa Aplicar",
        ["Page %d/%d"] = "Pág. %d/%d",
        ["Pause & save progress"] = "Pausar y guardar progreso",
        ["Pause A"] = "Pausar A",
        ["Pause B"] = "Pausar B",
        ["Pick #%d of %d (best remaining)"] = "Elige #%d de %d (mejor restante)",
        ["Pick exact rank in Top..."] = "Elegir posición exacta...",
        ["Pick track to move"] = "Elegir pista para mover",
        ["Placed #%d: %s"] = "Puesto #%d: %s",
        ["Play from #%d"] = "Reproducir desde #%d",
        ["Playlist: %s"] = "Lista: %s",
        ["Press Back to return to your updated Top"] = "Pulsa Atrás para volver al Top",
        ["Preview A (or hold track A)"] = "Escuchar A (o mantener A)",
        ["Preview B (or hold track B)"] = "Escuchar B (o mantener B)",
        ["Preview seek: %s"] = "Inicio vista previa: %s",
        ["Previous page (%d–%d)"] = "Página anterior (%d–%d)",
        ["Progress saved"] = "Progreso guardado",
        ["Quick session (%d duels)"] = "Sesión rápida (%d duelos)",
        ["Rank %d new tracks (~%d duels)"] = "Clasificar %d nuevos (~%d duelos)",
        ["Rank 1 track (~%d duels)"] = "Clasificar 1 pista (~%d duelos)",
        ["Rank all (%d tracks, ~%d duels)"] = "Clasificar todo (%d pistas, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Puesto: #%d de %d  |  Nota: %s",
        ["Ranking data reset"] = "Datos restablecidos",
        ["Re-rank this track"] = "Reclasificar esta pista",
        ["Reorder %d tracks (drag & drop)..."] = "Ordenar %d pistas (arrastrar)...",
        ["Reorder %d tracks (step by step)..."] = "Ordenar %d pistas (paso a paso)...",
        ["Reorder tracks (drag & drop)..."] = "Ordenar pistas (arrastrar)...",
        ["Reorder tracks (step by step)..."] = "Ordenar pistas (paso a paso)...",
        ["Reset"] = "Restablecer",
        ["Reset all VibraChart rankings and history?"] = "¿Borrar todo el Top y el historial?",
        ["Reset ranking data..."] = "Restablecer todo el Top...",
        ["Restore"] = "Restaurar",
        ["Restore backup from SD card"] = "Restaurar copia desde SD",
        ["Restore backup from SD card? Current data will be replaced."] = "¿Restaurar copia de SD? Se reemplazarán los datos actuales.",
        ["Round %d: %d confirmed, %d changed"] = "Ronda %d: %d confirm., %d camb.",
        ["Save backup to SD card"] = "Guardar copia en SD",
        ["Scanned %d / %d tracks..."] = "Escaneadas %d / %d pistas...",
        ["Scanning Top Rated library..."] = "Escaneando biblioteca mejor valorada...",
        ["Select source"] = "Seleccionar fuente",
        ["Session complete"] = "Sesión completada",
        ["Session paused: %d duels done, %d tracks left"] = "Pausado: %d duelos, %d pistas rest.",
        ["Settings, Export & Backup"] = "Ajustes, exportar y copia",
        ["Skip (pick other 5 tracks)"] = "Saltar (otras 5 pistas)",
        ["Skip this pair"] = "Saltar este par",
        ["Sort 5 tracks (drag & drop)"] = "Ordenar 5 pistas (arrastrar)",
        ["Source changed — syncing..."] = "Fuente cambiada — sincronizando...",
        ["Spot anomalies & distant (%d)"] = "Detectar anomalías (%d)",
        ["Star-rating prior"] = "Usar estrellas al inicio",
        ["Start (0%)"] = "Inicio (0%)",
        ["Swapped #%d / #%d"] = "Intercambio: #%d / #%d",
        ["Thorough (high confidence)"] = "Preciso (alta confianza)",
        ["Top Rated (%d*+)"] = "Mejor valoradas (%d*+)",
        ["Top Rated (database)"] = "Mejor valoradas (BD)",
        ["Top built! %d tracks · Confidence %d%%"] = "¡Top creado! %d pistas · Conf. %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top listo: %d pistas · Conf. %d%%",
        ["Track Stats"] = "Estadísticas",
        ["Track deferred"] = "Pista pospuesta",
        ["Track duel history"] = "Historial de duelos",
        ["Track excluded from Top"] = "Pista excluida del Top",
        ["Track queued for re-ranking"] = "Reclasificando pista...",
        ["Track restored to unranked queue"] = "Pista devuelta a la cola",
        ["Track source: %s"] = "Fuente: %s",
        ["Uncertainty detected (%d tracks)"] = "Conflicto detectado (%d pistas)",
        ["Undo last answer"] = "Deshacer última respuesta",
        ["Unknown Artist"] = "Artista desconocido",
        ["Untitled"] = "Sin título",
        ["Verify · Checking position"] = "Verificación · Comprobando puesto",
        ["VibraChart"] = "VibraChart — Top de canciones",
        ["VibraChart Settings"] = "Ajustes de VibraChart",
        ["VibraChart Top"] = "Mi Top de canciones",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAutor: %s\n\nFuente: %s\nEn el Top: %d  |  Pendientes: %d  |  Excluidas: %d\nComparaciones: %d  |  Conflictos resueltos: %d\nConfianza: %d%%\nÚltima calibración: %s\n\nCómo funciona:\n- Toca A o B para elegir la mejor canción.\n- Mantén pulsado A o B para escuchar en pantalla.\n- Toca Editar Top (o mantén una pista) para arrastrar o mover de puesto.\n- Calibra cuando quieras: duelos cercanos/lejanos, ordenar 5 pistas o anomalías.\n- Los ciclos (A > B > C > A) abren el editor manual.\n- Las copias se guardan en la SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Victorias: %d  |  Derrotas: %d  |  Elo: %d",
        ["beat"] = "venció a",
        ["calib"] = "calibr.",
        ["insert"] = "inserción",
        ["lost to"] = "perdió ante",
        ["manual"] = "manual",
        ["never"] = "nunca",
        ["verify"] = "verif.",
    },
    fi = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "5 kappaleen kalibrointi · %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "5 kpl kalibr.: %d kierr., %d samaa, %d muut. (%d%%)",
        ["About & Statistics"] = "Tietoja ja tilastot",
        ["Accuracy mode: %s"] = "Tarkkuus: %s",
        ["All tracks are already ranked!"] = "Kaikki kappaleet on jo arvioitu!",
        ["Already scanning library"] = "Skannaus on jo käynnissä",
        ["Apply order & continue"] = "Käytä järjestys ja jatka",
        ["Apply order & next round"] = "Käytä ja seuraava kierros",
        ["Backup failed: %s"] = "Varmuuskopiointi epäonnistui: %s",
        ["Backup restored (%d ranked tracks)"] = "Palautettu (%d kappaletta)",
        ["Backup saved to SD card"] = "Varmuuskopio tallennettu SD:lle",
        ["Balanced"] = "Tasapainoinen",
        ["Build Top (%d unranked, ~%d duels)"] = "Luo lista (%d arvioimatta, ~%d)",
        ["Calibrate Top"] = "Kalibroi lista",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Kalibr.: %d vert., %d samaa, %d muut. (%d%%)",
        ["Calibration mode"] = "Kalibrointitila",
        ["Calibration size: %d duels"] = "Kalibrointi: %d vertailua",
        ["Calibration · %d/%d"] = "Kalibrointi · %d/%d",
        ["Check unranked tracks"] = "Tarkista arvioimattomat",
        ["Choose session length"] = "Valitse jakson pituus",
        ["Conflict resolved!"] = "Ristiriita ratkaistu!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Ristiriita: %s. Järjestä nämä parhaasta huonoimpaan.",
        ["Continue Top (%d left, ~%d duels)"] = "Jatka listaa (%d jäljellä, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Jatka arviointia (%d jäljellä)",
        ["Database read failed: %s"] = "Tietokannan lukuvirhe: %s",
        ["Defer this track for later"] = "Siirrä kappale myöhemmäksi",
        ["Direct comparisons (%d):"] = "Suorat vertailut (%d):",
        ["Drag grip on the left, then press Back"] = "Vedä vasemmalta, paina Takaisin",
        ["Drag nearby (#%d–#%d)"] = "Vedä lähistöllä (#%d–#%d)",
        ["Duel · %d/%d"] = "Vertailu · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Vertailu · %d/%d (Kpl %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Vertailu · %d (~%d jäljellä)",
        ["Duels A/B: Full Top (%d)"] = "A/B-vertailut: Koko lista (%d)",
        ["Edit Top"] = "Muokkaa listaa",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Muokkaa listaa (vedä)",
        ["Exclude from Top"] = "Poista listalta",
        ["Excluded tracks (%d)"] = "Poistetut kappaleet (%d)",
        ["Export Top to .m3u playlist"] = "Vie .m3u-soittolistaksi",
        ["Export failed: %s"] = "Vienti epäonnistui: %s",
        ["Exported %d tracks to %s"] = "%d kappaletta viety: %s",
        ["Fast (min questions)"] = "Nopea (vähiten kys.)",
        ["Finish calibration"] = "Lopeta kalibrointi",
        ["Found %d new tracks to rank"] = "Löytyi %d uutta kappaletta",
        ["Last answer undone"] = "Vastaus kumottu",
        ["Manual order"] = "Järjestys: paras ylhäällä",
        ["Min star rating: %d*+"] = "Vähimmäisarvosana: %d*+",
        ["Move \"%s\" to which rank?"] = "Mille sijalle \"%s\"?",
        ["Move #%d: %s"] = "Siirrä #%d: %s",
        ["Move a track to any position..."] = "Siirrä kappale mihin tahansa kohtaan...",
        ["Move to #%d (bottom)"] = "Siirrä sijalle #%d (loppuun)",
        ["Move to #1 (top)"] = "Siirrä sijalle #1 (alkuun)",
        ["Move to another position..."] = "Siirrä toiseen kohtaan...",
        ["Moved: #%d -> #%d"] = "Siirretty: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Tarvitaan vähintään 2 kappaletta",
        ["Need at least 3 ranked tracks to calibrate"] = "Tarvitaan vähintään 3 kappaletta",
        ["Next page (%d–%d)"] = "Seuraava sivu (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Ei kappaleita arvosanalla %d*+",
        ["No backup file found on SD card"] = "Varmuuskopiota ei löytynyt SD:ltä",
        ["No direct comparisons recorded yet."] = "Ei suoria vertailuja vielä.",
        ["No excluded tracks"] = "Ei poistettuja kappaleita",
        ["Nothing to play yet"] = "Ei vielä toistettavaa",
        ["Order updated"] = "Järjestys päivitetty",
        ["Order updated — tap Apply"] = "Päivitetty — napauta Käytä",
        ["Page %d/%d"] = "Sivu %d/%d",
        ["Pause & save progress"] = "Keskeytä ja tallenna",
        ["Pause A"] = "Tauko A",
        ["Pause B"] = "Tauko B",
        ["Pick #%d of %d (best remaining)"] = "Valitse #%d / %d (paras jäljellä)",
        ["Pick exact rank in Top..."] = "Valitse tarkka sijoitus...",
        ["Pick track to move"] = "Valitse siirrettävä kappale",
        ["Placed #%d: %s"] = "Sija #%d: %s",
        ["Play from #%d"] = "Toista alkaen #%d",
        ["Playlist: %s"] = "Soittolista: %s",
        ["Press Back to return to your updated Top"] = "Palaa päivitettyyn listaan Takaisin-napilla",
        ["Preview A (or hold track A)"] = "Esikuuntele A (tai pidä A)",
        ["Preview B (or hold track B)"] = "Esikuuntele B (tai pidä B)",
        ["Preview seek: %s"] = "Esikuuntelun alku: %s",
        ["Previous page (%d–%d)"] = "Edellinen sivu (%d–%d)",
        ["Progress saved"] = "Edistyminen tallennettu",
        ["Quick session (%d duels)"] = "Pikajakso (%d vertailua)",
        ["Rank %d new tracks (~%d duels)"] = "Arvioi %d uutta (~%d vertailua)",
        ["Rank 1 track (~%d duels)"] = "Arvioi 1 kappale (~%d vert.)",
        ["Rank all (%d tracks, ~%d duels)"] = "Arvioi kaikki (%d kpl, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Sija: #%d / %d  |  Tähdet: %s",
        ["Ranking data reset"] = "Tiedot nollattu",
        ["Re-rank this track"] = "Arvioi kappale uudelleen",
        ["Reorder %d tracks (drag & drop)..."] = "Järjestä %d kappaletta (vedä)...",
        ["Reorder %d tracks (step by step)..."] = "Järjestä %d kappaletta (yksi kerrallaan)...",
        ["Reorder tracks (drag & drop)..."] = "Järjestä kappaleet (vedä)...",
        ["Reorder tracks (step by step)..."] = "Järjestä kappaleet (yksi kerrallaan)...",
        ["Reset"] = "Nollaa",
        ["Reset all VibraChart rankings and history?"] = "Nollataanko koko lista ja historia?",
        ["Reset ranking data..."] = "Nollaa kaikki tiedot...",
        ["Restore"] = "Palauta",
        ["Restore backup from SD card"] = "Palauta varmuuskopio SD:ltä",
        ["Restore backup from SD card? Current data will be replaced."] = "Palautetaanko SD-varmuuskopio? Nykyiset tiedot korvataan.",
        ["Round %d: %d confirmed, %d changed"] = "Kierros %d: %d samaa, %d muut.",
        ["Save backup to SD card"] = "Tallenna varmuuskopio SD:lle",
        ["Scanned %d / %d tracks..."] = "Skannattu %d / %d kappaletta...",
        ["Scanning Top Rated library..."] = "Skannataan huippukappaleita...",
        ["Select source"] = "Valitse lähde",
        ["Session complete"] = "Jakso valmis",
        ["Session paused: %d duels done, %d tracks left"] = "Keskeytetty: %d vert., %d jäljellä",
        ["Settings, Export & Backup"] = "Asetukset, vienti ja varmuuskopio",
        ["Skip (pick other 5 tracks)"] = "Ohita (valitse 5 muuta)",
        ["Skip this pair"] = "Ohita tämä pari",
        ["Sort 5 tracks (drag & drop)"] = "Järjestä 5 kappaletta (vedä)",
        ["Source changed — syncing..."] = "Lähde vaihdettu — synkronoidaan...",
        ["Spot anomalies & distant (%d)"] = "Etsi poikkeamat ja etäparit (%d)",
        ["Star-rating prior"] = "Tähdet lähtöarvona",
        ["Start (0%)"] = "Alku (0%)",
        ["Swapped #%d / #%d"] = "Vaihdettu: #%d / #%d",
        ["Thorough (high confidence)"] = "Tarkka (korkea varmuus)",
        ["Top Rated (%d*+)"] = "Huippuarvosanat (%d*+)",
        ["Top Rated (database)"] = "Huippuarvosanat (kirjasto)",
        ["Top built! %d tracks · Confidence %d%%"] = "Lista valmis! %d kpl · Varmuus %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Lista valmis: %d kpl · Varmuus %d%%",
        ["Track Stats"] = "Kappaleen tiedot",
        ["Track deferred"] = "Kappale siirretty myöhemmäksi",
        ["Track duel history"] = "Vertailuhistoria",
        ["Track excluded from Top"] = "Kappale poistettu listalta",
        ["Track queued for re-ranking"] = "Arvioidaan uudelleen...",
        ["Track restored to unranked queue"] = "Kappale palautettu jonoon",
        ["Track source: %s"] = "Lähde: %s",
        ["Uncertainty detected (%d tracks)"] = "Ristiriita havaittu (%d kpl)",
        ["Undo last answer"] = "Kumoa viimeisin vastaus",
        ["Unknown Artist"] = "Tuntematon artisti",
        ["Untitled"] = "Nimetön",
        ["Verify · Checking position"] = "Tarkistus · Varmistetaan sija",
        ["VibraChart"] = "VibraChart — Suosikkilista",
        ["VibraChart Settings"] = "VibraChart-asetukset",
        ["VibraChart Top"] = "Suosikkilista",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nTekijä: %s\n\nLähde: %s\nListalla: %d  |  Arvioimatta: %d  |  Poistettu: %d\nVertailuja: %d  |  Ristiriitoja ratkaistu: %d\nVarmuus: %d%%\nViimeisin kalibrointi: %s\n\nKäyttöohje:\n- Valitse parempi kappale napauttamalla A tai B.\n- Pidä A tai B pohjassa esikuunnellaksesi.\n- Muokkaa listaa vetämällä tai siirtämällä kappaleita.\n- Kalibroi milloin haluat: lähi-/etäparit, 5 kappaleen järjestely tai poikkeamat.\n- Ristiriidat (A > B > C > A) avautuvat manuaaliseen järjestykseen.\n- Varmuuskopio SD-kortilla (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Voitot: %d  |  Tappiot: %d  |  Pisteet: %d",
        ["beat"] = "voitti",
        ["calib"] = "kalibr.",
        ["insert"] = "lisäys",
        ["lost to"] = "hävisi",
        ["manual"] = "manuaalinen",
        ["never"] = "ei koskaan",
        ["verify"] = "tarkistus",
    },
    fr = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Calibration 5 titres · Tour %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Calibr. 5 titres : %d tours, %d conf., %d chang. (%d%%)",
        ["About & Statistics"] = "À propos et statistiques",
        ["Accuracy mode: %s"] = "Précision : %s",
        ["All tracks are already ranked!"] = "Tous les titres sont déjà classés !",
        ["Already scanning library"] = "Analyse déjà en cours",
        ["Apply order & continue"] = "Appliquer et continuer",
        ["Apply order & next round"] = "Appliquer et tour suivant",
        ["Backup failed: %s"] = "Échec sauvegarde : %s",
        ["Backup restored (%d ranked tracks)"] = "Restauré (%d titres classés)",
        ["Backup saved to SD card"] = "Sauvegarde enregistrée sur SD",
        ["Balanced"] = "Équilibré",
        ["Build Top (%d unranked, ~%d duels)"] = "Créer le Top (%d à classer, ~%d)",
        ["Calibrate Top"] = "Calibrer le Top",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Calibr. : %d duels, %d conf., %d chang. (%d%%)",
        ["Calibration mode"] = "Mode de calibration",
        ["Calibration size: %d duels"] = "Calibration : %d duels",
        ["Calibration · %d/%d"] = "Calibration · %d/%d",
        ["Check unranked tracks"] = "Vérifier les titres non classés",
        ["Choose session length"] = "Choisir la durée",
        ["Conflict resolved!"] = "Conflit résolu !",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Conflit : %s. Classez ces titres du meilleur au moins bon.",
        ["Continue Top (%d left, ~%d duels)"] = "Continuer le Top (%d rest., ~%d)",
        ["Continue ranking (%d tracks left)"] = "Continuer (%d titres restants)",
        ["Database read failed: %s"] = "Erreur de lecture BD : %s",
        ["Defer this track for later"] = "Reporter ce titre à plus tard",
        ["Direct comparisons (%d):"] = "Comparaisons directes (%d) :",
        ["Drag grip on the left, then press Back"] = "Glissez à gauche puis Retour",
        ["Drag nearby (#%d–#%d)"] = "Glisser autour (#%d–#%d)",
        ["Duel · %d/%d"] = "Duel · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duel · %d/%d (Titre %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duel · Étape %d (~%d rest.)",
        ["Duels A/B: Full Top (%d)"] = "Duels A/B : Tout le Top (%d)",
        ["Edit Top"] = "Modifier le Top",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Modifier le Top (glisser)",
        ["Exclude from Top"] = "Exclure du Top",
        ["Excluded tracks (%d)"] = "Titres exclus (%d)",
        ["Export Top to .m3u playlist"] = "Exporter en playlist .m3u",
        ["Export failed: %s"] = "Échec de l'export : %s",
        ["Exported %d tracks to %s"] = "%d titres exportés vers %s",
        ["Fast (min questions)"] = "Rapide (min. questions)",
        ["Finish calibration"] = "Terminer la calibration",
        ["Found %d new tracks to rank"] = "%d nouveaux titres à classer",
        ["Last answer undone"] = "Dernière réponse annulée",
        ["Manual order"] = "Ordre : meilleur en haut",
        ["Min star rating: %d*+"] = "Note minimale : %d*+",
        ["Move \"%s\" to which rank?"] = "Quel rang pour \"%s\" ?",
        ["Move #%d: %s"] = "Déplacer #%d : %s",
        ["Move a track to any position..."] = "Déplacer un titre vers un rang...",
        ["Move to #%d (bottom)"] = "Placer en #%d (bas)",
        ["Move to #1 (top)"] = "Placer en #1 (haut)",
        ["Move to another position..."] = "Déplacer à un autre rang...",
        ["Moved: #%d -> #%d"] = "Déplacé : #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Au moins 2 titres classés requis",
        ["Need at least 3 ranked tracks to calibrate"] = "Au moins 3 titres classés requis",
        ["Next page (%d–%d)"] = "Page suivante (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Aucun titre noté %d*+ trouvé",
        ["No backup file found on SD card"] = "Aucune sauvegarde sur la carte SD",
        ["No direct comparisons recorded yet."] = "Aucune comparaison directe.",
        ["No excluded tracks"] = "Aucun titre exclu",
        ["Nothing to play yet"] = "Rien à lire pour l'instant",
        ["Order updated"] = "Ordre mis à jour",
        ["Order updated — tap Apply"] = "Mis à jour — touchez Appliquer",
        ["Page %d/%d"] = "Page %d/%d",
        ["Pause & save progress"] = "Pause et enregistrer",
        ["Pause A"] = "Pause A",
        ["Pause B"] = "Pause B",
        ["Pick #%d of %d (best remaining)"] = "Choisir #%d sur %d (meilleur)",
        ["Pick exact rank in Top..."] = "Choisir le rang exact...",
        ["Pick track to move"] = "Choisir le titre à déplacer",
        ["Placed #%d: %s"] = "Placé #%d : %s",
        ["Play from #%d"] = "Lire depuis #%d",
        ["Playlist: %s"] = "Playlist : %s",
        ["Press Back to return to your updated Top"] = "Appuyez sur Retour pour voir le Top",
        ["Preview A (or hold track A)"] = "Écouter A (ou maintenir A)",
        ["Preview B (or hold track B)"] = "Écouter B (ou maintenir B)",
        ["Preview seek: %s"] = "Début aperçu : %s",
        ["Previous page (%d–%d)"] = "Page précédente (%d–%d)",
        ["Progress saved"] = "Progression enregistrée",
        ["Quick session (%d duels)"] = "Session rapide (%d duels)",
        ["Rank %d new tracks (~%d duels)"] = "Classer %d nouveaux (~%d duels)",
        ["Rank 1 track (~%d duels)"] = "Classer 1 titre (~%d duels)",
        ["Rank all (%d tracks, ~%d duels)"] = "Tout classer (%d titres, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Rang : #%d sur %d  |  Note : %s",
        ["Ranking data reset"] = "Données réinitialisées",
        ["Re-rank this track"] = "Reclasser ce titre",
        ["Reorder %d tracks (drag & drop)..."] = "Réordonner %d titres (glisser)...",
        ["Reorder %d tracks (step by step)..."] = "Réordonner %d titres (un par un)...",
        ["Reorder tracks (drag & drop)..."] = "Réordonner les titres (glisser)...",
        ["Reorder tracks (step by step)..."] = "Réordonner les titres (un par un)...",
        ["Reset"] = "Réinitialiser",
        ["Reset all VibraChart rankings and history?"] = "Effacer tout le Top et l'historique ?",
        ["Reset ranking data..."] = "Réinitialiser les données...",
        ["Restore"] = "Restaurer",
        ["Restore backup from SD card"] = "Restaurer depuis carte SD",
        ["Restore backup from SD card? Current data will be replaced."] = "Restaurer depuis SD ? Les données actuelles seront remplacées.",
        ["Round %d: %d confirmed, %d changed"] = "Tour %d : %d confirmés, %d changés",
        ["Save backup to SD card"] = "Sauvegarder sur carte SD",
        ["Scanned %d / %d tracks..."] = "%d / %d titres analysés...",
        ["Scanning Top Rated library..."] = "Analyse de la bibliothèque...",
        ["Select source"] = "Choisir la source",
        ["Session complete"] = "Session terminée",
        ["Session paused: %d duels done, %d tracks left"] = "En pause : %d duels, %d titres rest.",
        ["Settings, Export & Backup"] = "Paramètres, export et sauvegarde",
        ["Skip (pick other 5 tracks)"] = "Passer (5 autres titres)",
        ["Skip this pair"] = "Passer cette paire",
        ["Sort 5 tracks (drag & drop)"] = "Trier 5 titres (glisser)",
        ["Source changed — syncing..."] = "Source modifiée — synchro...",
        ["Spot anomalies & distant (%d)"] = "Détecter anomalies et écarts (%d)",
        ["Star-rating prior"] = "Utiliser les étoiles",
        ["Start (0%)"] = "Début (0%)",
        ["Swapped #%d / #%d"] = "Échangé : #%d / #%d",
        ["Thorough (high confidence)"] = "Précis (haute fiabilité)",
        ["Top Rated (%d*+)"] = "Mieux notés (%d*+)",
        ["Top Rated (database)"] = "Mieux notés (bibliothèque)",
        ["Top built! %d tracks · Confidence %d%%"] = "Top créé ! %d titres · Fiab. %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top prêt : %d titres · Fiab. %d%%",
        ["Track Stats"] = "Stats du titre",
        ["Track deferred"] = "Titre reporté",
        ["Track duel history"] = "Historique des duels",
        ["Track excluded from Top"] = "Titre exclu du Top",
        ["Track queued for re-ranking"] = "Reclassement du titre...",
        ["Track restored to unranked queue"] = "Titre remis dans la file",
        ["Track source: %s"] = "Source : %s",
        ["Uncertainty detected (%d tracks)"] = "Incohérence détectée (%d titres)",
        ["Undo last answer"] = "Annuler la dernière réponse",
        ["Unknown Artist"] = "Artiste inconnu",
        ["Untitled"] = "Sans titre",
        ["Verify · Checking position"] = "Vérification · Contrôle du rang",
        ["VibraChart"] = "VibraChart — Top des titres",
        ["VibraChart Settings"] = "Paramètres VibraChart",
        ["VibraChart Top"] = "Mon Top des titres",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAuteur : %s\n\nSource : %s\nClassés : %d  |  En attente : %d  |  Exclus : %d\nComparaisons : %d  |  Conflits résolus : %d\nFiabilité : %d%%\nDernière calibration : %s\n\nFonctionnement :\n- Touchez A ou B pour choisir le meilleur titre.\n- Maintenez A ou B pour écouter sans quitter l'écran.\n- Touchez Modifier le Top (ou maintenez un titre) pour glisser ou déplacer.\n- Calibration à la demande : duels proches/éloignés, tri par 5 titres ou anomalies.\n- Les cycles (A > B > C > A) ouvrent l'éditeur manuel.\n- Sauvegarde sur carte SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Victoires : %d  |  Défaites : %d  |  Score : %d",
        ["beat"] = "a battu",
        ["calib"] = "calibr.",
        ["insert"] = "insertion",
        ["lost to"] = "a perdu contre",
        ["manual"] = "manuel",
        ["never"] = "jamais",
        ["verify"] = "vérif.",
    },
    it = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Calibrazione 5 brani · Turno %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Calibr. 5 brani: %d turni, %d conf., %d camb. (%d%%)",
        ["About & Statistics"] = "Info e statistiche",
        ["Accuracy mode: %s"] = "Precisione: %s",
        ["All tracks are already ranked!"] = "Tutti i brani sono già classificati!",
        ["Already scanning library"] = "Scansione già in corso",
        ["Apply order & continue"] = "Applica ordine e continua",
        ["Apply order & next round"] = "Applica e turno successivo",
        ["Backup failed: %s"] = "Backup fallito: %s",
        ["Backup restored (%d ranked tracks)"] = "Ripristinato (%d brani)",
        ["Backup saved to SD card"] = "Backup salvato su SD",
        ["Balanced"] = "Bilanciato",
        ["Build Top (%d unranked, ~%d duels)"] = "Crea Top (%d da valutare, ~%d)",
        ["Calibrate Top"] = "Calibra Top",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Calibr.: %d duelli, %d conf., %d camb. (%d%%)",
        ["Calibration mode"] = "Modalità calibrazione",
        ["Calibration size: %d duels"] = "Calibrazione: %d duelli",
        ["Calibration · %d/%d"] = "Calibrazione · %d/%d",
        ["Check unranked tracks"] = "Controlla brani non valutati",
        ["Choose session length"] = "Scegli durata sessione",
        ["Conflict resolved!"] = "Conflitto risolto!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Conflitto: %s. Ordina questi brani dal migliore al peggiore.",
        ["Continue Top (%d left, ~%d duels)"] = "Continua Top (%d rimasti, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Continua valutazione (%d rim.)",
        ["Database read failed: %s"] = "Errore lettura DB: %s",
        ["Defer this track for later"] = "Rimanda questo brano",
        ["Direct comparisons (%d):"] = "Confronti diretti (%d):",
        ["Drag grip on the left, then press Back"] = "Trascina a sinistra e premi Indietro",
        ["Drag nearby (#%d–#%d)"] = "Trascina vicino (#%d–#%d)",
        ["Duel · %d/%d"] = "Duello · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duello · %d/%d (Brano %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duello · Passo %d (~%d rim.)",
        ["Duels A/B: Full Top (%d)"] = "Duelli A/B: Tutto il Top (%d)",
        ["Edit Top"] = "Modifica Top",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Modifica Top (trascina)",
        ["Exclude from Top"] = "Escludi dal Top",
        ["Excluded tracks (%d)"] = "Brani esclusi (%d)",
        ["Export Top to .m3u playlist"] = "Esporta Top in .m3u",
        ["Export failed: %s"] = "Esportazione fallita: %s",
        ["Exported %d tracks to %s"] = "%d brani esportati in %s",
        ["Fast (min questions)"] = "Veloce (min. domande)",
        ["Finish calibration"] = "Termina calibrazione",
        ["Found %d new tracks to rank"] = "Trovati %d nuovi brani da valutare",
        ["Last answer undone"] = "Risposta annullata",
        ["Manual order"] = "Ordine: migliore in alto",
        ["Min star rating: %d*+"] = "Voto minimo: %d*+",
        ["Move \"%s\" to which rank?"] = "Dove spostare \"%s\"?",
        ["Move #%d: %s"] = "Sposta #%d: %s",
        ["Move a track to any position..."] = "Sposta un brano in qualsiasi posizione...",
        ["Move to #%d (bottom)"] = "Sposta al #%d (fondo)",
        ["Move to #1 (top)"] = "Sposta al #1 (cima)",
        ["Move to another position..."] = "Sposta in un'altra posizione...",
        ["Moved: #%d -> #%d"] = "Spostato: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Servono almeno 2 brani classificati",
        ["Need at least 3 ranked tracks to calibrate"] = "Servono almeno 3 brani per calibrare",
        ["Next page (%d–%d)"] = "Pagina successiva (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Nessun brano con %d*+ trovato",
        ["No backup file found on SD card"] = "Nessun backup trovato su SD",
        ["No direct comparisons recorded yet."] = "Nessun confronto diretto.",
        ["No excluded tracks"] = "Nessun brano escluso",
        ["Nothing to play yet"] = "Nulla da riprodurre",
        ["Order updated"] = "Ordine aggiornato",
        ["Order updated — tap Apply"] = "Aggiornato — tocca Applica",
        ["Page %d/%d"] = "Pag. %d/%d",
        ["Pause & save progress"] = "Pausa e salva progresso",
        ["Pause A"] = "Pausa A",
        ["Pause B"] = "Pausa B",
        ["Pick #%d of %d (best remaining)"] = "Scegli #%d di %d (migliore)",
        ["Pick exact rank in Top..."] = "Scegli posizione esatta...",
        ["Pick track to move"] = "Scegli il brano da spostare",
        ["Placed #%d: %s"] = "Posizione #%d: %s",
        ["Play from #%d"] = "Riproduci da #%d",
        ["Playlist: %s"] = "Playlist: %s",
        ["Press Back to return to your updated Top"] = "Premi Indietro per tornare al Top",
        ["Preview A (or hold track A)"] = "Ascolta A (o tieni premuto A)",
        ["Preview B (or hold track B)"] = "Ascolta B (o tieni premuto B)",
        ["Preview seek: %s"] = "Inizio anteprima: %s",
        ["Previous page (%d–%d)"] = "Pagina precedente (%d–%d)",
        ["Progress saved"] = "Progresso salvato",
        ["Quick session (%d duels)"] = "Sessione rapida (%d duelli)",
        ["Rank %d new tracks (~%d duels)"] = "Classifica %d nuovi (~%d duelli)",
        ["Rank 1 track (~%d duels)"] = "Valuta 1 brano (~%d duelli)",
        ["Rank all (%d tracks, ~%d duels)"] = "Valuta tutti (%d brani, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Posizione: #%d di %d  |  Stelle: %s",
        ["Ranking data reset"] = "Dati azzerati",
        ["Re-rank this track"] = "Riclassifica questo brano",
        ["Reorder %d tracks (drag & drop)..."] = "Riordina %d brani (trascina)...",
        ["Reorder %d tracks (step by step)..."] = "Riordina %d brani (uno per volta)...",
        ["Reorder tracks (drag & drop)..."] = "Riordina brani (trascina)...",
        ["Reorder tracks (step by step)..."] = "Riordina brani (uno per volta)...",
        ["Reset"] = "Azzera",
        ["Reset all VibraChart rankings and history?"] = "Azzerare tutto il Top e la cronologia?",
        ["Reset ranking data..."] = "Azzera tutti i dati...",
        ["Restore"] = "Ripristina",
        ["Restore backup from SD card"] = "Ripristina backup da SD",
        ["Restore backup from SD card? Current data will be replaced."] = "Ripristinare da SD? I dati attuali saranno sostituiti.",
        ["Round %d: %d confirmed, %d changed"] = "Turno %d: %d conferm., %d camb.",
        ["Save backup to SD card"] = "Salva backup su SD",
        ["Scanned %d / %d tracks..."] = "Analizzati %d / %d brani...",
        ["Scanning Top Rated library..."] = "Scansione libreria in corso...",
        ["Select source"] = "Seleziona sorgente",
        ["Session complete"] = "Sessione completata",
        ["Session paused: %d duels done, %d tracks left"] = "In pausa: %d duelli, %d brani rim.",
        ["Settings, Export & Backup"] = "Impostazioni, export e backup",
        ["Skip (pick other 5 tracks)"] = "Salta (altri 5 brani)",
        ["Skip this pair"] = "Salta questa coppia",
        ["Sort 5 tracks (drag & drop)"] = "Ordina 5 brani (trascina)",
        ["Source changed — syncing..."] = "Sorgente cambiata — sincronizzo...",
        ["Spot anomalies & distant (%d)"] = "Trova anomalie e distanti (%d)",
        ["Star-rating prior"] = "Usa stelle all'inizio",
        ["Start (0%)"] = "Inizio (0%)",
        ["Swapped #%d / #%d"] = "Scambiati: #%d / #%d",
        ["Thorough (high confidence)"] = "Accurato (alta affid.)",
        ["Top Rated (%d*+)"] = "Più votati (%d*+)",
        ["Top Rated (database)"] = "Più votati (libreria)",
        ["Top built! %d tracks · Confidence %d%%"] = "Top creato! %d brani · Affid. %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top pronto: %d brani · Affid. %d%%",
        ["Track Stats"] = "Statistiche brano",
        ["Track deferred"] = "Brano rimandato",
        ["Track duel history"] = "Cronologia duelli",
        ["Track excluded from Top"] = "Brano escluso dal Top",
        ["Track queued for re-ranking"] = "Riclassificazione brano...",
        ["Track restored to unranked queue"] = "Brano ripristinato in coda",
        ["Track source: %s"] = "Sorgente: %s",
        ["Uncertainty detected (%d tracks)"] = "Conflitto rilevato (%d brani)",
        ["Undo last answer"] = "Annulla ultima risposta",
        ["Unknown Artist"] = "Artista sconosciuto",
        ["Untitled"] = "Senza titolo",
        ["Verify · Checking position"] = "Verifica · Controllo posizione",
        ["VibraChart"] = "VibraChart — Top brani",
        ["VibraChart Settings"] = "Impostazioni VibraChart",
        ["VibraChart Top"] = "La mia classifica Top",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAutore: %s\n\nSorgente: %s\nIn classifica: %d  |  In attesa: %d  |  Esclusi: %d\nConfronti totali: %d  |  Conflitti risolti: %d\nAffidabilità: %d%%\nUltima calibrazione: %s\n\nCome funziona:\n- Tocca A o B per scegliere il brano migliore.\n- Tieni premuto A o B per ascoltare subito.\n- Tocca Modifica Top (o tieni premuto un brano) per trascinare o spostare.\n- Calibra quando vuoi: duelli vicini/lontani, ordina 5 brani o anomalie.\n- I cicli (A > B > C > A) aprono l'editor manuale.\n- Backup salvato su SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Vittorie: %d  |  Sconfitte: %d  |  Punti: %d",
        ["beat"] = "ha battuto",
        ["calib"] = "calibr.",
        ["insert"] = "inserim.",
        ["lost to"] = "ha perso contro",
        ["manual"] = "manuale",
        ["never"] = "mai",
        ["verify"] = "verifica",
    },
    ja = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "5曲校正 · ラウンド %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "5曲校正: %d回, %d一致, %d変更 (信頼度%d%%)",
        ["About & Statistics"] = "情報と統計",
        ["Accuracy mode: %s"] = "精度モード: %s",
        ["All tracks are already ranked!"] = "すべての曲がランク付け済みです！",
        ["Already scanning library"] = "すでにスキャン中です",
        ["Apply order & continue"] = "順序を適用して続行",
        ["Apply order & next round"] = "確定して次のラウンドへ",
        ["Backup failed: %s"] = "バックアップ失敗: %s",
        ["Backup restored (%d ranked tracks)"] = "復元完了 (%d曲)",
        ["Backup saved to SD card"] = "SDカードに保存しました",
        ["Balanced"] = "バランス",
        ["Build Top (%d unranked, ~%d duels)"] = "トップ作成 (%d曲未評価, 約%d回)",
        ["Calibrate Top"] = "トップを校正",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "校正完了: %d回, %d一致, %d変更 (%d%%)",
        ["Calibration mode"] = "校正モード",
        ["Calibration size: %d duels"] = "校正回数: %d回",
        ["Calibration · %d/%d"] = "校正 · %d/%d",
        ["Check unranked tracks"] = "未評価の曲を確認",
        ["Choose session length"] = "セッション長を選択",
        ["Conflict resolved!"] = "矛盾を解決しました！",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "矛盾: %s。好きな順に並べてください。",
        ["Continue Top (%d left, ~%d duels)"] = "トップ続行 (残り%d曲, 約%d回)",
        ["Continue ranking (%d tracks left)"] = "評価を続ける (残り%d曲)",
        ["Database read failed: %s"] = "DB読み込み失敗: %s",
        ["Defer this track for later"] = "この曲を後回しにする",
        ["Direct comparisons (%d):"] = "直接対決 (%d):",
        ["Drag grip on the left, then press Back"] = "左のハンドルをドラッグし戻る",
        ["Drag nearby (#%d–#%d)"] = "周辺をドラッグ (#%d–#%d)",
        ["Duel · %d/%d"] = "対決 · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "対決 · %d/%d (曲 %d/%d)",
        ["Duel · Step %d (~%d left)"] = "対決 · %d回目 (残り約%d)",
        ["Duels A/B: Full Top (%d)"] = "A/B対決: 全体 (%d回)",
        ["Edit Top"] = "トップを編集",
        ["Edit Top #%d–#%d"] = "トップ #%d–#%d",
        ["Edit Top (drag & drop)"] = "トップを編集 (ドラッグ)",
        ["Exclude from Top"] = "トップから除外",
        ["Excluded tracks (%d)"] = "除外された曲 (%d)",
        ["Export Top to .m3u playlist"] = ".m3uプレイリストへ出力",
        ["Export failed: %s"] = "エクスポート失敗: %s",
        ["Exported %d tracks to %s"] = "%d曲を %s に出力しました",
        ["Fast (min questions)"] = "高速 (最少回数)",
        ["Finish calibration"] = "校正を終了",
        ["Found %d new tracks to rank"] = "%d曲の未評価曲が見つかりました",
        ["Last answer undone"] = "直前の回答を取り消しました",
        ["Manual order"] = "並び替え: 上が上位",
        ["Min star rating: %d*+"] = "最低評価: %d*+",
        ["Move \"%s\" to which rank?"] = "\"%s\" の移動先は？",
        ["Move #%d: %s"] = "移動 #%d: %s",
        ["Move a track to any position..."] = "曲を任意の位置へ移動...",
        ["Move to #%d (bottom)"] = "#%d (最下位) へ移動",
        ["Move to #1 (top)"] = "#1 (最上位) へ移動",
        ["Move to another position..."] = "別の順位へ移動...",
        ["Moved: #%d -> #%d"] = "移動完了: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "編集には2曲以上必要です",
        ["Need at least 3 ranked tracks to calibrate"] = "校正には3曲以上必要です",
        ["Next page (%d–%d)"] = "次のページ (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "%d*+の評価曲が見つかりません",
        ["No backup file found on SD card"] = "SDカードにバックアップがありません",
        ["No direct comparisons recorded yet."] = "直接対決の記録はまだありません。",
        ["No excluded tracks"] = "除外された曲はありません",
        ["Nothing to play yet"] = "再生できる曲がまだありません",
        ["Order updated"] = "並び順を更新しました",
        ["Order updated — tap Apply"] = "更新済 — 適用をタップしてください",
        ["Page %d/%d"] = "%d/%dページ",
        ["Pause & save progress"] = "一時停止して保存",
        ["Pause A"] = "Aを一時停止",
        ["Pause B"] = "Bを一時停止",
        ["Pick #%d of %d (best remaining)"] = "#%d / %d を選択 (残りから最良)",
        ["Pick exact rank in Top..."] = "順位を直接指定...",
        ["Pick track to move"] = "移動する曲を選択",
        ["Placed #%d: %s"] = "#%d位に配置: %s",
        ["Play from #%d"] = "#%dから再生",
        ["Playlist: %s"] = "プレイリスト: %s",
        ["Press Back to return to your updated Top"] = "戻るボタンで最新のトップへ戻ります",
        ["Preview A (or hold track A)"] = "Aを試聴 (またはA長押し)",
        ["Preview B (or hold track B)"] = "Bを試聴 (またはB長押し)",
        ["Preview seek: %s"] = "試聴開始位置: %s",
        ["Previous page (%d–%d)"] = "前のページ (%d–%d)",
        ["Progress saved"] = "進捗を保存しました",
        ["Quick session (%d duels)"] = "クイックセッション (%d回)",
        ["Rank %d new tracks (~%d duels)"] = "新着%d曲をランク付け (約%d回)",
        ["Rank 1 track (~%d duels)"] = "1曲だけ評価 (約%d回)",
        ["Rank all (%d tracks, ~%d duels)"] = "すべて評価 (%d曲, 約%d回)",
        ["Rank: #%d of %d  |  Stars: %s"] = "順位: #%d / %d  |  評価: %s",
        ["Ranking data reset"] = "データを初期化しました",
        ["Re-rank this track"] = "この曲を再評価",
        ["Reorder %d tracks (drag & drop)..."] = "%d曲を並び替え (ドラッグ)...",
        ["Reorder %d tracks (step by step)..."] = "%d曲を1曲ずつ選択...",
        ["Reorder tracks (drag & drop)..."] = "曲を並び替え (ドラッグ)...",
        ["Reorder tracks (step by step)..."] = "曲を1曲ずつ選択...",
        ["Reset"] = "初期化",
        ["Reset all VibraChart rankings and history?"] = "すべてのランキングと履歴を初期化しますか？",
        ["Reset ranking data..."] = "ランキングを初期化...",
        ["Restore"] = "復元",
        ["Restore backup from SD card"] = "SDカードから復元",
        ["Restore backup from SD card? Current data will be replaced."] = "SDから復元しますか？現在のデータは上書きされます。",
        ["Round %d: %d confirmed, %d changed"] = "ラウンド%d: %d一致, %d変更",
        ["Save backup to SD card"] = "SDカードにバックアップ",
        ["Scanned %d / %d tracks..."] = "%d / %d 曲をスキャン済...",
        ["Scanning Top Rated library..."] = "高評価ライブラリをスキャン中...",
        ["Select source"] = "ソースを選択",
        ["Session complete"] = "セッション完了",
        ["Session paused: %d duels done, %d tracks left"] = "一時停止: %d回完了, 残り%d曲",
        ["Settings, Export & Backup"] = "設定・エクスポート・バックアップ",
        ["Skip (pick other 5 tracks)"] = "スキップ (別の5曲)",
        ["Skip this pair"] = "このペアをスキップ",
        ["Sort 5 tracks (drag & drop)"] = "5曲を並び替え (ドラッグ)",
        ["Source changed — syncing..."] = "ソースを変更しました — 同期中...",
        ["Spot anomalies & distant (%d)"] = "ズレ・遠距離チェック (%d回)",
        ["Star-rating prior"] = "星評価を初期目安に使う",
        ["Start (0%)"] = "先頭 (0%)",
        ["Swapped #%d / #%d"] = "入れ替え: #%d / #%d",
        ["Thorough (high confidence)"] = "精密 (高信頼)",
        ["Top Rated (%d*+)"] = "高評価 (%d*+)",
        ["Top Rated (database)"] = "高評価 (ライブラリ)",
        ["Top built! %d tracks · Confidence %d%%"] = "トップ完成！ %d曲 · 信頼度%d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "トップ完成: %d曲 · 信頼度%d%%",
        ["Track Stats"] = "曲の統計",
        ["Track deferred"] = "曲を後回しにしました",
        ["Track duel history"] = "対決履歴を見る",
        ["Track excluded from Top"] = "トップから除外しました",
        ["Track queued for re-ranking"] = "再評価を開始します...",
        ["Track restored to unranked queue"] = "未評価キューに戻しました",
        ["Track source: %s"] = "ソース: %s",
        ["Uncertainty detected (%d tracks)"] = "矛盾を検出 (%d曲)",
        ["Undo last answer"] = "直前の回答を戻す",
        ["Unknown Artist"] = "不明なアーティスト",
        ["Untitled"] = "無題",
        ["Verify · Checking position"] = "確認 · 順位チェック",
        ["VibraChart"] = "VibraChart — マイトップ",
        ["VibraChart Settings"] = "VibraChart 設定",
        ["VibraChart Top"] = "マイトップランキング",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\n作者: %s\n\nソース: %s\nランク済: %d  |  未評価: %d  |  除外: %d\n総対決数: %d  |  矛盾解決: %d\n信頼度: %d%%\n最終校正: %s\n\n使い方:\n- AまたはBをタップして好きな曲を選びます。\n- A/Bを長押しするとその場で試聴できます。\n- トップ編集(または曲の長押し)でドラッグ並び替えや順位移動ができます。\n- いつでも校正可能: 近距離/遠距離対決、5曲並び替え、ズレ検出。\n- 矛盾 (A > B > C > A) は手動並び替えで解消します。\n- バックアップはSDに保存されます (.plugins/VibraChart/backup.vcb)。",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "勝: %d  |  敗: %d  |  スコア: %d",
        ["beat"] = "勝利:",
        ["calib"] = "校正",
        ["insert"] = "挿入",
        ["lost to"] = "敗北:",
        ["manual"] = "手動",
        ["never"] = "未実施",
        ["verify"] = "確認",
    },
    nl = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "5-nummers kalibratie · Ronde %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "5-nrs kalibr.: %d rondes, %d bev., %d gew. (%d%%)",
        ["About & Statistics"] = "Over & statistieken",
        ["Accuracy mode: %s"] = "Nauwkeurigheid: %s",
        ["All tracks are already ranked!"] = "Alle nummers zijn al gerangschikt!",
        ["Already scanning library"] = "Scannen is al bezig",
        ["Apply order & continue"] = "Toepassen & doorgaan",
        ["Apply order & next round"] = "Toepassen & volgende ronde",
        ["Backup failed: %s"] = "Back-up mislukt: %s",
        ["Backup restored (%d ranked tracks)"] = "Hersteld (%d nummers)",
        ["Backup saved to SD card"] = "Back-up op SD opgeslagen",
        ["Balanced"] = "Gebalanceerd",
        ["Build Top (%d unranked, ~%d duels)"] = "Top bouwen (%d ongerangschikt, ~%d)",
        ["Calibrate Top"] = "Top kalibreren",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Kalibr.: %d duels, %d bev., %d gew. (%d%%)",
        ["Calibration mode"] = "Kalibratiemodus",
        ["Calibration size: %d duels"] = "Kalibratie: %d duels",
        ["Calibration · %d/%d"] = "Kalibratie · %d/%d",
        ["Check unranked tracks"] = "Ongerangschikte nummers zoeken",
        ["Choose session length"] = "Kies sessielengte",
        ["Conflict resolved!"] = "Conflict opgelost!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Conflict: %s. Zet deze nummers van best naar minst.",
        ["Continue Top (%d left, ~%d duels)"] = "Top hervatten (%d over, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Doorgaan (%d nummers over)",
        ["Database read failed: %s"] = "Database lezen mislukt: %s",
        ["Defer this track for later"] = "Dit nummer uitstellen",
        ["Direct comparisons (%d):"] = "Directe vergelijkingen (%d):",
        ["Drag grip on the left, then press Back"] = "Sleep links en druk op Terug",
        ["Drag nearby (#%d–#%d)"] = "In buurt slepen (#%d–#%d)",
        ["Duel · %d/%d"] = "Duel · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duel · %d/%d (Nr %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duel · Stap %d (~%d over)",
        ["Duels A/B: Full Top (%d)"] = "Duels A/B: Hele Top (%d)",
        ["Edit Top"] = "Top bewerken",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Top bewerken (slepen)",
        ["Exclude from Top"] = "Uitsluiten van Top",
        ["Excluded tracks (%d)"] = "Uitgesloten nummers (%d)",
        ["Export Top to .m3u playlist"] = "Exporteren naar .m3u",
        ["Export failed: %s"] = "Export mislukt: %s",
        ["Exported %d tracks to %s"] = "%d nummers geëxporteerd naar %s",
        ["Fast (min questions)"] = "Snel (min. vragen)",
        ["Finish calibration"] = "Kalibratie voltooien",
        ["Found %d new tracks to rank"] = "%d nieuwe nummers gevonden",
        ["Last answer undone"] = "Antwoord ongedaan gemaakt",
        ["Manual order"] = "Volgorde: beste bovenaan",
        ["Min star rating: %d*+"] = "Min. beoordeling: %d*+",
        ["Move \"%s\" to which rank?"] = "Naar welke plek: \"%s\"?",
        ["Move #%d: %s"] = "Verplaats #%d: %s",
        ["Move a track to any position..."] = "Nummer naar een andere plek verplaatsen...",
        ["Move to #%d (bottom)"] = "Naar #%d (onderaan)",
        ["Move to #1 (top)"] = "Naar #1 (bovenaan)",
        ["Move to another position..."] = "Naar andere plek verplaatsen...",
        ["Moved: #%d -> #%d"] = "Verplaatst: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Minstens 2 nummers nodig om te bewerken",
        ["Need at least 3 ranked tracks to calibrate"] = "Minstens 3 nummers nodig",
        ["Next page (%d–%d)"] = "Volgende pagina (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Geen nummers met %d*+ gevonden",
        ["No backup file found on SD card"] = "Geen back-upbestand op SD",
        ["No direct comparisons recorded yet."] = "Nog geen directe vergelijkingen.",
        ["No excluded tracks"] = "Geen uitgesloten nummers",
        ["Nothing to play yet"] = "Nog niets om af te spelen",
        ["Order updated"] = "Volgorde bijgewerkt",
        ["Order updated — tap Apply"] = "Bijgewerkt — tik op Toepassen",
        ["Page %d/%d"] = "Pag. %d/%d",
        ["Pause & save progress"] = "Pauzeren & opslaan",
        ["Pause A"] = "Pauzeer A",
        ["Pause B"] = "Pauzeer B",
        ["Pick #%d of %d (best remaining)"] = "Kies #%d van %d (beste over)",
        ["Pick exact rank in Top..."] = "Kies exacte positie...",
        ["Pick track to move"] = "Kies nummer om te verplaatsen",
        ["Placed #%d: %s"] = "Geplaatst #%d: %s",
        ["Play from #%d"] = "Afspelen vanaf #%d",
        ["Playlist: %s"] = "Afspeellijst: %s",
        ["Press Back to return to your updated Top"] = "Druk op Terug voor de bijgewerkte Top",
        ["Preview A (or hold track A)"] = "Luister A (of houd A vast)",
        ["Preview B (or hold track B)"] = "Luister B (of houd B vast)",
        ["Preview seek: %s"] = "Voorbeeldstart: %s",
        ["Previous page (%d–%d)"] = "Vorige pagina (%d–%d)",
        ["Progress saved"] = "Voortgang opgeslagen",
        ["Quick session (%d duels)"] = "Snelle sessie (%d duels)",
        ["Rank %d new tracks (~%d duels)"] = "%d nieuwe nummers (~%d duels)",
        ["Rank 1 track (~%d duels)"] = "1 nummer rangschikken (~%d duels)",
        ["Rank all (%d tracks, ~%d duels)"] = "Alles rangschikken (%d nrs, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Positie: #%d van %d  |  Sterren: %s",
        ["Ranking data reset"] = "Gegevens gereset",
        ["Re-rank this track"] = "Opnieuw rangschikken",
        ["Reorder %d tracks (drag & drop)..."] = "%d nummers ordenen (slepen)...",
        ["Reorder %d tracks (step by step)..."] = "%d nummers ordenen (stap voor stap)...",
        ["Reorder tracks (drag & drop)..."] = "Nummers ordenen (slepen)...",
        ["Reorder tracks (step by step)..."] = "Nummers ordenen (stap voor stap)...",
        ["Reset"] = "Resetten",
        ["Reset all VibraChart rankings and history?"] = "Alle VibraChart-gegevens wissen?",
        ["Reset ranking data..."] = "Ranglijst resetten...",
        ["Restore"] = "Herstellen",
        ["Restore backup from SD card"] = "Back-up van SD herstellen",
        ["Restore backup from SD card? Current data will be replaced."] = "Herstellen van SD? Huidige gegevens worden vervangen.",
        ["Round %d: %d confirmed, %d changed"] = "Ronde %d: %d bevestigd, %d gewijzigd",
        ["Save backup to SD card"] = "Back-up op SD opslaan",
        ["Scanned %d / %d tracks..."] = "%d / %d nummers gescand...",
        ["Scanning Top Rated library..."] = "Bibliotheek wordt gescand...",
        ["Select source"] = "Selecteer bron",
        ["Session complete"] = "Sessie voltooid",
        ["Session paused: %d duels done, %d tracks left"] = "Gepauzeerd: %d duels, %d nrs over",
        ["Settings, Export & Backup"] = "Instellingen, export & back-up",
        ["Skip (pick other 5 tracks)"] = "Overslaan (5 andere nummers)",
        ["Skip this pair"] = "Dit paar overslaan",
        ["Sort 5 tracks (drag & drop)"] = "5 nummers sorteren (slepen)",
        ["Source changed — syncing..."] = "Bron gewijzigd — synchroniseren...",
        ["Spot anomalies & distant (%d)"] = "Uitschieters & ver weg (%d)",
        ["Star-rating prior"] = "Sterren als startwaarde",
        ["Start (0%)"] = "Start (0%)",
        ["Swapped #%d / #%d"] = "Gewisseld: #%d / #%d",
        ["Thorough (high confidence)"] = "Grondig (hoge zekerheid)",
        ["Top Rated (%d*+)"] = "Hoogst beoordeeld (%d*+)",
        ["Top Rated (database)"] = "Hoogst beoordeeld (bibliotheek)",
        ["Top built! %d tracks · Confidence %d%%"] = "Top gebouwd! %d nrs · Zekerheid %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top gereed: %d nrs · Zekerheid %d%%",
        ["Track Stats"] = "Nummerstatistieken",
        ["Track deferred"] = "Nummer uitgesteld",
        ["Track duel history"] = "Duelgeschiedenis",
        ["Track excluded from Top"] = "Nummer uitgesloten",
        ["Track queued for re-ranking"] = "Opnieuw rangschikken...",
        ["Track restored to unranked queue"] = "Teruggezet in wachtrij",
        ["Track source: %s"] = "Bron: %s",
        ["Uncertainty detected (%d tracks)"] = "Tegenstrijdigheid (%d nummers)",
        ["Undo last answer"] = "Laatste antwoord ongedaan maken",
        ["Unknown Artist"] = "Onbekende artiest",
        ["Untitled"] = "Naamloos",
        ["Verify · Checking position"] = "Controle · Positie verifiëren",
        ["VibraChart"] = "VibraChart — Topnummers",
        ["VibraChart Settings"] = "VibraChart-instellingen",
        ["VibraChart Top"] = "Mijn Toplijst",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAuteur: %s\n\nBron: %s\nGerangschikt: %d  |  Open: %d  |  Uitgesloten: %d\nVergelijkingen: %d  |  Conflicten opgelost: %d\nZekerheid: %d%%\nLaatste kalibratie: %s\n\nZo werkt het:\n- Tik op A of B om het betere nummer te kiezen.\n- Houd A of B ingedrukt om direct te luisteren.\n- Tik op Top bewerken (of houd een nummer vast) om te slepen of verplaatsen.\n- Kalibreer wanneer je wilt: nabij/ver duels, 5 nummers sorteren of uitschieters.\n- Conflicten (A > B > C > A) openen de handmatige editor.\n- Back-ups staan op SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Winst: %d  |  Verlies: %d  |  Score: %d",
        ["beat"] = "versloeg",
        ["calib"] = "kalibr.",
        ["insert"] = "invoegen",
        ["lost to"] = "verloor van",
        ["manual"] = "handmatig",
        ["never"] = "nooit",
        ["verify"] = "controle",
    },
    pt = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Calibração 5 faixas · Rodada %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Calibr. 5 faixas: %d rod., %d conf., %d alt. (%d%%)",
        ["About & Statistics"] = "Sobre e estatísticas",
        ["Accuracy mode: %s"] = "Precisão: %s",
        ["All tracks are already ranked!"] = "Todas as faixas já estão classificadas!",
        ["Already scanning library"] = "Análise já em andamento",
        ["Apply order & continue"] = "Aplicar ordem e continuar",
        ["Apply order & next round"] = "Aplicar e próxima rodada",
        ["Backup failed: %s"] = "Falha no backup: %s",
        ["Backup restored (%d ranked tracks)"] = "Restaurado (%d faixas)",
        ["Backup saved to SD card"] = "Backup salvo no SD",
        ["Balanced"] = "Equilibrado",
        ["Build Top (%d unranked, ~%d duels)"] = "Criar Top (%d sem nota, ~%d duelos)",
        ["Calibrate Top"] = "Calibrar Top",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Calibr.: %d duelos, %d conf., %d alt. (%d%%)",
        ["Calibration mode"] = "Modo de calibração",
        ["Calibration size: %d duels"] = "Calibração: %d duelos",
        ["Calibration · %d/%d"] = "Calibração · %d/%d",
        ["Check unranked tracks"] = "Verificar faixas sem classificação",
        ["Choose session length"] = "Escolher duração",
        ["Conflict resolved!"] = "Conflito resolvido!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Conflito: %s. Ordene estas faixas da melhor para a pior.",
        ["Continue Top (%d left, ~%d duels)"] = "Continuar Top (restam %d, ~%d)",
        ["Continue ranking (%d tracks left)"] = "Continuar (restam %d faixas)",
        ["Database read failed: %s"] = "Falha ao ler BD: %s",
        ["Defer this track for later"] = "Adiar esta faixa",
        ["Direct comparisons (%d):"] = "Comparações diretas (%d):",
        ["Drag grip on the left, then press Back"] = "Arraste à esquerda e pressione Voltar",
        ["Drag nearby (#%d–#%d)"] = "Arrastar perto (#%d–#%d)",
        ["Duel · %d/%d"] = "Duelo · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Duelo · %d/%d (Faixa %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Duelo · Passo %d (~%d rest.)",
        ["Duels A/B: Full Top (%d)"] = "Duelos A/B: Top inteiro (%d)",
        ["Edit Top"] = "Editar Top",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Editar Top (arrastar)",
        ["Exclude from Top"] = "Excluir do Top",
        ["Excluded tracks (%d)"] = "Faixas excluídas (%d)",
        ["Export Top to .m3u playlist"] = "Exportar Top para .m3u",
        ["Export failed: %s"] = "Falha ao exportar: %s",
        ["Exported %d tracks to %s"] = "%d faixas exportadas para %s",
        ["Fast (min questions)"] = "Rápido (mín. perguntas)",
        ["Finish calibration"] = "Finalizar calibração",
        ["Found %d new tracks to rank"] = "%d novas faixas encontradas",
        ["Last answer undone"] = "Resposta desfeita",
        ["Manual order"] = "Ordem: melhor no topo",
        ["Min star rating: %d*+"] = "Nota mínima: %d*+",
        ["Move \"%s\" to which rank?"] = "Qual posição para \"%s\"?",
        ["Move #%d: %s"] = "Mover #%d: %s",
        ["Move a track to any position..."] = "Mover faixa para qualquer posição...",
        ["Move to #%d (bottom)"] = "Mover para #%d (fim)",
        ["Move to #1 (top)"] = "Mover para #1 (topo)",
        ["Move to another position..."] = "Mover para outra posição...",
        ["Moved: #%d -> #%d"] = "Movido: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Precisa de pelo menos 2 faixas",
        ["Need at least 3 ranked tracks to calibrate"] = "Precisa de pelo menos 3 faixas",
        ["Next page (%d–%d)"] = "Próxima página (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Nenhuma faixa com %d*+ encontrada",
        ["No backup file found on SD card"] = "Nenhum backup encontrado no SD",
        ["No direct comparisons recorded yet."] = "Sem comparações diretas ainda.",
        ["No excluded tracks"] = "Nenhuma faixa excluída",
        ["Nothing to play yet"] = "Nada para tocar ainda",
        ["Order updated"] = "Ordem atualizada",
        ["Order updated — tap Apply"] = "Atualizado — toque em Aplicar",
        ["Page %d/%d"] = "Pág. %d/%d",
        ["Pause & save progress"] = "Pausar e salvar",
        ["Pause A"] = "Pausar A",
        ["Pause B"] = "Pausar B",
        ["Pick #%d of %d (best remaining)"] = "Escolha #%d de %d (melhor)",
        ["Pick exact rank in Top..."] = "Escolher posição exata...",
        ["Pick track to move"] = "Escolher faixa para mover",
        ["Placed #%d: %s"] = "Posição #%d: %s",
        ["Play from #%d"] = "Tocar a partir de #%d",
        ["Playlist: %s"] = "Playlist: %s",
        ["Press Back to return to your updated Top"] = "Pressione Voltar para ver o Top",
        ["Preview A (or hold track A)"] = "Ouvir A (ou segurar A)",
        ["Preview B (or hold track B)"] = "Ouvir B (ou segurar B)",
        ["Preview seek: %s"] = "Início da prévia: %s",
        ["Previous page (%d–%d)"] = "Página anterior (%d–%d)",
        ["Progress saved"] = "Progresso salvo",
        ["Quick session (%d duels)"] = "Sessão rápida (%d duelos)",
        ["Rank %d new tracks (~%d duels)"] = "Classificar %d novas (~%d duelos)",
        ["Rank 1 track (~%d duels)"] = "Classificar 1 faixa (~%d duelos)",
        ["Rank all (%d tracks, ~%d duels)"] = "Classificar tudo (%d faixas, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Posição: #%d de %d  |  Nota: %s",
        ["Ranking data reset"] = "Dados redefinidos",
        ["Re-rank this track"] = "Reclassificar esta faixa",
        ["Reorder %d tracks (drag & drop)..."] = "Reordenar %d faixas (arrastar)...",
        ["Reorder %d tracks (step by step)..."] = "Reordenar %d faixas (passo a passo)...",
        ["Reorder tracks (drag & drop)..."] = "Reordenar faixas (arrastar)...",
        ["Reorder tracks (step by step)..."] = "Reordenar faixas (passo a passo)...",
        ["Reset"] = "Redefinir",
        ["Reset all VibraChart rankings and history?"] = "Apagar todo o Top e o histórico?",
        ["Reset ranking data..."] = "Redefinir todos os dados...",
        ["Restore"] = "Restaurar",
        ["Restore backup from SD card"] = "Restaurar backup do SD",
        ["Restore backup from SD card? Current data will be replaced."] = "Restaurar do SD? Os dados atuais serão substituídos.",
        ["Round %d: %d confirmed, %d changed"] = "Rodada %d: %d confirm., %d alter.",
        ["Save backup to SD card"] = "Salvar backup no SD",
        ["Scanned %d / %d tracks..."] = "%d / %d faixas analisadas...",
        ["Scanning Top Rated library..."] = "Analisando biblioteca...",
        ["Select source"] = "Selecionar fonte",
        ["Session complete"] = "Sessão concluída",
        ["Session paused: %d duels done, %d tracks left"] = "Pausado: %d duelos, %d restantes",
        ["Settings, Export & Backup"] = "Configurações, exportar e backup",
        ["Skip (pick other 5 tracks)"] = "Pular (outras 5 faixas)",
        ["Skip this pair"] = "Pular este par",
        ["Sort 5 tracks (drag & drop)"] = "Ordenar 5 faixas (arrastar)",
        ["Source changed — syncing..."] = "Fonte alterada — sincronizando...",
        ["Spot anomalies & distant (%d)"] = "Detectar anomalias (%d)",
        ["Star-rating prior"] = "Usar estrelas no início",
        ["Start (0%)"] = "Início (0%)",
        ["Swapped #%d / #%d"] = "Trocado: #%d / #%d",
        ["Thorough (high confidence)"] = "Preciso (alta confiança)",
        ["Top Rated (%d*+)"] = "Mais bem avaliadas (%d*+)",
        ["Top Rated (database)"] = "Mais bem avaliadas (BD)",
        ["Top built! %d tracks · Confidence %d%%"] = "Top pronto! %d faixas · Conf. %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top pronto: %d faixas · Conf. %d%%",
        ["Track Stats"] = "Estatísticas da faixa",
        ["Track deferred"] = "Faixa adiada",
        ["Track duel history"] = "Histórico de duelos",
        ["Track excluded from Top"] = "Faixa excluída do Top",
        ["Track queued for re-ranking"] = "Reclassificando faixa...",
        ["Track restored to unranked queue"] = "Faixa restaurada para a fila",
        ["Track source: %s"] = "Fonte: %s",
        ["Uncertainty detected (%d tracks)"] = "Conflito detectado (%d faixas)",
        ["Undo last answer"] = "Desfazer última resposta",
        ["Unknown Artist"] = "Artista desconhecido",
        ["Untitled"] = "Sem título",
        ["Verify · Checking position"] = "Verificação · Checando posição",
        ["VibraChart"] = "VibraChart — Top faixas",
        ["VibraChart Settings"] = "Configurações VibraChart",
        ["VibraChart Top"] = "Meu Top de faixas",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nAutor: %s\n\nFonte: %s\nNo Top: %d  |  Pendentes: %d  |  Excluídas: %d\nComparações: %d  |  Conflitos resolvidos: %d\nConfiança: %d%%\nÚltima calibração: %s\n\nComo funciona:\n- Toque em A ou B para escolher a melhor faixa.\n- Segure A ou B para ouvir na própria tela.\n- Toque em Editar Top (ou segure uma faixa) para arrastar ou mover.\n- Calibre quando quiser: duelos próximos/distantes, ordenar 5 faixas ou anomalias.\n- Ciclos (A > B > C > A) abrem o editor manual.\n- Backups são salvos no SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Vitórias: %d  |  Derrotas: %d  |  Pontos: %d",
        ["beat"] = "venceu",
        ["calib"] = "calibr.",
        ["insert"] = "inserção",
        ["lost to"] = "perdeu para",
        ["manual"] = "manual",
        ["never"] = "nunca",
        ["verify"] = "verif.",
    },
    ru = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Калибровка 5 треков · Раунд %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Калибровка по 5: %d раунд., %d совп., %d изм. (%d%%)",
        ["About & Statistics"] = "Статистика и справка",
        ["Accuracy mode: %s"] = "Точность: %s",
        ["All tracks are already ranked!"] = "Все треки уже в топе!",
        ["Already scanning library"] = "Сканирование уже выполняется",
        ["Apply order & continue"] = "Применить порядок и продолжить",
        ["Apply order & next round"] = "Применить и следующий раунд",
        ["Backup failed: %s"] = "Ошибка бэкапа: %s",
        ["Backup restored (%d ranked tracks)"] = "Бэкап восстановлен (%d треков)",
        ["Backup saved to SD card"] = "Бэкап сохранён на SD-карту",
        ["Balanced"] = "Сбалансированный",
        ["Build Top (%d unranked, ~%d duels)"] = "Построить топ (%d треков, ~%d вопр.)",
        ["Calibrate Top"] = "Калибровка топа",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Калибровка: %d сравн., %d совп., %d изм. (%d%%)",
        ["Calibration mode"] = "Режим калибровки",
        ["Calibration size: %d duels"] = "Калибровка: %d сравнений",
        ["Calibration · %d/%d"] = "Калибровка · %d/%d",
        ["Check unranked tracks"] = "Проверить неоценённые треки",
        ["Choose session length"] = "Выберите размер сессии",
        ["Conflict resolved!"] = "Неопределённость устранена!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Конфликт: %s. Расставьте треки от лучшего к худшему.",
        ["Continue Top (%d left, ~%d duels)"] = "Продолжить топ (осталось %d, ~%d вопр.)",
        ["Continue ranking (%d tracks left)"] = "Продолжить оценку (осталось %d)",
        ["Database read failed: %s"] = "Не удалось прочитать БД: %s",
        ["Defer this track for later"] = "Отложить трек на потом",
        ["Direct comparisons (%d):"] = "Прямые сравнения (%d):",
        ["Drag grip on the left, then press Back"] = "Тяните за левую ручку, затем Назад",
        ["Drag nearby (#%d–#%d)"] = "Перетащить рядом (#%d–#%d)",
        ["Duel · %d/%d"] = "Сравнение · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Сравнение · %d/%d (Трек %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Сравнение · Шаг %d (~%d ост.)",
        ["Duels A/B: Full Top (%d)"] = "Дуэли A/B: весь топ (%d)",
        ["Edit Top"] = "Редактировать топ",
        ["Edit Top #%d–#%d"] = "Топ #%d–#%d",
        ["Edit Top (drag & drop)"] = "Редактировать топ",
        ["Exclude from Top"] = "Исключить из топа",
        ["Excluded tracks (%d)"] = "Исключённые треки (%d)",
        ["Export Top to .m3u playlist"] = "Экспорт топа в плейлист .m3u",
        ["Export failed: %s"] = "Ошибка экспорта: %s",
        ["Exported %d tracks to %s"] = "Экспортировано %d треков в %s",
        ["Fast (min questions)"] = "Быстрый (мин. вопросов)",
        ["Finish calibration"] = "Завершить калибровку",
        ["Found %d new tracks to rank"] = "Найдено новых треков для оценки: %d",
        ["Last answer undone"] = "Последний ответ отменён",
        ["Manual order"] = "Расставьте: лучший сверху",
        ["Min star rating: %d*+"] = "Мин. оценка: %d*+",
        ["Move \"%s\" to which rank?"] = "Куда: «%s»?",
        ["Move #%d: %s"] = "Переместить #%d: %s",
        ["Move a track to any position..."] = "Переместить трек на любую позицию...",
        ["Move to #%d (bottom)"] = "В самый конец (#%d)",
        ["Move to #1 (top)"] = "В начало топа (#1)",
        ["Move to another position..."] = "Переместить на позицию...",
        ["Moved: #%d -> #%d"] = "Перемещено: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Для редактирования нужно минимум 2 трека",
        ["Need at least 3 ranked tracks to calibrate"] = "Для калибровки нужно минимум 3 трека",
        ["Next page (%d–%d)"] = "Следующая страница (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Не найдено треков с оценкой %d*+",
        ["No backup file found on SD card"] = "Файл бэкапа на SD-карте не найден",
        ["No direct comparisons recorded yet."] = "Прямых сравнений пока нет.",
        ["No excluded tracks"] = "Нет исключённых треков",
        ["Nothing to play yet"] = "В топе пока нет треков",
        ["Order updated"] = "Порядок обновлён",
        ["Order updated — tap Apply"] = "Порядок обновлён — нажмите «Применить»",
        ["Page %d/%d"] = "Стр. %d/%d",
        ["Pause & save progress"] = "Пауза и сохранить",
        ["Pause A"] = "Пауза A",
        ["Pause B"] = "Пауза B",
        ["Pick #%d of %d (best remaining)"] = "Выберите #%d из %d (лучший)",
        ["Pick exact rank in Top..."] = "Выбрать позицию в топе...",
        ["Pick track to move"] = "Выберите трек для перемещения",
        ["Placed #%d: %s"] = "Позиция #%d: %s",
        ["Play from #%d"] = "Играть с #%d",
        ["Playlist: %s"] = "Плейлист: %s",
        ["Press Back to return to your updated Top"] = "Нажмите Назад, чтобы вернуться к топу",
        ["Preview A (or hold track A)"] = "Послушать A (или удержать A)",
        ["Preview B (or hold track B)"] = "Послушать B (или удержать B)",
        ["Preview seek: %s"] = "Старт превью: %s",
        ["Previous page (%d–%d)"] = "Предыдущая страница (%d–%d)",
        ["Progress saved"] = "Прогресс сохранён",
        ["Quick session (%d duels)"] = "Короткая сессия (%d вопр.)",
        ["Rank %d new tracks (~%d duels)"] = "Оценить новые треки: %d (~%d вопр.)",
        ["Rank 1 track (~%d duels)"] = "Оценить 1 трек (~%d вопр.)",
        ["Rank all (%d tracks, ~%d duels)"] = "Оценить все (%d треков, ~%d вопр.)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Позиция: #%d из %d  |  Оценка: %s",
        ["Ranking data reset"] = "Данные топа сброшены",
        ["Re-rank this track"] = "Переоценить трек (встроить заново)",
        ["Reorder %d tracks (drag & drop)..."] = "Расставить %d треков (перетаскивание)...",
        ["Reorder %d tracks (step by step)..."] = "Расставить %d треков (по одному)...",
        ["Reorder tracks (drag & drop)..."] = "Расставить порядок (перетаскивание)...",
        ["Reorder tracks (step by step)..."] = "Расставить порядок (по одному)...",
        ["Reset"] = "Сбросить",
        ["Reset all VibraChart rankings and history?"] = "Сбросить весь топ и историю сравнений?",
        ["Reset ranking data..."] = "Сбросить весь топ...",
        ["Restore"] = "Восстановить",
        ["Restore backup from SD card"] = "Восстановить бэкап с SD-карты",
        ["Restore backup from SD card? Current data will be replaced."] = "Восстановить бэкап с SD? Текущий топ будет заменён.",
        ["Round %d: %d confirmed, %d changed"] = "Раунд %d: %d совпад., %d измен.",
        ["Save backup to SD card"] = "Сохранить бэкап на SD-карту",
        ["Scanned %d / %d tracks..."] = "Проверено %d / %d треков...",
        ["Scanning Top Rated library..."] = "Поиск треков «С высокой оценкой»...",
        ["Select source"] = "Выберите источник треков",
        ["Session complete"] = "Сессия завершена",
        ["Session paused: %d duels done, %d tracks left"] = "Сессия завершена: %d сравн., осталось: %d",
        ["Settings, Export & Backup"] = "Настройки, экспорт и бэкап",
        ["Skip (pick other 5 tracks)"] = "Пропустить (другие 5 треков)",
        ["Skip this pair"] = "Пропустить пару",
        ["Sort 5 tracks (drag & drop)"] = "Сортировка по 5 треков",
        ["Source changed — syncing..."] = "Источник изменён — синхронизация...",
        ["Spot anomalies & distant (%d)"] = "Поиск неровностей и дальние (%d)",
        ["Star-rating prior"] = "Учитывать звёзды при старте",
        ["Start (0%)"] = "С начала (0%)",
        ["Swapped #%d / #%d"] = "Перестановка: #%d / #%d",
        ["Thorough (high confidence)"] = "Точный (высокая уверенность)",
        ["Top Rated (%d*+)"] = "С высокой оценкой (%d*+)",
        ["Top Rated (database)"] = "С высокой оценкой (библиотека)",
        ["Top built! %d tracks · Confidence %d%%"] = "Топ сформирован! %d треков · %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Топ готов: %d треков · Уверенность %d%%",
        ["Track Stats"] = "Статистика трека",
        ["Track deferred"] = "Трек отложен на потом",
        ["Track duel history"] = "История сравнений трека",
        ["Track excluded from Top"] = "Трек исключён из топа",
        ["Track queued for re-ranking"] = "Переоценка трека...",
        ["Track restored to unranked queue"] = "Трек возвращён в очередь оценки",
        ["Track source: %s"] = "Источник: %s",
        ["Uncertainty detected (%d tracks)"] = "Неопределённость (%d треков)",
        ["Undo last answer"] = "Отменить прошлый ответ",
        ["Unknown Artist"] = "Неизвестный исполнитель",
        ["Untitled"] = "Без названия",
        ["Verify · Checking position"] = "Проверка · Уточнение позиции",
        ["VibraChart"] = "VibraChart — Топ треков",
        ["VibraChart Settings"] = "Настройки VibraChart",
        ["VibraChart Top"] = "Топ любимых треков",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nАвтор: %s\n\nИсточник: %s\nВ топе: %d  |  Не оценено: %d  |  Исключено: %d\nВсего сравнений: %d  |  Разрешено конфликтов: %d\nУверенность топа: %d%%\nПоследняя калибровка: %s\n\nКак пользоваться:\n- Нажмите на трек A или B, чтобы выбрать лучший.\n- Удерживайте A или B (или нажмите «Послушать»), чтобы включить трек прямо на экране.\n- Нажмите «Редактировать топ» (или удерживайте любой трек), чтобы перетаскивать треки или перенести на нужную позицию.\n- Калибровку можно запускать в любой момент: близкие и дальние дуэли, сортировка по 5 треков или поиск неровностей.\n- При цикле (A > B > C > A) откроется экран ручной расстановки.\n- Бэкап сохраняется на SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Побед: %d  |  Поражений: %d  |  Рейтинг: %d",
        ["beat"] = "победил",
        ["calib"] = "калибр.",
        ["insert"] = "вставка",
        ["lost to"] = "уступил",
        ["manual"] = "вручную",
        ["never"] = "не проводилась",
        ["verify"] = "проверка",
    },
    uk = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Калібрування 5 треків · Раунд %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Калібрування по 5: %d раунд., %d збіг., %d змін (%d%%)",
        ["About & Statistics"] = "Статистика та довідка",
        ["Accuracy mode: %s"] = "Точність: %s",
        ["All tracks are already ranked!"] = "Усі треки вже у топі!",
        ["Already scanning library"] = "Сканування вже виконується",
        ["Apply order & continue"] = "Застосувати порядок і продовжити",
        ["Apply order & next round"] = "Застосувати і наступний раунд",
        ["Backup failed: %s"] = "Помилка бекапу: %s",
        ["Backup restored (%d ranked tracks)"] = "Бекап відновлено (%d треків)",
        ["Backup saved to SD card"] = "Бекап збережено на SD-карту",
        ["Balanced"] = "Збалансований",
        ["Build Top (%d unranked, ~%d duels)"] = "Побудувати топ (%d треків, ~%d пит.)",
        ["Calibrate Top"] = "Калібрування топу",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Калібрування: %d пор., %d збіг., %d змін (%d%%)",
        ["Calibration mode"] = "Режим калібрування",
        ["Calibration size: %d duels"] = "Калібрування: %d порівнянь",
        ["Calibration · %d/%d"] = "Калібрування · %d/%d",
        ["Check unranked tracks"] = "Перевірити неоцінені треки",
        ["Choose session length"] = "Оберіть розмір сесії",
        ["Conflict resolved!"] = "Невизначеність усунуто!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Конфлікт: %s. Розставте треки від кращого до гіршого.",
        ["Continue Top (%d left, ~%d duels)"] = "Продовжити топ (лишилось %d, ~%d пит.)",
        ["Continue ranking (%d tracks left)"] = "Продовжити оцінку (лишилось %d)",
        ["Database read failed: %s"] = "Не вдалося прочитати БД: %s",
        ["Defer this track for later"] = "Відкласти трек на потім",
        ["Direct comparisons (%d):"] = "Прямі порівняння (%d):",
        ["Drag grip on the left, then press Back"] = "Тягніть за ліву ручку, потім Назад",
        ["Drag nearby (#%d–#%d)"] = "Перетягнути поруч (#%d–#%d)",
        ["Duel · %d/%d"] = "Порівняння · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Порівняння · %d/%d (Трек %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Порівняння · Крок %d (~%d зал.)",
        ["Duels A/B: Full Top (%d)"] = "Дуелі A/B: весь топ (%d)",
        ["Edit Top"] = "Редагувати топ",
        ["Edit Top #%d–#%d"] = "Топ #%d–#%d",
        ["Edit Top (drag & drop)"] = "Редагувати топ",
        ["Exclude from Top"] = "Виключити з топу",
        ["Excluded tracks (%d)"] = "Виключені треки (%d)",
        ["Export Top to .m3u playlist"] = "Експорт топу у плейлист .m3u",
        ["Export failed: %s"] = "Помилка експорту: %s",
        ["Exported %d tracks to %s"] = "Експортовано %d треків у %s",
        ["Fast (min questions)"] = "Швидкий (мін. питань)",
        ["Finish calibration"] = "Завершити калібрування",
        ["Found %d new tracks to rank"] = "Знайдено нових треків для оцінки: %d",
        ["Last answer undone"] = "Останню відповідь скасовано",
        ["Manual order"] = "Розставте: кращий зверху",
        ["Min star rating: %d*+"] = "Мін. оцінка: %d*+",
        ["Move \"%s\" to which rank?"] = "Куди: «%s»?",
        ["Move #%d: %s"] = "Перемістити #%d: %s",
        ["Move a track to any position..."] = "Перемістити трек на будь-яку позицію...",
        ["Move to #%d (bottom)"] = "У самий кінець (#%d)",
        ["Move to #1 (top)"] = "На початок топу (#1)",
        ["Move to another position..."] = "Перемістити на позицію...",
        ["Moved: #%d -> #%d"] = "Переміщено: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Для редагування потрібно мінімум 2 треки",
        ["Need at least 3 ranked tracks to calibrate"] = "Для калібрування потрібно мінімум 3 треки",
        ["Next page (%d–%d)"] = "Наступна сторінка (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Не знайдено треків з оцінкою %d*+",
        ["No backup file found on SD card"] = "Файл бекапу на SD-карті не знайдено",
        ["No direct comparisons recorded yet."] = "Прямих порівнянь поки немає.",
        ["No excluded tracks"] = "Немає виключених треків",
        ["Nothing to play yet"] = "У топі поки немає треків",
        ["Order updated"] = "Порядок оновлено",
        ["Order updated — tap Apply"] = "Порядок оновлено — натисніть «Застосувати»",
        ["Page %d/%d"] = "Стор. %d/%d",
        ["Pause & save progress"] = "Пауза і зберегти",
        ["Pause A"] = "Пауза A",
        ["Pause B"] = "Пауза B",
        ["Pick #%d of %d (best remaining)"] = "Оберіть #%d з %d (найкращий)",
        ["Pick exact rank in Top..."] = "Обрати позицію в топі...",
        ["Pick track to move"] = "Оберіть трек для переміщення",
        ["Placed #%d: %s"] = "Позиція #%d: %s",
        ["Play from #%d"] = "Грати з #%d",
        ["Playlist: %s"] = "Плейлист: %s",
        ["Press Back to return to your updated Top"] = "Натисніть Назад, щоб повернутися до топу",
        ["Preview A (or hold track A)"] = "Послухати A (або утримати A)",
        ["Preview B (or hold track B)"] = "Послухати B (або утримати B)",
        ["Preview seek: %s"] = "Старт прев'ю: %s",
        ["Previous page (%d–%d)"] = "Попередня сторінка (%d–%d)",
        ["Progress saved"] = "Прогрес збережено",
        ["Quick session (%d duels)"] = "Коротка сесія (%d пит.)",
        ["Rank %d new tracks (~%d duels)"] = "Оцінити нові треки: %d (~%d пит.)",
        ["Rank 1 track (~%d duels)"] = "Оцінити 1 трек (~%d пит.)",
        ["Rank all (%d tracks, ~%d duels)"] = "Оцінити всі (%d треків, ~%d пит.)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Позиція: #%d з %d  |  Оцінка: %s",
        ["Ranking data reset"] = "Дані топу скинуто",
        ["Re-rank this track"] = "Переоцінити трек (вбудувати заново)",
        ["Reorder %d tracks (drag & drop)..."] = "Розставити %d треків (перетягування)...",
        ["Reorder %d tracks (step by step)..."] = "Розставити %d треків (по одному)...",
        ["Reorder tracks (drag & drop)..."] = "Розставити порядок (перетягування)...",
        ["Reorder tracks (step by step)..."] = "Розставити порядок (по одному)...",
        ["Reset"] = "Скинути",
        ["Reset all VibraChart rankings and history?"] = "Скинути весь топ та історію порівнянь?",
        ["Reset ranking data..."] = "Скинути весь топ...",
        ["Restore"] = "Відновити",
        ["Restore backup from SD card"] = "Відновити бекап з SD-карти",
        ["Restore backup from SD card? Current data will be replaced."] = "Відновити бекап з SD? Поточний топ буде замінено.",
        ["Round %d: %d confirmed, %d changed"] = "Раунд %d: %d збігів, %d змін",
        ["Save backup to SD card"] = "Зберегти бекап на SD-карту",
        ["Scanned %d / %d tracks..."] = "Перевірено %d / %d треків...",
        ["Scanning Top Rated library..."] = "Пошук треків «З високою оцінкою»...",
        ["Select source"] = "Оберіть джерело треків",
        ["Session complete"] = "Сесію завершено",
        ["Session paused: %d duels done, %d tracks left"] = "Сесію завершено: %d порівн., лишилось: %d",
        ["Settings, Export & Backup"] = "Налаштування, експорт і бекап",
        ["Skip (pick other 5 tracks)"] = "Пропустити (інші 5 треків)",
        ["Skip this pair"] = "Пропустити пару",
        ["Sort 5 tracks (drag & drop)"] = "Сортування по 5 треків",
        ["Source changed — syncing..."] = "Джерело змінено — синхронізація...",
        ["Spot anomalies & distant (%d)"] = "Пошук нерівностей і далекі (%d)",
        ["Star-rating prior"] = "Враховувати зірки на старті",
        ["Start (0%)"] = "З початку (0%)",
        ["Swapped #%d / #%d"] = "Перестановка: #%d / #%d",
        ["Thorough (high confidence)"] = "Точний (висока впевненість)",
        ["Top Rated (%d*+)"] = "З високою оцінкою (%d*+)",
        ["Top Rated (database)"] = "З високою оцінкою (бібліотека)",
        ["Top built! %d tracks · Confidence %d%%"] = "Топ сформовано! %d треків · %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Топ готовий: %d треків · Впевненість %d%%",
        ["Track Stats"] = "Статистика треку",
        ["Track deferred"] = "Трек відкладено на потім",
        ["Track duel history"] = "Історія порівнянь треку",
        ["Track excluded from Top"] = "Трек виключено з топу",
        ["Track queued for re-ranking"] = "Переоцінка треку...",
        ["Track restored to unranked queue"] = "Трек повернуто в чергу оцінки",
        ["Track source: %s"] = "Джерело: %s",
        ["Uncertainty detected (%d tracks)"] = "Невизначеність (%d треків)",
        ["Undo last answer"] = "Скасувати останню відповідь",
        ["Unknown Artist"] = "Невідомий виконавець",
        ["Untitled"] = "Без назви",
        ["Verify · Checking position"] = "Перевірка · Уточнення позиції",
        ["VibraChart"] = "VibraChart — Топ треків",
        ["VibraChart Settings"] = "Налаштування VibraChart",
        ["VibraChart Top"] = "Топ улюблених треків",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nАвтор: %s\n\nДжерело: %s\nУ топі: %d  |  Не оцінено: %d  |  Виключено: %d\nУсього порівнянь: %d  |  Вирішено конфліктів: %d\nВпевненість топу: %d%%\nОстаннє калібрування: %s\n\nЯк користуватися:\n- Натисніть на трек A або B, щоб обрати кращий.\n- Утримуйте A або B, щоб прослухати прямо на екрані.\n- Натисніть «Редагувати топ» (або утримуйте трек), щоб перетягувати чи переміщати треки.\n- Калібрування за бажанням: близькі й далекі дуелі, сортування по 5 треків або пошук нерівностей.\n- При циклі (A > B > C > A) відкриється ручне впорядкування.\n- Бекап зберігається на SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Перемог: %d  |  Поразок: %d  |  Рейтинг: %d",
        ["beat"] = "переміг",
        ["calib"] = "калібр.",
        ["insert"] = "вставка",
        ["lost to"] = "поступився",
        ["manual"] = "вручну",
        ["never"] = "не проводилось",
        ["verify"] = "перевірка",
    },
    vi = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "Hiệu chỉnh 5 bài · Vòng %d",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "Hiệu chỉnh 5 bài: %d vòng, %d khớp, %d đổi (%d%%)",
        ["About & Statistics"] = "Thông tin & Thống kê",
        ["Accuracy mode: %s"] = "Độ chính xác: %s",
        ["All tracks are already ranked!"] = "Tất cả bài hát đã được xếp hạng!",
        ["Already scanning library"] = "Đang quét thư viện",
        ["Apply order & continue"] = "Áp dụng & tiếp tục",
        ["Apply order & next round"] = "Áp dụng & vòng tiếp theo",
        ["Backup failed: %s"] = "Sao lưu thất bại: %s",
        ["Backup restored (%d ranked tracks)"] = "Đã khôi phục (%d bài)",
        ["Backup saved to SD card"] = "Đã lưu sao lưu lên SD",
        ["Balanced"] = "Cân bằng",
        ["Build Top (%d unranked, ~%d duels)"] = "Tạo Top (%d bài, ~%d lượt)",
        ["Calibrate Top"] = "Hiệu chỉnh Top",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "Hiệu chỉnh: %d lượt, %d khớp, %d đổi (%d%%)",
        ["Calibration mode"] = "Chế độ hiệu chỉnh",
        ["Calibration size: %d duels"] = "Cỡ hiệu chỉnh: %d lượt",
        ["Calibration · %d/%d"] = "Hiệu chỉnh · %d/%d",
        ["Check unranked tracks"] = "Kiểm tra bài chưa xếp hạng",
        ["Choose session length"] = "Chọn độ dài phiên",
        ["Conflict resolved!"] = "Đã giải quyết mâu thuẫn!",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "Mâu thuẫn: %s. Sắp xếp các bài từ hay nhất đến kém hơn.",
        ["Continue Top (%d left, ~%d duels)"] = "Tiếp tục Top (còn %d, ~%d lượt)",
        ["Continue ranking (%d tracks left)"] = "Tiếp tục xếp hạng (còn %d bài)",
        ["Database read failed: %s"] = "Lỗi đọc cơ sở dữ liệu: %s",
        ["Defer this track for later"] = "Để bài này sau",
        ["Direct comparisons (%d):"] = "So sánh trực tiếp (%d):",
        ["Drag grip on the left, then press Back"] = "Kéo thanh bên trái rồi nhấn Quay lại",
        ["Drag nearby (#%d–#%d)"] = "Kéo thả gần đây (#%d–#%d)",
        ["Duel · %d/%d"] = "Đấu · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "Đấu · %d/%d (Bài %d/%d)",
        ["Duel · Step %d (~%d left)"] = "Đấu · Bước %d (~%d còn)",
        ["Duels A/B: Full Top (%d)"] = "Đấu A/B: Toàn bộ Top (%d)",
        ["Edit Top"] = "Chỉnh sửa Top",
        ["Edit Top #%d–#%d"] = "Top #%d–#%d",
        ["Edit Top (drag & drop)"] = "Chỉnh sửa Top (kéo thả)",
        ["Exclude from Top"] = "Loại khỏi Top",
        ["Excluded tracks (%d)"] = "Bài đã loại (%d)",
        ["Export Top to .m3u playlist"] = "Xuất Top ra danh sách .m3u",
        ["Export failed: %s"] = "Xuất thất bại: %s",
        ["Exported %d tracks to %s"] = "Đã xuất %d bài ra %s",
        ["Fast (min questions)"] = "Nhanh (ít câu hỏi)",
        ["Finish calibration"] = "Kết thúc hiệu chỉnh",
        ["Found %d new tracks to rank"] = "Tìm thấy %d bài mới để xếp hạng",
        ["Last answer undone"] = "Đã hoàn tác",
        ["Manual order"] = "Sắp xếp: hay nhất ở trên",
        ["Min star rating: %d*+"] = "Đánh giá tối thiểu: %d*+",
        ["Move \"%s\" to which rank?"] = "Chuyển \"%s\" đến hạng nào?",
        ["Move #%d: %s"] = "Di chuyển #%d: %s",
        ["Move a track to any position..."] = "Di chuyển bài hát đến vị trí bất kỳ...",
        ["Move to #%d (bottom)"] = "Đưa xuống #%d (cuối bảng)",
        ["Move to #1 (top)"] = "Đưa lên #1 (đầu bảng)",
        ["Move to another position..."] = "Chuyển sang vị trí khác...",
        ["Moved: #%d -> #%d"] = "Đã chuyển: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "Cần ít nhất 2 bài để chỉnh sửa",
        ["Need at least 3 ranked tracks to calibrate"] = "Cần ít nhất 3 bài để hiệu chỉnh",
        ["Next page (%d–%d)"] = "Trang sau (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "Không có bài nào đạt %d*+",
        ["No backup file found on SD card"] = "Không tìm thấy tệp sao lưu trên SD",
        ["No direct comparisons recorded yet."] = "Chưa có lượt so sánh trực tiếp.",
        ["No excluded tracks"] = "Không có bài bị loại",
        ["Nothing to play yet"] = "Chưa có bài nào để phát",
        ["Order updated"] = "Đã cập nhật thứ tự",
        ["Order updated — tap Apply"] = "Đã cập nhật — nhấn Áp dụng",
        ["Page %d/%d"] = "Trang %d/%d",
        ["Pause & save progress"] = "Tạm dừng & lưu tiến độ",
        ["Pause A"] = "Tạm dừng A",
        ["Pause B"] = "Tạm dừng B",
        ["Pick #%d of %d (best remaining)"] = "Chọn #%d / %d (hay nhất còn lại)",
        ["Pick exact rank in Top..."] = "Chọn vị trí chính xác...",
        ["Pick track to move"] = "Chọn bài hát để di chuyển",
        ["Placed #%d: %s"] = "Đặt ở #%d: %s",
        ["Play from #%d"] = "Phát từ #%d",
        ["Playlist: %s"] = "Danh sách: %s",
        ["Press Back to return to your updated Top"] = "Nhấn Quay lại để xem Top mới",
        ["Preview A (or hold track A)"] = "Nghe thử A (hoặc giữ bài A)",
        ["Preview B (or hold track B)"] = "Nghe thử B (hoặc giữ bài B)",
        ["Preview seek: %s"] = "Điểm nghe thử: %s",
        ["Previous page (%d–%d)"] = "Trang trước (%d–%d)",
        ["Progress saved"] = "Đã lưu tiến độ",
        ["Quick session (%d duels)"] = "Phiên nhanh (%d lượt)",
        ["Rank %d new tracks (~%d duels)"] = "Xếp hạng %d bài mới (~%d lượt)",
        ["Rank 1 track (~%d duels)"] = "Xếp hạng 1 bài (~%d lượt)",
        ["Rank all (%d tracks, ~%d duels)"] = "Xếp hạng tất cả (%d bài, ~%d)",
        ["Rank: #%d of %d  |  Stars: %s"] = "Hạng: #%d / %d  |  Sao: %s",
        ["Ranking data reset"] = "Đã đặt lại dữ liệu",
        ["Re-rank this track"] = "Xếp hạng lại bài này",
        ["Reorder %d tracks (drag & drop)..."] = "Sắp xếp %d bài (kéo thả)...",
        ["Reorder %d tracks (step by step)..."] = "Sắp xếp %d bài (từng bài)...",
        ["Reorder tracks (drag & drop)..."] = "Sắp xếp bài (kéo thả)...",
        ["Reorder tracks (step by step)..."] = "Sắp xếp bài (từng bài)...",
        ["Reset"] = "Đặt lại",
        ["Reset all VibraChart rankings and history?"] = "Xóa toàn bộ bảng xếp hạng và lịch sử?",
        ["Reset ranking data..."] = "Đặt lại toàn bộ dữ liệu...",
        ["Restore"] = "Khôi phục",
        ["Restore backup from SD card"] = "Khôi phục sao lưu từ thẻ SD",
        ["Restore backup from SD card? Current data will be replaced."] = "Khôi phục từ SD? Dữ liệu hiện tại sẽ bị thay thế.",
        ["Round %d: %d confirmed, %d changed"] = "Vòng %d: %d khớp, %d đổi",
        ["Save backup to SD card"] = "Lưu bản sao lưu lên thẻ SD",
        ["Scanned %d / %d tracks..."] = "Đã quét %d / %d bài...",
        ["Scanning Top Rated library..."] = "Đang quét thư viện đánh giá cao...",
        ["Select source"] = "Chọn nguồn nhạc",
        ["Session complete"] = "Phiên hoàn tất",
        ["Session paused: %d duels done, %d tracks left"] = "Tạm dừng: %d lượt, còn %d bài",
        ["Settings, Export & Backup"] = "Cài đặt, xuất & sao lưu",
        ["Skip (pick other 5 tracks)"] = "Bỏ qua (chọn 5 bài khác)",
        ["Skip this pair"] = "Bỏ qua cặp này",
        ["Sort 5 tracks (drag & drop)"] = "Sắp xếp 5 bài (kéo thả)",
        ["Source changed — syncing..."] = "Đã đổi nguồn — đang đồng bộ...",
        ["Spot anomalies & distant (%d)"] = "Tìm điểm lệch & cặp xa (%d)",
        ["Star-rating prior"] = "Dùng số sao làm gợi ý",
        ["Start (0%)"] = "Từ đầu (0%)",
        ["Swapped #%d / #%d"] = "Đổi chỗ: #%d / #%d",
        ["Thorough (high confidence)"] = "Kỹ lưỡng (tin cậy cao)",
        ["Top Rated (%d*+)"] = "Đánh giá cao (%d*+)",
        ["Top Rated (database)"] = "Đánh giá cao (thư viện)",
        ["Top built! %d tracks · Confidence %d%%"] = "Đã tạo Top! %d bài · Tin cậy %d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "Top hoàn tất: %d bài · Độ tin cậy %d%%",
        ["Track Stats"] = "Thống kê bài hát",
        ["Track deferred"] = "Đã để bài này sau",
        ["Track duel history"] = "Lịch sử đối đầu",
        ["Track excluded from Top"] = "Đã loại bài khỏi Top",
        ["Track queued for re-ranking"] = "Đang xếp hạng lại...",
        ["Track restored to unranked queue"] = "Đã đưa bài trở lại hàng chờ",
        ["Track source: %s"] = "Nguồn: %s",
        ["Uncertainty detected (%d tracks)"] = "Phát hiện mâu thuẫn (%d bài)",
        ["Undo last answer"] = "Hoàn tác lựa chọn vừa rồi",
        ["Unknown Artist"] = "Nghệ sĩ không rõ",
        ["Untitled"] = "Không có tiêu đề",
        ["Verify · Checking position"] = "Xác minh · Kiểm tra vị trí",
        ["VibraChart"] = "VibraChart — Top bài hát",
        ["VibraChart Settings"] = "Cài đặt VibraChart",
        ["VibraChart Top"] = "Bảng xếp hạng bài hát",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\nTác giả: %s\n\nNguồn: %s\nĐã xếp hạng: %d  |  Chưa xếp: %d  |  Đã loại: %d\nTổng lượt so sánh: %d  |  Mâu thuẫn đã xử lý: %d\nĐộ tin cậy: %d%%\nLần hiệu chỉnh cuối: %s\n\nCách dùng:\n- Nhấn A hoặc B để chọn bài hay hơn.\n- Nhấn giữ A hoặc B để nghe thử ngay trên màn hình.\n- Nhấn Chỉnh sửa Top (hoặc giữ bài) để kéo thả hoặc đổi vị trí.\n- Hiệu chỉnh bất cứ lúc nào: đấu gần/xa, xếp 5 bài hoặc tìm điểm lệch.\n- Vòng lặp (A > B > C > A) sẽ mở trình sắp xếp thủ công.\n- Bản sao lưu nằm trên thẻ SD (.plugins/VibraChart/backup.vcb).",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "Thắng: %d  |  Thua: %d  |  Điểm: %d",
        ["beat"] = "thắng",
        ["calib"] = "hiệu chỉnh",
        ["insert"] = "chèn",
        ["lost to"] = "thua",
        ["manual"] = "thủ công",
        ["never"] = "chưa bao giờ",
        ["verify"] = "xác minh",
    },
    zh_CN = {
        ["#%d–#%d  ·  %s … %s"] = "#%d–#%d  ·  %s … %s",
        ["5-Track Calibration · Round %d"] = "5曲校准 · 第%d轮",
        ["5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)"] = "5曲校准: %d轮, %d一致, %d调整 (可信度%d%%)",
        ["About & Statistics"] = "关于与统计",
        ["Accuracy mode: %s"] = "精度模式: %s",
        ["All tracks are already ranked!"] = "所有曲目均已完成排名！",
        ["Already scanning library"] = "正在扫描曲库",
        ["Apply order & continue"] = "应用顺序并继续",
        ["Apply order & next round"] = "应用顺序并进入下一轮",
        ["Backup failed: %s"] = "备份失败: %s",
        ["Backup restored (%d ranked tracks)"] = "已恢复备份 (%d首曲目)",
        ["Backup saved to SD card"] = "备份已保存到 SD 卡",
        ["Balanced"] = "平衡",
        ["Build Top (%d unranked, ~%d duels)"] = "创建排行 (%d首未评, 约%d次)",
        ["Calibrate Top"] = "校准排行",
        ["Calibration done: %d duels, %d confirmed, %d changed (Conf %d%%)"] = "校准完成: %d次, %d一致, %d调整 (%d%%)",
        ["Calibration mode"] = "校准模式",
        ["Calibration size: %d duels"] = "校准次数: %d次",
        ["Calibration · %d/%d"] = "校准 · %d/%d",
        ["Check unranked tracks"] = "检查未排名曲目",
        ["Choose session length"] = "选择会话长度",
        ["Conflict resolved!"] = "冲突已解决！",
        ["Conflict: %s. Reorder these tracks from best to worst."] = "冲突: %s。请按喜好从高到低排序。",
        ["Continue Top (%d left, ~%d duels)"] = "继续排行 (剩余%d首, 约%d次)",
        ["Continue ranking (%d tracks left)"] = "继续排名 (剩余%d首)",
        ["Database read failed: %s"] = "读取数据库失败: %s",
        ["Defer this track for later"] = "推迟此曲目",
        ["Direct comparisons (%d):"] = "直接对比 (%d):",
        ["Drag grip on the left, then press Back"] = "拖动左侧手柄，完成后按返回",
        ["Drag nearby (#%d–#%d)"] = "拖拽附近范围 (#%d–#%d)",
        ["Duel · %d/%d"] = "对决 · %d/%d",
        ["Duel · %d/%d (Track %d/%d)"] = "对决 · %d/%d (第%d/%d首)",
        ["Duel · Step %d (~%d left)"] = "对决 · 第%d步 (约剩%d)",
        ["Duels A/B: Full Top (%d)"] = "A/B对决: 全榜混合 (%d次)",
        ["Edit Top"] = "编辑排行",
        ["Edit Top #%d–#%d"] = "排行 #%d–#%d",
        ["Edit Top (drag & drop)"] = "编辑排行 (拖拽排序)",
        ["Exclude from Top"] = "从排行中排除",
        ["Excluded tracks (%d)"] = "已排除曲目 (%d)",
        ["Export Top to .m3u playlist"] = "导出排行为 .m3u 列表",
        ["Export failed: %s"] = "导出失败: %s",
        ["Exported %d tracks to %s"] = "已导出%d首至 %s",
        ["Fast (min questions)"] = "快速 (最少次数)",
        ["Finish calibration"] = "完成校准",
        ["Found %d new tracks to rank"] = "发现%d首待排名新曲",
        ["Last answer undone"] = "已撤销上一步",
        ["Manual order"] = "手动排序: 最爱置顶",
        ["Min star rating: %d*+"] = "最低评分: %d*+",
        ["Move \"%s\" to which rank?"] = "将「%s」移至第几位？",
        ["Move #%d: %s"] = "移动 #%d: %s",
        ["Move a track to any position..."] = "将曲目移至任意位置...",
        ["Move to #%d (bottom)"] = "移至第#%d位 (底部)",
        ["Move to #1 (top)"] = "移至第#1位 (顶部)",
        ["Move to another position..."] = "移至其他位置...",
        ["Moved: #%d -> #%d"] = "已移动: #%d -> #%d",
        ["Need at least 2 ranked tracks to edit"] = "至少需要2首已排名曲目才能编辑",
        ["Need at least 3 ranked tracks to calibrate"] = "至少需要3首已排名曲目才能校准",
        ["Next page (%d–%d)"] = "下一页 (%d–%d)",
        ["No Top Rated tracks found (%d*+)"] = "未找到%d*+的高评分曲目",
        ["No backup file found on SD card"] = "SD 卡上未找到备份文件",
        ["No direct comparisons recorded yet."] = "暂无直接对比记录。",
        ["No excluded tracks"] = "没有已排除的曲目",
        ["Nothing to play yet"] = "排行中暂无曲目",
        ["Order updated"] = "顺序已更新",
        ["Order updated — tap Apply"] = "顺序已更新 — 请点击应用",
        ["Page %d/%d"] = "第%d/%d页",
        ["Pause & save progress"] = "暂停并保存进度",
        ["Pause A"] = "暂停 A",
        ["Pause B"] = "暂停 B",
        ["Pick #%d of %d (best remaining)"] = "选择第#%d/%d位 (剩余最佳)",
        ["Pick exact rank in Top..."] = "在排行中选择具体名次...",
        ["Pick track to move"] = "选择要移动的曲目",
        ["Placed #%d: %s"] = "排在第#%d位: %s",
        ["Play from #%d"] = "从第#%d首播放",
        ["Playlist: %s"] = "播放列表: %s",
        ["Press Back to return to your updated Top"] = "按返回键查看更新后的排行",
        ["Preview A (or hold track A)"] = "试听 A (或长按曲目 A)",
        ["Preview B (or hold track B)"] = "试听 B (或长按曲目 B)",
        ["Preview seek: %s"] = "试听起始位置: %s",
        ["Previous page (%d–%d)"] = "上一页 (%d–%d)",
        ["Progress saved"] = "进度已保存",
        ["Quick session (%d duels)"] = "快速模式 (%d次)",
        ["Rank %d new tracks (~%d duels)"] = "为%d首新曲排名 (约%d次)",
        ["Rank 1 track (~%d duels)"] = "仅评1首 (约%d次)",
        ["Rank all (%d tracks, ~%d duels)"] = "全部排名 (%d首, 约%d次)",
        ["Rank: #%d of %d  |  Stars: %s"] = "名次: #%d / %d  |  评分: %s",
        ["Ranking data reset"] = "排行数据已重置",
        ["Re-rank this track"] = "重新为该曲目排名",
        ["Reorder %d tracks (drag & drop)..."] = "拖拽排序%d首曲目...",
        ["Reorder %d tracks (step by step)..."] = "逐步排序%d首曲目...",
        ["Reorder tracks (drag & drop)..."] = "拖拽排序曲目...",
        ["Reorder tracks (step by step)..."] = "逐步排序曲目...",
        ["Reset"] = "重置",
        ["Reset all VibraChart rankings and history?"] = "确定重置所有 VibraChart 排行和历史？",
        ["Reset ranking data..."] = "重置所有排行数据...",
        ["Restore"] = "恢复",
        ["Restore backup from SD card"] = "从 SD 卡恢复备份",
        ["Restore backup from SD card? Current data will be replaced."] = "从 SD 卡恢复备份？当前数据将被覆盖。",
        ["Round %d: %d confirmed, %d changed"] = "第%d轮: %d一致, %d调整",
        ["Save backup to SD card"] = "保存备份到 SD 卡",
        ["Scanned %d / %d tracks..."] = "已扫描 %d / %d 首...",
        ["Scanning Top Rated library..."] = "正在扫描高评分曲库...",
        ["Select source"] = "选择曲目来源",
        ["Session complete"] = "会话完成",
        ["Session paused: %d duels done, %d tracks left"] = "已暂停: 完成%d次, 剩余%d首",
        ["Settings, Export & Backup"] = "设置、导出与备份",
        ["Skip (pick other 5 tracks)"] = "跳过 (换5首曲目)",
        ["Skip this pair"] = "跳过此对",
        ["Sort 5 tracks (drag & drop)"] = "5首曲目拖拽排序",
        ["Source changed — syncing..."] = "来源已更改 — 正在同步...",
        ["Spot anomalies & distant (%d)"] = "异常与跨区检测 (%d次)",
        ["Star-rating prior"] = "起始参考星级评分",
        ["Start (0%)"] = "开头 (0%)",
        ["Swapped #%d / #%d"] = "已交换: #%d / #%d",
        ["Thorough (high confidence)"] = "精确 (高可信度)",
        ["Top Rated (%d*+)"] = "高评分 (%d*+)",
        ["Top Rated (database)"] = "高评分曲目 (曲库)",
        ["Top built! %d tracks · Confidence %d%%"] = "排行完成！%d首 · 可信度%d%%",
        ["Top complete! %d tracks · Confidence %d%%"] = "排行完成: %d首 · 可信度%d%%",
        ["Track Stats"] = "曲目统计",
        ["Track deferred"] = "已推迟此曲目",
        ["Track duel history"] = "曲目对决历史",
        ["Track excluded from Top"] = "已从排行排除",
        ["Track queued for re-ranking"] = "正在重新排名...",
        ["Track restored to unranked queue"] = "曲目已恢复至待评队列",
        ["Track source: %s"] = "曲目来源: %s",
        ["Uncertainty detected (%d tracks)"] = "检测到循环矛盾 (%d首)",
        ["Undo last answer"] = "撤销上一次选择",
        ["Unknown Artist"] = "未知艺术家",
        ["Untitled"] = "无标题",
        ["Verify · Checking position"] = "复核 · 确认名次",
        ["VibraChart"] = "VibraChart — 最爱排行",
        ["VibraChart Settings"] = "VibraChart 设置",
        ["VibraChart Top"] = "我的最爱排行",
        ["VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb)."] = "VibraChart v%s\n作者: %s\n\n来源: %s\n已排名: %d  |  未排名: %d  |  已排除: %d\n总对决数: %d  |  已解决冲突: %d\n可信度: %d%%\n上次校准: %s\n\n使用说明:\n- 点击 A 或 B 选择更喜欢的曲目。\n- 长按 A 或 B 可在当前页面直接试听。\n- 点击「编辑排行」(或长按曲目) 可拖拽排序或移动名次。\n- 随时手动校准: 近/远距离对决、5曲拖拽排序或异常检测。\n- 出现循环矛盾 (A > B > C > A) 时将打开手动排序。\n- 备份自动保存在 SD 卡 (.plugins/VibraChart/backup.vcb)。",
        ["Wins: %d  |  Losses: %d  |  Score: %d"] = "胜: %d  |  负: %d  |  分数: %d",
        ["beat"] = "胜",
        ["calib"] = "校准",
        ["insert"] = "插入",
        ["lost to"] = "负于",
        ["manual"] = "手动",
        ["never"] = "从未",
        ["verify"] = "复核",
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
    if n <= 0 then return "-" end
    return tostring(n) .. "*"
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
    group5 = nil,              -- active 5-track calibration session state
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

-- Helper: scores a candidate calibration pair (i < j) with zero top-heavy bias.
local function score_calib_pair(i, j, now, seen_counts, anomaly_focus)
    local id_a = State.ranked[i]
    local id_b = State.ranked[j]
    local ta = State.tracks[id_a]
    local tb = State.tracks[id_b]
    local stars_a = ta and ta.stars or 3
    local stars_b = tb and tb.stars or 3
    local elo_a = ta and ta.elo or 1500
    local elo_b = tb and tb.elo or 1500
    local seen_a = seen_counts[id_a] or 0
    local seen_b = seen_counts[id_b] or 0

    local dist = j - i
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
    local star_tension = (stars_b > stars_a) and 1.35 or 1.0
    local elo_diff = elo_b - elo_a
    local elo_tension = 1.0
    if elo_diff > 15 then
        elo_tension = 1.0 + math.min(elo_diff / (anomaly_focus and 50.0 or 120.0), anomaly_focus and 3.5 or 1.2)
    end
    local variety = 1.0 / (1.0 + 0.85 * (seen_a + seen_b))
    local jitter = 0.85 + math.random() * 0.30

    if anomaly_focus then
        local games_a = (ta and ((ta.wins or 0) + (ta.losses or 0)) or 0)
        local games_b = (tb and ((tb.wins or 0) + (tb.losses or 0)) or 0)
        local undertested = 1.0 + 2.0 / (1.0 + 0.35 * math.min(games_a, games_b))
        return unc * staleness * star_tension * elo_tension * undertested * variety * jitter
    end

    local dist_w = (dist <= 6) and (1.0 / (dist ^ 0.70)) or (1.0 / (1.0 + 0.08 * math.log(dist, 2)))
    return dist_w * unc * staleness * star_tension * elo_tension * variety * jitter
end

-- Picks the most informative pair for a calibration duel, stratified evenly
-- across ALL zones of the chart AND mixing close, medium, and distant pairs
-- so both local precision and cross-chart irregularities are caught.
-- `opts` may specify `{ style = "mixed" | "anomalies", range_counts = {} }`.
function Engine.pick_calibration_pair(asked_pairs, seen_counts, zone_counts, opts)
    local n = #State.ranked
    if n < 2 then return nil end
    asked_pairs = asked_pairs or {}
    seen_counts = seen_counts or {}
    zone_counts = zone_counts or {}
    opts = opts or {}

    local now = now_ts()
    local style = opts.style or "mixed"
    local range_counts = opts.range_counts or {}
    local num_zones = math.min(5, math.max(1, math.floor(n / 4)))

    -- Dedicated Anomaly Hunter mode: directly hunts Elo/star mismatches & under-tested
    -- tracks across ANY rank distance (close, medium, or far apart).
    if style == "anomalies" then
        local best_score = -1
        local best_a, best_b, best_range = nil, nil, "distant"
        local max_samples = math.min(n, 160)
        -- Build candidate index pool: strongest Elo outliers + least-compared + uniform spread
        local pool = {}
        local in_pool = {}
        local function add_idx(idx)
            if idx >= 1 and idx <= n and not in_pool[idx] then
                in_pool[idx] = true
                pool[#pool + 1] = idx
            end
        end
        if n <= max_samples then
            for i = 1, n do add_idx(i) end
        else
            -- Rank every track by anomaly potential (low games or high Elo relative to rank)
            local scored = {}
            for i = 1, n do
                local t = State.tracks[State.ranked[i]]
                local elo = (t and t.elo) or 1500
                local games = (t and ((t.wins or 0) + (t.losses or 0))) or 0
                local expected_elo = 1650 - 300 * ((i - 1) / math.max(1, n - 1))
                local anom = math.abs(elo - expected_elo) + 40.0 / (1.0 + games * 0.4) + math.random() * 25
                scored[i] = { idx = i, s = anom }
            end
            table.sort(scored, function(a, b) return a.s > b.s end)
            for k = 1, math.min(90, n) do add_idx(scored[k].idx) end
            -- Plus uniform anchor coverage across the entire chart
            for k = 1, 70 do
                add_idx(clamp(math.floor((k - 0.5) * n / 70) + 1, 1, n))
            end
        end

        for p1 = 1, #pool do
            local i = pool[p1]
            -- Sample up to 24 partners across close, medium, and distant indices
            local step_p = math.max(1, math.floor(#pool / 24))
            local offset = math.random(0, step_p - 1)
            for p2 = 1 + offset, #pool, step_p do
                local j = pool[p2]
                if i < j then
                    local id_a, id_b = State.ranked[i], State.ranked[j]
                    if not asked_pairs[pair_key(id_a, id_b)] then
                        local sc = score_calib_pair(i, j, now, seen_counts, true)
                        if sc > best_score then
                            best_score = sc
                            best_a, best_b = id_a, id_b
                            local d = j - i
                            best_range = (d <= 6) and "close" or (d <= math.max(15, math.floor(n * 0.22))) and "medium" or "distant"
                        end
                    end
                end
            end
        end
        if best_a then
            local zone_id = clamp(math.floor((make_rank_map(State.ranked)[best_a] - 1) * num_zones / math.max(1, n)) + 1, 1, num_zones)
            if math.random() < 0.5 then best_a, best_b = best_b, best_a end
            return { a = best_a, b = best_b, kind = "calibrate", zone = zone_id, range_kind = best_range }
        end
    end

    -- Mixed Full-Chart mode: choose distance bucket so sessions naturally cover
    -- ~55% close (1..6), ~25% medium, and ~20% distant cross-chart pairs!
    local desired_range = "close"
    if n >= 12 then
        local c_close = range_counts.close or 0
        local c_med   = range_counts.medium or 0
        local c_dist  = range_counts.distant or 0
        local total_r = c_close + c_med + c_dist
        -- Pick bucket most behind its target ratio (close 55%, medium 25%, distant 20%)
        local def_close = 0.55 * (total_r + 1) - c_close + (math.random() * 0.12)
        local def_med   = 0.25 * (total_r + 1) - c_med   + (math.random() * 0.12)
        local def_dist  = 0.20 * (total_r + 1) - c_dist  + (math.random() * 0.12)
        if def_dist >= def_med and def_dist >= def_close then
            desired_range = "distant"
        elseif def_med >= def_close then
            desired_range = "medium"
        else
            desired_range = "close"
        end
    end

    local function distance_bounds(kind)
        if kind == "distant" and n >= 12 then
            local d_lo = math.max(10, math.floor(n * 0.20))
            local d_hi = math.min(n - 1, math.max(d_lo + 4, math.floor(n * 0.65)))
            return d_lo, d_hi
        elseif kind == "medium" and n >= 9 then
            local d_lo = 7
            local d_hi = math.min(n - 1, math.max(15, math.floor(n * 0.22)))
            return d_lo, d_hi
        end
        return 1, math.min(6, n - 1)
    end

    local function find_best_in_zone(i_lo, i_hi, d_lo, d_hi)
        local best_score = -1
        local best_a, best_b = nil, nil
        for i = i_lo, i_hi do
            local id_a = State.ranked[i]
            local j_start = i + d_lo
            local j_end = math.min(n, i + d_hi)
            if j_start <= j_end then
                local span = j_end - j_start + 1
                local step_j = (span <= 10) and 1 or math.max(1, math.floor(span / 8))
                local start_off = (step_j > 1) and math.random(0, step_j - 1) or 0
                for j = j_start + start_off, j_end, step_j do
                    local id_b = State.ranked[j]
                    if not asked_pairs[pair_key(id_a, id_b)] then
                        local score = score_calib_pair(i, j, now, seen_counts, false)
                        if score > best_score then
                            best_score = score
                            best_a = id_a
                            best_b = id_b
                        end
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

    -- Try desired distance bucket first, then fall back cleanly if exhausted.
    local try_order = { desired_range }
    if desired_range ~= "close" then try_order[#try_order + 1] = "close" end
    if desired_range ~= "medium" and n >= 9 then try_order[#try_order + 1] = "medium" end
    if desired_range ~= "distant" and n >= 12 then try_order[#try_order + 1] = "distant" end

    local best_a, best_b, chosen_zone, chosen_range = nil, nil, nil, nil
    for t_idx = 1, #try_order do
        local rkind = try_order[t_idx]
        local d_lo, d_hi = distance_bounds(rkind)
        for k = 1, #zones do
            local z = zones[k]
            -- For distant pairs, allow picking anchor `i` in `z` paired either downward (`i + d`)
            -- or upward (`i - d`, i.e., `j` in `z`) so bottom zones also participate in distant duels!
            local a, b, sc = find_best_in_zone(z.lo, z.hi, d_lo, d_hi)
            if (not a) and rkind ~= "close" then
                local up_lo = math.max(1, z.lo - d_hi)
                local up_hi = math.max(1, z.hi - d_lo)
                if up_lo <= up_hi then
                    local a2, b2, sc2 = find_best_in_zone(up_lo, up_hi, d_lo, d_hi)
                    if a2 and (not a or sc2 > sc) then a, b = a2, b2 end
                end
            end
            if a and b then
                best_a, best_b, chosen_zone, chosen_range = a, b, z.id, rkind
                break
            end
        end
        if best_a then break end
    end

    if not best_a then return nil end
    -- Randomize A/B display side so the user cannot guess which track is ranked higher!
    if math.random() < 0.5 then
        best_a, best_b = best_b, best_a
    end
    return { a = best_a, b = best_b, kind = "calibrate", zone = chosen_zone, range_kind = chosen_range }
end

-- Picks 5 (or up to N if N < 5) diverse tracks for a 5-track drag-and-drop calibration round.
-- Mixes tracks from different chart zones (not necessarily adjacent!) and shuffles display order.
function Engine.pick_calibration_group5(seen_counts, round_num)
    local n = #State.ranked
    if n < 3 then return nil end
    seen_counts = seen_counts or {}
    local k = math.min(5, n)

    local picked = {}
    local picked_set = {}
    local function pick_best_from_slice(lo, hi)
        local best_id = nil
        local best_s = -1
        for i = lo, hi do
            local id = State.ranked[i]
            if id and not picked_set[id] then
                local t = State.tracks[id]
                local games = (t and ((t.wins or 0) + (t.losses or 0))) or 0
                local seen = seen_counts[id] or 0
                local elo = (t and t.elo) or 1500
                local expected_elo = 1650 - 300 * ((i - 1) / math.max(1, n - 1))
                local elo_anom = math.abs(elo - expected_elo) / 80.0
                local s = (1.0 / (1.0 + 1.5 * seen)) * (1.0 + 1.2 / (1.0 + 0.3 * games) + elo_anom) * (0.75 + math.random() * 0.50)
                if s > best_s then
                    best_s = s
                    best_id = id
                end
            end
        end
        if best_id then
            picked_set[best_id] = true
            picked[#picked + 1] = best_id
        end
    end

    -- Alternate between full-chart 5-zone spread (odd rounds) and wide mixed-cluster
    -- spread (even rounds: ~40-60% span of chart) so both distant & mid-range orders are calibrated!
    local use_wide_window = (n >= 15) and ((round_num or 1) % 2 == 0)
    if use_wide_window then
        local span = clamp(math.floor(n * 0.45), 10, n)
        local start_i = math.random(1, math.max(1, n - span + 1))
        local end_i = math.min(n, start_i + span - 1)
        for z = 1, k do
            local zlo = start_i + math.floor((z - 1) * (end_i - start_i + 1) / k)
            local zhi = start_i + math.floor(z * (end_i - start_i + 1) / k) - 1
            if zhi < zlo then zhi = zlo end
            pick_best_from_slice(zlo, math.min(end_i, zhi))
        end
    else
        for z = 1, k do
            local zlo = math.floor((z - 1) * n / k) + 1
            local zhi = math.floor(z * n / k)
            if zhi < zlo then zhi = zlo end
            pick_best_from_slice(zlo, math.min(n, zhi))
        end
    end

    -- Fill any remaining slots if needed
    for i = 1, n do
        if #picked >= k then break end
        local id = State.ranked[i]
        if not picked_set[id] then
            picked_set[id] = true
            picked[#picked + 1] = id
        end
    end

    -- Fisher-Yates shuffle so the user sorts purely by preference without seeing current ranks.
    for i = #picked, 2, -1 do
        local j = math.random(i)
        picked[i], picked[j] = picked[j], picked[i]
    end
    return picked
end

-- Applies a user-sorted 5-track calibration group `ordered_ids` (best -> worst).
-- Splices the 5 tracks into their exact sorted chart slots, records all C(k,2) edges,
-- updates Elo, and detects any resulting cycle (`A > B > C > A`) with other tracks
-- so contradictions are resolved via the standard Conflict Resolver!
function Engine.apply_group5_order(ordered_ids)
    local m = #ordered_ids
    if m < 2 then return { status = "ok", confirmed = 0, changed = 0 } end

    local ts = now_ts()
    local old_rm = make_rank_map(State.ranked)
    local slots = {}
    for i = 1, m do
        local r = old_rm[ordered_ids[i]]
        if r then slots[#slots + 1] = r end
    end
    table.sort(slots)

    local confirmed = 0
    local changed = 0
    local reversed_pairs = {}

    for i = 1, m - 1 do
        local wi = ordered_ids[i]
        for j = i + 1, m do
            local lj = ordered_ids[j]
            local rw = old_rm[wi]
            local rl = old_rm[lj]
            if rw and rl and rw < rl then
                confirmed = confirmed + 1
            else
                changed = changed + 1
                reversed_pairs[#reversed_pairs + 1] = { w = wi, l = lj }
            end
            Graph.record_edge(wi, lj, "calibrate", ts)
            Engine.update_elo(wi, lj)
            State.stats.total_duels = (State.stats.total_duels or 0) + 1
        end
    end

    -- Splice ordered tracks into their exact sorted original slots.
    if #slots == m then
        for i = 1, m do
            State.ranked[slots[i]] = ordered_ids[i]
        end
    end

    -- Check if any reversed preference created a cycle (A > B > C > A) with other tracks!
    for i = 1, #reversed_pairs do
        local rp = reversed_pairs[i]
        local conflict = Graph.detect_conflict(rp.w, rp.l, State.ranked)
        if conflict and #conflict.nodes >= 3 then
            conflict.proposed = copy_array(conflict.nodes)
            return {
                status = "conflict",
                conflict = conflict,
                confirmed = confirmed,
                changed = changed,
            }
        end
    end

    return { status = "ok", confirmed = confirmed, changed = changed }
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
        session.range_counts = session.range_counts or {}
        local p = Engine.pick_calibration_pair(session.asked_pairs, session.seen_counts, session.zone_counts, {
            style = session.calib_style or "mixed",
            range_counts = session.range_counts,
        })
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
    if p.range_kind and session.range_counts then
        session.range_counts[p.range_kind] = (session.range_counts[p.range_kind] or 0) + 1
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
            -- Non-adjacent reversal without a detected intermediate cycle:
            -- if local (<= 7 tracks), open Conflict Resolver so user clarifies cleanly;
            -- if wide/distant, lift winner right above loser and schedule a quick check
            -- against its new upper neighbor so distant upsets settle cleanly.
            if (rw - rl) <= 6 then
                local slice = {}
                for i = rl, rw do slice[#slice + 1] = State.ranked[i] end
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
                table.remove(State.ranked, rw)
                table.insert(State.ranked, rl, winner)
                session.changed = (session.changed or 0) + 1
                if rl > 1 then
                    local upper = State.ranked[rl - 1]
                    if upper and not Graph.get_edge(winner, upper) then
                        session.pending_verify = { a = winner, b = upper, kind = "verify" }
                    end
                end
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
    if not content then return false, "invalid backup format" end
    -- Normalize Windows CRLF / CR line endings so backups edited on any OS restore cleanly.
    content = content:gsub("\r\n", "\n"):gsub("\r", "\n")
    if not content:match("^VIBRACHART_BACKUP_V1\n") then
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

    local def = default_settings()
    State.settings = def
    if type(meta.settings) == "table" then
        for k in pairs(def) do
            if meta.settings[k] ~= nil then State.settings[k] = meta.settings[k] end
        end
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
local show_group5_screen
local start_group5_calibration
local open_calibration_menu
local show_conflict_screen
local show_session_summary
local show_settings_screen
local show_edit_top_screen
local open_edit_top
local open_move_track_picker
local open_order_editor_for_ids
local open_step_order_picker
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
    Runtime.group5 = nil
    Runtime.session = {
        mode = opts.mode or "build",      -- "build" | "calibrate"
        calib_style = opts.calib_style or "mixed", -- "mixed" | "anomalies"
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
        range_counts = {},
        pending_verify = nil,
        current_pair = nil,
    }

    local pair = Engine.next_pair(Runtime.session)
    if not pair then
        Storage.save()
        if Runtime.session.mode == "build" then
            toast(trf("Top built! %d tracks · Confidence %d%%", #State.ranked, Engine.compute_confidence()))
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

-- ---- 5-Track Drag-and-Drop Calibration Screen ------------------------------

show_group5_screen = function(in_place)
    local g = Runtime.group5
    if not g or not g.proposed or #g.proposed < 2 then
        show_hub(false)
        return
    end

    local k = #g.proposed
    local title = trf("5-Track Calibration · Round %d", g.round or 1)
    local rows = {}
    local actions = {}

    local use_native_editor = has_cap("ui.order_editor")
        and type(plugin.show_order_editor) == "function"
        and k <= MAX_ORDER_EDITOR_ITEMS

    rows[#rows + 1] = {
        label = use_native_editor
            and trf("Reorder %d tracks (drag & drop)...", k)
            or trf("Reorder %d tracks (step by step)...", k),
        text_size = "medium",
    }
    actions[#actions + 1] = function()
        if use_native_editor then
            open_order_editor_for_ids(tr("Manual order"), g.proposed, function(ordered)
                g.proposed = ordered
                g.dirty = true
                toast(tr("Order updated — tap Apply"), 2000)
            end)
            watch_screen_return(function() return Runtime.duel_handle end, function()
                if Runtime.group5 then show_group5_screen(true) end
            end)
        else
            Runtime.picker_handle = nil
            open_step_order_picker(copy_array(g.proposed), {}, function(ordered)
                g.proposed = ordered
                g.dirty = true
                Runtime.picker_handle = nil
                show_group5_screen(false)
            end)
        end
    end

    rows[#rows + 1] = {
        label = tr("Apply order & next round"),
        text_size = "medium",
    }
    actions[#actions + 1] = function()
        Playback.stop_if_previewing()
        local res = Engine.apply_group5_order(g.proposed)
        for i = 1, #g.proposed do
            local id = g.proposed[i]
            g.seen_counts[id] = (g.seen_counts[id] or 0) + 1
        end
        g.rounds_done = (g.rounds_done or 0) + 1
        g.total_confirmed = (g.total_confirmed or 0) + (res.confirmed or 0)
        g.total_changed = (g.total_changed or 0) + (res.changed or 0)
        State.stats.last_calib_ts = now_ts()
        Storage.save()
        Storage.auto_backup_sd(false)

        if res.status == "conflict" and res.conflict then
            Runtime.conflict = res.conflict
            show_conflict_screen(false)
            return
        end

        toast(trf("Round %d: %d confirmed, %d changed", g.rounds_done, res.confirmed or 0, res.changed or 0), 2000)
        g.round = (g.round or 1) + 1
        g.proposed = Engine.pick_calibration_group5(g.seen_counts, g.round)
        g.dirty = false
        show_group5_screen(true)
    end

    rows[#rows + 1] = {
        label = tr("Skip (pick other 5 tracks)"),
        text_size = "small",
    }
    actions[#actions + 1] = function()
        Playback.stop_if_previewing()
        g.proposed = Engine.pick_calibration_group5(g.seen_counts, (g.round or 1) + 1)
        g.dirty = false
        show_group5_screen(true)
    end

    rows[#rows + 1] = {
        label = tr("Finish calibration"),
        text_size = "small",
    }
    actions[#actions + 1] = function()
        Playback.stop_if_previewing()
        local rounds = g.rounds_done or 0
        local conf_n = g.total_confirmed or 0
        local chg_n  = g.total_changed or 0
        if rounds > 0 then
            State.stats.last_calib_ts = now_ts()
            Storage.save()
            Storage.auto_backup_sd(false)
        end
        Runtime.group5 = nil
        show_session_summary(trf("5-track calibration: %d rounds, %d confirmed, %d changed (Conf %d%%)",
            rounds, conf_n, chg_n, Engine.compute_confidence()))
    end

    -- Previewable list of the 5 tracks in current proposed order (best -> worst).
    for i = 1, k do
        local id = g.proposed[i]
        local t = State.tracks[id]
        local icon = request_cover(id, function()
            if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and Runtime.group5 then
                show_group5_screen(true)
            end
        end)
        local playing = t and Playback.is_previewing(t.path)
        local state_tag = playing and "[||] " or ""
        rows[#rows + 1] = {
            label = utf8_truncate(string.format("%s#%d  %s [%s]",
                state_tag, i, track_short_label(id, 95), stars_str(t and t.stars or 0)), 150),
            icon = icon,
        }
        actions[#actions + 1] = function()
            Playback.toggle_preview(id, function()
                if Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and Runtime.group5 then
                    show_group5_screen(true)
                end
            end)
        end
    end

    local opts = { reset_scroll = not in_place }
    if in_place and Runtime.duel_handle and is_list_showing(Runtime.duel_handle) and has_cap("ui.list_update") then
        opts.replace = Runtime.duel_handle
    end
    Runtime.duel_handle = plugin.show_list(utf8_truncate(title, 120), rows, function(idx)
        local fn = actions[idx]
        if fn then fn() end
    end, opts)
end

start_group5_calibration = function()
    if #State.ranked < 3 then
        toast(tr("Need at least 3 ranked tracks to calibrate"))
        return
    end
    Runtime.session = nil
    Runtime.undo_stack = {}
    local seen = {}
    local group = Engine.pick_calibration_group5(seen, 1)
    if not group or #group < 2 then
        toast(tr("Need at least 3 ranked tracks to calibrate"))
        return
    end
    Runtime.group5 = {
        round = 1,
        rounds_done = 0,
        total_confirmed = 0,
        total_changed = 0,
        seen_counts = seen,
        proposed = group,
        dirty = false,
    }
    if Runtime.hub_handle then
        watch_screen_return(function() return Runtime.hub_handle end, function()
            Playback.stop_if_previewing()
            Runtime.group5 = nil
            show_hub(true, false)
        end)
    end
    show_group5_screen(Runtime.duel_handle ~= nil and is_list_showing(Runtime.duel_handle))
end

open_calibration_menu = function()
    if #State.ranked < 3 then
        toast(tr("Need at least 3 ranked tracks to calibrate"))
        return
    end
    local calib_len = State.settings.calib_count or 15
    if not has_cap("ui.menu") or type(plugin.show_menu) ~= "function" then
        start_session({ mode = "calibrate", calib_style = "mixed", limit = calib_len })
        return
    end
    local items = {
        trf("Duels A/B: Full Top (%d)", calib_len),
        tr("Sort 5 tracks (drag & drop)"),
        trf("Spot anomalies & distant (%d)", calib_len),
    }
    plugin.show_menu(tr("Calibration mode"), items, function(idx)
        if idx == 1 then
            start_session({ mode = "calibrate", calib_style = "mixed", limit = calib_len })
        elseif idx == 2 then
            start_group5_calibration()
        elseif idx == 3 then
            start_session({ mode = "calibrate", calib_style = "anomalies", limit = calib_len })
        end
    end)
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

open_step_order_picker = function(remaining, chosen, on_done)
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

open_order_editor_for_ids = function(title, ids, on_changed)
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

    if unranked_n > 0 or State.insertion ~= nil then
        rows[#rows + 1] = { label = trf("Continue ranking (%d tracks left)", unranked_n) }
        actions[#actions + 1] = function()
            offer_build_session()
        end
    elseif ranked_n >= 3 then
        rows[#rows + 1] = { label = tr("Calibrate Top") }
        actions[#actions + 1] = open_calibration_menu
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
        label = tr("Apply order & continue"),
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

        if Runtime.group5 then
            local g = Runtime.group5
            g.round = (g.round or 1) + 1
            g.proposed = Engine.pick_calibration_group5(g.seen_counts, g.round)
            g.dirty = false
            show_group5_screen(true)
        elseif Runtime.session then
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
                    summary = trf("Top built! %d tracks · Confidence %d%%",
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
        local prefix = playing and "[||] " or ""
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
        title = tr("Verify · Checking position")
    elseif s.mode == "calibrate" then
        title = trf("Calibration · %d/%d", s.done + 1, s.limit or (State.settings.calib_count or 15))
    elseif s.limit then
        title = trf("Duel · %d/%d", s.done + 1, s.limit)
    else
        local rem = Engine.estimate_comparisons_for_new(#State.ranked, #State.unranked, State.insertion)
        if s.tracks_target > 0 then
            local cur_track_num = math.min(s.tracks_target, (s.tracks_inserted or 0) + 1)
            title = trf("Duel · %d/%d (Track %d/%d)", s.done + 1, math.max(s.done + 1, s.done + rem), cur_track_num, s.tracks_target)
        else
            title = trf("Duel · Step %d (~%d left)", s.done + 1, rem)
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
        label = format_track_card("A:", p.a),
        icon = icon_a,
        wrap = wrap_ok or nil,
    }
    actions[#actions + 1] = "pick_a"

    -- Row 2: Track B (tap = B wins; hold = preview B)
    rows[#rows + 1] = {
        label = format_track_card("B:", p.b),
        icon = icon_b,
        wrap = wrap_ok or nil,
    }
    actions[#actions + 1] = "pick_b"

    -- Row 3: Preview A
    rows[#rows + 1] = {
        label = (ta and Playback.is_previewing(ta.path)) and tr("Pause A") or tr("Preview A (or hold track A)"),
        text_size = "small",
    }
    actions[#actions + 1] = "preview_a"

    -- Row 4: Preview B
    rows[#rows + 1] = {
        label = (tb and Playback.is_previewing(tb.path)) and tr("Pause B") or tr("Preview B (or hold track B)"),
        text_size = "small",
    }
    actions[#actions + 1] = "preview_b"

    -- Row 5: Undo (only when available)
    if #Runtime.undo_stack > 0 then
        rows[#rows + 1] = {
            label = tr("Undo last answer"),
            text_size = "small",
        }
        actions[#actions + 1] = "undo"
    end

    -- Row 6: Defer track / Skip pair
    rows[#rows + 1] = {
        label = (p.kind == "insert") and tr("Defer this track for later") or tr("Skip this pair"),
        text_size = "small",
    }
    actions[#actions + 1] = "skip"

    -- Row 7: Pause & Save
    rows[#rows + 1] = {
        label = tr("Pause & save progress"),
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
            toast(trf("Swapped #%d / #%d", res.swapped[1], res.swapped[2]), 1800)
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
                summary = trf("Top built! %d tracks · Confidence %d%%",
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
            lines[#lines + 1] = string.format("- %s %s (%s)", verb, track_short_label(opp, 60), tag)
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
            label = trf("Previous page (%d–%d)", prev_start, prev_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_destination_picker(track_id, page - 1, true, return_target)
        end
    end

    for i = page_start, page_end do
        local id = State.ranked[i]
        local marker = (id == track_id) and "> " or ""
        rows[#rows + 1] = {
            label = utf8_truncate(string.format("%s#%d  %s", marker, i, track_short_label(id, 110)), 150),
        }
        actions[#actions + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, i)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d -> #%d", old_r, new_r), 2000)
            end
            open_move_destination_picker(track_id, math.ceil((new_r or i) / PAGE_SIZE), true, return_target)
        end
    end

    if page < total_pages then
        local next_start = page * PAGE_SIZE + 1
        local next_end = math.min(n, (page + 1) * PAGE_SIZE)
        rows[#rows + 1] = {
            label = trf("Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_destination_picker(track_id, page + 1, true, return_target)
        end
    end

    local title = trf("Move \"%s\" to which rank?", utf8_truncate(track_title(track_id), 45))
    if total_pages > 1 then
        title = title .. " · " .. trf("Page %d/%d", page, total_pages)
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
        items[#items + 1] = trf("Drag nearby (#%d–#%d)", lo, hi)
        cbs[#cbs + 1] = function()
            local drag_ret = (Runtime.move_handle and is_list_showing(Runtime.move_handle)) and "move"
                or (return_target == "editor" and "editor" or "hub")
            drag_edit_window(lo, hi, drag_ret)
        end
    end

    if rank_idx > 1 then
        items[#items + 1] = tr("Move to #1 (top)")
        cbs[#cbs + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, 1)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d -> #%d", old_r, new_r), 2000)
                refresh_after_direct_move()
            end
        end
    end

    if rank_idx < n then
        items[#items + 1] = trf("Move to #%d (bottom)", n)
        cbs[#cbs + 1] = function()
            local moved, old_r, new_r = Engine.move_track_to_rank(track_id, n)
            if moved then
                Storage.save()
                Storage.auto_backup_sd(false)
                toast(trf("Moved: #%d -> #%d", old_r, new_r), 2000)
                refresh_after_direct_move()
            end
        end
    end

    items[#items + 1] = tr("Pick exact rank in Top...")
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
            label = trf("Previous page (%d–%d)", prev_start, prev_end),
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
            label = trf("Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            open_move_track_picker(Runtime.move_page + 1, true)
        end
    end

    local title = tr("Pick track to move")
    if total_pages > 1 then
        title = title .. " · " .. trf("Page %d/%d", Runtime.move_page, total_pages)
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

    rows[#rows + 1] = { label = tr("Move a track to any position...") }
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
            label = utf8_truncate(trf("#%d–#%d  ·  %s … %s", w.lo, w.hi, first_title, last_title), 150),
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
    return trf("Top Rated (%d*+)", State.settings.min_stars or 3)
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
        "VibraChart v%s\nAuthor: %s\n\nSource: %s\nRanked: %d  |  Unranked: %d  |  Excluded: %d\nTotal comparisons: %d  |  Conflicts resolved: %d\nConfidence: %d%%\nLast calibration: %s\n\nHow it works:\n- Tap A or B to pick the better track.\n- Hold A or B (or tap Preview) to listen right on the comparison screen.\n- Tap Edit Top (or hold any track) to reorder by drag & drop or jump to any rank.\n- Run Calibration anytime: mixed close/distant duels, 5-track sorting, or anomaly checks.\n- Contradictions (A > B > C > A) open the manual drag-and-drop resolver.\n- Backups are saved to SD (.plugins/VibraChart/backup.vcb).",
        PLUGIN_VERSION,
        PLUGIN_AUTHOR,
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
        toast(trf("Top complete! %d tracks · Confidence %d%%", #State.ranked, Engine.compute_confidence()))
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
            label = utf8_truncate(trf("Min star rating: %d*+", State.settings.min_stars or 3), 92),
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
        rows[#rows + 1] = { label = utf8_truncate(label, 150) }
        actions[#actions + 1] = offer_build_session
    elseif ranked_n > 0 then
        rows[#rows + 1] = {
            label = utf8_truncate(trf("Top complete! %d tracks · Confidence %d%%", ranked_n, conf), 150),
        }
        actions[#actions + 1] = show_about_stats
    else
        rows[#rows + 1] = {
            label = utf8_truncate(trf("No Top Rated tracks found (%d*+)", State.settings.min_stars or 3), 150),
        }
        actions[#actions + 1] = function()
            UI.run_sync(true, function(res)
                if res then show_hub(true, true) end
            end)
        end
    end

    -- 1b. Quick restore shortcut if chart is empty (e.g., after full firmware reflash)
    if ranked_n == 0 and Storage.backup_exists() then
        rows[#rows + 1] = { label = tr("Restore backup from SD card") }
        actions[#actions + 1] = function()
            local ok, count_or_err = Storage.restore_sd_backup()
            if ok then
                toast(trf("Backup restored (%d ranked tracks)", count_or_err), 3500)
                show_hub(true, true)
            else
                toast(trf("Backup failed: %s", tostring(count_or_err)), 3500)
            end
        end
    end

    -- 2. Manual drag-and-drop Top editor (available once >= 2 tracks ranked)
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
                toast(trf("No Top Rated tracks found (%d*+)", State.settings.min_stars or 3), 3000)
                show_hub(true, true)
            else
                toast(tr("All tracks are already ranked!"), 2500)
                show_hub(true, false)
            end
        end)
    end

    -- 4. Calibration button (available once >= 3 tracks ranked) -> opens mode menu
    if ranked_n >= 3 then
        rows[#rows + 1] = { label = tr("Calibrate Top") }
        actions[#actions + 1] = open_calibration_menu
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
            label = trf("Previous page (%d–%d)", prev_start, prev_end),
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
            label = trf("Next page (%d–%d)", next_start, next_end),
            text_size = "small",
        }
        actions[#actions + 1] = function()
            Runtime.hub_page = Runtime.hub_page + 1
            show_hub(true, true)
        end
    end

    local title = tr("VibraChart Top")
    if total_pages > 1 then
        title = title .. " · " .. trf("Page %d/%d", Runtime.hub_page, total_pages)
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
        show_group5_screen = show_group5_screen,
        start_group5_calibration = start_group5_calibration,
        open_calibration_menu = open_calibration_menu,
        show_conflict_screen = show_conflict_screen,
        show_settings_screen = show_settings_screen,
        show_edit_top_screen = show_edit_top_screen,
        open_edit_top = open_edit_top,
        compute_edit_windows = compute_edit_windows,
        start_session = start_session,
        T = T,
        utf8_truncate = utf8_truncate,
        pair_key = pair_key,
    })
end
