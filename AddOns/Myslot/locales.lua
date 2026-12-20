local _, MySlot = ...

local L = setmetatable({}, {
    __index = function(table, key)
        if key then
            table[key] = tostring(key)
        end
        return tostring(key)
    end,
})


MySlot.L = L

--
-- Use http://www.wowace.com/addons/myslot/localization/ to translate thanks
--
local locale = GetLocale()

if locale == 'enUs' then
L[" before Import"] = true
L[" during Export"] = true
L[" during Import"] = true
L["%s is busy sharing other profiles, try again later."] = true
L["%s is no longer sharing '%s'."] = true
L["%s is offline."] = true
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = true
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = true
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = true
L["<- share your profile here"] = true
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = true
L["All slots were restored"] = true
L["Allow"] = true
L["Already requesting '%s' from %s..."] = true
L["Apply now"] = true
L["Apply talents"] = true
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = true
L["Applying..."] = true
L["Are you SURE to delete '%s'?"] = true
L["Are you SURE to import ?"] = true
L["Backup"] = true
L["Backup failed"] = true
L["Bad importing text [CRC32]"] = true
L["Bad importing text [TEXT]"] = true
L["Battle.net friend"] = true
L["Before Last Import"] = true
L["By class"] = true
L["By date"] = true
L["By name"] = true
L["Character Name"] = true
L["Character-specific defaults"] = true
L["CLEAR"] = true
L["Clear is not allowed when you are in combat"] = true
L["Click Cast Bindings"] = true
L["Close the talent window first"] = true
L["Cooldown Manager"] = true
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = true
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = true
L["Copy this string and import it in the talent window"] = true
L["Could not apply CVar %s: %s"] = true
L["Could not clear the Cooldown Manager layout"] = true
L["Could not delete %d 'Myslot' talent loadout(s)"] = true
L["Could not import the Cooldown Manager layout"] = true
L["Could not read CVar %s: %s"] = true
L["Could not send the request, try again later."] = true
L["CVar API unavailable"] = true
L["CVar is not in the gameplay/UI allowlist"] = true
L["CVar is protected or its permissions are unavailable"] = true
L["CVar not available on this client"] = true
L["CVar value was not accepted"] = true
L["CVars"] = true
L["CVars: %d applied, %d skipped, %d failed."] = true
L["DANGEROUS"] = true
L["Deleted %d 'Myslot' talent loadout(s)"] = true
L["Deleting %d 'Myslot' talent loadout(s)..."] = true
L["Duplicate CVar entry"] = true
L["Export"] = true
L["Export is not allowed when you are in combat"] = true
L["Failed to apply talents"] = true
L["Failed to send profile '%s' to %s."] = true
L["Feedback"] = true
L["Force Import"] = true
L["Gamepad"] = true
L["IGNORE"] = true
L["Ignore missing item [id=%s]"] = true
L["Ignore unattained companion [id=%s], %s"] = true
L["Ignore unattained pet [id=%s]"] = true
L["Ignore unknown macro [id=%s]"] = true
L["Ignore unknown outfit [id=%s, name=%s]"] = true
L["Ignore unlearned skill [flyoutid=%s], %s"] = true
L["Ignore unlearned skill [id=%s], %s"] = true
L["Import"] = true
L["Import failed"] = true
L["Import is not allowed when you are in combat"] = true
L["Import stopped: you entered combat. Import again once out of combat."] = true
L["Importing..."] = true
L["Invalid CVar value"] = true
L["Kept your text, discarded the received profile '%s'."] = true
L["Key Binding"] = true
L["Keyboard"] = true
L["Later"] = true
L["Link in chat"] = true
L["Macro %s was ignored, check if there is enough space to create"] = true
L["Main Action Bar Page"] = true
L["Minimap Icon"] = true
L["Myslot"] = true
L["Name of exported text"] = true
L["No response from %s. They may be offline, busy, or not running Myslot."] = true
L["No talent string in this profile"] = true
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = true
L["Nothing to import"] = true
L["Nothing to share, save the profile first"] = true
L["Only my class"] = true
L["Open Myslot"] = true
L["Please type %s to confirm"] = true
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = true
L["Received a damaged profile from %s."] = true
L["Received profile '%s' from %s. Review it, then click Import to apply."] = true
L["Remove all Click Cast Bindings"] = true
L["Remove all Cooldown Manager"] = true
L["Remove all Key Bindings"] = true
L["Remove all Macros"] = true
L["Remove everything in ActionBar"] = true
L["Remove 'Myslot' talent loadouts"] = true
L["Rename"] = true
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = true
L["Requesting profile '%s' from %s..."] = true
L["Save the profile before sharing it."] = true
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = true
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = true
L["Save your changes before sharing, only saved profiles can be shared."] = true
L["Select a profile"] = true
L["Select a saved profile to share it."] = true
L["Sending profile '%s' to %s..."] = true
L["Skip bad CRC32"] = true
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = true
L["Skipped CVar %s: %s"] = true
L["Skyriding Bar"] = true
L["Sort by"] = true
L["Stance Action Bar"] = true
L["Starting backup..."] = true
L["Stopped sending a shared profile."] = true
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = true
L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = true
L["Talent loadouts are not supported by this game version"] = true
L["Talents are already being applied"] = true
L["Talents cannot be changed in combat"] = true
L["Talents differ"] = true
L["Talents for another spec"] = true
L["Talents match"] = true
L["Talents out of date"] = true
L["That Battle.net friend is not online in World of Warcraft."] = true
L["The link to profile '%s' is ready: open chat and it will be added."] = true
L["The profile has no Cooldown Manager layout for your class"] = true
L["The talents of this profile are different from your current talents."] = true
L["These talents are for %s, switch to that specialization first"] = true
L["These talents were saved from an older talent tree, check them before applying"] = true
L["This profile is no longer shared, link it again."] = true
L["Time"] = true
L["Timed out applying talents"] = true
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = true
L["TOC_NOTES"] = "Myslot is for transferring settings between accounts. Feedback farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = true
L["Too many saved talent loadouts, delete one first"] = true
L["Try force importing"] = true
L["Unsaved"] = true
L["Use random mount instead of an unattained mount"] = true
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = true

elseif locale == 'deDE' then
L[" before Import"] = " vor dem Importieren"
L[" during Export"] = " während des Exportierens"
L[" during Import"] = " während des Importierens"
L["%s is busy sharing other profiles, try again later."] = "%s ist mit dem Teilen anderer Profile beschäftigt, versuchen Sie es später erneut."
L["%s is no longer sharing '%s'."] = "%s teilt '%s' nicht mehr."
L["%s is offline."] = "%s ist offline."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[WARN] Slot aufgrund eines unbekannten Fehlers ignorieren DEBUG INFO = [S=%s T=%s I=%s] Bitte senden Sie den Import-Text und DEBUG-INFO an %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[WARN] Nicht unterstützte Tastenbelegung [ %s ] ignorieren, bitte kontaktieren Sie %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[WARN] Nicht unterstützten Slot-Typ [ %s ] ignorieren, bitte kontaktieren Sie %s"
L["<- share your profile here"] = "<- Teilen Sie Ihr Profil hier"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "Addon-Nachrichten sind gerade eingeschränkt (Kampf, Bossbegegnung, Mythisch+ oder PvP). Versuchen Sie es später erneut."
L["All slots were restored"] = "Alle Slots wurden wiederhergestellt"
L["Allow"] = "Erlauben"
L["Already requesting '%s' from %s..."] = "Profil '%s' wird bereits von %s angefordert..."
L["Apply now"] = "Jetzt anwenden"
L["Apply talents"] = "Talente anwenden"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "Mit 'Talente anwenden' kann es trotzdem geladen werden, aber die Talente haben sich seit dem Speichern geändert: Überprüfen Sie die Konfiguration im Talentfenster, bevor Sie auf 'Änderungen anwenden' klicken."
L["Applying..."] = "Wird angewendet..."
L["Are you SURE to delete '%s'?"] = "Sind Sie SICHER, '%s' zu löschen?"
L["Are you SURE to import ?"] = "Sind Sie SICHER, zu importieren?"
L["Backup"] = "Backup"
L["Backup failed"] = "Backup fehlgeschlagen"
L["Bad importing text [CRC32]"] = "Fehlerhafter Import-Text [CRC32]"
L["Bad importing text [TEXT]"] = "Fehlerhafter Import-Text [TEXT]"
L["Battle.net friend"] = "Battle.net-Freund"
L["Before Last Import"] = "Vor dem letzten Import"
L["By class"] = "Nach Klasse"
L["By date"] = "Nach Datum"
L["By name"] = "Nach Name"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "LÖSCHEN"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Klickzauber-Belegungen"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Abklingzeitmanager"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Änderungen am Abklingzeitmanager werden nach dem Neuladen der Benutzeroberfläche wirksam. Jetzt neu laden?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "Das Layout des Abklingzeitmanagers wurde gespeichert. Es wird bei der nächsten Anmeldung oder nach /reload wirksam."
L["Copy this string and import it in the talent window"] = "Kopieren Sie diesen Code und importieren Sie ihn im Talentfenster"
L["Could not apply CVar %s: %s"] = "CVar %s konnte nicht angewendet werden: %s"
L["Could not clear the Cooldown Manager layout"] = "Das Layout des Abklingzeitmanagers konnte nicht gelöscht werden"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "Konnte %d 'Myslot'-Talentkonfiguration(en) nicht löschen"
L["Could not import the Cooldown Manager layout"] = "Das Layout des Abklingzeitmanagers konnte nicht importiert werden"
L["Could not read CVar %s: %s"] = "CVar %s konnte nicht gelesen werden: %s"
L["Could not send the request, try again later."] = "Die Anfrage konnte nicht gesendet werden, versuchen Sie es später erneut."
L["CVar API unavailable"] = "CVar-API nicht verfügbar"
L["CVar is not in the gameplay/UI allowlist"] = "Die CVar steht nicht auf der Liste zulässiger Gameplay-/UI-Einstellungen"
L["CVar is protected or its permissions are unavailable"] = "Die CVar ist geschützt oder ihre Berechtigungen sind nicht verfügbar"
L["CVar not available on this client"] = "Die CVar ist auf diesem Client nicht verfügbar"
L["CVar value was not accepted"] = "Der CVar-Wert wurde nicht akzeptiert"
L["CVars"] = "Konsolenvariablen"
L["CVars: %d applied, %d skipped, %d failed."] = "Konsolenvariablen: %d angewendet, %d übersprungen, %d fehlgeschlagen."
L["DANGEROUS"] = "GEFÄHRLICH"
L["Deleted %d 'Myslot' talent loadout(s)"] = "%d 'Myslot'-Talentkonfiguration(en) gelöscht"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Lösche %d 'Myslot'-Talentkonfiguration(en)..."
L["Duplicate CVar entry"] = "Doppelter CVar-Eintrag"
L["Export"] = "Exportieren"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Anwenden der Talente fehlgeschlagen"
L["Failed to send profile '%s' to %s."] = "Profil '%s' konnte nicht an %s gesendet werden."
L["Feedback"] = "Feedback"
L["Force Import"] = "Import erzwingen"
L["Gamepad"] = "Gamepad"
L["IGNORE"] = "IGNORIEREN"
L["Ignore missing item [id=%s]"] = "Fehlenden Gegenstand ignorieren [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Nicht erhaltenen Begleiter ignorieren [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Nicht erhaltenes Haustier ignorieren [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Unbekanntes Makro ignorieren [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Unbekanntes Outfit ignorieren [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ungelernte Fertigkeit ignorieren [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ungelernte Fertigkeit ignorieren [id=%s], %s"
L["Import"] = "Importieren"
L["Import failed"] = "Import fehlgeschlagen"
L["Import is not allowed when you are in combat"] = "Importieren ist im Kampf nicht erlaubt"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importiere..."
L["Invalid CVar value"] = "Ungültiger CVar-Wert"
L["Kept your text, discarded the received profile '%s'."] = "Ihr Text wurde beibehalten, das empfangene Profil '%s' wurde verworfen."
L["Key Binding"] = "Tastenbelegung"
L["Keyboard"] = "Tastatur"
L["Later"] = "Später"
L["Link in chat"] = "Im Chat verlinken"
L["Macro %s was ignored, check if there is enough space to create"] = "Makro %s wurde ignoriert, prüfen Sie, ob genügend Platz vorhanden ist"
L["Main Action Bar Page"] = "Haupt-Aktionsleisten-Seite"
L["Minimap Icon"] = "Minikarten-Symbol"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Name des exportierten Textes"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Keine Antwort von %s. Der Spieler ist möglicherweise offline, beschäftigt oder verwendet Myslot nicht."
L["No talent string in this profile"] = "Kein Talentcode in diesem Profil"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "Nichts anzuwenden: Das importierte Profil enthält kein Layout des Abklingzeitmanagers für deine aktuelle Spezialisierung."
L["Nothing to import"] = "Nichts zu importieren"
L["Nothing to share, save the profile first"] = "Nichts zu teilen, speichern Sie zuerst das Profil"
L["Only my class"] = "Nur meine Klasse"
L["Open Myslot"] = "Myslot öffnen"
L["Please type %s to confirm"] = "Bitte geben Sie %s ein, um zu bestätigen"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Einen Link zum ausgewählten Profil im Chat posten. Andere Myslot-Benutzer können darauf klicken, um eine Kopie zu erhalten."
L["Received a damaged profile from %s."] = "Beschädigtes Profil von %s empfangen."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Profil '%s' von %s empfangen. Überprüfen Sie es und klicken Sie dann auf 'Importieren', um es anzuwenden."
L["Remove all Click Cast Bindings"] = "Alle Klickzauber-Belegungen entfernen"
L["Remove all Cooldown Manager"] = "Alle Abklingzeitmanager-Einstellungen entfernen"
L["Remove all Key Bindings"] = "Alle Tastenbelegungen entfernen"
L["Remove all Macros"] = "Alle Makros entfernen"
L["Remove everything in ActionBar"] = "Alles in der Aktionsleiste entfernen"
L["Remove 'Myslot' talent loadouts"] = "'Myslot'-Talentkonfigurationen entfernen"
L["Rename"] = "Umbenennen"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "Den nicht gespeicherten Text durch das empfangene Profil '%s' ersetzen? Ihre nicht gespeicherten Änderungen gehen verloren."
L["Requesting profile '%s' from %s..."] = "Profil '%s' wird von %s angefordert..."
L["Save the profile before sharing it."] = "Speichern Sie das Profil, bevor Sie es teilen."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Speichert die Talente dieses Profils als Talentkonfiguration 'Myslot' (ersetzt die vorherige) und öffnet sie im Talentfenster. Klicken Sie dort auf 'Änderungen anwenden', um sie zu verwenden."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Speichern Sie Ihre Änderungen vor dem Teilen, nur gespeicherte Profile können geteilt werden."
L["Select a profile"] = "Profil auswählen"
L["Select a saved profile to share it."] = "Wählen Sie ein gespeichertes Profil aus, um es zu teilen."
L["Sending profile '%s' to %s..."] = "Profil '%s' wird an %s gesendet..."
L["Skip bad CRC32"] = "Fehlerhafte CRC32 überspringen"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "%d Layout(s) des Abklingzeitmanagers übersprungen: Dieser Charakter hat bereits die maximale Anzahl an Layouts."
L["Skipped CVar %s: %s"] = "CVar %s übersprungen: %s"
L["Skyriding Bar"] = "Himmelsreiten-Leiste"
L["Sort by"] = "Sortieren nach"
L["Stance Action Bar"] = "Haltungs-Aktionsleiste"
L["Starting backup..."] = "Backup wird gestartet..."
L["Stopped sending a shared profile."] = "Senden eines geteilten Profils abgebrochen."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "Talentkonfiguration 'Myslot' ist bereit, klicken Sie im Talentfenster auf 'Änderungen anwenden', um sie zu verwenden"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Talentkonfigurationen werden von dieser Spielversion nicht unterstützt"
L["Talents are already being applied"] = "Talente werden bereits angewendet"
L["Talents cannot be changed in combat"] = "Talente können im Kampf nicht geändert werden"
L["Talents differ"] = "Talente unterschiedlich"
L["Talents for another spec"] = "Talente einer anderen Spezialisierung"
L["Talents match"] = "Talente stimmen überein"
L["Talents out of date"] = "Talente veraltet"
L["That Battle.net friend is not online in World of Warcraft."] = "Dieser Battle.net-Freund ist nicht in World of Warcraft online."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "Das Profil enthält kein Layout des Abklingzeitmanagers für deine Klasse"
L["The talents of this profile are different from your current talents."] = "Die Talente dieses Profils unterscheiden sich von Ihren aktuellen Talenten."
L["These talents are for %s, switch to that specialization first"] = "Diese Talente sind für %s, wechseln Sie zuerst zu dieser Spezialisierung"
L["These talents were saved from an older talent tree, check them before applying"] = "Diese Talente wurden mit einem älteren Talentbaum gespeichert, überprüfen Sie sie vor dem Anwenden"
L["This profile is no longer shared, link it again."] = "Dieses Profil wird nicht mehr geteilt, verlinken Sie es erneut."
L["Time"] = "Zeit"
L["Timed out applying talents"] = "Zeitüberschreitung beim Anwenden der Talente"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "So wendest du das Layout des Abklingzeitmanagers für deine aktuelle Spezialisierung sofort an: Kopiere den Text unten (Strg+C), öffne den Abklingzeitmanager (/cdm), wähle im Einstellungsmenü die Option zum Importieren eines Layouts, füge den Text ein und vergib einen Namen. Wähle dann das Layout aus und klicke auf Speichern. Andernfalls wird das gesamte importierte Layout bei der nächsten Anmeldung oder nach /reload wirksam."
L["TOC_NOTES"] = "Myslot dient zum Übertragen von Einstellungen zwischen Konten. Feedback farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Zu viele Profile, bitte löschen Sie eines, bevor Sie ein neues erstellen."
L["Too many saved talent loadouts, delete one first"] = "Zu viele gespeicherte Talentkonfigurationen, löschen Sie zuerst eine"
L["Try force importing"] = "Versuchen Sie, den Import zu erzwingen"
L["Unsaved"] = "Nicht gespeichert"
L["Use random mount instead of an unattained mount"] = "Verwenden Sie ein zufälliges Reittier anstelle eines nicht erhaltenen"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Du hast Änderungen im Abklingzeitmanager gespeichert. Deshalb wird das zuvor von Myslot gespeicherte Layout nicht angewendet."

