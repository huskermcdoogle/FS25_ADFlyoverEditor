--[[
Russian (language code "ru") for the Flyover Editor.

DRAFT - machine-assisted first pass, waiting for review by a native speaker. See translations/README.md.

Every key is the exact English text the editor shows, so each line reads  ["English"] = "Русский".
Nothing else needs wiring: a missing entry just shows the English. Keep %d / %s / %.1f markers exactly as
they are, and keep labels short - the panel is narrow. The tables mirror Locale.lua's German ones.
Section titles in GENERAL are written in capitals by hand: Lua's string.upper does not touch Cyrillic.
]]

ADFlyoverLocale.STRINGS.ru = {

    -- header / notes / status / cursor readout
    ["FLYOVER EDITOR"] = "РЕДАКТОР FLYOVER",
    ["Standard AutoDrive editing suspended"] = "Обычное редактирование AutoDrive приостановлено",
    ["tool card hidden - press H or the button to show"] = "карточка скрыта - H или кнопка, чтобы показать",
    ["under cursor"] = "под курсором",
    ["selected %d   undo %d   placed %d"] = "выделено: %d   отмен: %d   поставлено: %d",

    -- panel section headers
    ["MODE"] = "РЕЖИМ",
    ["CREATE"] = "СОЗДАТЬ",
    ["SHAPE"] = "ФОРМА",
    ["CONNECT"] = "СОЕДИНИТЬ",
    ["UTILITY"] = "СЕРВИС",
    ["ACTIONS"] = "ДЕЙСТВИЯ",
    ["SETTINGS"] = "НАСТРОЙКИ",
    ["COLOUR OVERRIDE"] = "СВОЙ ЦВЕТ",
    ["NEW CONNECTIONS"] = "НОВЫЕ СВЯЗИ",
    ["THIS TOOL"] = "ЭТОТ ИНСТРУМЕНТ",
    ["NEXT"] = "ДАЛЕЕ",

    -- settings-dialog section headers
    ["DISPLAY"] = "ЭКРАН",
    ["THEME"] = "ТЕМА",
    ["ADVANCED - PER-ROLE COLOUR"] = "ДОПОЛНИТЕЛЬНО - ЦВЕТ ПО РОЛЯМ",

    -- tool names, lower case (panel buttons)
    ["select"] = "выбор",
    ["draw"] = "рисовать",
    ["spline"] = "сплайн",
    ["field loop"] = "контур поля",
    ["parallel"] = "параллель",
    ["siding"] = "разъезд",
    ["move"] = "переместить",
    ["smooth"] = "сгладить",
    ["straighten"] = "выпрямить",
    ["divide"] = "разделить",
    ["ground"] = "опустить",
    ["convert"] = "изменить",
    ["merge"] = "объединить",
    ["junction"] = "перекрёсток",
    ["junction BETA"] = "перекрёсток BETA",
    ["name"] = "назвать",
    ["delete"] = "удалить",

    -- tool names, capitalised (manual / help page titles, from Help.name)
    ["Select"] = "Выбор",
    ["Draw"] = "Рисовать",
    ["Spline"] = "Сплайн",
    ["Field loop"] = "Контур поля",
    ["Parallel"] = "Параллель",
    ["Siding"] = "Разъезд",
    ["Move"] = "Переместить",
    ["Smooth"] = "Сгладить",
    ["Straighten"] = "Выпрямить",
    ["Divide"] = "Разделить",
    ["Ground"] = "Опустить",
    ["Convert"] = "Изменить",
    ["Merge"] = "Объединить",
    ["Junction"] = "Перекрёсток",
    ["Name"] = "Назвать",
    ["Delete"] = "Удалить",

    -- actions / buttons / setting labels
    ["undo"] = "отменить",
    ["redo"] = "повторить",
    ["settings"] = "настройки",
    ["show tool card"] = "показать карточку",
    ["hide tool card"] = "скрыть карточку",
    ["reset to default"] = "сбросить",
    ["more settings..."] = "ещё настройки...",
    ["clear this colour"] = "сбросить этот цвет",
    ["reset all to default"] = "сбросить всё",
    ["close"] = "закрыть",
    ["open"] = "открыто",
    ["advanced colours"] = "доп. цвета",
    ["shown"] = "показано",
    ["hidden"] = "скрыто",
    ["ui scale"] = "масштаб UI",
    ["line weight"] = "толщина линий",
    ["theme"] = "тема",
    ["accent"] = "акцент",
    ["edit"] = "править",
    ["role"] = "роль",
    ["current"] = "текущий",
    ["current (custom)"] = "текущий (свой)",
    ["click / scroll / +- to change - saved automatically"] = "клик / колесо / +- - изменить, сохраняется само",
    ["changes apply live and save automatically  -  Esc to close"] = "изменения действуют сразу и сохраняются сами  -  Esc закрывает",

    -- toggle labels
    ["direction"] = "направление",
    ["priority"] = "приоритет",
    ["side"] = "сторона",
    ["covers"] = "охватывает",
    ["snap to"] = "привязка к",
    ["mode"] = "режим",
    ["level"] = "уровень",
    ["off the ground"] = "не на земле",
    ["make it"] = "сделать",
    ["scope"] = "охват",
    ["applies to"] = "применить к",
    ["tool card"] = "карточка",
    ["camera through buildings"] = "камера сквозь здания",
    ["on: the camera flies under roofs, to place points inside sheds"] = "вкл: камера залетает под крыши, чтобы ставить точки в ангарах",
    ["height slice (G)"] = "срез по высоте (G)",
    ["slice height on foot"] = "высота среза пешком",
    ["slice: looks straight down and hides roofs and trees over your vehicle's height"] = "срез: вид прямо вниз, крыши и деревья выше вашей техники скрыты",
    ["pin"] = "прикрепить",
    ["picked side"] = "выбранная сторона",
    ["up"] = "сверху",
    ["selection"] = "выделение",
    ["other way"] = "наоборот",
    ["reverse-way"] = "задний ход",
    ["action"] = "действие",
    ["offset needs a run or span pick"] = "для смещения выберите маршрут или отрезок",
    ["other way flips a one-way; reverse-way = vehicles back along it"] = "наоборот - разворачивает одностороннюю; задний ход - техника едет задом",
    ["OPTIONS"] = "ПАРАМЕТРЫ",
    ["Those two points are only joined the long way round - pick points on the same stretch of track."] = "Эти точки связаны только длинным путём в обход - выберите точки на одном участке линии.",
    ["That point is only joined to the span the long way round - the span was not changed."] = "Эта точка связана с отрезком только в обход - отрезок не изменён.",
    ["selection  %d pts"] = "выделение  точек: %d",
    ["clear"] = "очистить",
    ["delete selection"] = "удалить выделение",
    ["That would break the selection in two - for this tool a Ctrl selection has to be one connected run."] = "Так выделение распадётся на две части - для этого инструмента выделение с Ctrl должно быть одним связным маршрутом.",
    ["Green marks what would be absorbed. Click the OTHER track to merge (right-click if it is the only one)."] = "Зелёным отмечено то, что будет поглощено. Кликните по ДРУГОЙ линии, чтобы объединить (правый клик, если она одна).",
    ["Click one end of the span to merge, or double-click for the whole run."] = "Кликните по концу отрезка для объединения или двойной клик - весь маршрут.",
    ["click = point, 2nd click = span, double-click = run"] = "клик = точка, 2-й клик = отрезок, двойной клик = маршрут",
    ["offset needs a picked run or span"] = "смещению нужен выбранный маршрут или отрезок",
    ["a scattered selection moves rigidly - no falloff"] = "разрозненное выделение движется целиком - без затухания",
    ["selection is one run - falloff tapers to its ends"] = "выделение - один маршрут, затухание к его концам",
    ["No clear run through here - it is a junction, or a loop that leaves and returns to one junction. Click the two ends of the part you want instead."] = "Здесь нет однозначного маршрута - это перекрёсток или петля, которая уходит от перекрёстка и к нему же возвращается. Кликните лучше по двум концам нужной части.",
    ["Those two points are not connected, so they are not two ends of one span."] = "Эти две точки не связаны, поэтому они не концы одного отрезка.",
    ["That point is not connected to the other end, so the span was not changed."] = "Эта точка не связана с другим концом, отрезок не изменён.",
    ["same way"] = "попутно",
    ["opposite"] = "встречно",
    ["(only matters beside a one-way track)"] = "(важно только рядом с односторонней линией)",
    ["spline direction"] = "направление сплайна",
    ["curve by"] = "тип кривой",
    ["multi-point"] = "многоточечная",
    ["spacing"] = "шаг",
    ["start heading"] = "направление начала",
    ["end heading"] = "направление конца",
    ["waypoints"] = "точки",
    ["as clicked"] = "по кликам",
    ["traffic"] = "движение",
    ["reversed builds the curve from the far end"] = "обратно - кривая строится от дальнего конца",
    ["(shape, and on one-way the way it runs)"] = "(форма, а на односторонней - направление движения)",
    ["reverse-way = a road vehicles back along"] = "задний ход = дорога, по которой техника едет задом",
    ["2 clicks = span, double-click = run, or select points"] = "2 клика = отрезок, двойной клик = маршрут, или выделите точки",
    ["Click a span or double-click a run, or select points (box, circle, Ctrl-click) - connected or not - to find waypoints off the ground."] = "Кликните по отрезку, двойной клик - маршрут, или выделите точки (рамка, круг, Ctrl-клик), связанные или нет, чтобы найти точки не на земле.",
    ["Click one end of a span to run a track alongside it, or double-click for the whole run."] = "Кликните по концу отрезка, чтобы проложить рядом линию, или двойной клик - весь маршрут.",
    ["2 clicks = span, double-click = run"] = "2 клика = отрезок, двойной клик = маршрут",
    ["Click one end of a span to find waypoints off the ground, or double-click for the whole run."] = "Кликните по концу отрезка, чтобы найти точки не на земле, или двойной клик - весь маршрут.",
    ["Click one end of a span to straighten it, or double-click for the whole run."] = "Кликните по концу отрезка, чтобы выпрямить его, или двойной клик - весь маршрут.",
    ["down"] = "снизу",
    ["other side"] = "другая сторона",
    ["relax"] = "выровнять",
    ["clockwise"] = "по часовой",
    ["counter-clockwise"] = "против часовой",
    ["pivot"] = "центр",
    ["track"] = "линия",
    ["FOLLOW"] = "СЛЕДОВАНИЕ",
    ["OFFSET"] = "СМЕЩЕНИЕ",
    ["COPY AND BREAK"] = "КОПИЯ И РАЗРЫВ",
    ["ROTATE"] = "ВРАЩЕНИЕ",
    ["HOOKUP"] = "СТЫКОВКА",
    ["pinned"] = "прикреплена",
    ["stays put"] = "на месте",
    ["follows work"] = "следует за работой",
    ["removes"] = "удаляет",
    ["flow"] = "поток",
    ["endpoints (shape)"] = "концы (форма)",
    ["end tangent"] = "касательная в конце",
    ["start tangent"] = "касательная в начале",
    ["curvature (wheel)"] = "кривизна (колесо)",
    ["strength"] = "сила",
    ["tolerance"] = "допуск",
    ["points"] = "точки",
    ["distance"] = "расстояние",
    ["picks"] = "выбор",
    ["falloff"] = "затухание",
    ["copy (b)"] = "копия (b)",
    ["disconnect"] = "отсоединить",
    ["auto-hookup"] = "автостыковка",
    ["rotate pivot"] = "центр вращения",
    ["offset falloff"] = "затухание смещения",
    ["detect custom field"] = "своё поле",
    ["Courseplay field"] = "поле Courseplay",
    ["leave out islands"] = "без островков",
    ["avoid obstacles"] = "обход препятствий",
    ["combo gap"] = "зазор склейки",

    -- editable-number labels
    ["offset"] = "смещение",
    ["length"] = "длина",
    ["margin"] = "отступ",
    ["obstacle clearance"] = "зазор до препятствий",
    ["turning radius"] = "радиус поворота",
    ["vehicle height"] = "высота техники",
    ["max spacing"] = "макс. шаг",
    ["merge distance"] = "расст. объединения",
    ["divergence"] = "расхождение",
    ["falloff along track"] = "затухание по линии",

    -- toggle option values / name tables
    ["primary"] = "основная",
    ["secondary"] = "второстепенная",
    ["one-way"] = "односторонняя",
    ["two-way"] = "двусторонняя",
    ["reverse"] = "обратно",
    ["reversed"] = "обратно",
    ["left"] = "слева",
    ["right"] = "справа",
    ["terrain"] = "рельеф",
    ["surface"] = "поверхность",
    ["span line"] = "линия отрезка",
    ["top surface"] = "верх поверхности",
    ["picked span"] = "выбранный отрезок",
    ["whole run"] = "весь маршрут",
    ["one waypoint"] = "одна точка",
    ["relax (move points)"] = "выровнять (сдвиг точек)",
    ["rebuild (respace)"] = "перестроить (новый шаг)",
    ["swapped"] = "переставлено",
    ["normal"] = "обычно",
    ["flipped"] = "развёрнуто",
    ["auto"] = "авто",
    ["on"] = "вкл",
    ["off"] = "выкл",
    ["point"] = "точка",
    ["run"] = "маршрут",
    ["span"] = "отрезок",
    ["click point"] = "точка клика",
    ["centroid"] = "центр",

    -- theme preset names
    ["Contrast Dark"] = "Контрастная тёмная",
    ["Amber"] = "Янтарная",
    ["Cyan"] = "Бирюзовая",
    ["Green"] = "Зелёная",
    ["Slate + Blue"] = "Графит + синий",
    ["HC Light"] = "Контрастная светлая",
    ["Classic"] = "Классика",

    -- accent names
    ["amber"] = "янтарный",
    ["blue"] = "синий",
    ["cyan"] = "бирюзовый",
    ["green"] = "зелёный",
    ["red"] = "красный",
    ["purple"] = "фиолетовый",
    ["white"] = "белый",

    -- per-role colour labels (advanced editor)
    ["panel bg"] = "фон панели",
    ["card bg"] = "фон карточки",
    ["header bg"] = "фон заголовка",
    ["panel border"] = "граница панели",
    ["card border"] = "граница карточки",
    ["body text"] = "основной текст",
    ["value text"] = "текст значений",
    ["muted text"] = "бледный текст",
    ["section text"] = "текст разделов",
    ["header text"] = "текст заголовка",
    ["accent text"] = "текст акцента",
    ["hover"] = "наведение",
    ["danger"] = "опасность",
    ["tool bg"] = "фон инструмента",
    ["stepper bg"] = "фон кнопок +-",

    -- help / manual chrome
    ["help"] = "справка",
    ["browse the full manual  >"] = "полное руководство  >",
    ["<  prev"] = "<  назад",
    ["next  >"] = "далее  >",
    ["General reference"] = "Общая справка",
    ["WHAT IT DOES"] = "ЧТО ДЕЛАЕТ",
    ["HOW TO USE IT"] = "КАК ПОЛЬЗОВАТЬСЯ",
    ["CONTROLS"] = "УПРАВЛЕНИЕ",

    -- cursor field readout templates (formatted in FlyoverEditor)
    ["field %d"] = "поле %d",
    ["farmland %d (no field)"] = "участок %d (не поле)",

    -- Select-mode context menu (headers, actions, the armed popup note)
    ["point %d"] = "точка %d",
    ["span  %d pts"] = "отрезок  точек: %d",
    ["run  %s pts"] = "маршрут  точек: %s",
    ["%s - selected"] = "%s - выделено",
    ["name..."] = "назвать...",
    ["connect from here"] = "соединить отсюда",
    ["connect"] = "соединить",
    ["spline from here"] = "сплайн отсюда",
    ["make two-way"] = "сделать двусторонней",
    ["make one-way"] = "сделать односторонней",
    ["flip direction"] = "развернуть",
    ["make primary"] = "сделать основной",
    ["make secondary"] = "сделать второстепенной",
    ["delete point"] = "удалить точку",
    ["delete span"] = "удалить отрезок",
    ["delete run"] = "удалить маршрут",
    ["apply"] = "применить",
    ["cancel"] = "отмена",
    ["scroll or +/- to adjust - right-click applies"] = "колесо или +/- - изменить, правый клик - применить",

    -- "NEXT" helper guidance (each is one whole message, wrapped to the panel at render; the format

    -- placeholders must survive into the German exactly as they are here)
    ["No tool selected. Pick one above, or press 1-9 / 0."] = "Инструмент не выбран. Выберите его выше или нажмите 1-9 / 0.",
    ["Click ground to extend, or a waypoint to link. Right-click ends."] = "Кликните по земле, чтобы продолжить, или по точке, чтобы связать. Правый клик завершает.",
    ["Click to start a run, or a waypoint to draw on from it."] = "Кликните, чтобы начать маршрут, или по точке, чтобы рисовать от неё.",
    ["Wheel changes falloff (%.1fm), live. Release to drop."] = "Колесо меняет затухание (%.1f м) на ходу. Отпустите, чтобы поставить.",
    ["Drag the highlighted waypoint."] = "Перетащите подсвеченную точку.",
    ["Point at a waypoint, then drag it."] = "Наведите на точку и перетащите её.",
    ["Right-click deletes the %d selected. Esc clears the selection."] = "Правый клик удаляет выделенные (%d). Esc очищает выделение.",
    ["Click a run to delete all of it, out to the junctions at each end."] = "Кликните по маршруту, чтобы удалить его целиком, до перекрёстков на обоих концах.",
    ["Click to delete the highlighted one."] = "Кликните, чтобы удалить подсвеченную.",
    ["Point at a waypoint to delete it."] = "Наведите на точку, чтобы удалить её.",
    ["Wheel sets max spacing (%.1fm). Curves stay denser."] = "Колесо задаёт макс. шаг (%.1f м). На кривых точки гуще.",
    ["Wheel sets strength (%d). Right-click applies it."] = "Колесо задаёт силу (%d). Правый клик применяет.",
    ["Click the far end of the span."] = "Кликните по дальнему концу отрезка.",
    ["Click one end of the span."] = "Кликните по одному концу отрезка.",

    -- span pick, shared by every span tool card (2026-11-03)
    ["right-click applies - Esc goes back"] = "правый клик - применить, Esc - назад",
    ["click other end, then its new spot"] = "клик по другому концу, затем по новому месту",
    ["Click a run to take all of it."] = "Кликните по маршруту, чтобы взять его целиком.",
    ["A click takes the run through that point instead."] = "Клик возьмёт вместо этого маршрут через эту точку.",
    ["A click moves the nearer end there, along the track."] = "Клик переносит туда ближний конец, вдоль линии.",
    ["A click on your own track moves the nearer end there."] = "Клик по своей же линии переносит туда ближний конец.",
    ["Right-click applies; Esc goes back to the menu."] = "Правый клик применяет; Esc - назад в меню.",
    ["Esc goes back to the menu."] = "Esc - назад в меню.",
    ["Wheel sets distance (%.1fm %s). Flip the side on the panel. Right-click applies."] = "Колесо задаёт расстояние (%.1f м %s). Сторону меняйте на панели. Правый клик применяет.",
    ["Drag any selected point to move the set."] = "Перетащите любую выделенную точку, чтобы переместить всё выделение.",
    ["Drag any point of the run to move all of it."] = "Перетащите любую точку маршрута, чтобы переместить его целиком.",
    ["Drag any point of the span to move it."] = "Перетащите любую точку отрезка, чтобы переместить его.",
    ["Click the other end for a span, or drag a point to move it."] = "Кликните по другому концу для отрезка или перетащите точку.",
    ["Drag a point to move it, or click two points for a span (double-click: run)."] = "Перетащите точку или кликните по двум точкам для отрезка (двойной клик: маршрут).",
    ["Drag a point to move it."] = "Перетащите точку, чтобы переместить её.",
    ["Click a run to pick all of it, or drag a point."] = "Кликните по маршруту, чтобы выбрать его целиком, или перетащите точку.",
    ["more clicks move the last end set"] = "следующие клики двигают последний заданный конец",
    ["or select points (box, Ctrl-click)"] = "или выделите точки (рамка, Ctrl-клик)",
    ["Click one end of the span, or double-click for the whole run."] = "Кликните по концу отрезка или двойной клик - весь маршрут.",
    ["Or select points (box, circle, Ctrl-click)."] = "Или выделите точки (рамка, круг, Ctrl-клик).",
    ["Click the other end. The span follows the track, round a loop too."] = "Кликните по другому концу. Отрезок идёт по линии, и по петле тоже.",
    ["Stay on the SAME track."] = "Оставайтесь на ТОЙ ЖЕ линии.",
    ["End picked up: click where it should go."] = "Конец взят: кликните, куда его поставить.",
    ["Clicks on your own track move the last end set. Click the other end to move that one."] = "Клики по своей линии двигают последний заданный конец. Кликните по другому концу, чтобы двигать его.",
    ["More clicks move the last end set, round loops too. Click the other end to move that one."] = "Следующие клики двигают последний заданный конец, и по петлям тоже. Кликните по другому концу, чтобы двигать его.",
    ["Click a waypoint to name it."] = "Кликните по точке, чтобы назвать её.",
    ["Wheel adjusts the curve. Right-click places it."] = "Колесо меняет кривую. Правый клик ставит её.",
    ["Click the waypoint to curve to."] = "Кликните по точке, куда идёт кривая.",
    ["Click the waypoint to curve from."] = "Кликните по точке, откуда идёт кривая.",
    ["Click to add a point (on the line it goes in between), drag one to move it, Ctrl-click one to remove it. Hold Alt to place without snapping. Right-click lays it."] = "Клик добавляет точку (на линии - вставляет между), перетаскивание двигает её, Ctrl-клик убирает. Удерживайте Alt, чтобы ставить без привязки. Правый клик прокладывает кривую.",
    ["Click the next point. On a waypoint it joins the road there; hold Alt to place without snapping."] = "Кликните следующую точку. На существующей точке кривая примыкает к дороге; удерживайте Alt, чтобы ставить без привязки.",
    ["Click the first point - on a waypoint to start from the road, or on the ground. Hold Alt to place without snapping."] = "Кликните первую точку - на существующей точке, чтобы начать от дороги, или на земле. Удерживайте Alt, чтобы ставить без привязки.",
    ["Waypoints can only be placed on the server (host/singleplayer)."] = "Точки можно ставить только на сервере (хост/одиночная игра).",
    ["The spline starts and ends on the same waypoint."] = "Сплайн начинается и кончается на одной и той же точке.",
    ["Click inside a field to ring it. Uses the field loop settings."] = "Кликните внутри поля, чтобы обвести его. Берутся настройки контура поля.",
    ["Will not fit here. See the log for why."] = "Здесь не помещается. Причина - в логе.",
    ["Wheel sets length (%.0fm, %s side). Flip the side on the panel. Right-click applies."] = "Колесо задаёт длину (%.0f м, сторона: %s). Сторону меняйте на панели. Правый клик применяет.",
    ["Click where the siding should sit - the click is its centre."] = "Кликните, где должен быть разъезд - клик задаёт его середину.",
    ["Too tight to offset that far. Wheel it back, or swap sides."] = "Слишком тесно для такого смещения. Уменьшите колесом или смените сторону.",
    ["Wheel sets offset (%.1fm %s). Flip the side on the panel. Right-click applies."] = "Колесо задаёт смещение (%.1f м %s). Сторону меняйте на панели. Правый клик применяет.",
    ["Click a run to offset the whole thing, junction to junction."] = "Кликните по маршруту, чтобы сместить его целиком, от перекрёстка до перекрёстка.",
    ["Click one end of a span to run a track alongside it."] = "Кликните по концу отрезка, чтобы проложить рядом линию.",
    ["Nothing over %.1fm off the ground. Wheel the tolerance down to see more."] = "Нет точек дальше %.1f м от земли. Уменьшите допуск колесом, чтобы увидеть больше.",
    ["%d of %d waypoint(s) off the ground. Right-click re-seats them."] = "Точек не на земле: %d из %d. Правый клик возвращает их на поверхность.",
    ["Click a run to check the whole thing for waypoints off the ground."] = "Кликните по маршруту, чтобы проверить его целиком на точки не на земле.",
    ["Click one end of a span to find waypoints off the ground."] = "Кликните по концу отрезка, чтобы найти точки не на земле.",
    ["Wheel sets tolerance (%.2fm). Right-click straightens the span."] = "Колесо задаёт допуск (%.2f м). Правый клик выпрямляет отрезок.",
    ["Click one end of a span to straighten it."] = "Кликните по концу отрезка, чтобы выпрямить его.",
    ["Wheel sets the count (%d). Right-click applies it."] = "Колесо задаёт число точек (%d). Правый клик применяет.",
    ["Click one end of the span to divide."] = "Кликните по концу отрезка, который нужно разделить.",
    ["Click to make it %s (%s)."] = "Кликните, чтобы сделать: %s (%s).",
    ["this waypoint"] = "эта точка",
    ["Green marks what would be absorbed. Click a point on the OTHER track."] = "Зелёным отмечено то, что будет поглощено. Кликните по точке на ДРУГОЙ линии.",
    ["Click the far end of the span, on the SAME track."] = "Кликните по дальнему концу отрезка, на ТОЙ ЖЕ линии.",
    ["Click one end of the span to merge."] = "Кликните по концу отрезка для объединения.",

    -- junction tool: NEXT guidance
    ["Site locked: %d new, %d rebuilt. Right-click places; left-click moves the lock."] = "Место закреплено: новых %d, перестроено %d. Правый клик ставит; левый клик переносит закрепление.",
    ["Site locked: %d new turn(s). Right-click places; left-click moves the lock."] = "Место закреплено, новых поворотов: %d. Правый клик ставит; левый клик переносит закрепление.",
    ["Site locked, nothing new to place. Right-click unlocks; left-click moves the lock."] = "Место закреплено, ставить нечего. Правый клик снимает закрепление; левый клик переносит его.",
    ["%d turn(s) to lay here. Left-click locks the site."] = "Поворотов к прокладке: %d. Левый клик закрепляет место.",
    ["Point at a crossing and left-click to lock it. Right-click leaves the tool."] = "Наведите на пересечение, левый клик закрепляет его. Правый клик - выход из инструмента.",

    -- junction tool: NEXT guidance (clear mode)
    ["Site locked: will clear %d point(s). Right-click clears; left-click moves the lock."] = "Место закреплено, точек к очистке: %d. Правый клик очищает; левый клик переносит закрепление.",
    ["Site locked, nothing here to clear. Right-click unlocks; left-click moves the lock."] = "Место закреплено, очищать нечего. Правый клик снимает закрепление; левый клик переносит его.",
    ["%d point(s) to clear here. Left-click locks the site."] = "Точек к очистке: %d. Левый клик закрепляет место.",
    ["Site locked: one shared point of farm tracks, %d track(s) to cut off it. Right-click clears; left-click moves the lock."] = "Место закреплено: общая точка полевых дорог, линий к отсоединению: %d. Правый клик очищает; левый клик переносит закрепление.",
    ["One shared point of farm tracks here. Left-click locks the site."] = "Здесь одна общая точка полевых дорог. Левый клик закрепляет место.",
    ["Point at a junction and left-click to lock it. Right-click leaves the tool."] = "Наведите на перекрёсток, левый клик закрепляет его. Правый клик - выход из инструмента.",
    ["Site locked. Right-click clears and builds; left-click moves the lock."] = "Место закреплено. Правый клик очищает и строит; левый клик переносит закрепление.",
    ["Left-click locks this junction; right-click then clears and builds it."] = "Левый клик закрепляет этот перекрёсток; затем правый клик очищает и строит его.",
    ["Site locked: right-click lays the %s %s; left-click moves the lock."] = "Место закреплено: правый клик прокладывает шаблон (%s %s); левый клик переносит закрепление.",
    ["Site locked: the pattern won't fit, so right-click builds nothing. Left-click moves the lock."] = "Место закреплено: шаблон не помещается, правый клик ничего не построит. Левый клик переносит закрепление.",

    -- junction tool: card labels and values
    ["build"] = "построить",
    ["leave through paths"] = "оставить сквозные пути",

    -- the short card (doc 12)
    ["clear + build"] = "очистить + построить",
    ["through roads"] = "сквозные дороги",
    ["kept"] = "оставлены",
    ["cleared"] = "очищены",
    ["shape"] = "форма",
    ["mod"] = "мод",
    ["type"] = "тип",
    ["state"] = "состояние",
    ["will do"] = "сделает",
    ["then"] = "затем",
    ["nothing to clear"] = "нечего очищать",
    ["nothing to clear here"] = "здесь нечего очищать",
    ["nothing - no pattern fits"] = "ничего - шаблон не подходит",
    ["lock it to see if the pattern fits"] = "закрепите, чтобы проверить шаблон",
    ["turns"] = "повороты",
    ["refused"] = "отклонено",
    ["advanced says why"] = "причина - в доп. настройках",
    ["advanced"] = "дополнительно",
    ["show"] = "показать",
    ["hide"] = "скрыть",
    ["pattern won't fit"] = "шаблон не подходит",
    ["turn by turn"] = "по поворотам",
    ["refuse"] = "отказ",
    ["last clear"] = "последняя очистка",
    ["last build"] = "последняя постройка",
    ["no junction here"] = "здесь нет перекрёстка",
    ["no box here"] = "здесь нет рамки",
    ["debug capture"] = "отладочная запись",
    ["approaches found"] = "найдено подъездов",
    ["will clear"] = "очистит",
    ["through points kept"] = "сквозные точки оставлены",
    ["tidy lane ends to"] = "концы полос до",
    ["lane ends to box edge"] = "концы полос к краю рамки",
    ["point at a junction"] = "наведите на перекрёсток",
    ["numbered once it is built"] = "номер появится после постройки",
    ["search radius"] = "радиус поиска",
    ["turn radius"] = "радиус поворота",
    ["road check"] = "проверка дороги",
    ["off (radius only)"] = "выкл (только радиус)",
    ["trim/extend"] = "обрезка/удлинение",
    ["off (clamp at trim)"] = "выкл (стоп у обрезки)",
    ["existing turns"] = "имеющиеся повороты",
    ["keep"] = "оставить",
    ["rebuild"] = "перестроить",
    ["curve"] = "кривая",
    ["obstacles"] = "препятствия",
    ["swept path"] = "габарит проезда",
    ["small rig"] = "малая техника",
    ["big rig"] = "большая техника",
    ["semi"] = "фура",
    ["measured rig"] = "замеренная техника",
    ["must fit"] = "должна пройти",
    ["junction numbers"] = "номера перекрёстков",
    ["not checked"] = "не проверено",
    ["fit"] = "проходит",
    ["trailer cut-in"] = "срезание прицепом",
    ["trailer past corridor"] = "прицеп вне коридора",
    ["corridor"] = "коридор",
    ["clearance"] = "зазор",
    ["approaches"] = "подъезды",
    ["new movements"] = "новые повороты",
    ["rebuilt existing"] = "перестроенные",
    ["old points to clear"] = "старые точки к очистке",
    ["radius used"] = "взятый радиус",
    ["too tight (refused)"] = "слишком круто (отклонено)",
    ["off road (refused)"] = "вне дороги (отклонено)",
    ["no joinable curve"] = "нет кривой для стыка",
    ["skipped as U-turn"] = "пропущен как разворот",
    ["too far apart"] = "слишком далеко",
    ["redundant lane"] = "лишняя полоса",
    ["blocked (refused)"] = "заблокировано (отклонено)",
    ["laid wide"] = "проложен широко",
    ["rig off road (refused)"] = "техника вне дороги (отклонено)",
    ["rig hits obstacle (refused)"] = "техника задевает препятствие (отклонено)",
    ["already there"] = "уже есть",
    ["confidence"] = "уверенность",
    ["point at a crossing"] = "наведите на пересечение",

    -- (keys only the pt-br file has)

    -- header / notes / status / cursor readout

    -- panel section headers

    -- settings-dialog section headers

    -- tool names, lower case (panel buttons)

    -- tool names, capitalised (manual / help page titles, from Help.name)

    -- actions / buttons / setting labels

    -- toggle labels

    -- editable-number labels

    -- toggle option values / name tables

    -- theme preset names

    -- accent names

    -- per-role colour labels (advanced editor)

    -- help / manual chrome

    -- cursor field readout templates (formatted in FlyoverEditor)

    -- Select-mode context menu (headers, actions, the armed popup note)

    -- "NEXT" helper guidance

    -- span pick, shared by every span tool card (2026-11-03)

    -- junction tool: NEXT guidance
    ["%d turn(s) to lay here. Left-click locks the site; wheel = scope."] = "Поворотов к прокладке: %d. Левый клик закрепляет место; колесо = охват.",
    ["Point at a crossing and left-click to lock it. Wheel = scope; right-click leaves the tool."] = "Наведите на пересечение, левый клик закрепляет его. Колесо = охват; правый клик - выход из инструмента.",

    -- junction tool: card labels and values
}

