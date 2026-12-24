# Translations

Thank you for helping! Each language is one file:

| Language | File | State |
|---|---|---|
| German | [`scripts/editor/Locale.lua`](../scripts/editor/Locale.lua) | complete |
| Brazilian Portuguese (PT-BR) | [`scripts/editor/locale/br.lua`](../scripts/editor/locale/br.lua) | first draft, since 1.0.3.0 |
| French | [`scripts/editor/locale/fr.lua`](../scripts/editor/locale/fr.lua) | first draft, new |
| Russian | [`scripts/editor/locale/ru.lua`](../scripts/editor/locale/ru.lua) | first draft, since 1.0.3.5 |
| Ukrainian | [`scripts/editor/locale/uk.lua`](../scripts/editor/locale/uk.lua) | first draft, on branch `translation-uk` |

The Portuguese, French, Russian and Ukrainian files are first drafts made with Claude's help. They need a native speaker to make them sound natural. French and Russian were asked for by players on KingMods. Ukrainian was offered by Reks0079 on [issue #37](https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/issues/37); it was written from the English, not from the Russian.

The game's language setting picks the file. Canadian French uses the French file.

## How to edit

Each line looks like this:

    ["MODE"] = "MODO",

- The part in the **first** brackets is the English text shown in the editor. **Do not change it.**
- The part after `=` is your language. **Change this** whenever it sounds wrong.
- Keep `%d`, `%s` and `%.1f` exactly as they are. The game fills in numbers there.
- Keep it short. The editor panel is narrow, and long labels get cut off.
- Keep the quote marks and the comma at the end of the line.
- To write a quote inside a text, use `\"`.

Long help text (the `HELP` section) is one paragraph per line. Do not break it into short lines yourself, because the editor wraps it.

Section titles in `GENERAL` are written in capitals by hand (the editor cannot make Cyrillic or accented letters upper-case itself).

To see which English texts a file is still missing, run from the repository folder:

    lua tools/locale_coverage.lua fr

## Brazilian Portuguese

1. **Terms.** The same word should be used for the same thing everywhere. The words we chose:

   | English | Portuguese |
   |---|---|
   | waypoint | ponto |
   | span | trecho |
   | run | rota |
   | junction | cruzamento |
   | lane | faixa |
   | siding | desvio |
   | field loop | contorno de campo |
   | one-way / two-way | mão única / mão dupla |
   | reverse-way | contramão |
   | falloff | atenuação |

2. **Words we are not sure about** (please say what you would use instead):
   - "assentar" for *Ground* (put points back on the surface)
   - "desvio" for *Siding*
   - "contramão" for *reverse-way*. In Brazil it normally means driving against traffic, but here it means vehicles reversing along the road.
   - "conversão" for a junction turn
   - "faixa" and "pista", which may be confused
   - "refazer" is used for both *Redo* and *Rebuild*. Maybe "recriar" for Rebuild?
   - "Seleção" in the help text means the row of *picks*. The label on screen is "escolhas".
   - "estrada de preferência para o outro lado" (give-way road) sounds awkward
   - short forms used to save space: "pts", "desl.", "lig.", "ligação auto"

3. **The junction help** was translated from the German version, because the English has no text for it yet.

4. About 70 newer texts (junction card, spline card) are not in the Portuguese file yet and show in English.

## French

1. **Terms:**

   | English | French |
   |---|---|
   | waypoint | point |
   | span | tronçon |
   | run | parcours |
   | junction / crossing | carrefour / croisement |
   | junction turn | virage |
   | lane | voie |
   | track | tracé |
   | siding | évitement |
   | field loop | tour de champ |
   | one-way / two-way | sens unique / double sens |
   | reverse-way | marche arrière |
   | primary / secondary | principale / secondaire |
   | falloff | atténuation |
   | picks | choix |
   | tool card | carte d'outil |
   | Ground (the tool) | reposer |
   | Smooth / Straighten | lisser / redresser |
   | road runs | parcours routiers |
   | undo / redo | annuler / rétablir |
   | clear / build | effacer / construire |