elseif locale == 'esES' then
L[" before Import"] = " antes de importar"
L[" during Export"] = " durante la exportación"
L[" during Import"] = " durante la importación"
L["%s is busy sharing other profiles, try again later."] = "%s está ocupado compartiendo otros perfiles, inténtalo de nuevo más tarde."
L["%s is no longer sharing '%s'."] = "%s ya no comparte '%s'."
L["%s is offline."] = "%s está desconectado."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[ADVERTENCIA] Ignorar ranura debido a un error desconocido INFO DEBUG = [S=%s T=%s I=%s] Por favor envía el texto de importación y la INFO DEBUG a %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[ADVERTENCIA] Ignorar tecla no soportada [ %s ], por favor contacta con %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[ADVERTENCIA] Ignorar tipo de ranura no soportado [ %s ], por favor contacta con %s"
L["<- share your profile here"] = "<- comparte tu perfil aquí"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "Los mensajes de addons están restringidos ahora mismo (combate, encuentro, mítica+ o JcJ). Inténtalo de nuevo más tarde."
L["All slots were restored"] = "Todas las ranuras fueron restauradas"
L["Allow"] = "Permitir"
L["Already requesting '%s' from %s..."] = "Ya se está solicitando '%s' a %s..."
L["Apply now"] = "Aplicar ahora"
L["Apply talents"] = "Aplicar talentos"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Aplicar talentos' aún puede cargarlo, pero los talentos han cambiado desde que se guardó: revisa la configuración en la ventana de talentos antes de pulsar 'Aplicar cambios'."
L["Applying..."] = "Aplicando..."
L["Are you SURE to delete '%s'?"] = "¿Estás SEGURO de eliminar '%s'?"
L["Are you SURE to import ?"] = "¿Estás SEGURO de importar?"
L["Backup"] = "Copia de seguridad"
L["Backup failed"] = "La copia de seguridad falló"
L["Bad importing text [CRC32]"] = "Texto de importación erróneo [CRC32]"
L["Bad importing text [TEXT]"] = "Texto de importación erróneo [TEXT]"
L["Battle.net friend"] = "Amigo de Battle.net"
L["Before Last Import"] = "Antes del último importado"
L["By class"] = "Por clase"
L["By date"] = "Por fecha"
L["By name"] = "Por nombre"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "LIMPIAR"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Asignaciones de lanzamiento con clic"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Gestor de tiempos de reutilización"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Los cambios del gestor de tiempos de reutilización se aplican al recargar la interfaz. ¿Recargar ahora?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "Se ha guardado el diseño del gestor de tiempos de reutilización. Se aplicará la próxima vez que inicies sesión o ejecutes /reload."
L["Copy this string and import it in the talent window"] = "Copia este código e impórtalo en la ventana de talentos"
L["Could not apply CVar %s: %s"] = "No se pudo aplicar la CVar %s: %s"
L["Could not clear the Cooldown Manager layout"] = "No se pudo borrar el diseño del gestor de tiempos de reutilización"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "No se pudieron eliminar %d configuraciones de talentos 'Myslot'"
L["Could not import the Cooldown Manager layout"] = "No se pudo importar el diseño del gestor de tiempos de reutilización"
L["Could not read CVar %s: %s"] = "No se pudo leer la CVar %s: %s"
L["Could not send the request, try again later."] = "No se pudo enviar la solicitud, inténtalo de nuevo más tarde."
L["CVar API unavailable"] = "La API de CVars no está disponible"
L["CVar is not in the gameplay/UI allowlist"] = "La CVar no está en la lista de ajustes de juego/interfaz permitidos"
L["CVar is protected or its permissions are unavailable"] = "La CVar está protegida o sus permisos no están disponibles"
L["CVar not available on this client"] = "La CVar no está disponible en este cliente"
L["CVar value was not accepted"] = "No se ha aceptado el valor de la CVar"
L["CVars"] = "Variables de consola"
L["CVars: %d applied, %d skipped, %d failed."] = "Variables de consola: %d aplicadas, %d omitidas, %d fallidas."
L["DANGEROUS"] = "PELIGROSO"
L["Deleted %d 'Myslot' talent loadout(s)"] = "Se eliminaron %d configuraciones de talentos 'Myslot'"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Eliminando %d configuraciones de talentos 'Myslot'..."
L["Duplicate CVar entry"] = "Entrada de CVar duplicada"
L["Export"] = "Exportar"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Error al aplicar los talentos"
L["Failed to send profile '%s' to %s."] = "No se pudo enviar el perfil '%s' a %s."
L["Feedback"] = "Comentarios"
L["Force Import"] = "Forzar importación"
L["Gamepad"] = "Mando"
L["IGNORE"] = "IGNORAR"
L["Ignore missing item [id=%s]"] = "Ignorar objeto faltante [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Ignorar compañero no obtenido [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Ignorar mascota no obtenida [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Ignorar macro desconocida [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Ignorar atuendo desconocido [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ignorar habilidad no aprendida [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ignorar habilidad no aprendida [id=%s], %s"
L["Import"] = "Importar"
L["Import failed"] = "Error al importar"
L["Import is not allowed when you are in combat"] = "No se permite importar mientras estás en combate"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importando..."
L["Invalid CVar value"] = "Valor de CVar no válido"
L["Kept your text, discarded the received profile '%s'."] = "Se ha conservado tu texto y se ha descartado el perfil recibido '%s'."
L["Key Binding"] = "Atajo de teclado"
L["Keyboard"] = "Teclado"
L["Later"] = "Más tarde"
L["Link in chat"] = "Enlace al chat"
L["Macro %s was ignored, check if there is enough space to create"] = "La macro %s fue ignorada, verifica si hay suficiente espacio para crearla"
L["Main Action Bar Page"] = "Página de barra de acción principal"
L["Minimap Icon"] = "Icono del minimapa"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Nombre del texto exportado"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Sin respuesta de %s. Puede que esté desconectado, ocupado o que no use Myslot."
L["No talent string in this profile"] = "Este perfil no tiene código de talentos"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "No hay nada que aplicar: el perfil importado no contiene un diseño del gestor de tiempos de reutilización para tu especialización actual."
L["Nothing to import"] = "Nada que importar"
L["Nothing to share, save the profile first"] = "Nada que compartir, guarda primero el perfil"
L["Only my class"] = "Solo mi clase"
L["Open Myslot"] = "Abrir Myslot"
L["Please type %s to confirm"] = "Por favor, escribe %s para confirmar"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Publica un enlace al perfil seleccionado en el chat. Otros usuarios de Myslot pueden hacer clic en él para obtener una copia."
L["Received a damaged profile from %s."] = "Se ha recibido un perfil dañado de %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Se ha recibido el perfil '%s' de %s. Revísalo y luego pulsa 'Importar' para aplicarlo."
L["Remove all Click Cast Bindings"] = "Eliminar todas las asignaciones de lanzamiento con clic"
L["Remove all Cooldown Manager"] = "Eliminar toda la configuración del gestor de tiempos de reutilización"
L["Remove all Key Bindings"] = "Eliminar todas las asignaciones de teclas"
L["Remove all Macros"] = "Eliminar todas las macros"
L["Remove everything in ActionBar"] = "Eliminar todo en la barra de acción"
L["Remove 'Myslot' talent loadouts"] = "Eliminar configuraciones de talentos 'Myslot'"
L["Rename"] = "Renombrar"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "¿Reemplazar el texto no guardado con el perfil recibido '%s'? Se perderán los cambios no guardados."
L["Requesting profile '%s' from %s..."] = "Solicitando el perfil '%s' a %s..."
L["Save the profile before sharing it."] = "Guarda el perfil antes de compartirlo."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Guarda los talentos de este perfil como la configuración de talentos 'Myslot', reemplazando la anterior, y la abre en la ventana de talentos. Pulsa 'Aplicar cambios' allí para usarla."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Guarda tus cambios antes de compartir, solo se pueden compartir perfiles guardados."
L["Select a profile"] = "Selecciona un perfil"
L["Select a saved profile to share it."] = "Selecciona un perfil guardado para compartirlo."
L["Sending profile '%s' to %s..."] = "Enviando el perfil '%s' a %s..."
L["Skip bad CRC32"] = "Saltar CRC32 erróneo"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "Se han omitido %d diseños del gestor de tiempos de reutilización: este personaje ya tiene el número máximo de diseños."
L["Skipped CVar %s: %s"] = "Se ha omitido la CVar %s: %s"
L["Skyriding Bar"] = "Barra de vuelo"
L["Sort by"] = "Ordenar por"
L["Stance Action Bar"] = "Barra de acción de postura"
L["Starting backup..."] = "Iniciando copia de seguridad..."
L["Stopped sending a shared profile."] = "Se detuvo el envío de un perfil compartido."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "La configuración de talentos 'Myslot' está lista, pulsa 'Aplicar cambios' en la ventana de talentos para usarla"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Esta versión del juego no admite configuraciones de talentos"
L["Talents are already being applied"] = "Ya se están aplicando los talentos"
L["Talents cannot be changed in combat"] = "No se pueden cambiar los talentos en combate"
L["Talents differ"] = "Talentos distintos"
L["Talents for another spec"] = "Talentos de otra especialización"
L["Talents match"] = "Talentos coinciden"
L["Talents out of date"] = "Talentos desactualizados"
L["That Battle.net friend is not online in World of Warcraft."] = "Ese amigo de Battle.net no está conectado en World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "El perfil no contiene un diseño del gestor de tiempos de reutilización para tu clase"
L["The talents of this profile are different from your current talents."] = "Los talentos de este perfil son distintos de tus talentos actuales."
L["These talents are for %s, switch to that specialization first"] = "Estos talentos son para %s, cambia primero a esa especialización"
L["These talents were saved from an older talent tree, check them before applying"] = "Estos talentos se guardaron con un árbol de talentos anterior, revísalos antes de aplicarlos"
L["This profile is no longer shared, link it again."] = "Este perfil ya no se comparte, vuelve a enlazarlo."
L["Time"] = "Tiempo"
L["Timed out applying talents"] = "Se agotó el tiempo al aplicar los talentos"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Para aplicar ahora el diseño del gestor de tiempos de reutilización de tu especialización actual: copia el texto de abajo (Ctrl+C), abre el gestor de tiempos de reutilización (/cdm), elige la opción de importar diseño en su menú de ajustes, pega el texto y asígnale un nombre. Después, selecciona el diseño y haz clic en Guardar. Si no lo haces, todo el diseño importado se aplicará la próxima vez que inicies sesión o ejecutes /reload."
L["TOC_NOTES"] = "Myslot es para transferir configuraciones entre cuentas. Comentarios: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Demasiados perfiles, por favor elimina antes de crear uno nuevo."
L["Too many saved talent loadouts, delete one first"] = "Demasiadas configuraciones de talentos guardadas, elimina una primero"
L["Try force importing"] = "Intentar forzar la importación"
L["Unsaved"] = "No guardado"
L["Use random mount instead of an unattained mount"] = "Usar montura aleatoria en lugar de una no obtenida"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Has guardado cambios en el gestor de tiempos de reutilización, por lo que no se aplicará el diseño que Myslot había guardado anteriormente."