ADFlyoverLocale.SUMMARIES.ru = {
    ["select"] = "Режим по умолчанию. Кликните по объекту, чтобы править его; инструмент не нужен.",
    ["draw"] = "Ставит точки и соединяет их в путь.",
    ["spline"] = "Рисует плавную кривую через любое число точек.",
    ["field loop"] = "Строит проезжий контур вокруг поля под курсором.",
    ["parallel"] = "Прокладывает новую линию параллельно отрезку или маршруту.",
    ["siding"] = "Параллельный отвод, который на обоих концах сплайном возвращается назад.",
    ["road runs"] = "Прокладывает маршруты AutoDrive по дорогам карты и полевым дорогам, где пути ещё нет, и меняет форму уже построенных дорог.",
    ["move"] = "Тянет точку, отрезок, маршрут или выделение - переместить, копировать, отсоединить или сдвинуть вбок.",
    ["smooth"] = "Сглаживает дрожание отрезка или маршрута.",
    ["straighten"] = "Убирает шум с отрезка, сохраняя настоящие изгибы.",
    ["divide"] = "Заново расставляет заданное число точек на отрезке или маршруте.",
    ["ground"] = "Возвращает точки на поверхность под ними.",
    ["convert"] = "Меняет направление и приоритет точки или маршрута одним кликом.",
    ["merge"] = "Сводит две параллельные полосы в одну общую линию.",
    ["junction"] = "Очищает повороты перекрёстка, прокладывает новые или делает и то и другое одним правым кликом.",
    ["name"] = "Даёт точке имя метки на карте.",
    ["delete"] = "Удаляет точку, маршрут или выделение.",
}