2. **Words we are not sure about:**
   - "reposer" for *Ground* (put points back on the surface), and "hors sol" for *off the ground* (it means both floating and buried points)
   - "abandonner" for *cancel*, because "annuler" is already *undo*
   - "oui / non" for *on / off*, to keep labels short. The game itself may say "activé / désactivé".
   - "zone balayée" for the *swept path* of a vehicle (maybe "enveloppe de giration"?)
   - "flux" for the same way / opposite toggle in Parallel
   - "écart de jonction" for *combo gap*
   - "remorque coupe" for *trailer cut-in*
   - "assouplir" for *relax* (a Smooth mode)
   - "passer" for *fit* ("le modèle ne passe pas" = the pattern won't fit)
   - "COPIER ET DÉTACHER" and "RACCORD" (Move's copy and auto-hookup)
   - "annulations %d" in the status line (how many undo steps)
   - more words we chose: connection = liaison, connect = relier, direction = sens, end of a span = bout, settings = paramètres

## Russian

1. **Terms:**

   | English | Russian |
   |---|---|
   | waypoint | точка |
   | span | отрезок |
   | run | маршрут |
   | junction / crossing | перекрёсток / пересечение |
   | junction turn | поворот |
   | lane | полоса |
   | track | линия |
   | siding | разъезд |
   | field loop | контур поля |
   | one-way / two-way | односторонняя / двусторонняя |
   | reverse-way | задний ход |
   | primary / secondary | основная / второстепенная |
   | falloff | затухание |
   | selection / picks | выделение / выбор |
   | popup | меню |
   | tool card | карточка инструмента |
   | Ground (the tool) | опустить |
   | Smooth / Straighten | сгладить / выпрямить |
   | road runs | по дорогам |
   | undo / redo | отменить / повторить |
   | clear / build | очистить / построить |

2. **Words we are not sure about:**
   - "сгладить" for the junction card's *smooth* shape option. It shares its English key with the Smooth tool, so the card shows the verb where "плавная" is meant. Fixing it needs a code change.
   - "габарит проезда" for the *swept path* of a vehicle
   - "зазор склейки" for *combo gap*
   - "своё поле" for *detect custom field*
   - "выровнять" for *relax* (a Smooth mode). It is close to "выпрямить" (Straighten).
   - "СЛЕДОВАНИЕ" for the *FOLLOW* header on the Move card
   - "наоборот" for *other way*, "обратно" for *reverse / reversed*
   - "второстепенная" for *secondary*: long for the narrow panel
   - "не на земле" for *off the ground* (it means both floating and buried points)
   - "Место закреплено" / "переносит закрепление" for a locked junction site: wordy
   - "выделено: %d   отмен: %d   поставлено: %d" in the status line
   - more words we chose: loop = петля, rotate = вращать, auto-hookup = автостыковка, pin the tool card = прикрепить, scope = охват, farm track = полевая дорога, fork = развилка, approach = подъезд

## Ukrainian

1. **Terms:**

   | English | Ukrainian |
   |---|---|
   | waypoint | точка |
   | span | відрізок |
   | run | маршрут |
   | junction / crossing | перехрестя / перетин |
   | junction turn | поворот |
   | lane | смуга |
   | track | лінія |
   | siding | роз'їзд |
   | field loop | контур поля |
   | field link | з'єднання поля |
   | road runs (the tool) | уздовж доріг |
   | one-way / two-way | одностороння / двостороння |
   | reverse-way | задній хід |
   | primary / secondary | головна / другорядна |
   | falloff | згасання |
   | selection / picks | виділення / вибір |
   | popup | меню |
   | tool card | картка інструмента |
   | Ground (the tool) | приземлити |
   | Smooth / Straighten | згладити / випрямити |
   | Convert / Merge | перетворити / об'єднати |
   | undo / redo | скасувати / повторити |
   | clear / build | очистити / побудувати |
   | mouse wheel | коліщатко |

2. **Words we are not sure about:**
   - "приземлити" for *Ground* (put points back on the surface; it also raises buried points)
   - "облишити" for *cancel*, because "скасувати" is already *undo*
   - "згладити" for the junction card's *smooth* shape option. It shares its English key with the Smooth tool, so the card shows the verb where "плавна" is meant. Fixing it needs a code change.
   - "вирівняти" for *relax* (a Smooth mode)
   - "габаритний коридор" for the *swept path* of a vehicle
   - "зчіпка" for a *rig* (tractor or truck with its trailer), "напівпричіп" for *semi*
   - "проміжок частин" for *combo gap*
   - "уздовж доріг" for the *road runs* tool, "ручка" for a *handle* you drag, "нове / змінити наявне" for *new / edit placed*
   - "СЛІДОМ" for the *FOLLOW* header on the Move card
   - "попутно / зустрічно" for *same way / opposite* (Parallel's flow)
   - "СЕРВІС" for the *UTILITY* group (Name and Delete)
   - "не на землі" for *off the ground* (it means both floating and buried points)
   - "увімк. / вимк." for *on / off*, to keep labels short
   - short forms used to save space: "точ." (points), "макс.", "вимк. (стоп на обрізці)"
   - "вибрано %d   скасувань %d   поставлено %d" in the status line
   - more words we chose: connect = з'єднати, auto-hookup = автоприєднання, rotate = обертати, scope = охоплення, farm track = польова дорога, fork = розвилка, approach = під'їзд, pin = закріпити, settings = налаштування, log = журнал

3. **Newer lines, not checked by a native speaker yet** (2026-12-24): the block in `uk.lua` below the comment "Texts no other language file has yet". Reks0079 found that these had no line in the file at all.

## Still in English

**In every language, until the code changes.** These are put together from pieces while the game runs, so a line in a language file cannot reach them yet:

- Values with numbers and words mixed, such as "7.5 m wide, lanes 3.6 m apart", "clear 12 point(s)", "lay the mod's X" and "radius 8-12 m".
- The "last loop: ..." line on the field loop card, and "split: ..." on the junction card.
- Some field link reasons and warnings, such as "No road within 50 m square across from here."
- The results the junction card lists under "last clear" and "last build", and why a place is not a junction.
- The road detection view on the road runs card (only with verbose logging on) and the in-game test card (only in test builds).

**In every language except Ukrainian.** These only need lines in the language file. `uk.lua` has them, below the comment "Texts no other language file has yet"; copy that block to add them to another language:

- The lower half of the settings dialog (launch button, road runs, beta, debug).
- The road runs card, the field link card, and the spline card's "new" / "edit placed". The help in the other languages quotes these in English.
- The split / keep whole row on the junction card, the offset and hookup numbers on the Move card, and a few NEXT lines.

## How to edit and save (in your browser, nothing to install)

> **Ukrainian is open** on the branch `translation-uk` (cut from 1.0.3.5); talk about it on [issue #37](https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/issues/37). For another language, open a new issue and say which one. The maintainer will open a branch for it from the current release (for example `translation-fr`), then the steps below apply.

1. Accept the invitation to the repository (GitHub or your email).
2. Open your language's file on its translation branch, for example:
   <https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/blob/translation-uk/scripts/editor/locale/uk.lua>
3. Check that the branch name at the top left is your translation branch. Do not use `main`.
4. Click the **pencil** icon (Edit this file) and change the text.
5. Click **Commit changes...**, write a short note (for example "fix junction words"), and confirm.

You can save as often as you like, a few lines or many. Every save goes to the translation branch only, and nothing reaches the released mod until the maintainer merges it.

If you are unsure about a word, leave a comment on your language's issue (Ukrainian: [issue #37](https://github.com/huskermcdoogle/FS25_ADFlyoverEditor/issues/37)) and we will talk it through.

To test in game, set the game to your language. The editor uses it automatically.

In `uk.lua`, the six tools that pick a span (Parallel, Smooth, Straighten, Divide, Ground, Merge) share their first four help lines. They are written once, in `PICK` just above the `HELP` section, so fix them there.