elseif locale == 'esMX' then
L[" before Import"] = " antes de importar"
L[" during Export"] = " durante la exportación"
L[" during Import"] = " durante la importación"
L["%s is busy sharing other profiles, try again later."] = "%s está ocupado compartiendo otros perfiles, inténtalo de nuevo más tarde."
L["%s is no longer sharing '%s'."] = "%s ya no comparte '%s'."
L["%s is offline."] = "%s está desconectado."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[ADVERTENCIA] Ignorar ranura debido a un error desconocido INFO DEBUG = [S=%s T=%s I=%s] Por favor envía el texto de importación y la INFO DEBUG a %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[ADVERTENCIA] Ignorar tecla no soportada [ %s ], por favor contacta con %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[ADVERTENCIA] Ignorar tipo de ranura no soportado [ %s ], por favor contacta con %s"
L["<- share your profile here"] = "<- comparte tu perfil aquí"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "Los mensajes de addons están restringidos ahora mismo (combate, encuentro, mítica+ o JcJ). Inténtalo de nuevo más tarde."
L["All slots were restored"] = "Todas las ranuras fueron restauradas"
L["Allow"] = "Permitir"
L["Already requesting '%s' from %s..."] = "Ya se está solicitando '%s' a %s..."
L["Apply now"] = "Aplicar ahora"
L["Apply talents"] = "Aplicar talentos"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Aplicar talentos' aún puede cargarlo, pero los talentos han cambiado desde que se guardó: revisa la selección en la ventana de talentos antes de hacer clic en 'Aplicar cambios'."
L["Applying..."] = "Aplicando..."
L["Are you SURE to delete '%s'?"] = "¿Estás SEGURO de eliminar '%s'?"
L["Are you SURE to import ?"] = "¿Estás SEGURO de importar?"
L["Backup"] = "Copia de seguridad"
L["Backup failed"] = "La copia de seguridad falló"
L["Bad importing text [CRC32]"] = "Texto de importación erróneo [CRC32]"
L["Bad importing text [TEXT]"] = "Texto de importación erróneo [TEXT]"
L["Battle.net friend"] = "Amigo de Battle.net"
L["Before Last Import"] = "Antes del último importado"
L["By class"] = "Por clase"
L["By date"] = "Por fecha"
L["By name"] = "Por nombre"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "LIMPIAR"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Asignaciones de lanzamiento con clic"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Administrador de habilidades"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Los cambios del administrador de tiempos de reutilización se aplican al recargar la interfaz. ¿Recargar ahora?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "Se guardó el diseño del administrador de tiempos de reutilización. Se aplicará la próxima vez que inicies sesión o ejecutes /reload."
L["Copy this string and import it in the talent window"] = "Copia este código e impórtalo en la ventana de talentos"
L["Could not apply CVar %s: %s"] = "No se pudo aplicar la CVar %s: %s"
L["Could not clear the Cooldown Manager layout"] = "No se pudo borrar el diseño del administrador de tiempos de reutilización"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "No se pudieron eliminar %d selecciones de talentos 'Myslot'"
L["Could not import the Cooldown Manager layout"] = "No se pudo importar el diseño del administrador de tiempos de reutilización"
L["Could not read CVar %s: %s"] = "No se pudo leer la CVar %s: %s"
L["Could not send the request, try again later."] = "No se pudo enviar la solicitud, inténtalo de nuevo más tarde."
L["CVar API unavailable"] = "La API de CVars no está disponible"
L["CVar is not in the gameplay/UI allowlist"] = "La CVar no está en la lista de ajustes de juego/interfaz permitidos"
L["CVar is protected or its permissions are unavailable"] = "La CVar está protegida o sus permisos no están disponibles"
L["CVar not available on this client"] = "La CVar no está disponible en este cliente"
L["CVar value was not accepted"] = "No se aceptó el valor de la CVar"
L["CVars"] = "Variables de consola"
L["CVars: %d applied, %d skipped, %d failed."] = "Variables de consola: %d aplicadas, %d omitidas, %d fallidas."
L["DANGEROUS"] = "PELIGROSO"
L["Deleted %d 'Myslot' talent loadout(s)"] = "Se eliminaron %d selecciones de talentos 'Myslot'"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Eliminando %d selecciones de talentos 'Myslot'..."
L["Duplicate CVar entry"] = "Entrada de CVar duplicada"
L["Export"] = "Exportar"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Error al aplicar los talentos"
L["Failed to send profile '%s' to %s."] = "No se pudo enviar el perfil '%s' a %s."
L["Feedback"] = "Comentarios"
L["Force Import"] = "Forzar importación"
L["Gamepad"] = "Control de juego"
L["IGNORE"] = "IGNORAR"
L["Ignore missing item [id=%s]"] = "Ignorar objeto faltante [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Ignorar compañero no obtenido [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Ignorar mascota no obtenida [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Ignorar macro desconocida [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Ignorar indumentaria desconocida [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ignorar habilidad no aprendida [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ignorar habilidad no aprendida [id=%s], %s"
L["Import"] = "Importar"
L["Import failed"] = "Error al importar"
L["Import is not allowed when you are in combat"] = "No se permite importar mientras estás en combate"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importando..."
L["Invalid CVar value"] = "Valor de CVar inválido"
L["Kept your text, discarded the received profile '%s'."] = "Se ha conservado tu texto y se ha descartado el perfil recibido '%s'."
L["Key Binding"] = "Atajo de teclado"
L["Keyboard"] = "Teclado"
L["Later"] = "Más tarde"
L["Link in chat"] = "Enlace al chat"
L["Macro %s was ignored, check if there is enough space to create"] = "La macro %s fue ignorada, verifica si hay suficiente espacio para crearla"
L["Main Action Bar Page"] = "Página de barra de acción principal"
L["Minimap Icon"] = "Icono del minimapa"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Nombre del texto exportado"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Sin respuesta de %s. Puede que esté desconectado, ocupado o que no use Myslot."
L["No talent string in this profile"] = "Este perfil no tiene código de talentos"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "No hay nada que aplicar: el perfil importado no contiene un diseño del administrador de tiempos de reutilización para tu especialización actual."
L["Nothing to import"] = "Nada que importar"
L["Nothing to share, save the profile first"] = "Nada que compartir, guarda primero el perfil"
L["Only my class"] = "Solo mi clase"
L["Open Myslot"] = "Abrir Myslot"
L["Please type %s to confirm"] = "Por favor, escribe %s para confirmar"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Publica un enlace al perfil seleccionado en el chat. Otros usuarios de Myslot pueden hacer clic en él para obtener una copia."
L["Received a damaged profile from %s."] = "Se ha recibido un perfil dañado de %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Se ha recibido el perfil '%s' de %s. Revísalo y luego haz clic en 'Importar' para aplicarlo."
L["Remove all Click Cast Bindings"] = "Eliminar todas las asignaciones de lanzamiento con clic"
L["Remove all Cooldown Manager"] = "Eliminar toda la configuración del administrador de habilidades"
L["Remove all Key Bindings"] = "Eliminar todas las asignaciones de teclas"
L["Remove all Macros"] = "Eliminar todas las macros"
L["Remove everything in ActionBar"] = "Eliminar todo en la barra de acción"
L["Remove 'Myslot' talent loadouts"] = "Eliminar selecciones de talentos 'Myslot'"
L["Rename"] = "Renombrar"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "¿Reemplazar el texto no guardado con el perfil recibido '%s'? Se perderán los cambios no guardados."
L["Requesting profile '%s' from %s..."] = "Solicitando el perfil '%s' a %s..."
L["Save the profile before sharing it."] = "Guarda el perfil antes de compartirlo."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Guarda los talentos de este perfil como la selección de talentos 'Myslot', reemplazando la anterior, y la abre en la ventana de talentos. Haz clic en 'Aplicar cambios' allí para usarla."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Guarda tus cambios antes de compartir, solo se pueden compartir perfiles guardados."
L["Select a profile"] = "Selecciona un perfil"
L["Select a saved profile to share it."] = "Selecciona un perfil guardado para compartirlo."
L["Sending profile '%s' to %s..."] = "Enviando el perfil '%s' a %s..."
L["Skip bad CRC32"] = "Saltar CRC32 erróneo"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "Se omitieron %d diseños del administrador de tiempos de reutilización: este personaje ya tiene el número máximo de diseños."
L["Skipped CVar %s: %s"] = "Se omitió la CVar %s: %s"
L["Skyriding Bar"] = "Barra de vuelo"
L["Sort by"] = "Ordenar por"
L["Stance Action Bar"] = "Barra de acción de postura"
L["Starting backup..."] = "Iniciando copia de seguridad..."
L["Stopped sending a shared profile."] = "Se detuvo el envío de un perfil compartido."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "La selección de talentos 'Myslot' está lista, haz clic en 'Aplicar cambios' en la ventana de talentos para usarla"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Esta versión del juego no admite selecciones de talentos"
L["Talents are already being applied"] = "Ya se están aplicando los talentos"
L["Talents cannot be changed in combat"] = "No se pueden cambiar los talentos en combate"
L["Talents differ"] = "Talentos distintos"
L["Talents for another spec"] = "Talentos de otra especialización"
L["Talents match"] = "Talentos coinciden"
L["Talents out of date"] = "Talentos desactualizados"
L["That Battle.net friend is not online in World of Warcraft."] = "Ese amigo de Battle.net no está conectado en World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "El perfil no contiene un diseño del administrador de tiempos de reutilización para tu clase"
L["The talents of this profile are different from your current talents."] = "Los talentos de este perfil son distintos de tus talentos actuales."
L["These talents are for %s, switch to that specialization first"] = "Estos talentos son para %s, cambia primero a esa especialización"
L["These talents were saved from an older talent tree, check them before applying"] = "Estos talentos se guardaron con un árbol de talentos anterior, revísalos antes de aplicarlos"
L["This profile is no longer shared, link it again."] = "Este perfil ya no se comparte, vuelve a enlazarlo."
L["Time"] = "Tiempo"
L["Timed out applying talents"] = "Se agotó el tiempo al aplicar los talentos"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Para aplicar ahora el diseño del administrador de tiempos de reutilización de tu especialización actual: copia el texto de abajo (Ctrl+C), abre el administrador de tiempos de reutilización (/cdm), elige la opción de importar diseño en su menú de ajustes, pega el texto y asígnale un nombre. Después, selecciona el diseño y haz clic en Guardar. Si no lo haces, todo el diseño importado se aplicará la próxima vez que inicies sesión o ejecutes /reload."
L["TOC_NOTES"] = "Myslot es para transferir configuraciones entre cuentas. Comentarios: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Demasiados perfiles, por favor elimina antes de crear uno nuevo."
L["Too many saved talent loadouts, delete one first"] = "Demasiadas selecciones de talentos guardadas, elimina una primero"
L["Try force importing"] = "Intentar forzar la importación"
L["Unsaved"] = "No guardado"
L["Use random mount instead of an unattained mount"] = "Usar montura aleatoria en lugar de una no obtenida"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Guardaste cambios en el administrador de tiempos de reutilización, por lo que no se aplicará el diseño que Myslot había guardado anteriormente."