ADFlyoverLocale.GENERAL.ru = {
    summary = "Открытие, выход, а также клавиши и управление, которые работают везде.",
    sections = {
        { title = "ОТКРЫТЬ И ВЫЙТИ", lines = {
            "Откройте редактор клавишами левый Alt + V или левый Alt + F (меняются в меню управления) или кнопкой рядом с HUD AutoDrive.",
            "Esc - выход. Любую правку можно отменить.",
            "Только одиночная игра. Правки записываются, когда вы хост.",
        } },
        { title = "КЛАВИШИ", lines = {
            "1-9, 0 - выбрать инструмент (номер показан на кнопке каждого инструмента).",
            "Q - отменить, E - повторить.",
            "H - скрыть / показать плавающую карточку инструмента (она также прячется сама, пока вы тянете).",
            ", и . - затухание инструмента Переместить меньше / больше.",
            "B - вкл / выкл копию в инструменте Переместить.",
            "G - срез по высоте вкл / выкл: вид прямо вниз, крыши и деревья выше вашей техники скрыты.",
            "/ - показать / скрыть эту справку.",
            "R (удерживать) + колесо - вращать то, что перетаскивается (Переместить, во время перетаскивания).",
            "Esc - назад на ОДИН шаг: введённое число, окно, меню (и его выделение), инструмент, выбранный из меню (назад к меню), справка, ожидающее действие, выделение, инструмент - и только потом выход из редактора.",
        } },
        { title = "МЫШЬ И КАМЕРА", lines = {
            "Левый клик - выбрать; тянуть левой кнопкой - переместить (Переместить). Второй клик = отрезок, двойной клик = маршрут, во всех инструментах, которые работают с участком.",
            "Правый клик - применить то, что ожидает (завершить маршрут, проложить линию, подтвердить), или закрыть меню. Если ничего не ожидает, ещё один правый клик чуть позже убирает инструмент.",
            "Средняя кнопка мыши - вращать камеру. WASD двигают её.",
            "Колесо мыши - приближение камеры или изменение числа под курсором.",
            "Ctrl - добавить в выделение / убрать из него, отдельно или поверх фигуры ниже. В Сгладить, Выпрямить, Разделить, Параллель и Объединить выделение должно оставаться одним связным маршрутом.",
            "Alt+тянуть - рамка, Shift+тянуть - круг, Alt+Shift+тянуть - от руки, Пробел+тянуть+клик - повёрнутая рамка.",
        } },
        { title = "МЕНЮ", lines = {
            "Клик по сети открывает меню для точки, отрезка, маршрута или выделения. Оно открывается в стороне от того, с чем работает, и его можно тянуть за заголовок.",
        } },
        { title = "КАРТОЧКА ИНСТРУМЕНТА", lines = {
            "Плавающая карточка содержит настройки активного инструмента: переключатели подсвечены, когда включены, варианты стоят рядом, числа можно менять кнопками, колесом или вводом. Параметры, которые сейчас неприменимы, серые.",
            "Если инструмент выбран из меню, карточка открывается на месте меню. Она отходит в сторону, когда закрыла бы вашу работу, а иначе остаётся там, куда вы её перетащили (за полосу заголовка).",
            "Прикрепить (на заголовке или в окне настроек) держит её точно на месте, всегда.",
            "H скрывает и показывает её; она также прячется сама, пока вы тянете точку.",
        } },
        { title = "ЧИСЛОВЫЕ ПОЛЯ", lines = {
            "Любое число на панели меняется тремя способами: кнопки - / +, колесо над ним или клик по значению и ввод с клавиатуры.",
        } },
        { title = "НАСТРОЙКИ И ЦВЕТА", lines = {
            "В разделе НАСТРОЙКИ на панели есть масштаб UI, тема и акцент; тяните правый нижний угол панели, чтобы изменить её размер. \"ещё настройки...\" (или шестерёнка) открывает окно: толщина линий, цвета по ролям, прикрепление карточки, кнопка запуска и отладочный лог.",
            "Всё действует сразу и сохраняется само. Консольная команда FlyoverResetTheme сбрасывает цвета и масштаб, если из-за своего цвета панель стало трудно читать.",
        } },
    },
}