elseif locale == 'frFR' then
L[" before Import"] = " avant l'importation"
L[" during Export"] = " pendant l'exportation"
L[" during Import"] = " pendant l'importation"
L["%s is busy sharing other profiles, try again later."] = "%s est occupé à partager d'autres profils, réessayez plus tard."
L["%s is no longer sharing '%s'."] = "%s ne partage plus '%s'."
L["%s is offline."] = "%s est hors ligne."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[AVERTISSEMENT] Ignorer l'emplacement en raison d'une erreur inconnue INFO DEBUG = [S=%s T=%s I=%s] Veuillez envoyer le texte d'importation et les INFOS DEBUG à %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[AVERTISSEMENT] Ignorer la liaison de touche non prise en charge [ %s ], veuillez contacter %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[AVERTISSEMENT] Ignorer le type d'emplacement non pris en charge [ %s ], veuillez contacter %s"
L["<- share your profile here"] = "<- partagez votre profil ici"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "Les messages d'addon sont actuellement restreints (combat, rencontre, mythique+ ou JcJ). Réessayez plus tard."
L["All slots were restored"] = "Tous les emplacements ont été restaurés"
L["Allow"] = "Autoriser"
L["Already requesting '%s' from %s..."] = "Demande de '%s' à %s déjà en cours..."
L["Apply now"] = "Appliquer maintenant"
L["Apply talents"] = "Appliquer les talents"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Appliquer les talents' peut encore la charger, mais les talents ont changé depuis la sauvegarde : vérifiez la configuration dans la fenêtre des talents avant de cliquer sur 'Appliquer changements'."
L["Applying..."] = "Application..."
L["Are you SURE to delete '%s'?"] = "Êtes-vous SÛR de supprimer '%s' ?"
L["Are you SURE to import ?"] = "Êtes-vous SÛR d'importer ?"
L["Backup"] = "Sauvegarde"
L["Backup failed"] = "Échec de la sauvegarde"
L["Bad importing text [CRC32]"] = "Texte d'importation incorrect [CRC32]"
L["Bad importing text [TEXT]"] = "Texte d'importation incorrect [TEXT]"
L["Battle.net friend"] = "Ami Battle.net"
L["Before Last Import"] = "Avant le dernier import"
L["By class"] = "Par classe"
L["By date"] = "Par date"
L["By name"] = "Par nom"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "EFFACER"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Raccourcis des sorts à la souris"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Gestionnaire de temps de recharge"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Les modifications du gestionnaire de temps de recharge prennent effet après le rechargement de l'interface. Recharger maintenant ?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "La configuration du gestionnaire de temps de recharge a été enregistrée. Elle prendra effet à la prochaine connexion ou après /reload."
L["Copy this string and import it in the talent window"] = "Copiez ce code et importez-le dans la fenêtre des talents"
L["Could not apply CVar %s: %s"] = "Impossible d'appliquer la CVar %s : %s"
L["Could not clear the Cooldown Manager layout"] = "Impossible d'effacer la configuration du gestionnaire de temps de recharge"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "Impossible de supprimer %d configuration(s) de talents 'Myslot'"
L["Could not import the Cooldown Manager layout"] = "Impossible d'importer la configuration du gestionnaire de temps de recharge"
L["Could not read CVar %s: %s"] = "Impossible de lire la CVar %s : %s"
L["Could not send the request, try again later."] = "Impossible d'envoyer la demande, réessayez plus tard."
L["CVar API unavailable"] = "API des CVars indisponible"
L["CVar is not in the gameplay/UI allowlist"] = "La CVar ne figure pas dans la liste des paramètres de jeu/interface autorisés"
L["CVar is protected or its permissions are unavailable"] = "La CVar est protégée ou ses autorisations sont indisponibles"
L["CVar not available on this client"] = "Cette CVar n'est pas disponible sur ce client"
L["CVar value was not accepted"] = "La valeur de la CVar n'a pas été acceptée"
L["CVars"] = "Variables de console"
L["CVars: %d applied, %d skipped, %d failed."] = "Variables de console : %d appliquées, %d ignorées, %d en échec."
L["DANGEROUS"] = "DANGEREUX"
L["Deleted %d 'Myslot' talent loadout(s)"] = "%d configuration(s) de talents 'Myslot' supprimée(s)"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Suppression de %d configuration(s) de talents 'Myslot'..."
L["Duplicate CVar entry"] = "Entrée de CVar en double"
L["Export"] = "Exporter"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Échec de l'application des talents"
L["Failed to send profile '%s' to %s."] = "Échec de l'envoi du profil '%s' à %s."
L["Feedback"] = "Retour"
L["Force Import"] = "Forcer l'importation"
L["Gamepad"] = "Manette"
L["IGNORE"] = "IGNORER"
L["Ignore missing item [id=%s]"] = "Ignorer l'objet manquant [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Ignorer le compagnon non obtenu [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Ignorer le familier non obtenu [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Ignorer la macro inconnue [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Ignorer la tenue inconnue [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ignorer la compétence non apprise [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ignorer la compétence non apprise [id=%s], %s"
L["Import"] = "Importer"
L["Import failed"] = "Échec de l'importation"
L["Import is not allowed when you are in combat"] = "L'importation n'est pas autorisée en combat"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importation..."
L["Invalid CVar value"] = "Valeur de CVar invalide"
L["Kept your text, discarded the received profile '%s'."] = "Votre texte a été conservé, le profil reçu '%s' a été ignoré."
L["Key Binding"] = "Raccourci clavier"
L["Keyboard"] = "Clavier"
L["Later"] = "Plus tard"
L["Link in chat"] = "Poster le lien"
L["Macro %s was ignored, check if there is enough space to create"] = "La macro %s a été ignorée, vérifiez s'il y a suffisamment d'espace pour la créer"
L["Main Action Bar Page"] = "Page de la barre d'action principale"
L["Minimap Icon"] = "Icône de la minimap"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Nom du texte exporté"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Aucune réponse de %s. Ce joueur est peut-être hors ligne, occupé ou n'utilise pas Myslot."
L["No talent string in this profile"] = "Aucun code de talents dans ce profil"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "Rien à appliquer : le profil importé ne contient aucune configuration du gestionnaire de temps de recharge pour votre spécialisation actuelle."
L["Nothing to import"] = "Rien à importer"
L["Nothing to share, save the profile first"] = "Rien à partager, enregistrez d'abord le profil"
L["Only my class"] = "Seulement ma classe"
L["Open Myslot"] = "Ouvrir Myslot"
L["Please type %s to confirm"] = "Veuillez taper %s pour confirmer"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Poste un lien vers le profil sélectionné dans le chat. Les autres utilisateurs de Myslot peuvent cliquer dessus pour en obtenir une copie."
L["Received a damaged profile from %s."] = "Profil endommagé reçu de %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Profil '%s' reçu de %s. Vérifiez-le, puis cliquez sur 'Importer' pour l'appliquer."
L["Remove all Click Cast Bindings"] = "Supprimer tous les raccourcis des sorts à la souris"
L["Remove all Cooldown Manager"] = "Supprimer toute la configuration du gestionnaire de temps de recharge"
L["Remove all Key Bindings"] = "Supprimer tous les raccourcis"
L["Remove all Macros"] = "Supprimer toutes les macros"
L["Remove everything in ActionBar"] = "Supprimer tout dans la barre d'action"
L["Remove 'Myslot' talent loadouts"] = "Supprimer les configurations de talents 'Myslot'"
L["Rename"] = "Renommer"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "Remplacer le texte non enregistré par le profil reçu '%s' ? Vos modifications non enregistrées seront perdues."
L["Requesting profile '%s' from %s..."] = "Demande du profil '%s' à %s..."
L["Save the profile before sharing it."] = "Enregistrez le profil avant de le partager."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Enregistre les talents de ce profil comme configuration de talents 'Myslot', en remplaçant la précédente, puis l'ouvre dans la fenêtre des talents. Cliquez ensuite sur 'Appliquer changements' pour l'utiliser."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Enregistrez vos modifications avant de partager, seuls les profils enregistrés peuvent être partagés."
L["Select a profile"] = "Sélectionnez un profil"
L["Select a saved profile to share it."] = "Sélectionnez un profil enregistré pour le partager."
L["Sending profile '%s' to %s..."] = "Envoi du profil '%s' à %s..."
L["Skip bad CRC32"] = "Ignorer les CRC32 incorrects"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "%d configuration(s) du gestionnaire de temps de recharge ignorée(s) : ce personnage a déjà atteint le nombre maximal de configurations."
L["Skipped CVar %s: %s"] = "CVar %s ignorée : %s"
L["Skyriding Bar"] = "Barre de vol"
L["Sort by"] = "Trier par"
L["Stance Action Bar"] = "Barre d'action de posture"
L["Starting backup..."] = "Début de la sauvegarde..."
L["Stopped sending a shared profile."] = "Envoi d'un profil partagé interrompu."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "La configuration de talents 'Myslot' est prête, cliquez sur 'Appliquer changements' dans la fenêtre des talents pour l'utiliser"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Les configurations de talents ne sont pas prises en charge par cette version du jeu"
L["Talents are already being applied"] = "Les talents sont déjà en cours d'application"
L["Talents cannot be changed in combat"] = "Impossible de changer les talents en combat"
L["Talents differ"] = "Talents différents"
L["Talents for another spec"] = "Talents d'une autre spécialisation"
L["Talents match"] = "Talents identiques"
L["Talents out of date"] = "Talents obsolètes"
L["That Battle.net friend is not online in World of Warcraft."] = "Cet ami Battle.net n'est pas connecté à World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "Le profil ne contient aucune configuration du gestionnaire de temps de recharge pour votre classe"
L["The talents of this profile are different from your current talents."] = "Les talents de ce profil sont différents de vos talents actuels."
L["These talents are for %s, switch to that specialization first"] = "Ces talents sont pour %s, passez d'abord à cette spécialisation"
L["These talents were saved from an older talent tree, check them before applying"] = "Ces talents ont été enregistrés avec un ancien arbre de talents, vérifiez-les avant de les appliquer"
L["This profile is no longer shared, link it again."] = "Ce profil n'est plus partagé, publiez à nouveau le lien."
L["Time"] = "Temps"
L["Timed out applying talents"] = "Délai dépassé lors de l'application des talents"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Pour appliquer immédiatement la configuration du gestionnaire de temps de recharge de votre spécialisation actuelle : copiez le texte ci-dessous (Ctrl+C), ouvrez le gestionnaire de temps de recharge (/cdm), choisissez l'option d'importation de configuration dans son menu de paramètres, collez le texte et donnez-lui un nom. Sélectionnez ensuite la configuration et cliquez sur Enregistrer. Sinon, l'ensemble de la configuration importée prendra effet à la prochaine connexion ou après /reload."
L["TOC_NOTES"] = "Myslot permet de transférer des paramètres entre comptes. Retour : farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Trop de profils, veuillez en supprimer avant d'en créer un nouveau."
L["Too many saved talent loadouts, delete one first"] = "Trop de configurations de talents enregistrées, supprimez-en une d'abord"
L["Try force importing"] = "Essayer de forcer l'importation"
L["Unsaved"] = "Non sauvegardé"
L["Use random mount instead of an unattained mount"] = "Utiliser une monture aléatoire au lieu d'une non obtenue"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Vous avez enregistré des modifications dans le gestionnaire de temps de recharge. La configuration précédemment enregistrée par Myslot ne sera donc pas appliquée."

elseif locale == 'itIT' then
L[" before Import"] = " prima dell'importazione"
L[" during Export"] = " durante l'esportazione"
L[" during Import"] = " durante l'importazione"
L["%s is busy sharing other profiles, try again later."] = "%s è impegnato a condividere altri profili, riprova più tardi."
L["%s is no longer sharing '%s'."] = "%s non condivide più '%s'."
L["%s is offline."] = "%s è offline."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[ATTENZIONE] Ignora slot a causa di un errore sconosciuto INFO DEBUG = [S=%s T=%s I=%s] Invia il testo di importazione e le INFO DEBUG a %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[ATTENZIONE] Ignora assegnazione di tasto non supportata [ %s ], contatta %s per favore"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[ATTENZIONE] Ignora tipo di slot non supportato [ %s ], contatta %s per favore"
L["<- share your profile here"] = "<- condividi il tuo profilo qui"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "I messaggi degli addon sono limitati in questo momento (combattimento, scontro, Mitica+ o PvP). Riprova più tardi."
L["All slots were restored"] = "Tutti gli slot sono stati ripristinati"
L["Allow"] = "Permetti"
L["Already requesting '%s' from %s..."] = "Richiesta di '%s' a %s già in corso..."
L["Apply now"] = "Applica ora"
L["Apply talents"] = "Applica talenti"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Applica talenti' può comunque caricarlo, ma i talenti sono cambiati da quando è stato salvato: controlla la configurazione nella finestra dei talenti prima di fare clic su 'Applica modifiche'."
L["Applying..."] = "Applicazione..."
L["Are you SURE to delete '%s'?"] = "Sei SICURO di eliminare '%s'?"
L["Are you SURE to import ?"] = "Sei SICURO di importare?"
L["Backup"] = "Backup"
L["Backup failed"] = "Backup fallito"
L["Bad importing text [CRC32]"] = "Testo di importazione non valido [CRC32]"
L["Bad importing text [TEXT]"] = "Testo di importazione non valido [TEXT]"
L["Battle.net friend"] = "Amico Battle.net"
L["Before Last Import"] = "Prima dell'ultimo import"
L["By class"] = "Per classe"
L["By date"] = "Per data"
L["By name"] = "Per nome"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "CANCELLA"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Assegnazioni lancio al clic"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Gestore tempi di recupero"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Le modifiche al gestore dei tempi di recupero diventano effettive dopo aver ricaricato l'interfaccia. Ricaricare ora?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "La disposizione del gestore dei tempi di recupero è stata salvata. Diventerà effettiva al prossimo accesso o dopo /reload."
L["Copy this string and import it in the talent window"] = "Copia questo codice e importalo nella finestra dei talenti"
L["Could not apply CVar %s: %s"] = "Impossibile applicare la CVar %s: %s"
L["Could not clear the Cooldown Manager layout"] = "Impossibile cancellare la disposizione del gestore dei tempi di recupero"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "Impossibile eliminare %d configurazioni dei talenti 'Myslot'"
L["Could not import the Cooldown Manager layout"] = "Impossibile importare la disposizione del gestore dei tempi di recupero"
L["Could not read CVar %s: %s"] = "Impossibile leggere la CVar %s: %s"
L["Could not send the request, try again later."] = "Impossibile inviare la richiesta, riprova più tardi."
L["CVar API unavailable"] = "API delle CVar non disponibile"
L["CVar is not in the gameplay/UI allowlist"] = "La CVar non è nell'elenco delle impostazioni di gioco/interfaccia consentite"
L["CVar is protected or its permissions are unavailable"] = "La CVar è protetta o i suoi permessi non sono disponibili"
L["CVar not available on this client"] = "La CVar non è disponibile su questo client"
L["CVar value was not accepted"] = "Il valore della CVar non è stato accettato"
L["CVars"] = "Variabili di console"
L["CVars: %d applied, %d skipped, %d failed."] = "Variabili di console: %d applicate, %d ignorate, %d non riuscite."
L["DANGEROUS"] = "PERICOLOSO"
L["Deleted %d 'Myslot' talent loadout(s)"] = "Eliminate %d configurazioni dei talenti 'Myslot'"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Eliminazione di %d configurazioni dei talenti 'Myslot'..."
L["Duplicate CVar entry"] = "Voce CVar duplicata"
L["Export"] = "Esporta"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Applicazione dei talenti non riuscita"
L["Failed to send profile '%s' to %s."] = "Invio del profilo '%s' a %s non riuscito."
L["Feedback"] = "Feedback"
L["Force Import"] = "Forza Importazione"
L["Gamepad"] = "Gamepad"
L["IGNORE"] = "IGNORA"
L["Ignore missing item [id=%s]"] = "Ignora oggetto mancante [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Ignora compagno non ottenuto [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Ignora mascotte non ottenuta [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Ignora macro sconosciuta [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Ignora completo sconosciuto [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ignora abilità non appresa [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ignora abilità non appresa [id=%s], %s"
L["Import"] = "Importa"
L["Import failed"] = "Importazione non riuscita"
L["Import is not allowed when you are in combat"] = "L'importazione non è consentita durante il combattimento"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importazione..."
L["Invalid CVar value"] = "Valore CVar non valido"
L["Kept your text, discarded the received profile '%s'."] = "Il tuo testo è stato mantenuto, il profilo ricevuto '%s' è stato scartato."
L["Key Binding"] = "Assegnazione tasti"
L["Keyboard"] = "Tastiera"
L["Later"] = "Più tardi"
L["Link in chat"] = "Crea link in chat"
L["Macro %s was ignored, check if there is enough space to create"] = "La macro %s è stata ignorata, verifica se c'è spazio sufficiente per crearla"
L["Main Action Bar Page"] = "Pagina principale della barra delle azioni"
L["Minimap Icon"] = "Icona minimappa"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Nome del testo esportato"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Nessuna risposta da %s. Potrebbe essere offline, occupato o non usare Myslot."
L["No talent string in this profile"] = "Nessun codice dei talenti in questo profilo"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "Niente da applicare: il profilo importato non contiene una disposizione del gestore dei tempi di recupero per la tua specializzazione attuale."
L["Nothing to import"] = "Niente da importare"
L["Nothing to share, save the profile first"] = "Niente da condividere, salva prima il profilo"
L["Only my class"] = "Solo la mia classe"
L["Open Myslot"] = "Apri Myslot"
L["Please type %s to confirm"] = "Digita %s per confermare"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Pubblica in chat un link al profilo selezionato. Gli altri utenti di Myslot possono cliccarlo per ottenerne una copia."
L["Received a damaged profile from %s."] = "Ricevuto un profilo danneggiato da %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Ricevuto il profilo '%s' da %s. Controllalo, poi fai clic su 'Importa' per applicarlo."
L["Remove all Click Cast Bindings"] = "Rimuovi tutte le assegnazioni lancio al clic"
L["Remove all Cooldown Manager"] = "Rimuovi tutte le impostazioni del gestore tempi di recupero"
L["Remove all Key Bindings"] = "Rimuovi tutte le assegnazioni tasti"
L["Remove all Macros"] = "Rimuovi tutte le macro"
L["Remove everything in ActionBar"] = "Rimuovi tutto dalla barra delle azioni"
L["Remove 'Myslot' talent loadouts"] = "Rimuovi le configurazioni dei talenti 'Myslot'"
L["Rename"] = "Rinomina"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "Sostituire il testo non salvato con il profilo ricevuto '%s'? Le modifiche non salvate andranno perse."
L["Requesting profile '%s' from %s..."] = "Richiesta del profilo '%s' a %s..."
L["Save the profile before sharing it."] = "Salva il profilo prima di condividerlo."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Salva i talenti di questo profilo come configurazione dei talenti 'Myslot', sostituendo la precedente, e la apre nella finestra dei talenti. Fai clic su 'Applica modifiche' per usarla."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Salva le modifiche prima di condividere, solo i profili salvati possono essere condivisi."
L["Select a profile"] = "Seleziona un profilo"
L["Select a saved profile to share it."] = "Seleziona un profilo salvato per condividerlo."
L["Sending profile '%s' to %s..."] = "Invio del profilo '%s' a %s..."
L["Skip bad CRC32"] = "Ignora CRC32 errati"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "Ignorate %d disposizioni del gestore dei tempi di recupero: questo personaggio ha già raggiunto il numero massimo di disposizioni."
L["Skipped CVar %s: %s"] = "CVar %s ignorata: %s"
L["Skyriding Bar"] = "Barra di volo"
L["Sort by"] = "Ordina per"
L["Stance Action Bar"] = "Barra azioni postura"
L["Starting backup..."] = "Inizio backup..."
L["Stopped sending a shared profile."] = "Invio di un profilo condiviso interrotto."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "La configurazione dei talenti 'Myslot' è pronta, fai clic su 'Applica modifiche' nella finestra dei talenti per usarla"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Le configurazioni dei talenti non sono supportate da questa versione del gioco"
L["Talents are already being applied"] = "I talenti sono già in fase di applicazione"
L["Talents cannot be changed in combat"] = "Non puoi cambiare i talenti in combattimento"
L["Talents differ"] = "Talenti diversi"
L["Talents for another spec"] = "Talenti di un'altra specializzazione"
L["Talents match"] = "Talenti corrispondenti"
L["Talents out of date"] = "Talenti obsoleti"
L["That Battle.net friend is not online in World of Warcraft."] = "Quell'amico Battle.net non è online in World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "Il profilo non contiene una disposizione del gestore dei tempi di recupero per la tua classe"
L["The talents of this profile are different from your current talents."] = "I talenti di questo profilo sono diversi dai tuoi talenti attuali."
L["These talents are for %s, switch to that specialization first"] = "Questi talenti sono per %s, passa prima a quella specializzazione"
L["These talents were saved from an older talent tree, check them before applying"] = "Questi talenti sono stati salvati con un albero dei talenti precedente, controllali prima di applicarli"
L["This profile is no longer shared, link it again."] = "Questo profilo non è più condiviso, crea di nuovo il link."
L["Time"] = "Tempo"
L["Timed out applying talents"] = "Tempo scaduto durante l'applicazione dei talenti"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Per applicare subito la disposizione del gestore dei tempi di recupero della tua specializzazione attuale: copia il testo qui sotto (Ctrl+C), apri il gestore dei tempi di recupero (/cdm), scegli l'opzione per importare una disposizione dal menu delle impostazioni, incolla il testo e assegna un nome. Poi seleziona la disposizione e clicca su Salva. Altrimenti, l'intera disposizione importata diventerà effettiva al prossimo accesso o dopo /reload."
L["TOC_NOTES"] = "Myslot serve per trasferire impostazioni tra account. Feedback: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Troppi profili, eliminane uno prima di crearne uno nuovo."
L["Too many saved talent loadouts, delete one first"] = "Troppe configurazioni dei talenti salvate, eliminane prima una"
L["Try force importing"] = "Prova a forzare l'importazione"
L["Unsaved"] = "Non salvato"
L["Use random mount instead of an unattained mount"] = "Usa una cavalcatura casuale invece di una non ottenuta"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Hai salvato delle modifiche nel gestore dei tempi di recupero, quindi la disposizione salvata in precedenza da Myslot non verrà applicata."