ADFlyoverLocale.HELP.ru = {
    ["select"] = {
        what = {
            "В режиме выбора вы работаете с тем, что уже есть. Клик по сети открывает небольшое меню действий для того, по чему вы кликнули - точки, отрезка или целого маршрута, - а выделение открывает меню для всего набора, так что большинству правок инструмент вообще не нужен. Меню открывается в стороне от того, с чем работает, и его можно тянуть за заголовок.",
        },
        how = {
            "Клик по точке: её меню ТОЧКА (назвать, переместить, соединить, сплайн, одно-/двусторонняя, основная/второстепенная, удалить).",
            "Клик по второй точке: ОТРЕЗОК между ними. Двойной клик по точке: весь МАРШРУТ.",
            "Alt+тянуть - рамка, Shift+тянуть - круг, Alt+Shift+тянуть - от руки, Пробел+тянуть+клик - повёрнутая рамка, или Ctrl-клик по точкам по одной - так создаётся ВЫДЕЛЕНИЕ; его меню действует на весь набор. Обычный клик, а за ним Ctrl-клики сохраняют первую точку; если осталась одна точка, это снова точка.",
            "Инструмент, выбранный из меню, открывает свою карточку на месте меню; Esc возвращает к меню. Для выпрямить, сгладить, разделить, опустить и параллель применяет правый клик.",
            "Esc закрывает меню и сбрасывает выделение; правый клик только закрывает меню.",
        },
        controls = {
            "Меню точки: назвать, переместить, соединить, сплайн, сделать односторонней или двусторонней, сделать основной или второстепенной, удалить точку.",
            "Меню отрезка / маршрута: переместить, выпрямить, сгладить, разделить, опустить (+ параллель на маршруте), сделать односторонней или двусторонней, развернуть направление, сделать основной или второстепенной, удалить.",
            "Меню выделения: переместить, очистить, сделать односторонней или двусторонней, развернуть направление, сделать основной или второстепенной, удалить выделение. Изменения касаются только связей МЕЖДУ выделенными точками.",
            "Кнопки изменения: каждая предлагает противоположное тому, что есть сейчас, и меняется после клика; при смеси предлагаются обе; если между точками нет связей, кнопок направления нет. На точке или отрезке односторонняя продолжается по дороге за концами.",
        },
    },
    ["draw"] = {
        what = {
            "Рисовать ставит новые точки по одному клику и соединяет каждую с предыдущей, так что путь растёт по ходу. Это основной способ строить линию, которая не выводится из уже имеющейся формы.",
        },
        how = {
            "Кликните по пустой земле, чтобы поставить точку; каждая новая соединяется с предыдущей.",
            "Кликните по существующей точке, чтобы рисовать ОТ неё и вплести новый маршрут в сеть. Пока маршрут рисуется, клик по точке связывает с ней - или убирает связь, если она уже есть.",
            "Правый клик завершает текущий маршрут, и следующий клик начинает новый.",
        },
        controls = {
            "движение: односторонняя, двусторонняя или задний ход (дорога, по которой техника едет задним ходом).",
            "приоритет: основная или второстепенная (второстепенная показана как дорога с уступкой).",
            "привязка к: поверхность или рельеф - на чём стоят новые точки.",
        },
    },
    ["spline"] = {
        what = {
            "Сплайн прокладывает плавную кривую через каждую точку, по которой вы кликнули, - для широких изгибов, которые техника проходит на скорости. Живой предпросмотр показывает кривую и точки, которые она проложит, до подтверждения. Конец, кликнутый на точке, примыкает там к дороге и следует её направлению; конец на голой земле получает новую точку. Если действие стоит на \"edit placed\", клик по уже проложенному маршруту так же берёт его для изменения формы.",
        },
        how = {
            "Кликайте точки по порядку - на земле или прямо на существующей точке, чтобы примкнуть там к дороге. Два конца достают дальше: первый клик примыкает к точке в пределах примерно 1,5 м (сперва к концу полосы), а при правом клике последняя точка так близко от существующей точки переходит на неё и примыкает - но никогда не к началу самого сплайна. Средние точки привязываются, только если стоят прямо на точке. Удерживайте Alt, чтобы ставить точку без привязки. Значок под мышью показывает, что сделает клик: жёлтый - примкнуть к точке, белый - голая земля, зелёный - вставить в линию.",
            "Клик по кривой вставляет туда точку. Перетащите точку, чтобы сдвинуть её. Ctrl-клик по точке убирает её.",
            "Правый клик прокладывает кривую одним шагом отмены; Esc отбрасывает её.",
            "Чтобы изменить форму уже проложенного маршрута, поставьте действие на \"edit placed\" и кликните по маршруту: его форма становится точками, которые можно тянуть, добавлять (клик по кривой) или убирать (Ctrl-клик). Два его конца остаются на месте, так как там сходятся другие дороги. Правый клик прокладывает его заново, сохраняя направление, одно- или двустороннее движение и приоритет; одна отмена возвращает всё назад.",
        },
        controls = {
            "действие: \"new\" прокладывает новый сплайн; \"edit placed\" меняет форму уже проложенного маршрута (участка между двумя перекрёстками).",
            "тип кривой: многоточечная - эта кривая; AutoDrive - старый сплайн по двум точкам (кликните по двум точкам, колесо - кривизна).",
            "шаг: расстояние между проложенными точками, в метрах.",
            "направление начала / конца: развернуть, в какую сторону по дороге уходит или приходит примкнувший конец.",
            "движение / приоритет: как в Рисовать - односторонняя, двусторонняя или задний ход (дорога AutoDrive для заднего хода, по ней техника едет задом) и основная/второстепенная.",
        },
    },
    ["field loop"] = {
        what = {
            "Контур поля строит полный путь (двусторонний и второстепенный, если в карточке не задано иначе), который идёт сразу за границей поля, сглажен до радиуса поворота и отодвинут внутрь вокруг деревьев на пути. Он остаётся со стороны поля от забора (внутри очертания поля, где забор стоит внутри него) и уменьшает свой отступ, чтобы не задеть соседний контур поля. Это отдельная петля - без меток на карте и без связи с остальной сетью, - так что подключите её потом через Рисовать или редактор.",
        },
        how = {
            "Кликните внутри поля, которое нужно обвести. Граница поля считывается, и контур прокладывается сразу.",
            "Потом вплетите контур в свою сеть, если он должен быть с ней связан.",
        },
        controls = {
            "приоритет: основная или второстепенная (по умолчанию).",
            "линия: по часовой, против часовой или двусторонняя (по умолчанию).",
            "отступ: насколько дальше границы идёт контур.",
            "зазор до препятствий: на каком расстоянии контур держится от деревьев, столбов, заборов и зданий, прежде чем объехать их.",
            "радиус поворота: самый крутой поворот, который может сделать контур, от 2 до 20 м. При очень малых значениях острый угол поля может выглядеть как излом.",
            "высота техники: для какой высоты машины проверка деревьев оставляет проезд.",
            "своё поле: включено по умолчанию; находит и землю, вспаханную так, чтобы соединить два отдельных поля карты в одно, а не только поле, заданное картой. Выключите, чтобы искать только поля карты, если поле в вашем сохранении читается неверно.",
            "поле Courseplay: видно только при установленном Courseplay. Включено по умолчанию; если курсор внутри одного из ваших своих полей Courseplay, контур идёт по этому очертанию. Карточка показывает, какую границу взял последний контур.",
            "обход препятствий: включено по умолчанию; отодвигает контур от деревьев, столбов, заборов и зданий, а не прокладывает его сквозь них. Выключите, чтобы взять смещённую границу как есть, если проверка препятствий всё время находит то, что на самом деле не мешает.",
            "без островков: включено по умолчанию; карта может вырезать из поля участок со столбом или деревьями через прорезь в очертании. Тогда контур идёт вокруг поля, а не заходит в каждый такой участок. Выключите, чтобы идти по очертанию так, как его рисует карта.",
            "зазор склейки: насколько далеко автоматически искать другой отдельный кусок того же поля, если его разделяет проезд, и включить его в тот же контур. 0 (по умолчанию) никогда не выходит за кликнутое поле. Увеличивайте только для поля, разделённого проездом; уменьшите, если контур вдруг тянется через настоящую дорогу в чужое поле. Два поля, которые касаются без всякого зазора, всё равно считаются одним полем.",
        },
    },
    ["parallel"] = {
        what = {
            "Параллель копирует отрезок или маршрут вбок на заданное расстояние как вторую линию рядом - полосу для обгона или обратный путь.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Сторона следует за курсором в момент выбора отрезка; её можно сменить в карточке.",
            "Задайте расстояние (ввод, кнопки или колесо), затем правый клик прокладывает линию.",
        },
        controls = {
            "сторона: у односторонней линии - слева / справа по ходу движения. У двусторонней - слева / справа или сверху / снизу, как она лежит на экране; слова следуют за камерой.",
            "поток: рядом с односторонней дорогой новая линия идёт ПОПУТНО или ВСТРЕЧНО как обратная полоса. Серый на двусторонней дороге, где это неважно.",
            "выбор: отрезок / маршрут - что выбрано; клик фиксирует тип.",
            "расстояние: насколько в сторону стоит новая линия.",
        },
    },
    ["siding"] = {
        what = {
            "Разъезд одним действием ставит короткий параллельный участок рядом с маршрутом и на обоих концах заводит его кривой обратно в маршрут - как карман или разъезд для встречных.",
        },
        how = {
            "Кликните по точке маршрута там, где должен быть разъезд - клик задаёт его середину (он сдвигается, если слишком близко к концу), а сторона следует за курсором.",
            "Задайте смещение и длину (колесо меняет длину), затем правый клик прокладывает разъезд.",
        },
        controls = {
            "сторона: как в Параллель - слева / справа по ходу на односторонней линии, по экрану на двусторонней.",
            "смещение: насколько в сторону стоит разъезд.",
            "длина (колесо): длина параллельного участка.",
        },
    },
    ["road runs"] = {
        what = {
            "\"Road runs\" (по дорогам) считывает покраску земли вокруг мыши - асфальт и бетон, гравий, грунтовые дороги - и подсвечивает дороги, на которых ещё нет пути AutoDrive. Клик ведёт дорогу дальше через перекрёстки, где она идёт прямо, и останавливается на T-образных перекрёстках, настоящих концах и уже имеющихся путях. Прокладываются выбранные вами полосы: односторонняя, одна двусторонняя линия или две полосы с правосторонним движением. У развилок путь кончается чуть раньше, чтобы инструмент перекрёсток их достроил; полевая дорога, выходящая на дорогу, доходит прямо до асфальта. Мосты и рампы находятся по дорожным моделям игры. Уже построенную дорогу можно менять ручками, в том числе сквозь её перекрёстки, и примыкающие дороги следуют за ней.",
        },
        how = {
            "Наведите на дорогу: она подсвечивается, с предпросмотром полос. Клик выбирает её; двойной клик ведёт её дальше через развилки.",
            "Для односторонней дороги кликайте по той стороне, по которой вы бы ехали (правой).",
            "Кликните по выбранной дороге, чтобы выделить её: тяните ручку, чтобы изменить форму, клик по линии добавляет ручку, Ctrl-клик по ручке убирает её (у маршрута их остаётся две). Конец, перетащенный на точку, примыкает к ней (удерживайте Alt - без привязки).",
            "Правый клик строит всё выбранное. Одна отмена возвращает всё назад.",
            "Кликните по уже построенной дороге, чтобы так же изменить её форму. Дорога из двух полос меняется по середине, обе полосы вместе. Точки перекрёстков двигаются вместе с ней; короткие повороты изгибаются, а боковые дороги плавно встают на место. Правый клик применяет, одним шагом отмены.",
        },
        controls = {
            "\"lay as\": авто (две полосы на мощёных дорогах, одна двусторонняя линия на грунтовках), односторонняя, двусторонняя или две полосы.",
            "приоритет: основная или второстепенная, как в Рисовать.",
            "\"roads to find\": мощёные, гравий и грунт - выключите вид, чтобы он больше не подсвечивался.",
            "\"lane gap\": \"from road\" - по ширине дороги; \"set\" - введите своё значение.",
            "\"through junctions\": при изменении построенной дороги - вести выделение дальше через её перекрёстки (вкл) или брать только маршрут между двумя перекрёстками (выкл).",
            "окно настроек: \"light up\" (\"under mouse\" или \"all nearby\"), \"side check\" (\"bridges\" или \"everywhere\"), \"rig width\" (3,0 м) и \"fork gap\" (7,5 м).",
        },
    },
    ["move"] = {
        what = {
            "Переместить перетаскивает точки на новое место и ставит их там на настоящую землю. КЛИК выбирает, что двигать (точку, отрезок, маршрут), ПЕРЕТАСКИВАНИЕ двигает это, так что выбор и перемещение - те же жесты, что и везде. Затухание решает, будет ли сдвиг плавно сходить на нет или пойдёт одним жёстким куском. Копия оставляет оригиналы и двигает новую копию; отсоединить отрезает перемещаемый кусок. Действие СМЕЩЕНИЕ сдвигает отрезок или маршрут вбок на месте, а не двигает его свободно.",
        },
        how = {
            "Нажмите на точку и тяните, чтобы переместить её. Отпустите, чтобы поставить.",
            "Клик (без перетаскивания) вместо этого выбирает: точку; вторая точка - ОТРЕЗОК между ними; двойной клик - весь МАРШРУТ. Затем тяните любую точку выбора, чтобы переместить всё. Если тянуть точку вне выбора, двигается только она.",
            "Кликайте дальше за дальним концом отрезка, чтобы продлить его, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" подсвечивает то, что выбрано. Клик по типу фиксирует его: маршрут - весь маршрут двигается от одного захвата, точка - отрезки не создаются. Повторный клик снимает фиксацию.",
            "Выделение (рамка, круг, от руки, повёрнутая рамка, Ctrl-клик) главнее: возьмите любую выделенную точку, чтобы переместить весь набор. Один связный маршрут точек считается отрезком; разрозненный набор двигается жёстко.",
            "Затухание: для одной точки сдвиг расходится по линии на величину затухания (колесо, кнопки, ввод или , и .). Для отрезка, маршрута или выделения в виде маршрута сдвиг сходит от взятой точки до нуля на его двух концах - задавать ничего не нужно.",
            "Копия (B): если включить до захвата, вы вытягиваете новую копию, а оригинал остаётся; если включить посреди перетаскивания, оригинал сразу встаёт на место, а копия едет дальше; если включить сразу после того, как отпустили, этот сдвиг становится копией.",
            "Действие СМЕЩЕНИЕ (выбран отрезок или маршрут): расстояние курсора от цепочки сдвигает её вбок; отпустите, подстройте колесом или вводом числа, правый клик завершает. Копия и отсоединить работают и здесь.",
            "Удерживайте R и крутите колесо ВО ВРЕМЯ перетаскивания, чтобы вращать то, что двигается, вокруг взятой точки или центра.",
            "Неприменимые параметры серые: затухание и отсоединить исключают друг друга, затухание смещения и отсоединить тоже, а отсоединить серое, когда к куску ничего не присоединено.",
        },
        controls = {
            "выбор: точка / отрезок / маршрут - показывает, что выбрал клик, и фиксирует тип.",
            "действие: переместить (свободно) или смещение (сдвиг вбок; нужен отрезок или маршрут).",
            "затухание: плавно или жёстко. Для одной точки дальность сдвига - это величина затухания.",
            "автостыковка: при отпускании соединяет свободный конец с тем, рядом с чем он лёг.",
            "копия (b) / отсоединить: оставить копию / отрезать перемещённый кусок.",
            "затухание смещения: (смещение) сдвиг плавно сходит к концам цепочки.",
            "центр вращения: точка клика или центр, для R+колесо.",
            "привязка к: рельеф или поверхность для поставленных точек.",
        },
    },
    ["smooth"] = {
        what = {
            "Сгладить убирает мелкие изломы на участке, чтобы проезд не дёргался. Выровнять подтягивает имеющиеся точки в линию (перекрёстки и метки остаются); перестроить прокладывает участок заново точно по выбранному пути: точки не дальше макс. шага друг от друга, на кривых гуще.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Или Ctrl-клик по точкам по одной - они должны оставаться одним связным маршрутом; обычный клик после этого сбрасывает их и начинает новый выбор.",
            "Задайте режим и силу / шаг, затем правый клик применяет.",
        },
        controls = {
            "режим: выровнять (сдвиг точек) или перестроить (новый шаг).",
            "сила: насколько сильно тянет выровнять.",
            "макс. шаг: самый большой промежуток при перестройке; на кривых точки ближе.",
        },
    },
    ["straighten"] = {
        what = {
            "Выпрямить убирает блуждающие мелочи, но сохраняет настоящие углы, затем расставляет то же число точек ровно по более прямой линии. Перекрёстки, метки и концы остаются; каждый участок между ними выпрямляется по выбранному пути.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Или Ctrl-клик по точкам по одной (один связный маршрут).",
            "Задайте допуск - чем больше, тем прямее, - затем правый клик применяет.",
        },
        controls = {
            "допуск: насколько далеко колебание может уходить от прямой и всё равно быть выпрямлено.",
        },
    },
    ["divide"] = {
        what = {
            "Разделить расставляет заданное число точек равномерно по расстоянию вдоль участка, по выбранному пути, а перекрёстки и метки остаются на месте.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Или Ctrl-клик по точкам по одной (один связный маршрут).",
            "Задайте число точек, затем правый клик применяет.",
        },
        controls = {
            "точки: сколько точек между концами (сначала столько, сколько есть сейчас).",
        },
    },
    ["ground"] = {
        what = {
            "Опустить опускает (или поднимает) точки, которые дальше допуска от земли, и исправляет висящие или закопанные точки. При привязке к = поверхность точка, уже стоящая на поставленной рампе или настиле моста, остаётся на месте.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Или выделите точки - рамка, круг, Ctrl-клик - связанные или нет; Опустить проверяет каждую отдельно.",
            "Задайте допуск; найденные точки не на земле отмечаются. Правый клик возвращает их на поверхность.",
        },
        controls = {
            "выбор: отрезок / маршрут / выделение.",
            "уровень: ставить на линию отрезка или на верх поверхности. Серый при привязке к рельефу.",
            "привязка к: рельеф или любая поверхность, которая там есть (дороги, настилы).",
            "допуск: насколько точка может отстоять от поверхности, прежде чем её сдвинут.",
        },
    },
    ["convert"] = {
        what = {
            "Изменить переписывает уже существующие связи. Задайте в карточке нужное направление И приоритет; один клик применяет оба, одним шагом отмены.",
        },
        how = {
            "Задайте в карточке направление и приоритет, а также применять к одной точке или ко всему маршруту.",
            "Кликните по точке или маршруту.",
        },
        controls = {
            "направление: двусторонняя, односторонняя, наоборот (разворачивает одностороннюю; задний ход остаётся задним ходом) или задний ход (дорога AutoDrive для заднего хода, по ней едут задом).",
            "приоритет: основная или второстепенная (дорога с уступкой).",
            "применить к: одна точка или весь маршрут.",
        },
    },
    ["merge"] = {
        what = {
            "Объединить нужен там, где две отдельно записанные линии идут рядом - два направления дороги или полоса, записанная дважды, - и вы хотите сделать из них одну. Выберите участок на одной линии, затем кликните по другой: другая линия вливается, а выбранный участок сдвигается в середину и становится двусторонним.",
        },
        how = {
            "Выберите участок как обычно: клик по одному концу, затем по другому - ОТРЕЗОК, или двойной клик - весь МАРШРУТ между перекрёстками. На петле два клика берут более короткий путь.",
            "Кликайте дальше за дальним концом, чтобы продлить выбор; он идёт по линии, и по петле тоже. Первый клик остаётся на месте: кликните по нему, затем туда, куда его поставить, чтобы перенести. После двойного клика по маршруту клик переносит ближний конец.",
            "Строка \"выбор\" показывает, что вы выбрали; клик по типу фиксирует его (остальные тускнеют), повторный клик снимает фиксацию.",
            "Две точки, связанные только длинным путём в обход (с линии через перекрёсток и обратно), отклоняются.",
            "Зелёным отмечено то, что будет поглощено. Кликните по ДРУГОЙ линии, чтобы объединить, - или правый клик, если рядом только одна линия.",
            "Чтобы что-то объединилось, две линии должны быть друг от друга не дальше расстояния объединения.",
        },
        controls = {
            "расст. объединения: на каком расстоянии друг от друга могут быть две линии, чтобы всё равно объединиться.",
            "расхождение: насколько они могут разойтись вдоль участка, прежде чем объединение там остановится.",
            "привязка к: рельеф или оставить объединённые точки на поверхности моста / рампы.",
        },
    },
    ["junction"] = {
        what = {
            "Инструмент перекрёсток работает с одним перекрёстком за раз. Очистить убирает старые связи поворотов внутри перекрёстка и обрезает полосы до чистых концов; построить прокладывает новые повороты - собственный шаблон мода X или T, где он подходит ко всем дорогам, а где не подходит - по поворотам (или ничего, как сказано в доп. настройке). Очистить + построить делает и то и другое одним шагом отмены. Перекрёстки пронумерованы на карте, и номера хранятся в сохранении игры. Это BETA: сейчас хорошо получаются простые X- и T-перекрёстки дорог; двусторонние полевые дороги, Y-образные и косые перекрёстки ещё впереди. Выключите его в окне настроек (раздел BETA), и его кнопка исчезнет.",
        },
        how = {
            "Наведите на перекрёсток: карточка показывает, какой это и какого типа. Левый клик закрепляет его.",
            "Выберите действие в карточке: очистить, построить или очистить + построить.",
            "Правый клик выполняет. Одна отмена возвращает всё назад.",
            "Левый клик в другом месте переносит закрепление на другой перекрёсток. Правый клик, когда делать нечего, снимает закрепление; Esc убирает инструмент.",
        },
        controls = {
            "действие: очистить, построить или очистить + построить.",
            "сквозные дороги: при очистке - оставлены (дороги насквозь остаются) или тоже очищены.",
            "форма: при постройке - мод (собственный X или T мода) или сгладить (более круглые повороты).",
            "должна пройти: техника, под которую должен подходить каждый новый поворот.",
            "дополнительно: радиусы и проверки, на которых держится постройка; по умолчанию закрыто.",
        },
    },
    ["name"] = {
        what = {
            "Назвать даёт точке имя, и она становится именованной целью/меткой на карте - так же, как называются цели AutoDrive.",
        },
        how = {
            "Кликните по точке, которую хотите назвать.",
            "Введите имя в открывшемся окне и подтвердите.",
        },
        controls = {
            "окно имени: стандартное окно ввода текста игры, открывается по клику.",
        },
    },
    ["delete"] = {
        what = {
            "Удалить убирает точки и связи через них - одну точку или целый маршрут между перекрёстками за клик, или всё выделенное.",
        },
        how = {
            "Кликните по точке: она (или её маршрут, как задано в карточке) удаляется.",
            "При выделении левый клик ничего не делает - правый клик удаляет выделение, Esc очищает его.",
            "Всё можно отменить (Q).",
        },
        controls = {
            "удаляет: одну точку или весь маршрут. Серое, пока есть выделение.",
        },
    },
}