elseif locale == 'koKR' then
L[" before Import"] = " 가져오기 전"
L[" during Export"] = " 내보내는 중"
L[" during Import"] = " 가져오는 중"
L["%s is busy sharing other profiles, try again later."] = "%s 님은 다른 프로필을 공유하는 중입니다. 나중에 다시 시도하세요."
L["%s is no longer sharing '%s'."] = "%s 님이 더 이상 '%s' 프로필을 공유하지 않습니다."
L["%s is offline."] = "%s 님은 오프라인입니다."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[경고] 알 수 없는 오류로 슬롯을 무시했습니다. 디버그 정보 = [S=%s T=%s I=%s] 가져오기 텍스트와 디버그 정보를 %s로 보내주세요."
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[경고] 지원되지 않는 키 설정 [ %s ] 무시, %s에게 문의해주세요."
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[경고] 지원되지 않는 슬롯 유형 [ %s ] 무시, %s에게 문의해주세요."
L["<- share your profile here"] = "<- 여기에서 프로필 공유"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "지금은 애드온 메시지가 제한되어 있습니다(전투, 우두머리 전투, 쐐기돌 또는 PvP). 나중에 다시 시도하세요."
L["All slots were restored"] = "모든 슬롯이 복원되었습니다."
L["Allow"] = "허용"
L["Already requesting '%s' from %s..."] = "이미 '%s' 프로필을 %s 님에게 요청하는 중입니다..."
L["Apply now"] = "지금 적용"
L["Apply talents"] = "특성 적용"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'특성 적용'으로 불러올 수는 있지만 저장 이후 특성이 변경되었습니다. '변경 사항 적용'을 누르기 전에 특성 창에서 구성을 확인하세요."
L["Applying..."] = "적용 중..."
L["Are you SURE to delete '%s'?"] = "'%s'를 정말 삭제하시겠습니까?"
L["Are you SURE to import ?"] = "정말 가져오시겠습니까?"
L["Backup"] = "백업"
L["Backup failed"] = "백업 실패"
L["Bad importing text [CRC32]"] = "잘못된 가져오기 텍스트 [CRC32]"
L["Bad importing text [TEXT]"] = "잘못된 가져오기 텍스트 [TEXT]"
L["Battle.net friend"] = "Battle.net 친구"
L["Before Last Import"] = "마지막 가져오기 전"
L["By class"] = "직업별"
L["By date"] = "날짜별"
L["By name"] = "이름별"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "지우기"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "클릭 시전 설정"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "재사용 대기시간 관리자"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "재사용 대기시간 관리자의 변경 사항은 UI를 다시 불러온 후 적용됩니다. 지금 다시 불러오시겠습니까?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "재사용 대기시간 관리자 레이아웃이 저장되었습니다. 다음 로그인 또는 /reload 후 적용됩니다."
L["Copy this string and import it in the talent window"] = "이 문자열을 복사하여 특성 창에서 가져오세요"
L["Could not apply CVar %s: %s"] = "CVar %s 적용 실패: %s"
L["Could not clear the Cooldown Manager layout"] = "재사용 대기시간 관리자 레이아웃을 지울 수 없습니다"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "'Myslot' 특성 구성 %d개를 삭제하지 못했습니다"
L["Could not import the Cooldown Manager layout"] = "재사용 대기시간 관리자 레이아웃을 가져올 수 없습니다"
L["Could not read CVar %s: %s"] = "CVar %s 읽기 실패: %s"
L["Could not send the request, try again later."] = "요청을 보낼 수 없습니다. 나중에 다시 시도하세요."
L["CVar API unavailable"] = "CVar API를 사용할 수 없습니다"
L["CVar is not in the gameplay/UI allowlist"] = "게임플레이/UI 설정 허용 목록에 없는 CVar입니다"
L["CVar is protected or its permissions are unavailable"] = "보호된 CVar이거나 권한 정보를 사용할 수 없습니다"
L["CVar not available on this client"] = "이 클라이언트에서 사용할 수 없는 CVar입니다"
L["CVar value was not accepted"] = "CVar 값이 허용되지 않았습니다"
L["CVars"] = "콘솔 변수"
L["CVars: %d applied, %d skipped, %d failed."] = "콘솔 변수: %d개 적용, %d개 건너뜀, %d개 실패."
L["DANGEROUS"] = "위험"
L["Deleted %d 'Myslot' talent loadout(s)"] = "'Myslot' 특성 구성 %d개를 삭제했습니다"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "'Myslot' 특성 구성 %d개 삭제 중..."
L["Duplicate CVar entry"] = "중복된 CVar 항목"
L["Export"] = "내보내기"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "특성 적용 실패"
L["Failed to send profile '%s' to %s."] = "'%s' 프로필을 %s 님에게 보내지 못했습니다."
L["Feedback"] = "피드백"
L["Force Import"] = "강제 가져오기"
L["Gamepad"] = "게임패드"
L["IGNORE"] = "무시"
L["Ignore missing item [id=%s]"] = "누락된 아이템 무시 [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "획득하지 않은 동반자 무시 [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "획득하지 않은 애완동물 무시 [id=%s]"
L["Ignore unknown macro [id=%s]"] = "알 수 없는 매크로 무시 [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "알 수 없는 의상 무시 [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "배우지 않은 스킬 무시 [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "배우지 않은 스킬 무시 [id=%s], %s"
L["Import"] = "가져오기"
L["Import failed"] = "가져오기 실패"
L["Import is not allowed when you are in combat"] = "전투 중에는 가져오기가 허용되지 않습니다."
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "가져오는 중..."
L["Invalid CVar value"] = "잘못된 CVar 값"
L["Kept your text, discarded the received profile '%s'."] = "입력한 텍스트를 유지하고 받은 프로필 '%s'을(를) 버렸습니다."
L["Key Binding"] = "키 설정"
L["Keyboard"] = "키보드"
L["Later"] = "나중에"
L["Link in chat"] = "대화창에 링크"
L["Macro %s was ignored, check if there is enough space to create"] = "매크로 %s이 무시되었습니다. 생성할 공간이 충분한지 확인하세요."
L["Main Action Bar Page"] = "주 행동바 페이지"
L["Minimap Icon"] = "미니맵 아이콘"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "내보낸 텍스트의 이름"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "%s 님의 응답이 없습니다. 오프라인이거나 바쁘거나 Myslot을 사용하지 않을 수 있습니다."
L["No talent string in this profile"] = "이 프로필에 특성 문자열이 없습니다"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "적용할 항목이 없습니다. 가져온 프로필에 현재 전문화에 맞는 재사용 대기시간 관리자 레이아웃이 없습니다."
L["Nothing to import"] = "가져올 항목이 없습니다"
L["Nothing to share, save the profile first"] = "공유할 항목이 없습니다. 먼저 프로필을 저장하세요"
L["Only my class"] = "내 직업만"
L["Open Myslot"] = "Myslot 열기"
L["Please type %s to confirm"] = "확인하려면 %s를 입력하세요."
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "선택한 프로필의 링크를 대화창에 게시합니다. 다른 Myslot 사용자가 클릭하여 사본을 받을 수 있습니다."
L["Received a damaged profile from %s."] = "%s 님에게서 손상된 프로필을 받았습니다."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "'%s' 프로필을 %s 님에게서 받았습니다. 확인한 후 '가져오기'를 눌러 적용하세요."
L["Remove all Click Cast Bindings"] = "모든 클릭 시전 설정 제거"
L["Remove all Cooldown Manager"] = "모든 재사용 대기시간 관리자 설정 제거"
L["Remove all Key Bindings"] = "모든 키 설정 제거"
L["Remove all Macros"] = "모든 매크로 제거"
L["Remove everything in ActionBar"] = "행동바의 모든 항목 제거"
L["Remove 'Myslot' talent loadouts"] = "'Myslot' 특성 구성 제거"
L["Rename"] = "이름 변경"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "저장되지 않은 텍스트를 받은 프로필 '%s'(으)로 바꾸시겠습니까? 저장되지 않은 변경 사항은 사라집니다."
L["Requesting profile '%s' from %s..."] = "'%s' 프로필을 %s 님에게 요청하는 중..."
L["Save the profile before sharing it."] = "공유하기 전에 프로필을 저장하세요."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "이 프로필의 특성을 'Myslot' 특성 구성으로 저장하고(이전 구성을 대체), 특성 창에서 엽니다. 거기서 '변경 사항 적용'을 눌러 사용하세요."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "공유하기 전에 변경 사항을 저장하세요. 저장된 프로필만 공유할 수 있습니다."
L["Select a profile"] = "프로필 선택"
L["Select a saved profile to share it."] = "공유할 저장된 프로필을 선택하세요."
L["Sending profile '%s' to %s..."] = "'%s' 프로필을 %s 님에게 보내는 중..."
L["Skip bad CRC32"] = "잘못된 CRC32 건너뛰기"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "재사용 대기시간 관리자 레이아웃 %d개를 건너뛰었습니다. 이 캐릭터의 레이아웃 수가 이미 최대치에 도달했습니다."
L["Skipped CVar %s: %s"] = "CVar %s 건너뜀: %s"
L["Skyriding Bar"] = "비행바"
L["Sort by"] = "정렬 기준"
L["Stance Action Bar"] = "태세 행동바"
L["Starting backup..."] = "백업 시작 중..."
L["Stopped sending a shared profile."] = "공유 프로필 전송을 중단했습니다."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "'Myslot' 특성 구성이 준비되었습니다. 특성 창에서 '변경 사항 적용'을 눌러 사용하세요"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "이 게임 버전에서는 특성 구성을 지원하지 않습니다"
L["Talents are already being applied"] = "이미 특성을 적용하는 중입니다"
L["Talents cannot be changed in combat"] = "전투 중에는 특성을 변경할 수 없습니다"
L["Talents differ"] = "특성 다름"
L["Talents for another spec"] = "다른 전문화의 특성"
L["Talents match"] = "특성 일치"
L["Talents out of date"] = "오래된 특성"
L["That Battle.net friend is not online in World of Warcraft."] = "해당 Battle.net 친구는 World of Warcraft에 접속 중이 아닙니다."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "프로필에 현재 직업에 맞는 재사용 대기시간 관리자 레이아웃이 없습니다"
L["The talents of this profile are different from your current talents."] = "이 프로필의 특성이 현재 특성과 다릅니다."
L["These talents are for %s, switch to that specialization first"] = "이 특성은 %s 전문화용입니다. 먼저 해당 전문화로 변경하세요"
L["These talents were saved from an older talent tree, check them before applying"] = "이전 특성 트리에서 저장된 특성입니다. 적용하기 전에 확인하세요"
L["This profile is no longer shared, link it again."] = "이 프로필은 더 이상 공유되지 않습니다. 다시 링크하세요."
L["Time"] = "시간"
L["Timed out applying talents"] = "특성 적용 시간 초과"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "현재 전문화의 재사용 대기시간 관리자 레이아웃을 지금 적용하려면 아래 텍스트를 복사(Ctrl+C)하고 재사용 대기시간 관리자(/cdm)를 여세요. 설정 메뉴에서 레이아웃 가져오기를 선택하고 텍스트를 붙여넣은 뒤 이름을 지정하세요. 그런 다음 해당 레이아웃을 선택하고 저장을 클릭하세요. 이 작업을 하지 않으면 가져온 전체 레이아웃은 다음 로그인 또는 /reload 후 적용됩니다."
L["TOC_NOTES"] = "Myslot은 계정 간 설정 전송에 사용됩니다. 피드백: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "프로필이 너무 많습니다. 새로 만들기 전에 삭제하세요."
L["Too many saved talent loadouts, delete one first"] = "저장된 특성 구성이 너무 많습니다. 먼저 하나를 삭제하세요"
L["Try force importing"] = "강제 가져오기 시도"
L["Unsaved"] = "저장되지 않음"
L["Use random mount instead of an unattained mount"] = "획득하지 않은 탈것 대신 랜덤 탈것 사용"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "재사용 대기시간 관리자에서 변경 사항을 저장했으므로 Myslot이 이전에 저장한 레이아웃은 적용되지 않습니다."

elseif locale == 'ptBR' then
L[" before Import"] = " antes da importação"
L[" during Export"] = " durante a exportação"
L[" during Import"] = " durante a importação"
L["%s is busy sharing other profiles, try again later."] = "%s está ocupado compartilhando outros perfis, tente novamente mais tarde."
L["%s is no longer sharing '%s'."] = "%s não está mais compartilhando '%s'."
L["%s is offline."] = "%s está desconectado."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[AVISO] Ignorar slot devido a um erro desconhecido INFO DE DEPURAÇÃO = [S=%s T=%s I=%s] Por favor, envie o texto de importação e a INFO DE DEPURAÇÃO para %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[AVISO] Ignorar atalho de tecla não suportado [ %s ], entre em contato com %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[AVISO] Ignorar tipo de slot não suportado [ %s ], entre em contato com %s"
L["<- share your profile here"] = "<- compartilhe seu perfil aqui"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "As mensagens de addons estão restritas no momento (combate, encontro, Mítica+ ou JxJ). Tente novamente mais tarde."
L["All slots were restored"] = "Todos os slots foram restaurados"
L["Allow"] = "Permitir"
L["Already requesting '%s' from %s..."] = "Já solicitando '%s' de %s..."
L["Apply now"] = "Aplicar agora"
L["Apply talents"] = "Aplicar talentos"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Aplicar talentos' ainda pode carregá-lo, mas os talentos mudaram desde que foi salvo: confira o equipamento na janela de talentos antes de clicar em 'Aplicar mudanças'."
L["Applying..."] = "Aplicando..."
L["Are you SURE to delete '%s'?"] = "Você tem CERTEZA de que deseja excluir '%s'?"
L["Are you SURE to import ?"] = "Você tem CERTEZA de que deseja importar?"
L["Backup"] = "Backup"
L["Backup failed"] = "Falha no backup"
L["Bad importing text [CRC32]"] = "Texto de importação inválido [CRC32]"
L["Bad importing text [TEXT]"] = "Texto de importação inválido [TEXT]"
L["Battle.net friend"] = "Amigo da Battle.net"
L["Before Last Import"] = "Antes da última importação"
L["By class"] = "Por classe"
L["By date"] = "Por data"
L["By name"] = "Por nome"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "LIMPAR"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Atalhos de lançar com clique"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Gerenciador de recarga"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "As alterações do Gerenciador de Recarga entram em vigor após recarregar a interface. Recarregar agora?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "O layout do Gerenciador de Recarga foi salvo. Ele entrará em vigor na próxima vez que você entrar no jogo ou executar /reload."
L["Copy this string and import it in the talent window"] = "Copie este código e importe-o na janela de talentos"
L["Could not apply CVar %s: %s"] = "Não foi possível aplicar a CVar %s: %s"
L["Could not clear the Cooldown Manager layout"] = "Não foi possível apagar o layout do Gerenciador de Recarga"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "Não foi possível excluir %d equipamento(s) de talentos 'Myslot'"
L["Could not import the Cooldown Manager layout"] = "Não foi possível importar o layout do Gerenciador de Recarga"
L["Could not read CVar %s: %s"] = "Não foi possível ler a CVar %s: %s"
L["Could not send the request, try again later."] = "Não foi possível enviar a solicitação, tente novamente mais tarde."
L["CVar API unavailable"] = "A API de CVars não está disponível"
L["CVar is not in the gameplay/UI allowlist"] = "A CVar não está na lista de configurações de jogo/interface permitidas"
L["CVar is protected or its permissions are unavailable"] = "A CVar é protegida ou suas permissões não estão disponíveis"
L["CVar not available on this client"] = "A CVar não está disponível neste cliente"
L["CVar value was not accepted"] = "O valor da CVar não foi aceito"
L["CVars"] = "Variáveis de console"
L["CVars: %d applied, %d skipped, %d failed."] = "Variáveis de console: %d aplicadas, %d ignoradas, %d com falha."
L["DANGEROUS"] = "PERIGOSO"
L["Deleted %d 'Myslot' talent loadout(s)"] = "%d equipamento(s) de talentos 'Myslot' excluído(s)"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Excluindo %d equipamento(s) de talentos 'Myslot'..."
L["Duplicate CVar entry"] = "Entrada de CVar duplicada"
L["Export"] = "Exportar"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Falha ao aplicar os talentos"
L["Failed to send profile '%s' to %s."] = "Falha ao enviar o perfil '%s' para %s."
L["Feedback"] = "Feedback"
L["Force Import"] = "Forçar Importação"
L["Gamepad"] = "Controle"
L["IGNORE"] = "IGNORAR"
L["Ignore missing item [id=%s]"] = "Ignorar item ausente [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Ignorar companheiro não obtido [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Ignorar mascote não obtido [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Ignorar macro desconhecida [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Ignorar roupa desconhecida [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Ignorar habilidade não aprendida [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Ignorar habilidade não aprendida [id=%s], %s"
L["Import"] = "Importar"
L["Import failed"] = "Falha na importação"
L["Import is not allowed when you are in combat"] = "A importação não é permitida durante o combate"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Importando..."
L["Invalid CVar value"] = "Valor de CVar inválido"
L["Kept your text, discarded the received profile '%s'."] = "Seu texto foi mantido e o perfil recebido '%s' foi descartado."
L["Key Binding"] = "Atalho de Tecla"
L["Keyboard"] = "Teclado"
L["Later"] = "Mais tarde"
L["Link in chat"] = "Link no bate-papo"
L["Macro %s was ignored, check if there is enough space to create"] = "A macro %s foi ignorada, verifique se há espaço suficiente para criar"
L["Main Action Bar Page"] = "Página da Barra de Ações Principal"
L["Minimap Icon"] = "Ícone do Minimapa"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Nome do texto exportado"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Sem resposta de %s. O jogador pode estar desconectado, ocupado ou sem o Myslot."
L["No talent string in this profile"] = "Nenhum código de talentos neste perfil"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "Nada para aplicar: o perfil importado não contém um layout do Gerenciador de Recarga para sua especialização atual."
L["Nothing to import"] = "Nada para importar"
L["Nothing to share, save the profile first"] = "Nada para compartilhar, salve o perfil primeiro"
L["Only my class"] = "Apenas minha classe"
L["Open Myslot"] = "Abrir Myslot"
L["Please type %s to confirm"] = "Digite %s para confirmar"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Publica um link para o perfil selecionado no bate-papo. Outros usuários do Myslot podem clicar nele para obter uma cópia."
L["Received a damaged profile from %s."] = "Perfil danificado recebido de %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Perfil '%s' recebido de %s. Revise-o e clique em 'Importar' para aplicá-lo."
L["Remove all Click Cast Bindings"] = "Remover todos os atalhos de lançar com clique"
L["Remove all Cooldown Manager"] = "Remover todas as configurações do Gerenciador de recarga"
L["Remove all Key Bindings"] = "Remover todos os atalhos de teclas"
L["Remove all Macros"] = "Remover todas as macros"
L["Remove everything in ActionBar"] = "Remover tudo na Barra de Ações"
L["Remove 'Myslot' talent loadouts"] = "Remover equipamentos de talentos 'Myslot'"
L["Rename"] = "Renomear"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "Substituir o texto não salvo pelo perfil recebido '%s'? Suas alterações não salvas serão perdidas."
L["Requesting profile '%s' from %s..."] = "Solicitando o perfil '%s' de %s..."
L["Save the profile before sharing it."] = "Salve o perfil antes de compartilhá-lo."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Salva os talentos deste perfil como o equipamento de talentos 'Myslot', substituindo o anterior, e o abre na janela de talentos. Clique em 'Aplicar mudanças' lá para usá-lo."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Salve suas alterações antes de compartilhar, apenas perfis salvos podem ser compartilhados."
L["Select a profile"] = "Selecione um perfil"
L["Select a saved profile to share it."] = "Selecione um perfil salvo para compartilhá-lo."
L["Sending profile '%s' to %s..."] = "Enviando o perfil '%s' para %s..."
L["Skip bad CRC32"] = "Pular CRC32 inválido"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "%d layouts do Gerenciador de Recarga ignorados: este personagem já atingiu o número máximo de layouts."
L["Skipped CVar %s: %s"] = "CVar %s ignorada: %s"
L["Skyriding Bar"] = "Barra de Voo"
L["Sort by"] = "Classificar por"
L["Stance Action Bar"] = "Barra de Ações de Postura"
L["Starting backup..."] = "Iniciando backup..."
L["Stopped sending a shared profile."] = "O envio de um perfil compartilhado foi interrompido."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "O equipamento de talentos 'Myslot' está pronto, clique em 'Aplicar mudanças' na janela de talentos para usá-lo"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Equipamentos de talentos não são suportados nesta versão do jogo"
L["Talents are already being applied"] = "Os talentos já estão sendo aplicados"
L["Talents cannot be changed in combat"] = "Não é possível mudar os talentos em combate"
L["Talents differ"] = "Talentos diferentes"
L["Talents for another spec"] = "Talentos de outra especialização"
L["Talents match"] = "Talentos correspondem"
L["Talents out of date"] = "Talentos desatualizados"
L["That Battle.net friend is not online in World of Warcraft."] = "Esse amigo da Battle.net não está on-line no World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "O perfil não contém um layout do Gerenciador de Recarga para sua classe"
L["The talents of this profile are different from your current talents."] = "Os talentos deste perfil são diferentes dos seus talentos atuais."
L["These talents are for %s, switch to that specialization first"] = "Estes talentos são para %s, mude para essa especialização primeiro"
L["These talents were saved from an older talent tree, check them before applying"] = "Estes talentos foram salvos em uma árvore de talentos antiga, confira-os antes de aplicar"
L["This profile is no longer shared, link it again."] = "Este perfil não está mais compartilhado, crie o link novamente."
L["Time"] = "Tempo"
L["Timed out applying talents"] = "Tempo esgotado ao aplicar os talentos"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Para aplicar agora o layout do Gerenciador de Recarga da sua especialização atual: copie o texto abaixo (Ctrl+C), abra o Gerenciador de Recarga (/cdm), escolha a opção de importar layout no menu de configurações, cole o texto e dê um nome ao layout. Depois, selecione o layout e clique em Salvar. Caso contrário, todo o layout importado entrará em vigor na próxima vez que você entrar no jogo ou executar /reload."
L["TOC_NOTES"] = "Myslot é para transferir configurações entre contas. Feedback: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Perfis demais, exclua antes de criar um novo."
L["Too many saved talent loadouts, delete one first"] = "Equipamentos de talentos salvos demais, exclua um primeiro"
L["Try force importing"] = "Tentar forçar a importação"
L["Unsaved"] = "Não Salvo"
L["Use random mount instead of an unattained mount"] = "Usar montaria aleatória em vez de uma não obtida"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Você salvou alterações no Gerenciador de Recarga, então o layout salvo anteriormente pelo Myslot não será aplicado."

elseif locale == 'ruRU' then
L[" before Import"] = " перед импортом"
L[" during Export"] = " во время экспорта"
L[" during Import"] = " во время импорта"
L["%s is busy sharing other profiles, try again later."] = "%s занят отправкой других профилей, повторите попытку позже."
L["%s is no longer sharing '%s'."] = "%s больше не делится профилем '%s'."
L["%s is offline."] = "%s не в сети."
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[ПРЕДУПРЕЖДЕНИЕ] Слот пропущен из-за неизвестной ошибки DEBUG INFO = [S=%s T=%s I=%s]. Пожалуйста, отправьте текст импорта и DEBUG INFO на %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[ПРЕДУПРЕЖДЕНИЕ] Пропущена неподдерживаемая клавиша [ %s ], свяжитесь с %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[ПРЕДУПРЕЖДЕНИЕ] Пропущен неподдерживаемый тип слота [ %s ], свяжитесь с %s"
L["<- share your profile here"] = "<- поделитесь вашим профилем здесь"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "Сообщения аддонов сейчас ограничены (бой, сражение с боссом, эпохальный+ или PvP). Повторите попытку позже."
L["All slots were restored"] = "Все слоты восстановлены"
L["Allow"] = "Разрешить"
L["Already requesting '%s' from %s..."] = "Профиль '%s' уже запрашивается у %s..."
L["Apply now"] = "Применить сейчас"
L["Apply talents"] = "Применить таланты"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "'Применить таланты' всё ещё может загрузить его, но таланты изменились с момента сохранения: проверьте макет в окне талантов, прежде чем нажать 'Применить изменения'."
L["Applying..."] = "Применение..."
L["Are you SURE to delete '%s'?"] = "Вы УВЕРЕНЫ, что хотите удалить '%s'?"
L["Are you SURE to import ?"] = "Вы УВЕРЕНЫ, что хотите импортировать?"
L["Backup"] = "Резервная копия"
L["Backup failed"] = "Резервное копирование не удалось"
L["Bad importing text [CRC32]"] = "Неверный текст импорта [CRC32]"
L["Bad importing text [TEXT]"] = "Неверный текст импорта [TEXT]"
L["Battle.net friend"] = "Друг из Battle.net"
L["Before Last Import"] = "Перед последним импортом"
L["By class"] = "По классу"
L["By date"] = "По дате"
L["By name"] = "По имени"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "ОЧИСТИТЬ"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "Привязки заклинаний к кнопкам мыши"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "Трекер восстановления"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "Изменения менеджера восстановления способностей вступят в силу после перезагрузки интерфейса. Перезагрузить сейчас?"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "Макет менеджера восстановления способностей сохранён. Он вступит в силу при следующем входе в игру или после /reload."
L["Copy this string and import it in the talent window"] = "Скопируйте эту строку и импортируйте её в окне талантов"
L["Could not apply CVar %s: %s"] = "Не удалось применить CVar %s: %s"
L["Could not clear the Cooldown Manager layout"] = "Не удалось очистить макет менеджера восстановления способностей"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "Не удалось удалить макеты талантов 'Myslot': %d"
L["Could not import the Cooldown Manager layout"] = "Не удалось импортировать макет менеджера восстановления способностей"
L["Could not read CVar %s: %s"] = "Не удалось прочитать CVar %s: %s"
L["Could not send the request, try again later."] = "Не удалось отправить запрос, повторите попытку позже."
L["CVar API unavailable"] = "API консольных переменных недоступен"
L["CVar is not in the gameplay/UI allowlist"] = "CVar отсутствует в списке разрешённых настроек игрового процесса и интерфейса"
L["CVar is protected or its permissions are unavailable"] = "CVar защищена или сведения о её разрешениях недоступны"
L["CVar not available on this client"] = "CVar недоступна в этом клиенте"
L["CVar value was not accepted"] = "Значение CVar не было принято"
L["CVars"] = "Консольные переменные"
L["CVars: %d applied, %d skipped, %d failed."] = "Консольные переменные: применено — %d, пропущено — %d, ошибок — %d."
L["DANGEROUS"] = "ОПАСНО"
L["Deleted %d 'Myslot' talent loadout(s)"] = "Удалено макетов талантов 'Myslot': %d"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "Удаление макетов талантов 'Myslot': %d..."
L["Duplicate CVar entry"] = "Повторяющаяся запись CVar"
L["Export"] = "Экспорт"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "Не удалось применить таланты"
L["Failed to send profile '%s' to %s."] = "Не удалось отправить профиль '%s' игроку %s."
L["Feedback"] = "Обратная связь"
L["Force Import"] = "Принудительный импорт"
L["Gamepad"] = "Геймпад"
L["IGNORE"] = "ИГНОРИРОВАТЬ"
L["Ignore missing item [id=%s]"] = "Пропустить отсутствующий предмет [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "Пропустить недоступного спутника [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "Пропустить недоступного питомца [id=%s]"
L["Ignore unknown macro [id=%s]"] = "Пропустить неизвестную макрос [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "Пропустить неизвестное снаряжение [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "Пропустить невыученный навык [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "Пропустить невыученный навык [id=%s], %s"
L["Import"] = "Импорт"
L["Import failed"] = "Ошибка импорта"
L["Import is not allowed when you are in combat"] = "Импорт запрещен во время боя"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "Импорт..."
L["Invalid CVar value"] = "Недопустимое значение CVar"
L["Kept your text, discarded the received profile '%s'."] = "Ваш текст сохранён, полученный профиль '%s' отброшен."
L["Key Binding"] = "Привязка клавиш"
L["Keyboard"] = "Клавиатура"
L["Later"] = "Позже"
L["Link in chat"] = "Поделиться в чате"
L["Macro %s was ignored, check if there is enough space to create"] = "Макрос %s пропущен, проверьте, достаточно ли места для создания"
L["Main Action Bar Page"] = "Основная панель действий"
L["Minimap Icon"] = "Значок на миникарте"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "Имя экспортированного текста"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "Нет ответа от %s. Возможно, игрок не в сети, занят или не использует Myslot."
L["No talent string in this profile"] = "В этом профиле нет строки талантов"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "Нечего применять: в импортированном профиле нет макета менеджера восстановления способностей для вашей текущей специализации."
L["Nothing to import"] = "Нечего импортировать"
L["Nothing to share, save the profile first"] = "Нечем делиться, сначала сохраните профиль"
L["Only my class"] = "Только мой класс"
L["Open Myslot"] = "Открыть Myslot"
L["Please type %s to confirm"] = "Введите %s для подтверждения"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "Опубликовать в чате ссылку на выбранный профиль. Другие пользователи Myslot смогут нажать на неё, чтобы получить копию."
L["Received a damaged profile from %s."] = "Получен повреждённый профиль от %s."
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "Получен профиль '%s' от %s. Проверьте его и нажмите 'Импорт', чтобы применить."
L["Remove all Click Cast Bindings"] = "Удалить все привязки заклинаний к кнопкам мыши"
L["Remove all Cooldown Manager"] = "Удалить все настройки трекера восстановления"
L["Remove all Key Bindings"] = "Удалить все привязки клавиш"
L["Remove all Macros"] = "Удалить все макросы"
L["Remove everything in ActionBar"] = "Удалить все с панели действий"
L["Remove 'Myslot' talent loadouts"] = "Удалить макеты талантов 'Myslot'"
L["Rename"] = "Переименовать"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "Заменить несохранённый текст полученным профилем '%s'? Несохранённые изменения будут потеряны."
L["Requesting profile '%s' from %s..."] = "Запрос профиля '%s' у %s..."
L["Save the profile before sharing it."] = "Сохраните профиль, прежде чем делиться им."
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "Сохранить таланты этого профиля как макет талантов 'Myslot', заменив предыдущий, и открыть его в окне талантов. Нажмите там 'Применить изменения', чтобы использовать его."
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "Сохраните изменения перед отправкой, делиться можно только сохранёнными профилями."
L["Select a profile"] = "Выберите профиль"
L["Select a saved profile to share it."] = "Выберите сохранённый профиль, чтобы поделиться им."
L["Sending profile '%s' to %s..."] = "Отправка профиля '%s' игроку %s..."
L["Skip bad CRC32"] = "Пропустить неверный CRC32"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "Пропущено макетов менеджера восстановления способностей: %d. Этот персонаж уже достиг максимального количества макетов."
L["Skipped CVar %s: %s"] = "Пропущена CVar %s: %s"
L["Skyriding Bar"] = "Панель полета"
L["Sort by"] = "Сортировка"
L["Stance Action Bar"] = "Панель действий стоек"
L["Starting backup..."] = "Начинается резервное копирование..."
L["Stopped sending a shared profile."] = "Отправка общего профиля остановлена."
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "Макет талантов 'Myslot' готов, нажмите 'Применить изменения' в окне талантов, чтобы использовать его"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "Макеты талантов не поддерживаются в этой версии игры"
L["Talents are already being applied"] = "Таланты уже применяются"
L["Talents cannot be changed in combat"] = "Нельзя менять таланты во время боя"
L["Talents differ"] = "Таланты отличаются"
L["Talents for another spec"] = "Таланты другой специализации"
L["Talents match"] = "Таланты совпадают"
L["Talents out of date"] = "Таланты устарели"
L["That Battle.net friend is not online in World of Warcraft."] = "Этот друг из Battle.net не в сети в World of Warcraft."
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "В профиле нет макета менеджера восстановления способностей для вашего класса"
L["The talents of this profile are different from your current talents."] = "Таланты этого профиля отличаются от ваших текущих талантов."
L["These talents are for %s, switch to that specialization first"] = "Эти таланты для %s, сначала переключитесь на эту специализацию"
L["These talents were saved from an older talent tree, check them before applying"] = "Эти таланты сохранены для старого дерева талантов, проверьте их перед применением"
L["This profile is no longer shared, link it again."] = "Этот профиль больше не доступен, поделитесь ссылкой снова."
L["Time"] = "Время"
L["Timed out applying talents"] = "Время ожидания применения талантов истекло"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "Чтобы применить макет менеджера восстановления способностей для текущей специализации прямо сейчас, скопируйте текст ниже (Ctrl+C), откройте менеджер восстановления способностей (/cdm), выберите импорт макета в меню настроек, вставьте текст и задайте имя. Затем выберите этот макет и нажмите «Сохранить». В противном случае весь импортированный макет вступит в силу при следующем входе в игру или после /reload."
L["TOC_NOTES"] = "Myslot предназначен для передачи настроек между учетными записями. Обратная связь: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "Слишком много профилей, удалите один перед созданием нового."
L["Too many saved talent loadouts, delete one first"] = "Слишком много сохранённых макетов талантов, сначала удалите один"
L["Try force importing"] = "Попробовать принудительный импорт"
L["Unsaved"] = "Не сохранено"
L["Use random mount instead of an unattained mount"] = "Использовать случайное средство передвижения вместо недоступного"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "Вы сохранили изменения в менеджере восстановления способностей, поэтому макет, ранее сохранённый Myslot, не будет применён."

elseif locale == 'zhCN' then
L[" before Import"] = " 导入前"
L[" during Export"] = " 导出中"
L[" during Import"] = " 导入中"
L["%s is busy sharing other profiles, try again later."] = "%s 正在分享其他配置文件，请稍后再试。"
L["%s is no longer sharing '%s'."] = "%s 已不再分享'%s'。"
L["%s is offline."] = "%s 已离线。"
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[警告] 因未知错误忽略插槽 调试信息 = [S=%s T=%s I=%s] 请发送导入文本和调试信息到 %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[警告] 忽略不支持的按键绑定 [ %s ] ，请联系 %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[警告] 忽略不支持的插槽类型 [ %s ] ，请联系 %s"
L["<- share your profile here"] = "<- 在这里分享你的配置文件"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "插件消息当前受限（战斗、首领战、史诗钥石或PvP）。请稍后再试。"
L["All slots were restored"] = "所有插槽已恢复"
L["Allow"] = "允许"
L["Already requesting '%s' from %s..."] = "已在请求'%s'（来自 %s）..."
L["Apply now"] = "立即应用"
L["Apply talents"] = "应用天赋"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "仍可通过'应用天赋'加载，但保存后天赋已发生变化：点击'应用改动'前请在天赋窗口中检查配置。"
L["Applying..."] = "正在应用..."
L["Are you SURE to delete '%s'?"] = "你确定要删除 '%s' 吗？"
L["Are you SURE to import ?"] = "你确定要导入吗？"
L["Backup"] = "备份"
L["Backup failed"] = "备份失败"
L["Bad importing text [CRC32]"] = "无效的导入文本 [CRC32]"
L["Bad importing text [TEXT]"] = "无效的导入文本 [TEXT]"
L["Battle.net friend"] = "战网好友"
L["Before Last Import"] = "上次导入之前"
L["By class"] = "按职业"
L["By date"] = "按日期"
L["By name"] = "按名称"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "清除"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "点击施法绑定"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "冷却管理器"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "冷却管理器的更改将在重载界面后生效。现在重载吗？"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "冷却管理器布局已保存，将在下次登录或执行 /reload 后生效。"
L["Copy this string and import it in the talent window"] = "复制此字符串并在天赋窗口中导入"
L["Could not apply CVar %s: %s"] = "无法应用 CVar %s：%s"
L["Could not clear the Cooldown Manager layout"] = "无法清除冷却管理器布局"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "无法删除 %d 个'Myslot'天赋配置"
L["Could not import the Cooldown Manager layout"] = "无法导入冷却管理器布局"
L["Could not read CVar %s: %s"] = "无法读取 CVar %s：%s"
L["Could not send the request, try again later."] = "无法发送请求，请稍后再试。"
L["CVar API unavailable"] = "CVar API 不可用"
L["CVar is not in the gameplay/UI allowlist"] = "CVar 不在游戏玩法/界面设置允许列表中"
L["CVar is protected or its permissions are unavailable"] = "CVar 受到保护或无法获取其权限"
L["CVar not available on this client"] = "此客户端不支持该 CVar"
L["CVar value was not accepted"] = "CVar 的值未被接受"
L["CVars"] = "控制台变量"
L["CVars: %d applied, %d skipped, %d failed."] = "控制台变量：已应用 %d 项，已跳过 %d 项，失败 %d 项。"
L["DANGEROUS"] = "危险"
L["Deleted %d 'Myslot' talent loadout(s)"] = "已删除 %d 个'Myslot'天赋配置"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "正在删除 %d 个'Myslot'天赋配置..."
L["Duplicate CVar entry"] = "重复的 CVar 条目"
L["Export"] = "导出"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "应用天赋失败"
L["Failed to send profile '%s' to %s."] = "发送配置文件'%s'给 %s 失败。"
L["Feedback"] = "反馈"
L["Force Import"] = "强制导入"
L["Gamepad"] = "游戏手柄"
L["IGNORE"] = "忽略"
L["Ignore missing item [id=%s]"] = "忽略缺失的物品 [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "忽略未获得的伙伴 [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "忽略未获得的宠物 [id=%s]"
L["Ignore unknown macro [id=%s]"] = "忽略未知的宏 [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "忽略未知的外观方案 [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "忽略未学会的技能 [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "忽略未学会的技能 [id=%s], %s"
L["Import"] = "导入"
L["Import failed"] = "导入失败"
L["Import is not allowed when you are in combat"] = "战斗中无法导入"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "正在导入..."
L["Invalid CVar value"] = "无效的 CVar 值"
L["Kept your text, discarded the received profile '%s'."] = "已保留你的文本，丢弃收到的配置文件'%s'。"
L["Key Binding"] = "按键绑定"
L["Keyboard"] = "键盘"
L["Later"] = "稍后"
L["Link in chat"] = "链接至聊天栏"
L["Macro %s was ignored, check if there is enough space to create"] = "宏 %s 被忽略，请检查是否有足够空间创建"
L["Main Action Bar Page"] = "主动作条页面"
L["Minimap Icon"] = "小地图图标"
L["Myslot"] = "Myslot"
L["Name of exported text"] = "导出文本的名称"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "%s 没有响应。对方可能离线、忙碌或未运行Myslot。"
L["No talent string in this profile"] = "此配置文件中没有天赋字符串"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "没有可应用的布局：导入的配置中没有适用于当前专精的冷却管理器布局。"
L["Nothing to import"] = "没有可导入的内容"
L["Nothing to share, save the profile first"] = "没有可分享的内容，请先保存配置文件"
L["Only my class"] = "仅限我的职业"
L["Open Myslot"] = "打开Myslot"
L["Please type %s to confirm"] = "请输入 %s 以确认"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "在聊天中发布所选配置文件的链接。其他Myslot用户点击即可获取副本。"
L["Received a damaged profile from %s."] = "收到来自 %s 的损坏配置文件。"
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "已收到配置文件'%s'（来自 %s）。检查后点击'导入'即可应用。"
L["Remove all Click Cast Bindings"] = "移除所有点击施法绑定"
L["Remove all Cooldown Manager"] = "移除所有冷却管理器设置"
L["Remove all Key Bindings"] = "移除所有按键绑定"
L["Remove all Macros"] = "移除所有宏"
L["Remove everything in ActionBar"] = "移除动作条上的所有内容"
L["Remove 'Myslot' talent loadouts"] = "移除'Myslot'天赋配置"
L["Rename"] = "重命名"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "用收到的配置文件'%s'替换未保存的文本？未保存的更改将会丢失。"
L["Requesting profile '%s' from %s..."] = "正在请求配置文件'%s'（来自 %s）..."
L["Save the profile before sharing it."] = "分享前请先保存配置文件。"
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "将此配置文件的天赋保存为天赋配置'Myslot'（替换之前的配置），并在天赋窗口中打开。在那里点击'应用改动'即可使用。"
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "分享前请保存更改，只能分享已保存的配置文件。"
L["Select a profile"] = "选择配置文件"
L["Select a saved profile to share it."] = "选择一个已保存的配置文件进行分享。"
L["Sending profile '%s' to %s..."] = "正在发送配置文件'%s'给 %s..."
L["Skip bad CRC32"] = "跳过无效的 CRC32"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "已跳过 %d 个冷却管理器布局：此角色的布局数量已达上限。"
L["Skipped CVar %s: %s"] = "已跳过 CVar %s：%s"
L["Skyriding Bar"] = "飞行栏"
L["Sort by"] = "排序"
L["Stance Action Bar"] = "姿态动作条"
L["Starting backup..."] = "正在开始备份..."
L["Stopped sending a shared profile."] = "已停止发送分享的配置文件。"
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "天赋配置'Myslot'已就绪，在天赋窗口中点击'应用改动'即可使用"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "此游戏版本不支持天赋配置"
L["Talents are already being applied"] = "天赋正在应用中"
L["Talents cannot be changed in combat"] = "战斗中无法更改天赋"
L["Talents differ"] = "天赋不同"
L["Talents for another spec"] = "其他专精的天赋"
L["Talents match"] = "天赋一致"
L["Talents out of date"] = "天赋已过时"
L["That Battle.net friend is not online in World of Warcraft."] = "该战网好友未在魔兽世界中在线。"
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "此配置中没有适用于你当前职业的冷却管理器布局"
L["The talents of this profile are different from your current talents."] = "此配置文件的天赋与你当前的天赋不同。"
L["These talents are for %s, switch to that specialization first"] = "这些天赋属于%s，请先切换到该专精"
L["These talents were saved from an older talent tree, check them before applying"] = "这些天赋保存自旧版天赋树，应用前请检查"
L["This profile is no longer shared, link it again."] = "此配置文件已不再分享，请重新链接。"
L["Time"] = "时间"
L["Timed out applying talents"] = "应用天赋超时"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "要立即应用当前专精的冷却管理器布局：复制下方文本（Ctrl+C），打开冷却管理器（/cdm），在设置菜单中选择“导入布局”，粘贴文本并命名，然后选中该布局并点击“保存”。否则，完整的导入布局将在下次登录或执行 /reload 后生效。"
L["TOC_NOTES"] = "Myslot 用于在账户之间传输设置。反馈: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "配置文件过多，请删除后再创建新文件。"
L["Too many saved talent loadouts, delete one first"] = "已保存的天赋配置过多，请先删除一个"
L["Try force importing"] = "尝试强制导入"
L["Unsaved"] = "未保存"
L["Use random mount instead of an unattained mount"] = "使用随机坐骑替代未获得的坐骑"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "你已在冷却管理器中保存了更改，因此不会应用 Myslot 先前保存的布局。"

elseif locale == 'zhTW' then
L[" before Import"] = " 匯入前"
L[" during Export"] = " 匯出中"
L[" during Import"] = " 匯入中"
L["%s is busy sharing other profiles, try again later."] = "%s 正在分享其他設定檔，請稍後再試。"
L["%s is no longer sharing '%s'."] = "%s 已不再分享'%s'。"
L["%s is offline."] = "%s 已離線。"
L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"] = "[警告] 因未知錯誤忽略插槽 調試信息 = [S=%s T=%s I=%s] 請將匯入文本和調試信息發送至 %s"
L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"] = "[警告] 忽略不支援的按鍵綁定 [ %s ] ，請聯繫 %s"
L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"] = "[警告] 忽略不支援的插槽類型 [ %s ] ，請聯繫 %s"
L["<- share your profile here"] = "<- 在此分享你的設定檔"
L["Addon messages are restricted right now (combat, encounter, Mythic+ or PvP). Try again later."] = "插件訊息目前受到限制（戰鬥、首領戰、傳奇鑰石或PvP）。請稍後再試。"
L["All slots were restored"] = "所有插槽已恢復"
L["Allow"] = "允許"
L["Already requesting '%s' from %s..."] = "已在請求'%s'（來自 %s）..."
L["Apply now"] = "立即套用"
L["Apply talents"] = "套用天賦"
L["'Apply talents' can still load it, but talents changed since it was saved: check the loadout in the talent window before clicking 'Apply Changes'."] = "仍可透過'套用天賦'載入，但儲存後天賦已變更：點擊'套用變更'前請在天賦視窗中檢查配置。"
L["Applying..."] = "正在套用..."
L["Are you SURE to delete '%s'?"] = "你確定要刪除 '%s' 嗎？"
L["Are you SURE to import ?"] = "你確定要匯入嗎？"
L["Backup"] = "備份"
L["Backup failed"] = "備份失敗"
L["Bad importing text [CRC32]"] = "無效的匯入文本 [CRC32]"
L["Bad importing text [TEXT]"] = "無效的匯入文本 [TEXT]"
L["Battle.net friend"] = "Battle.net好友"
L["Before Last Import"] = "上次匯入前"
L["By class"] = "依職業"
L["By date"] = "依日期"
L["By name"] = "依名稱"
--[[Translation missing --]]
--[[ L["Character Name"] = "Character Name"--]] 
--[[Translation missing --]]
--[[ L["Character-specific defaults"] = "Character-specific defaults"--]] 
L["CLEAR"] = "清除"
--[[Translation missing --]]
--[[ L["Clear is not allowed when you are in combat"] = "Clear is not allowed when you are in combat"--]] 
L["Click Cast Bindings"] = "點擊施放綁定"
--[[Translation missing --]]
--[[ L["Close the talent window first"] = "Close the talent window first"--]] 
L["Cooldown Manager"] = "技能監控"
L["Cooldown Manager changes take effect after you reload the UI. Reload now?"] = "冷卻管理器的變更將在重新載入介面後生效。現在重新載入嗎？"
L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."] = "冷卻管理器配置已儲存，將在下次登入或執行 /reload 後生效。"
L["Copy this string and import it in the talent window"] = "複製此字串並在天賦視窗中匯入"
L["Could not apply CVar %s: %s"] = "無法套用 CVar %s：%s"
L["Could not clear the Cooldown Manager layout"] = "無法清除冷卻管理器配置"
L["Could not delete %d 'Myslot' talent loadout(s)"] = "無法刪除 %d 個'Myslot'天賦配置"
L["Could not import the Cooldown Manager layout"] = "無法匯入冷卻管理器配置"
L["Could not read CVar %s: %s"] = "無法讀取 CVar %s：%s"
L["Could not send the request, try again later."] = "無法傳送請求，請稍後再試。"
L["CVar API unavailable"] = "CVar API 無法使用"
L["CVar is not in the gameplay/UI allowlist"] = "CVar 不在遊戲玩法／介面設定允許清單中"
L["CVar is protected or its permissions are unavailable"] = "CVar 受到保護或無法取得其權限"
L["CVar not available on this client"] = "此用戶端不支援該 CVar"
L["CVar value was not accepted"] = "CVar 的值未被接受"
L["CVars"] = "控制台變數"
L["CVars: %d applied, %d skipped, %d failed."] = "控制台變數：已套用 %d 項，已略過 %d 項，失敗 %d 項。"
L["DANGEROUS"] = "危險"
L["Deleted %d 'Myslot' talent loadout(s)"] = "已刪除 %d 個'Myslot'天賦配置"
L["Deleting %d 'Myslot' talent loadout(s)..."] = "正在刪除 %d 個'Myslot'天賦配置..."
L["Duplicate CVar entry"] = "重複的 CVar 項目"
L["Export"] = "匯出"
--[[Translation missing --]]
--[[ L["Export is not allowed when you are in combat"] = "Export is not allowed when you are in combat"--]] 
L["Failed to apply talents"] = "套用天賦失敗"
L["Failed to send profile '%s' to %s."] = "傳送設定檔'%s'給 %s 失敗。"
L["Feedback"] = "反饋"
L["Force Import"] = "強制匯入"
L["Gamepad"] = "遊戲控制器"
L["IGNORE"] = "忽略"
L["Ignore missing item [id=%s]"] = "忽略缺失的物品 [id=%s]"
L["Ignore unattained companion [id=%s], %s"] = "忽略未獲得的夥伴 [id=%s], %s"
L["Ignore unattained pet [id=%s]"] = "忽略未獲得的寵物 [id=%s]"
L["Ignore unknown macro [id=%s]"] = "忽略未知的巨集 [id=%s]"
L["Ignore unknown outfit [id=%s, name=%s]"] = "忽略未知的服裝 [id=%s, name=%s]"
L["Ignore unlearned skill [flyoutid=%s], %s"] = "忽略未學會的技能 [flyoutid=%s], %s"
L["Ignore unlearned skill [id=%s], %s"] = "忽略未學會的技能 [id=%s], %s"
L["Import"] = "匯入"
L["Import failed"] = "匯入失敗"
L["Import is not allowed when you are in combat"] = "戰鬥中無法匯入"
--[[Translation missing --]]
--[[ L["Import stopped: you entered combat. Import again once out of combat."] = "Import stopped: you entered combat. Import again once out of combat."--]] 
L["Importing..."] = "正在匯入..."
L["Invalid CVar value"] = "無效的 CVar 值"
L["Kept your text, discarded the received profile '%s'."] = "已保留你的文本，捨棄收到的設定檔'%s'。"
L["Key Binding"] = "按鍵綁定"
L["Keyboard"] = "鍵盤"
L["Later"] = "稍後"
L["Link in chat"] = "分享到對話窗"
L["Macro %s was ignored, check if there is enough space to create"] = "巨集 %s 被忽略，請檢查是否有足夠空間創建"
L["Main Action Bar Page"] = "主動作條頁面"
L["Minimap Icon"] = "小地圖圖標"
L["Myslot"] = "我的設定檔"
L["Name of exported text"] = "匯出文本名稱"
L["No response from %s. They may be offline, busy, or not running Myslot."] = "%s 沒有回應。對方可能離線、忙碌或未執行Myslot。"
L["No talent string in this profile"] = "此設定檔中沒有天賦字串"
L["Nothing to apply: the imported profile has no Cooldown Manager layout for your current specialization."] = "沒有可套用的配置：匯入的設定檔中沒有適用於目前專精的冷卻管理器配置。"
L["Nothing to import"] = "沒有可匯入的內容"
L["Nothing to share, save the profile first"] = "沒有可分享的內容，請先儲存設定檔"
L["Only my class"] = "僅限我的職業"
L["Open Myslot"] = "開啟我的設定檔"
L["Please type %s to confirm"] = "請輸入 %s 以確認"
L["Post a link to the selected profile in chat. Other Myslot users can click it to get a copy."] = "在聊天中發佈所選設定檔的連結。其他Myslot使用者點擊即可取得副本。"
L["Received a damaged profile from %s."] = "收到來自 %s 的損壞設定檔。"
L["Received profile '%s' from %s. Review it, then click Import to apply."] = "已收到設定檔'%s'（來自 %s）。檢查後點擊'匯入'即可套用。"
L["Remove all Click Cast Bindings"] = "移除所有點擊施放綁定"
L["Remove all Cooldown Manager"] = "移除所有技能監控設定"
L["Remove all Key Bindings"] = "移除所有按鍵綁定"
L["Remove all Macros"] = "移除所有巨集"
L["Remove everything in ActionBar"] = "移除動作條上的所有內容"
L["Remove 'Myslot' talent loadouts"] = "移除'Myslot'天賦配置"
L["Rename"] = "重新命名"
L["Replace the unsaved text with the received profile '%s'? Your unsaved changes will be lost."] = "用收到的設定檔'%s'取代未儲存的文本？未儲存的變更將會遺失。"
L["Requesting profile '%s' from %s..."] = "正在請求設定檔'%s'（來自 %s）..."
L["Save the profile before sharing it."] = "分享前請先儲存設定檔。"
L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one, and open it in the talent window. Click 'Apply Changes' there to use it."] = "將此設定檔的天賦儲存為天賦配置'Myslot'（取代先前的配置），並在天賦視窗中開啟。在那裡點擊'套用變更'即可使用。"
--[[Translation missing --]]
--[[ L["Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."] = "Save the talents of this profile as the talent loadout 'Myslot', replacing the previous one. Then pick it in the talent window's loadout list and click 'Apply Changes' to use it."--]] 
L["Save your changes before sharing, only saved profiles can be shared."] = "分享前請儲存變更，只能分享已儲存的設定檔。"
L["Select a profile"] = "選擇設定檔"
L["Select a saved profile to share it."] = "選擇一個已儲存的設定檔進行分享。"
L["Sending profile '%s' to %s..."] = "正在傳送設定檔'%s'給 %s..."
L["Skip bad CRC32"] = "跳過無效的 CRC32"
L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."] = "已略過 %d 個冷卻管理器配置：此角色的配置數量已達上限。"
L["Skipped CVar %s: %s"] = "已略過 CVar %s：%s"
L["Skyriding Bar"] = "飛行欄"
L["Sort by"] = "分類方式"
L["Stance Action Bar"] = "姿態動作條"
L["Starting backup..."] = "正在開始備份..."
L["Stopped sending a shared profile."] = "已停止傳送分享的設定檔。"
L["Talent loadout 'Myslot' is ready, click 'Apply Changes' in the talent window to use it"] = "天賦配置'Myslot'已就緒，在天賦視窗中點擊'套用變更'即可使用"
--[[Translation missing --]]
--[[ L["Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"] = "Talent loadout 'Myslot' is ready: open the talent window, pick 'Myslot' in the loadout list and click 'Apply Changes'"--]] 
L["Talent loadouts are not supported by this game version"] = "此遊戲版本不支援天賦配置"
L["Talents are already being applied"] = "天賦正在套用中"
L["Talents cannot be changed in combat"] = "戰鬥中無法變更天賦"
L["Talents differ"] = "天賦不同"
L["Talents for another spec"] = "其他專精的天賦"
L["Talents match"] = "天賦一致"
L["Talents out of date"] = "天賦已過時"
L["That Battle.net friend is not online in World of Warcraft."] = "該Battle.net好友未在魔獸世界中上線。"
--[[Translation missing --]]
--[[ L["The link to profile '%s' is ready: open chat and it will be added."] = "The link to profile '%s' is ready: open chat and it will be added."--]] 
L["The profile has no Cooldown Manager layout for your class"] = "此設定檔中沒有適用於你目前職業的冷卻管理器配置"
L["The talents of this profile are different from your current talents."] = "此設定檔的天賦與你目前的天賦不同。"
L["These talents are for %s, switch to that specialization first"] = "這些天賦屬於%s，請先切換到該專精"
L["These talents were saved from an older talent tree, check them before applying"] = "這些天賦儲存自舊版天賦樹，套用前請檢查"
L["This profile is no longer shared, link it again."] = "此設定檔已不再分享，請重新連結。"
L["Time"] = "時間"
L["Timed out applying talents"] = "套用天賦逾時"
L["To apply your current specialization's Cooldown Manager layout now: copy the text below (Ctrl+C), open the Cooldown Manager (/cdm), choose Import Layout from its settings menu, paste it, name it, then select it and click Save. Otherwise the whole imported layout takes effect the next time you log in or /reload."] = "若要立即套用目前專精的冷卻管理器配置：複製下方文字（Ctrl+C），開啟冷卻管理器（/cdm），在設定選單中選擇「匯入配置」，貼上文字並命名，然後選取該配置並點擊「儲存」。否則，完整的匯入配置將在下次登入或執行 /reload 後生效。"
L["TOC_NOTES"] = "Myslot 用於在帳號之間傳輸設定。反饋: farmer1992@gmail.com"
L["Too many profiles, please delete before create new one."] = "設定檔過多，請刪除後再創建新的。"
L["Too many saved talent loadouts, delete one first"] = "已儲存的天賦配置過多，請先刪除一個"
L["Try force importing"] = "嘗試強制匯入"
L["Unsaved"] = "未保存"
L["Use random mount instead of an unattained mount"] = "使用隨機坐騎替代未獲得的坐騎"
L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."] = "你已在冷卻管理器中儲存了變更，因此不會套用 Myslot 先前儲存的配置。"

end
