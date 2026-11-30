--[[
French (language code "fr"; Canadian French "fc" uses it too) for the Flyover Editor.

DRAFT - machine-assisted first pass, waiting for review by a native speaker. See translations/README.md.

Every key is the exact English text the editor shows, so each line reads  ["English"] = "Français".
Nothing else needs wiring: a missing entry just shows the English. Keep %d / %s / %.1f markers exactly as
they are, and keep labels short - the panel is narrow. The tables mirror Locale.lua's German ones.
]]

ADFlyoverLocale.STRINGS.fr = {

    -- header / notes / status / cursor readout
    ["FLYOVER EDITOR"] = "ÉDITEUR FLYOVER",
    ["Standard AutoDrive editing suspended"] = "Édition AutoDrive standard suspendue",
    ["tool card hidden - press H or the button to show"] = "carte d'outil masquée - H ou le bouton pour l'afficher",
    ["under cursor"] = "sous le curseur",
    ["selected %d   undo %d   placed %d"] = "sélection %d   annulations %d   posés %d",

    -- panel section headers
    ["MODE"] = "MODE",
    ["CREATE"] = "CRÉER",
    ["SHAPE"] = "FORME",
    ["CONNECT"] = "RELIER",
    ["UTILITY"] = "OUTILS",
    ["ACTIONS"] = "ACTIONS",
    ["SETTINGS"] = "PARAMÈTRES",
    ["COLOUR OVERRIDE"] = "COULEUR FORCÉE",
    ["NEW CONNECTIONS"] = "NOUVELLES LIAISONS",
    ["THIS TOOL"] = "CET OUTIL",
    ["NEXT"] = "ÉTAPE SUIVANTE",

    -- settings-dialog section headers
    ["DISPLAY"] = "AFFICHAGE",
    ["THEME"] = "THÈME",
    ["ADVANCED - PER-ROLE COLOUR"] = "AVANCÉ - COULEUR PAR RÔLE",

    -- tool names, lower case (panel buttons)
    ["select"] = "sélection",
    ["draw"] = "dessiner",
    ["spline"] = "spline",
    ["field loop"] = "tour de champ",
    ["parallel"] = "parallèle",
    ["siding"] = "évitement",
    ["move"] = "déplacer",
    ["smooth"] = "lisser",
    ["straighten"] = "redresser",
    ["divide"] = "diviser",
    ["ground"] = "reposer",
    ["convert"] = "convertir",
    ["merge"] = "fusionner",
    ["junction"] = "carrefour",
    ["junction BETA"] = "carrefour BETA",
    ["name"] = "nommer",
    ["delete"] = "supprimer",

    -- tool names, capitalised (manual / help page titles, from Help.name)
    ["Select"] = "Sélection",
    ["Draw"] = "Dessiner",
    ["Spline"] = "Spline",
    ["Field loop"] = "Tour de champ",
    ["Parallel"] = "Parallèle",
    ["Siding"] = "Évitement",
    ["Move"] = "Déplacer",
    ["Smooth"] = "Lisser",
    ["Straighten"] = "Redresser",
    ["Divide"] = "Diviser",
    ["Ground"] = "Reposer",
    ["Convert"] = "Convertir",
    ["Merge"] = "Fusionner",
    ["Junction"] = "Carrefour",
    ["Name"] = "Nommer",
    ["Delete"] = "Supprimer",

    -- actions / buttons / setting labels
    ["undo"] = "annuler",
    ["redo"] = "rétablir",
    ["settings"] = "paramètres",
    ["show tool card"] = "afficher la carte d'outil",
    ["hide tool card"] = "masquer la carte d'outil",
    ["reset to default"] = "réinitialiser",
    ["more settings..."] = "plus de paramètres...",
    ["clear this colour"] = "effacer cette couleur",
    ["reset all to default"] = "tout réinitialiser",
    ["close"] = "fermer",
    ["open"] = "ouvert",
    ["advanced colours"] = "couleurs avancées",
    ["shown"] = "visible",
    ["hidden"] = "masqué",
    ["ui scale"] = "taille UI",
    ["line weight"] = "épaisseur trait",
    ["theme"] = "thème",
    ["accent"] = "accent",
    ["edit"] = "modifier",
    ["role"] = "rôle",
    ["current"] = "actuel",
    ["current (custom)"] = "actuel (perso)",
    ["click / scroll / +- to change - saved automatically"] = "clic / molette / +- pour changer - enregistré auto",
    ["changes apply live and save automatically  -  Esc to close"] = "appliqué en direct, enregistré auto  -  Échap pour fermer",

    -- toggle labels
    ["direction"] = "sens",
    ["priority"] = "priorité",
    ["side"] = "côté",
    ["covers"] = "couvre",
    ["snap to"] = "accrocher à",
    ["mode"] = "mode",
    ["level"] = "niveau",
    ["off the ground"] = "hors sol",
    ["make it"] = "passer en",
    ["scope"] = "portée",
    ["applies to"] = "s'applique à",
    ["tool card"] = "carte d'outil",
    ["camera through buildings"] = "caméra dans bâtiments",
    ["on: the camera flies under roofs, to place points inside sheds"] = "oui: la caméra passe sous les toits, pour poser des points dans les hangars",
    ["height slice (G)"] = "coupe en hauteur (G)",
    ["slice height on foot"] = "hauteur de coupe à pied",
    ["slice: looks straight down and hides roofs and trees over your vehicle's height"] = "coupe: vue d'en haut, masque toits et arbres plus hauts que le véhicule",
    ["pin"] = "épingler",
    ["picked side"] = "côté choisi",
    ["up"] = "haut",
    ["selection"] = "sélection",
    ["other way"] = "autre sens",
    ["reverse-way"] = "marche arrière",
    ["action"] = "action",
    ["offset needs a run or span pick"] = "décalage: choisir un parcours ou tronçon",
    ["other way flips a one-way; reverse-way = vehicles back along it"] = "autre sens inverse un sens unique; marche arrière = les véhicules y reculent",
    ["OPTIONS"] = "OPTIONS",
    ["Those two points are only joined the long way round - pick points on the same stretch of track."] = "Ces deux points ne sont reliés que par un long détour - choisir des points sur le même bout de tracé.",
    ["That point is only joined to the span the long way round - the span was not changed."] = "Ce point n'est relié au tronçon que par un long détour - le tronçon n'a pas changé.",
    ["selection  %d pts"] = "sélection  %d pts",
    ["clear"] = "effacer",
    ["delete selection"] = "suppr. sélection",
    ["That would break the selection in two - for this tool a Ctrl selection has to be one connected run."] = "Cela couperait la sélection en deux - pour cet outil, une sélection Ctrl doit être un seul parcours relié.",
    ["Green marks what would be absorbed. Click the OTHER track to merge (right-click if it is the only one)."] = "Le vert montre ce qui serait absorbé. Cliquer sur l'AUTRE tracé pour fusionner (clic droit s'il est le seul).",
    ["Click one end of the span to merge, or double-click for the whole run."] = "Cliquer sur un bout du tronçon à fusionner, ou double-clic pour tout le parcours.",
    ["click = point, 2nd click = span, double-click = run"] = "clic = point, 2e clic = tronçon, double-clic = parcours",
    ["offset needs a picked run or span"] = "décalage: choisir un parcours ou tronçon",
    ["a scattered selection moves rigidly - no falloff"] = "une sélection dispersée bouge d'un bloc - sans atténuation",
    ["selection is one run - falloff tapers to its ends"] = "la sélection est un parcours - l'atténuation diminue vers ses bouts",
    ["No clear run through here - it is a junction, or a loop that leaves and returns to one junction. Click the two ends of the part you want instead."] = "Pas de parcours net ici - c'est un carrefour, ou une boucle qui part d'un carrefour et y revient. Cliquer plutôt sur les deux bouts de la partie voulue.",
    ["Those two points are not connected, so they are not two ends of one span."] = "Ces deux points ne sont pas reliés, ce ne sont donc pas les deux bouts d'un tronçon.",
    ["That point is not connected to the other end, so the span was not changed."] = "Ce point n'est pas relié à l'autre bout, le tronçon n'a donc pas changé.",
    ["same way"] = "même sens",
    ["opposite"] = "opposé",
    ["(only matters beside a one-way track)"] = "(compte seulement à côté d'un sens unique)",
    ["spline direction"] = "sens de la spline",
    ["curve by"] = "courbe par",
    ["multi-point"] = "multi-points",
    ["spacing"] = "espacement",
    ["start heading"] = "cap de départ",
    ["end heading"] = "cap d'arrivée",
    ["waypoints"] = "points",
    ["as clicked"] = "comme cliqué",
    ["traffic"] = "circulation",
    ["reversed builds the curve from the far end"] = "inversé construit la courbe depuis l'autre bout",
    ["(shape, and on one-way the way it runs)"] = "(forme, et en sens unique le sens de marche)",
    ["reverse-way = a road vehicles back along"] = "marche arrière = route où les véhicules reculent",
    ["2 clicks = span, double-click = run, or select points"] = "2 clics = tronçon, double-clic = parcours, ou sélectionner des points",
    ["Click a span or double-click a run, or select points (box, circle, Ctrl-click) - connected or not - to find waypoints off the ground."] = "Cliquer un tronçon ou double-cliquer un parcours, ou sélectionner des points (cadre, cercle, Ctrl-clic) - reliés ou non - pour trouver les points hors sol.",
    ["Click one end of a span to run a track alongside it, or double-click for the whole run."] = "Cliquer sur un bout d'un tronçon pour poser un tracé à côté, ou double-clic pour tout le parcours.",
    ["2 clicks = span, double-click = run"] = "2 clics = tronçon, double-clic = parcours",
    ["Click one end of a span to find waypoints off the ground, or double-click for the whole run."] = "Cliquer sur un bout d'un tronçon pour trouver les points hors sol, ou double-clic pour tout le parcours.",
    ["Click one end of a span to straighten it, or double-click for the whole run."] = "Cliquer sur un bout d'un tronçon pour le redresser, ou double-clic pour tout le parcours.",
    ["down"] = "bas",
    ["other side"] = "autre côté",
    ["relax"] = "assouplir",
    ["clockwise"] = "horaire",
    ["counter-clockwise"] = "anti-horaire",
    ["pivot"] = "pivot",
    ["track"] = "tracé",
    ["FOLLOW"] = "SUIVRE",
    ["OFFSET"] = "DÉCALAGE",
    ["COPY AND BREAK"] = "COPIER ET DÉTACHER",
    ["ROTATE"] = "ROTATION",
    ["HOOKUP"] = "RACCORD",
    ["pinned"] = "épinglé",
    ["stays put"] = "reste en place",
    ["follows work"] = "suit le travail",
    ["removes"] = "supprime",
    ["flow"] = "flux",
    ["endpoints (shape)"] = "bouts (forme)",
    ["end tangent"] = "tangente arrivée",
    ["start tangent"] = "tangente départ",
    ["curvature (wheel)"] = "courbure (molette)",
    ["strength"] = "force",
    ["tolerance"] = "tolérance",
    ["points"] = "points",
    ["distance"] = "distance",
    ["picks"] = "choix",
    ["falloff"] = "atténuation",
    ["copy (b)"] = "copie (b)",
    ["disconnect"] = "détacher",
    ["auto-hookup"] = "raccord auto",
    ["rotate pivot"] = "pivot rotation",
    ["offset falloff"] = "atténuation décal.",
    ["detect custom field"] = "détecter champ perso",
    ["Courseplay field"] = "champ Courseplay",
    ["leave out islands"] = "ignorer les îlots",
    ["avoid obstacles"] = "éviter obstacles",
    ["combo gap"] = "écart de jonction",

    -- editable-number labels
    ["offset"] = "décalage",
    ["length"] = "longueur",
    ["margin"] = "marge",
    ["obstacle clearance"] = "distance obstacles",
    ["turning radius"] = "rayon de braquage",
    ["vehicle height"] = "hauteur véhicule",
    ["max spacing"] = "espacement max",
    ["merge distance"] = "distance fusion",
    ["divergence"] = "divergence",
    ["falloff along track"] = "atténuation le long",

    -- toggle option values / name tables
    ["primary"] = "principale",
    ["secondary"] = "secondaire",
    ["one-way"] = "sens unique",
    ["two-way"] = "double sens",
    ["reverse"] = "inverse",
    ["reversed"] = "inversé",
    ["left"] = "gauche",
    ["right"] = "droite",
    ["terrain"] = "terrain",
    ["surface"] = "surface",
    ["span line"] = "ligne du tronçon",
    ["top surface"] = "surface du dessus",
    ["picked span"] = "tronçon choisi",
    ["whole run"] = "parcours entier",
    ["one waypoint"] = "un point",
    ["relax (move points)"] = "assouplir (bouger pts)",
    ["rebuild (respace)"] = "reconstruire (respacer)",
    ["swapped"] = "échangé",
    ["normal"] = "normal",
    ["flipped"] = "retourné",
    ["auto"] = "auto",
    ["on"] = "oui",
    ["off"] = "non",
    ["point"] = "point",
    ["run"] = "parcours",
    ["span"] = "tronçon",
    ["click point"] = "point cliqué",
    ["centroid"] = "barycentre",

    -- theme preset names
    ["Contrast Dark"] = "Contraste sombre",
    ["Amber"] = "Ambre",
    ["Cyan"] = "Cyan",
    ["Green"] = "Vert",
    ["Slate + Blue"] = "Ardoise + Bleu",
    ["HC Light"] = "HC Clair",
    ["Classic"] = "Classique",

    -- accent names
    ["amber"] = "ambre",
    ["blue"] = "bleu",
    ["cyan"] = "cyan",
    ["green"] = "vert",
    ["red"] = "rouge",
    ["purple"] = "violet",
    ["white"] = "blanc",

    -- per-role colour labels (advanced editor)
    ["panel bg"] = "fond panneau",
    ["card bg"] = "fond carte",
    ["header bg"] = "fond en-tête",
    ["panel border"] = "bord panneau",
    ["card border"] = "bord carte",
    ["body text"] = "texte courant",
    ["value text"] = "texte valeur",
    ["muted text"] = "texte estompé",
    ["section text"] = "texte section",
    ["header text"] = "texte en-tête",
    ["accent text"] = "texte accent",
    ["hover"] = "survol",
    ["danger"] = "danger",
    ["tool bg"] = "fond outil",
    ["stepper bg"] = "fond boutons +/-",

    -- help / manual chrome
    ["help"] = "aide",
    ["browse the full manual  >"] = "voir le manuel complet  >",
    ["<  prev"] = "<  préc.",
    ["next  >"] = "suiv.  >",
    ["General reference"] = "Référence générale",
    ["WHAT IT DOES"] = "À QUOI ÇA SERT",
    ["HOW TO USE IT"] = "MODE D'EMPLOI",
    ["CONTROLS"] = "COMMANDES",

    -- cursor field readout templates (formatted in FlyoverEditor)
    ["field %d"] = "champ %d",
    ["farmland %d (no field)"] = "parcelle %d (sans champ)",

    -- Select-mode context menu (headers, actions, the armed popup note)
    ["point %d"] = "point %d",
    ["span  %d pts"] = "tronçon  %d pts",
    ["run  %s pts"] = "parcours  %s pts",
    ["%s - selected"] = "%s - sélectionné",
    ["name..."] = "nommer...",
    ["connect from here"] = "relier d'ici",
    ["connect"] = "relier",
    ["spline from here"] = "spline d'ici",
    ["make two-way"] = "en double sens",
    ["make one-way"] = "en sens unique",
    ["flip direction"] = "inverser le sens",
    ["make primary"] = "en principale",
    ["make secondary"] = "en secondaire",
    ["delete point"] = "suppr. point",
    ["delete span"] = "suppr. tronçon",
    ["delete run"] = "suppr. parcours",
    ["apply"] = "appliquer",
    ["cancel"] = "abandonner",
    ["scroll or +/- to adjust - right-click applies"] = "molette ou +/- pour régler - clic droit applique",

    -- "NEXT" helper guidance (each is one whole message, wrapped to the panel at render; the format

    -- placeholders must survive into the German exactly as they are here)
    ["No tool selected. Pick one above, or press 1-9 / 0."] = "Aucun outil choisi. En choisir un ci-dessus, ou appuyer sur 1-9 / 0.",
    ["Click ground to extend, or a waypoint to link. Right-click ends."] = "Cliquer sur le sol pour prolonger, ou sur un point pour relier. Clic droit termine.",
    ["Click to start a run, or a waypoint to draw on from it."] = "Cliquer pour commencer un parcours, ou sur un point pour dessiner à partir de lui.",
    ["Wheel changes falloff (%.1fm), live. Release to drop."] = "La molette change l'atténuation (%.1fm), en direct. Relâcher pour poser.",
    ["Drag the highlighted waypoint."] = "Glisser le point en surbrillance.",
    ["Point at a waypoint, then drag it."] = "Viser un point, puis le glisser.",
    ["Right-click deletes the %d selected. Esc clears the selection."] = "Clic droit supprime les %d sélectionnés. Échap efface la sélection.",
    ["Click a run to delete all of it, out to the junctions at each end."] = "Cliquer sur un parcours pour le supprimer en entier, jusqu'aux carrefours de chaque bout.",
    ["Click to delete the highlighted one."] = "Cliquer pour supprimer celui en surbrillance.",
    ["Point at a waypoint to delete it."] = "Viser un point pour le supprimer.",
    ["Wheel sets max spacing (%.1fm). Curves stay denser."] = "La molette règle l'espacement max (%.1fm). Les courbes restent plus denses.",
    ["Wheel sets strength (%d). Right-click applies it."] = "La molette règle la force (%d). Clic droit applique.",
    ["Click the far end of the span."] = "Cliquer sur l'autre bout du tronçon.",
    ["Click one end of the span."] = "Cliquer sur un bout du tronçon.",

    -- span pick, shared by every span tool card (2026-11-03)
    ["right-click applies - Esc goes back"] = "clic droit applique - Échap revient",
    ["click other end, then its new spot"] = "cliquer l'autre bout, puis sa nouvelle place",
    ["Click a run to take all of it."] = "Cliquer sur un parcours pour le prendre en entier.",
    ["A click takes the run through that point instead."] = "Un clic prend plutôt le parcours qui passe par ce point.",
    ["A click moves the nearer end there, along the track."] = "Un clic y déplace le bout le plus proche, le long du tracé.",
    ["A click on your own track moves the nearer end there."] = "Un clic sur votre propre tracé y déplace le bout le plus proche.",
    ["Right-click applies; Esc goes back to the menu."] = "Clic droit applique; Échap revient au menu.",
    ["Esc goes back to the menu."] = "Échap revient au menu.",
    ["Wheel sets distance (%.1fm %s). Flip the side on the panel. Right-click applies."] = "La molette règle la distance (%.1fm %s). Changer de côté sur le panneau. Clic droit applique.",
    ["Drag any selected point to move the set."] = "Glisser un point sélectionné pour déplacer l'ensemble.",
    ["Drag any point of the run to move all of it."] = "Glisser un point du parcours pour le déplacer en entier.",
    ["Drag any point of the span to move it."] = "Glisser un point du tronçon pour le déplacer.",
    ["Click the other end for a span, or drag a point to move it."] = "Cliquer l'autre bout pour un tronçon, ou glisser un point pour le déplacer.",
    ["Drag a point to move it, or click two points for a span (double-click: run)."] = "Glisser un point pour le déplacer, ou cliquer deux points pour un tronçon (double-clic: parcours).",
    ["Drag a point to move it."] = "Glisser un point pour le déplacer.",
    ["Click a run to pick all of it, or drag a point."] = "Cliquer sur un parcours pour le choisir en entier, ou glisser un point.",
    ["more clicks move the last end set"] = "d'autres clics déplacent le dernier bout posé",
    ["or select points (box, Ctrl-click)"] = "ou sélectionner des points (cadre, Ctrl-clic)",
    ["Click one end of the span, or double-click for the whole run."] = "Cliquer sur un bout du tronçon, ou double-clic pour tout le parcours.",
    ["Or select points (box, circle, Ctrl-click)."] = "Ou sélectionner des points (cadre, cercle, Ctrl-clic).",
    ["Click the other end. The span follows the track, round a loop too."] = "Cliquer l'autre bout. Le tronçon suit le tracé, autour d'une boucle aussi.",
    ["Stay on the SAME track."] = "Rester sur le MÊME tracé.",
    ["End picked up: click where it should go."] = "Bout saisi: cliquer là où il doit aller.",
    ["Clicks on your own track move the last end set. Click the other end to move that one."] = "Les clics sur votre propre tracé déplacent le dernier bout posé. Cliquer l'autre bout pour déplacer celui-là.",
    ["More clicks move the last end set, round loops too. Click the other end to move that one."] = "D'autres clics déplacent le dernier bout posé, autour des boucles aussi. Cliquer l'autre bout pour déplacer celui-là.",
    ["Click a waypoint to name it."] = "Cliquer sur un point pour le nommer.",
    ["Wheel adjusts the curve. Right-click places it."] = "La molette règle la courbe. Clic droit la pose.",
    ["Click the waypoint to curve to."] = "Cliquer sur le point d'arrivée de la courbe.",
    ["Click the waypoint to curve from."] = "Cliquer sur le point de départ de la courbe.",
    ["Click to add a point (on the line it goes in between), drag one to move it, Ctrl-click one to remove it. Hold Alt to place without snapping. Right-click lays it."] = "Cliquer pour ajouter un point (sur la ligne, il s'insère entre deux), glisser pour le déplacer, Ctrl-clic pour l'enlever. Maintenir Alt pour poser sans accrocher. Clic droit pose la courbe.",
    ["Click the next point. On a waypoint it joins the road there; hold Alt to place without snapping."] = "Cliquer le point suivant. Sur un point, la courbe rejoint la route là; maintenir Alt pour poser sans accrocher.",
    ["Click the first point - on a waypoint to start from the road, or on the ground. Hold Alt to place without snapping."] = "Cliquer le premier point - sur un point pour partir de la route, ou sur le sol. Maintenir Alt pour poser sans accrocher.",
    ["Waypoints can only be placed on the server (host/singleplayer)."] = "Les points ne se posent que sur le serveur (hôte/solo).",
    ["The spline starts and ends on the same waypoint."] = "La spline commence et finit sur le même point.",
    ["Click inside a field to ring it. Uses the field loop settings."] = "Cliquer dans un champ pour en faire le tour. Utilise les paramètres du tour de champ.",
    ["Will not fit here. See the log for why."] = "Ne passe pas ici. Voir le log pour la raison.",
    ["Wheel sets length (%.0fm, %s side). Flip the side on the panel. Right-click applies."] = "La molette règle la longueur (%.0fm, côté %s). Changer de côté sur le panneau. Clic droit applique.",
    ["Click where the siding should sit - the click is its centre."] = "Cliquer là où doit être l'évitement - le clic en est le centre.",
    ["Too tight to offset that far. Wheel it back, or swap sides."] = "Trop serré pour décaler autant. Réduire à la molette, ou changer de côté.",
    ["Wheel sets offset (%.1fm %s). Flip the side on the panel. Right-click applies."] = "La molette règle le décalage (%.1fm %s). Changer de côté sur le panneau. Clic droit applique.",
    ["Click a run to offset the whole thing, junction to junction."] = "Cliquer sur un parcours pour le décaler en entier, de carrefour à carrefour.",
    ["Click one end of a span to run a track alongside it."] = "Cliquer sur un bout d'un tronçon pour poser un tracé à côté.",
    ["Nothing over %.1fm off the ground. Wheel the tolerance down to see more."] = "Rien à plus de %.1fm hors sol. Baisser la tolérance à la molette pour en voir plus.",
    ["%d of %d waypoint(s) off the ground. Right-click re-seats them."] = "%d sur %d point(s) hors sol. Clic droit les repose.",
    ["Click a run to check the whole thing for waypoints off the ground."] = "Cliquer sur un parcours pour y chercher les points hors sol.",
    ["Click one end of a span to find waypoints off the ground."] = "Cliquer sur un bout d'un tronçon pour trouver les points hors sol.",
    ["Wheel sets tolerance (%.2fm). Right-click straightens the span."] = "La molette règle la tolérance (%.2fm). Clic droit redresse le tronçon.",
    ["Click one end of a span to straighten it."] = "Cliquer sur un bout d'un tronçon pour le redresser.",
    ["Wheel sets the count (%d). Right-click applies it."] = "La molette règle le nombre (%d). Clic droit applique.",
    ["Click one end of the span to divide."] = "Cliquer sur un bout du tronçon à diviser.",
    ["Click to make it %s (%s)."] = "Cliquer pour passer en %s (%s).",
    ["this waypoint"] = "ce point",
    ["Green marks what would be absorbed. Click a point on the OTHER track."] = "Le vert montre ce qui serait absorbé. Cliquer un point sur l'AUTRE tracé.",
    ["Click the far end of the span, on the SAME track."] = "Cliquer l'autre bout du tronçon, sur le MÊME tracé.",
    ["Click one end of the span to merge."] = "Cliquer sur un bout du tronçon à fusionner.",

    -- junction tool: NEXT guidance
    ["Site locked: %d new, %d rebuilt. Right-click places; left-click moves the lock."] = "Site verrouillé: %d nouveaux, %d refaits. Clic droit pose; clic gauche déplace le verrou.",
    ["Site locked: %d new turn(s). Right-click places; left-click moves the lock."] = "Site verrouillé: %d nouveau(x) virage(s). Clic droit pose; clic gauche déplace le verrou.",
    ["Site locked, nothing new to place. Right-click unlocks; left-click moves the lock."] = "Site verrouillé, rien de nouveau à poser. Clic droit déverrouille; clic gauche déplace le verrou.",
    ["%d turn(s) to lay here. Left-click locks the site."] = "%d virage(s) à poser ici. Clic gauche verrouille le site.",
    ["Point at a crossing and left-click to lock it. Right-click leaves the tool."] = "Viser un croisement et clic gauche pour le verrouiller. Clic droit quitte l'outil.",

    -- junction tool: NEXT guidance (clear mode)
    ["Site locked: will clear %d point(s). Right-click clears; left-click moves the lock."] = "Site verrouillé: %d point(s) à effacer. Clic droit efface; clic gauche déplace le verrou.",
    ["Site locked, nothing here to clear. Right-click unlocks; left-click moves the lock."] = "Site verrouillé, rien à effacer ici. Clic droit déverrouille; clic gauche déplace le verrou.",
    ["%d point(s) to clear here. Left-click locks the site."] = "%d point(s) à effacer ici. Clic gauche verrouille le site.",
    ["Site locked: one shared point of farm tracks, %d track(s) to cut off it. Right-click clears; left-click moves the lock."] = "Site verrouillé: un point commun de chemins agricoles, %d tracé(s) à en détacher. Clic droit efface; clic gauche déplace le verrou.",
    ["One shared point of farm tracks here. Left-click locks the site."] = "Un point commun de chemins agricoles ici. Clic gauche verrouille le site.",
    ["Point at a junction and left-click to lock it. Right-click leaves the tool."] = "Viser un carrefour et clic gauche pour le verrouiller. Clic droit quitte l'outil.",
    ["Site locked. Right-click clears and builds; left-click moves the lock."] = "Site verrouillé. Clic droit efface et construit; clic gauche déplace le verrou.",
    ["Left-click locks this junction; right-click then clears and builds it."] = "Clic gauche verrouille ce carrefour; clic droit l'efface puis le construit.",
    ["Site locked: right-click lays the %s %s; left-click moves the lock."] = "Site verrouillé: clic droit pose le modèle (%s %s); clic gauche déplace le verrou.",
    ["Site locked: the pattern won't fit, so right-click builds nothing. Left-click moves the lock."] = "Site verrouillé: le modèle ne passe pas, clic droit ne construit rien. Clic gauche déplace le verrou.",

    -- junction tool: card labels and values
    ["build"] = "construire",
    ["leave through paths"] = "garder les traversées",

    -- the short card (doc 12)
    ["clear + build"] = "effacer + construire",
    ["through roads"] = "routes traversantes",
    ["kept"] = "gardées",
    ["cleared"] = "effacées",
    ["shape"] = "forme",
    ["mod"] = "mod",
    ["type"] = "type",
    ["state"] = "état",
    ["will do"] = "fera",
    ["then"] = "ensuite",
    ["nothing to clear"] = "rien à effacer",
    ["nothing to clear here"] = "rien à effacer ici",
    ["nothing - no pattern fits"] = "rien - aucun modèle ne passe",
    ["lock it to see if the pattern fits"] = "verrouiller pour voir si le modèle passe",
    ["turns"] = "virages",
    ["refused"] = "refusé",
    ["advanced says why"] = "avancé dit pourquoi",
    ["advanced"] = "avancé",
    ["show"] = "afficher",
    ["hide"] = "masquer",
    ["pattern won't fit"] = "modèle ne passe pas",
    ["turn by turn"] = "virage par virage",
    ["refuse"] = "refuser",
    ["last clear"] = "dernier effacement",
    ["last build"] = "dernière construction",
    ["no junction here"] = "pas de carrefour ici",
    ["no box here"] = "pas de cadre ici",
    ["debug capture"] = "capture debug",
    ["approaches found"] = "accès trouvés",
    ["will clear"] = "effacera",
    ["through points kept"] = "points traversants gardés",
    ["tidy lane ends to"] = "fins de voie jusqu'à",
    ["lane ends to box edge"] = "fins de voie au bord du cadre",
    ["point at a junction"] = "viser un carrefour",
    ["numbered once it is built"] = "numéroté une fois construit",
    ["search radius"] = "rayon de recherche",
    ["turn radius"] = "rayon de virage",
    ["road check"] = "contrôle route",
    ["off (radius only)"] = "non (rayon seul)",
    ["trim/extend"] = "couper/prolonger",
    ["off (clamp at trim)"] = "non (arrêt à la coupe)",
    ["existing turns"] = "virages existants",
    ["keep"] = "garder",
    ["rebuild"] = "reconstruire",
    ["curve"] = "courbe",
    ["obstacles"] = "obstacles",
    ["swept path"] = "zone balayée",
    ["small rig"] = "petit attelage",
    ["big rig"] = "grand attelage",
    ["semi"] = "semi-remorque",
    ["measured rig"] = "attelage mesuré",
    ["must fit"] = "doit passer",
    ["junction numbers"] = "numéros carrefours",
    ["not checked"] = "non vérifié",
    ["fit"] = "passe",
    ["trailer cut-in"] = "remorque coupe",
    ["trailer past corridor"] = "remorque hors couloir",
    ["corridor"] = "couloir",
    ["clearance"] = "dégagement",
    ["approaches"] = "accès",
    ["new movements"] = "nouveaux virages",
    ["rebuilt existing"] = "existants refaits",
    ["old points to clear"] = "anciens pts à effacer",
    ["radius used"] = "rayon utilisé",
    ["too tight (refused)"] = "trop serré (refusé)",
    ["off road (refused)"] = "hors route (refusé)",
    ["no joinable curve"] = "aucune courbe possible",
    ["skipped as U-turn"] = "ignoré (demi-tour)",
    ["too far apart"] = "trop éloignés",
    ["redundant lane"] = "voie en double",
    ["blocked (refused)"] = "bloqué (refusé)",
    ["laid wide"] = "posé large",
    ["rig off road (refused)"] = "attelage hors route (refusé)",
    ["rig hits obstacle (refused)"] = "attelage touche obstacle (refusé)",
    ["already there"] = "déjà présent",
    ["confidence"] = "confiance",
    ["point at a crossing"] = "viser un croisement",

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
    ["%d turn(s) to lay here. Left-click locks the site; wheel = scope."] = "%d virage(s) à poser ici. Clic gauche verrouille le site; molette = portée.",
    ["Point at a crossing and left-click to lock it. Wheel = scope; right-click leaves the tool."] = "Viser un croisement et clic gauche pour le verrouiller. Molette = portée; clic droit quitte l'outil.",

    -- junction tool: card labels and values
}

ADFlyoverLocale.SUMMARIES.fr = {
    ["select"] = "Le mode par défaut. Cliquer sur les éléments pour les modifier; aucun outil en main.",
    ["draw"] = "Poser des points et les relier en un itinéraire.",
    ["spline"] = "Dessiner une courbe douce passant par autant de points que voulu.",
    ["field loop"] = "Créer un tour praticable autour du champ sous le curseur.",
    ["parallel"] = "Poser un nouveau tracé parallèle à un tronçon ou un parcours.",
    ["siding"] = "Un tracé parallèle qui rejoint la ligne en spline à chaque bout.",
    ["road runs"] = "Poser des parcours AutoDrive le long des routes et chemins de la carte qui n'en ont pas, et remodeler les routes déjà construites.",
    ["move"] = "Glisser un point, un tronçon, un parcours ou une sélection - déplacer, copier, détacher ou décaler de côté.",
    ["smooth"] = "Arrondir les à-coups d'un tronçon ou d'un parcours.",
    ["straighten"] = "Gommer le bruit d'un tronçon en gardant les vrais virages.",
    ["divide"] = "Respacer un tronçon ou un parcours avec un nombre de points choisi.",
    ["ground"] = "Reposer les points sur la surface en dessous.",
    ["convert"] = "Changer le sens et la priorité d'un point ou d'un parcours en un clic.",
    ["merge"] = "Réunir deux voies parallèles en un seul tracé commun.",
    ["junction"] = "Effacer les virages d'un carrefour, en poser de nouveaux, ou les deux en un clic droit.",
    ["name"] = "Donner à un point un nom de marqueur de carte.",
    ["delete"] = "Supprimer un point, un parcours ou une sélection.",
}

ADFlyoverLocale.GENERAL.fr = {
    summary = "Ouvrir, quitter, et les touches et commandes valables partout.",
    sections = {
        { title = "OUVRIR ET QUITTER", lines = {
            "Ouvrir l'éditeur avec Alt gauche + V ou Alt gauche + F (modifiables dans le menu des commandes), ou avec le bouton à côté du HUD d'AutoDrive.",
            "Appuyer sur Échap pour quitter. Toute modification peut être annulée.",
            "Solo uniquement. Les modifications sont écrites quand vous êtes l'hôte.",
        } },
        { title = "TOUCHES", lines = {
            "1-9, 0 - choisir un outil (le numéro affiché sur chaque bouton d'outil).",
            "Q - annuler, E - rétablir.",
            "H - masquer / afficher la carte d'outil flottante (elle se masque aussi pendant un glisser).",
            ", et . - baisser / monter l'atténuation de Déplacer.",
            "B - activer / désactiver la copie de Déplacer.",
            "G - coupe en hauteur oui / non: vue d'en haut, masque les toits et arbres plus hauts que le véhicule.",
            "/ - afficher / masquer cette aide.",
            "R (maintenu) + molette - faire tourner ce qui est glissé (Déplacer, pendant le glisser).",
            "Échap - recule d'UNE étape: un nombre tapé, une boîte de dialogue, un popup (et sa sélection), un outil choisi depuis un popup (retour au popup), l'aide, une action en attente, la sélection, l'outil - et seulement ensuite quitte l'éditeur.",
        } },
        { title = "SOURIS ET CAMÉRA", lines = {
            "Clic gauche - choisir; glisser clic gauche - déplacer (Déplacer). Deuxième clic = tronçon, double-clic = parcours, dans chaque outil qui agit sur une portion.",
            "Clic droit - appliquer ce qui est en attente (finir un parcours, poser un tracé, valider), ou fermer un popup. Sans rien en attente, un nouveau clic droit un instant après range l'outil.",
            "Bouton du milieu - faire tourner la caméra. WASD la déplace.",
            "Molette - zoom de la caméra, ou régler le nombre sous le curseur.",
            "Ctrl - ajouter à / retirer de la sélection, seul ou en plus d'une forme ci-dessous. Dans Lisser, Redresser, Diviser, Parallèle et Fusionner, elle doit rester un seul parcours relié.",
            "Alt+glisser cadre, Maj+glisser cercle, Alt+Maj+glisser main levée, Espace+glisser+clic cadre tourné.",
        } },
        { title = "POPUPS", lines = {
            "Cliquer sur le réseau ouvre un popup pour le point, le tronçon, le parcours ou la sélection. Il s'ouvre à l'écart de ce qu'il concerne et se déplace par son en-tête.",
        } },
        { title = "LA CARTE D'OUTIL", lines = {
            "La carte flottante porte les réglages de l'outil actif: interrupteurs allumés quand actifs, choix côte à côte, nombres à régler par pas, à la molette ou au clavier. Les options inutilisables pour l'instant sont grisées.",
            "Choisie depuis un popup, la carte s'ouvre là où était le popup. Elle s'écarte quand elle couvrirait votre travail, sinon elle reste là où vous l'avez glissée (bande d'en-tête).",
            "Épingler (sur l'en-tête, ou dans la boîte de paramètres) la garde exactement en place, toujours.",
            "H la masque et l'affiche; elle se masque aussi pendant que vous glissez un point.",
        } },
        { title = "CHAMPS NUMÉRIQUES", lines = {
            "Chaque nombre du panneau se change de trois façons: cliquer les boutons - / +, tourner la molette dessus, ou cliquer la valeur et la taper.",
        } },
        { title = "PARAMÈTRES ET COULEURS", lines = {
            "PARAMÈTRES dans le panneau contient la taille UI, le thème et l'accent; glisser le coin bas-droit du panneau pour le redimensionner. \"plus de paramètres...\" (ou l'engrenage) ouvre la boîte: épaisseur trait, couleurs par rôle, l'épingle de la carte d'outil, le bouton de lancement et le log de debug.",
            "Tout s'applique en direct et s'enregistre tout seul. La commande console FlyoverResetTheme remet couleurs et taille si une couleur perso rend le panneau illisible.",
        } },
    },
}

ADFlyoverLocale.HELP.fr = {
    ["select"] = {
        what = {
            "Le mode Sélection sert à agir sur ce qui existe déjà. Cliquer sur le réseau ouvre un petit popup d'actions pour ce qui a été cliqué - un point, un tronçon ou un parcours entier - et une sélection en ouvre un pour tout l'ensemble, donc la plupart des modifications n'ont besoin d'aucun outil. Le popup s'ouvre à l'écart de ce qu'il concerne et se déplace par son en-tête.",
        },
        how = {
            "Cliquer sur un point: son popup POINT (nommer, déplacer, relier, spline, sens unique / double sens, principale / secondaire, supprimer).",
            "Cliquer un deuxième point: le TRONÇON entre les deux. Double-cliquer un point: le PARCOURS entier.",
            "Alt+glisser un cadre, Maj+glisser un cercle, Alt+Maj+glisser à main levée, Espace+glisser+clic un cadre tourné, ou Ctrl-clic sur les points un par un pour faire une SÉLECTION; son popup agit sur tout l'ensemble. Un clic simple suivi de Ctrl-clics garde le premier point; s'il ne reste qu'un point, c'est de nouveau un point.",
            "Choisir un outil dans un popup ouvre sa carte là où était le popup; Échap revient au popup. Pour redresser, lisser, diviser, reposer et parallèle, clic droit applique.",
            "Échap ferme le popup et abandonne la sélection; clic droit ferme seulement le popup.",
        },
        controls = {
            "Popup point: nommer, déplacer, relier, spline, passer en sens unique ou double sens, passer en principale ou secondaire, supprimer le point.",
            "Popup tronçon / parcours: déplacer, redresser, lisser, diviser, reposer (+ parallèle sur un parcours), passer en sens unique ou double sens, inverser le sens, passer en principale ou secondaire, supprimer.",
            "Popup sélection: déplacer, effacer, passer en sens unique ou double sens, inverser le sens, passer en principale ou secondaire, supprimer la sélection. Les conversions ne touchent que les liaisons ENTRE points sélectionnés.",
            "Boutons de conversion: chacun propose l'inverse de l'état actuel et bascule après un clic; un mélange propose les deux; sans liaison entre les points, il n'y a pas de bouton de sens. Sur un point ou un tronçon, le sens unique suit la route au-delà des bouts.",
        },
    },
    ["draw"] = {
        what = {
            "Dessiner pose de nouveaux points un clic à la fois, chacun relié au précédent, pour qu'un itinéraire grandisse au fur et à mesure. C'est la façon de base de construire un tracé qui ne vient pas d'une forme existante.",
        },
        how = {
            "Cliquer sur le sol libre pour poser un point; chaque nouveau point se relie au précédent.",
            "Cliquer sur un point existant pour dessiner À PARTIR de lui, ce qui branche le nouveau parcours sur le réseau. Pendant un parcours, un clic sur un point le relie - ou retire la liaison si elle existe déjà.",
            "Clic droit termine le parcours en cours; le clic suivant en commence un nouveau.",
        },
        controls = {
            "circulation: sens unique, double sens ou marche arrière (une route que les véhicules prennent en marche arrière).",
            "priorité: principale ou secondaire (secondaire s'affiche comme route non prioritaire).",
            "accrocher à: surface ou terrain - ce sur quoi les nouveaux points se posent.",
        },
    },
    ["spline"] = {
        what = {
            "Spline pose une courbe douce qui passe par chaque point cliqué, pour de grandes courbes qu'un véhicule suit à bonne vitesse. Un aperçu en direct montre la courbe et les points qu'elle posera avant de valider. Un bout cliqué sur un point rejoint la route là et suit son cap; un bout sur le sol nu reçoit un nouveau point. Avec action sur \"edit placed\", un clic sur un parcours déjà posé le reprend pour le remodeler de la même façon.",
        },
        how = {
            "Cliquer les points dans l'ordre - sur le sol, ou pile sur un point pour rejoindre la route là. Les deux bouts vont plus loin: le premier clic rejoint un point à environ 1,5 m (un bout de voie d'abord), et au clic droit un dernier point aussi proche d'un point s'y place et le rejoint - jamais sur le propre départ de la spline. Les points du milieu n'accrochent que pile sur un point. Maintenir Alt pour poser un point sans accrocher. Un repère sous la souris montre ce que fait un clic: jaune rejoint un point, blanc est le sol nu, vert s'insère dans la ligne.",
            "Cliquer sur la courbe pour y insérer un point dans la ligne. Glisser un point pour le déplacer. Ctrl-clic sur un point pour l'enlever.",
            "Clic droit la pose en une seule étape d'annulation; Échap l'abandonne.",
            "Pour remodeler un parcours déjà posé, mettre action sur \"edit placed\" et cliquer le parcours: sa forme devient des points à glisser, ajouter (cliquer la courbe) ou enlever (Ctrl-clic). Ses deux bouts restent, car d'autres routes s'y rejoignent. Clic droit le pose de nouveau, en gardant son sens, sens unique ou double sens et sa priorité; une annulation le remet comme avant.",
        },
        controls = {
            "action: \"new\" pose une nouvelle spline; \"edit placed\" remodèle un parcours déjà posé (la portion entre deux carrefours).",
            "courbe par: multi-points est cette courbe; AutoDrive est l'ancienne spline à deux points (cliquer deux points, molette pour la courbure).",
            "espacement: écart entre les points posés, en mètres.",
            "cap de départ / d'arrivée: inverser le sens dans lequel un bout relié quitte ou rejoint la route.",
            "circulation / priorité: comme pour Dessiner - sens unique, double sens ou marche arrière (la route en marche arrière d'AutoDrive, que les véhicules prennent en reculant) et principale / secondaire.",
        },
    },
    ["field loop"] = {
        what = {
            "Tour de champ construit un itinéraire complet (double sens et secondaire sauf si la carte dit autre chose) qui longe l'extérieur de la limite d'un champ, lissé selon un rayon de braquage et rentré vers l'intérieur autour des arbres gênants. Il reste du côté champ d'une clôture (dans le contour du champ là où la clôture est à l'intérieur) et réduit sa marge pour éviter un autre tour de champ voisin. C'est une boucle autonome - sans marqueur, non reliée au reste du réseau - à brancher ensuite avec Dessiner ou l'éditeur.",
        },
        how = {
            "Cliquer dans le champ à entourer. L'outil lit la limite du champ et pose le tour aussitôt.",
            "Relier ensuite le tour au réseau si besoin.",
        },
        controls = {
            "priorité: principale ou secondaire (par défaut).",
            "tracé: horaire, anti-horaire ou double sens (par défaut).",
            "marge: distance entre la limite et le tour, vers l'extérieur.",
            "distance obstacles: distance gardée avec arbres, poteaux, clôtures et bâtiments avant de les contourner.",
            "rayon de braquage: le virage le plus serré permis au tour, de 2 m à 20 m. Une très petite valeur peut laisser un angle de champ aigu en forme de coude.",
            "hauteur véhicule: la hauteur de machine pour laquelle le contrôle des arbres laisse la place.",
            "détecter champ perso: oui par défaut; trouve aussi le sol labouré pour réunir deux champs de la carte en un seul, pas seulement un champ livré avec la carte. Le mettre sur non pour revenir à la recherche par champ de carte s'il lit mal un champ de votre sauvegarde.",
            "champ Courseplay: affiché seulement si Courseplay est installé. Oui par défaut; quand le curseur est dans un de vos champs perso Courseplay, le tour suit ce contour. La carte indique quelle limite le dernier tour a utilisée.",
            "éviter obstacles: oui par défaut; écarte le tour des arbres, poteaux, clôtures et bâtiments au lieu de passer au travers. Le mettre sur non pour garder la limite décalée telle quelle si le contrôle signale sans cesse quelque chose qui ne gêne pas vraiment.",
            "ignorer les îlots: oui par défaut; une carte peut découper un pylône ou un bosquet dans un champ avec une fente dans son contour. Le tour fait alors le tour du champ, sans entrer dans chaque îlot. Le mettre sur non pour suivre le contour tel que la carte le dessine.",
            "écart de jonction: jusqu'où chercher une autre partie séparée du même champ, coupée par un chemin, pour la réunir dans le même tour. 0 (par défaut) ne quitte jamais le champ cliqué. L'augmenter seulement pour un champ coupé par un chemin; le baisser s'il franchit une vraie route vers un autre champ. Deux champs qui se touchent sans aucun écart comptent toujours comme un seul.",
        },
    },
    ["parallel"] = {
        what = {
            "Parallèle copie un tronçon ou un parcours sur le côté, à une distance choisie, en un second tracé - une voie de dépassement ou un retour.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Le côté suit la position du curseur au choix du tronçon; le changer sur la carte.",
            "Régler la distance (taper, pas à pas ou molette), puis clic droit pour poser.",
        },
        controls = {
            "côté: sur un sens unique: gauche / droite par rapport au sens de marche. Sur un double sens: gauche / droite ou haut / bas selon l'écran - les mots suivent la caméra.",
            "flux: à côté d'une route à sens unique: le nouveau tracé va dans le MÊME sens, ou en sens OPPOSÉ comme voie de retour. Grisé sur une route à double sens, où cela ne change rien.",
            "choix: tronçon / parcours - ce qui a été choisi; cliquer pour verrouiller le type.",
            "distance: écart sur le côté du nouveau tracé.",
        },
    },
    ["siding"] = {
        what = {
            "Évitement pose une courte portion parallèle à côté d'un parcours et la recourbe dans le parcours à chaque bout, comme une aire de dégagement ou de croisement, en une seule action.",
        },
        how = {
            "Cliquer un point du parcours là où doit être l'évitement - le clic en est le centre (il glisse s'il est trop près d'un bout), et le côté suit le curseur.",
            "Régler le décalage et la longueur (la molette règle la longueur), puis clic droit pour poser.",
        },
        controls = {
            "côté: comme pour Parallèle: gauche / droite du sens de marche sur un sens unique, selon l'écran sur un double sens.",
            "décalage: écart sur le côté de l'évitement.",
            "longueur (molette): longueur de la portion parallèle.",
        },
    },
    ["road runs"] = {
        what = {
            "Road runs lit la peinture du sol autour de la souris - goudron et béton, gravier, chemins de terre - et éclaire les routes sans itinéraire AutoDrive. Un clic suit la route à travers les carrefours où elle continue tout droit, et s'arrête aux T, aux vrais bouts et aux itinéraires existants. Il pose les voies choisies: sens unique, une ligne double sens, ou deux voies à droite. Il s'arrête avant les fourches pour que l'outil carrefour les termine; un chemin qui rejoint une route va jusqu'au goudron. Ponts et rampes sont trouvés depuis les maillages de route du jeu. Une route déjà construite se remodèle avec des poignées, à travers ses carrefours, et les routes qui la rejoignent suivent.",
        },
        how = {
            "Viser une route: elle s'éclaire, avec l'aperçu de ses voies. Cliquer pour la choisir; double-clic la prolonge à travers les fourches.",
            "Pour un parcours à sens unique, cliquer du côté de la route où l'on roule (à droite).",
            "Cliquer une route choisie pour la sélectionner: glisser une poignée pour la remodeler, cliquer la ligne pour ajouter une poignée, Ctrl-clic sur une poignée pour l'enlever (un parcours en garde deux). Un bout glissé sur un point le rejoint (maintenir Alt pour ne pas accrocher).",
            "Clic droit construit tout ce qui est choisi. Une annulation retire tout.",
            "Cliquer une route déjà construite pour la remodeler de la même façon. Une route à deux voies se modèle par son milieu, les deux voies ensemble. Les points de carrefour bougent avec elle; les virages courts se plient et les routes latérales se remettent en place. Clic droit applique, en une seule étape d'annulation.",
        },
        controls = {
            "\"lay as\": auto (deux voies sur route goudronnée, une ligne double sens sur les chemins), sens unique, double sens, ou deux voies.",
            "priorité: principale ou secondaire, comme pour Dessiner.",
            "\"roads to find\": goudron, gravier et terre - désactiver un type pour qu'il ne s'éclaire plus.",
            "\"lane gap\": \"from road\": mesuré sur la largeur de la route; \"set\": taper sa propre valeur.",
            "\"through junctions\": pour remodeler une route construite: prolonger la sélection à travers ses carrefours (oui), ou prendre seulement le parcours entre deux carrefours (non).",
            "boîte de paramètres: éclairage (sous la souris ou tout autour), contrôle de côté (ponts ou partout), largeur d'attelage (3,0 m) et écart aux fourches (7,5 m).",
        },
    },
    ["move"] = {
        what = {
            "Déplacer glisse des points à une nouvelle place et les repose sur le vrai sol à cet endroit. Un CLIC choisit ce qui bouge (un point, un tronçon, un parcours), un GLISSER le déplace, donc choisir et déplacer se font avec les mêmes gestes que partout ailleurs. L'atténuation décide si le déplacement s'estompe en douceur ou se fait d'un seul bloc rigide. Copie laisse les originaux et déplace une nouvelle copie; détacher coupe la pièce déplacée du reste. L'action DÉCALAGE fait glisser un tronçon ou un parcours sur le côté, sur place, au lieu de le déplacer librement.",
        },
        how = {
            "Appuyer et glisser un point pour le déplacer. Relâcher pour le poser.",
            "Cliquer (sans glisser) pour choisir à la place: un point; un deuxième point pour le TRONÇON entre les deux; double-clic pour le PARCOURS entier. Puis glisser n'importe quel point du choix pour déplacer le tout. Glisser un point hors du choix ne déplace que ce point.",
            "Cliquer au-delà de l'autre bout d'un tronçon pour aller plus loin, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" s'allume pour montrer ce qui est choisi. Cliquer un type pour le verrouiller: parcours déplace tout le parcours d'une seule prise, point ne forme jamais de tronçon. Le recliquer pour déverrouiller.",
            "Une sélection (cadre, cercle, main levée, cadre tourné, Ctrl-clic) l'emporte: saisir n'importe quel point sélectionné pour déplacer l'ensemble. Un seul parcours de points reliés compte comme un tronçon; un ensemble dispersé bouge d'un bloc.",
            "Atténuation: sur un seul point, elle s'étend le long du tracé selon la valeur d'atténuation (molette, boutons, valeur tapée, ou , et .). Sur un tronçon, un parcours ou une sélection en forme de parcours, elle diminue depuis le point saisi jusqu'à zéro à ses deux bouts - aucune valeur à régler.",
            "Copie (B): activée avant la prise, on tire une nouvelle copie et l'original reste; activée en cours de route, l'original revient aussitôt en place et la copie continue; activée juste après avoir posé, ce déplacement devient une copie.",
            "Action DÉCALAGE (tronçon ou parcours choisi): la distance du curseur à la chaîne la fait glisser sur le côté; relâcher, ajuster à la molette ou par une valeur tapée, clic droit pour finir. Copie et détacher marchent ici aussi.",
            "Maintenir R et tourner la molette PENDANT le glisser pour faire tourner ce qui bouge, autour du point saisi ou du barycentre.",
            "Les options inutilisables sont grisées: atténuation et détacher s'excluent, atténuation décal. et détacher aussi, et détacher est grisé quand rien n'est relié à la pièce.",
        },
        controls = {
            "choix: point / tronçon / parcours - indique ce qu'un clic a choisi, et verrouille le type.",
            "action: déplacer (glisser libre) ou décalage (glissement de côté; demande un tronçon ou un parcours).",
            "atténuation: progressive ou rigide. La portée sur un seul point est la valeur d'atténuation.",
            "raccord auto: en posant, relie un bout libre à ce qu'il touche.",
            "copie (b) / détacher: laisser une copie / couper la pièce déplacée du reste.",
            "atténuation décal.: (décalage) réduit le glissement vers les bouts de la chaîne.",
            "pivot rotation: point cliqué ou barycentre, pour R+molette.",
            "accrocher à: terrain ou surface pour les points posés.",
        },
    },
    ["smooth"] = {
        what = {
            "Lisser enlève les petits coudes d'une portion pour qu'un trajet ne donne plus d'à-coups. Assouplir pousse les points existants en ligne (en gardant carrefours et marqueurs); reconstruire repose la portion exactement le long de l'itinéraire choisi: points espacés au plus de l'espacement max, plus serrés dans les courbes.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Ou Ctrl-clic sur les points un par un - ils doivent rester un seul parcours relié; un clic simple ensuite abandonne cela et commence un nouveau choix.",
            "Régler le mode et la force / l'espacement, puis clic droit pour appliquer.",
        },
        controls = {
            "mode: assouplir (bouger pts) ou reconstruire (respacer).",
            "force: l'intensité avec laquelle assouplir tire.",
            "espacement max: le plus grand écart en reconstruisant; les courbes ont des points plus serrés.",
        },
    },
    ["straighten"] = {
        what = {
            "Redresser enlève les détails qui serpentent mais garde les vrais angles, puis répartit le même nombre de points régulièrement le long de la ligne plus droite. Carrefours, marqueurs et bouts sont gardés; chaque portion entre eux est redressée le long de l'itinéraire choisi.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Ou Ctrl-clic sur les points un par un (un seul parcours relié).",
            "Régler la tolérance - plus grande, elle redresse davantage - puis clic droit pour appliquer.",
        },
        controls = {
            "tolérance: jusqu'où un écart peut s'éloigner de la ligne droite et être quand même aplani.",
        },
    },
    ["divide"] = {
        what = {
            "Diviser répartit un nombre choisi de points à distances égales le long d'une portion, sur l'itinéraire choisi, en gardant carrefours et marqueurs à leur place.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Ou Ctrl-clic sur les points un par un (un seul parcours relié).",
            "Régler le nombre de points, puis clic droit pour appliquer.",
        },
        controls = {
            "points: nombre de points entre les bouts (part du nombre actuel).",
        },
    },
    ["ground"] = {
        what = {
            "Reposer descend (ou monte) les points à plus de la tolérance du sol, pour corriger les points qui flottent ou sont enterrés. Avec accrocher à = surface, un point déjà sur une rampe ou un tablier de pont posé reste là.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Ou sélectionner des points - cadre, cercle, Ctrl-clic - reliés ou non; Reposer vérifie chacun séparément.",
            "Régler la tolérance; les points trouvés hors sol sont marqués. Clic droit les repose.",
        },
        controls = {
            "choix: tronçon / parcours / sélection.",
            "niveau: se poser sur la ligne du tronçon ou la surface du dessus. Grisé quand on accroche au terrain.",
            "accrocher à: terrain, ou la surface présente (routes, tabliers).",
            "tolérance: l'écart permis entre un point et la surface avant qu'il soit déplacé.",
        },
    },
    ["convert"] = {
        what = {
            "Convertir réécrit des liaisons qui existent déjà. Régler le sens ET la priorité voulus sur la carte; un clic applique les deux, en une seule étape d'annulation.",
        },
        how = {
            "Régler le sens et la priorité sur la carte, et si cela s'applique à un point ou au parcours entier.",
            "Cliquer le point ou le parcours.",
        },
        controls = {
            "sens: double sens, sens unique, autre sens (inverse un sens unique; une marche arrière reste marche arrière), ou marche arrière (la route en marche arrière d'AutoDrive, prise en reculant).",
            "priorité: principale, ou secondaire (une route non prioritaire).",
            "s'applique à: un point, ou le parcours entier.",
        },
    },
    ["merge"] = {
        what = {
            "Fusionner sert là où deux tracés enregistrés séparément courent côte à côte - les deux sens d'une route, ou une voie enregistrée deux fois - et qu'on veut n'en faire qu'un. Choisir la portion sur un tracé, puis cliquer l'autre: l'autre tracé est absorbé, et la portion choisie passe au milieu et devient double sens.",
        },
        how = {
            "Choisir la portion comme d'habitude: cliquer un bout puis l'autre pour un TRONÇON, ou double-clic pour le PARCOURS entier entre carrefours. Sur une boucle, deux clics prennent le chemin le plus court.",
            "Cliquer au-delà de l'autre bout pour aller plus loin; cela suit le tracé, autour d'une boucle aussi. Le premier clic reste en place: le cliquer, puis cliquer sa nouvelle place pour le déplacer. Après un parcours en double-clic, un clic déplace le bout le plus proche.",
            "La ligne \"choix\" montre ce qui a été choisi; cliquer un type pour s'y verrouiller (les autres pâlissent), le recliquer pour déverrouiller.",
            "Deux points reliés seulement par un long détour (sortir du tracé à un carrefour et revenir) sont refusés.",
            "Le vert montre ce qui serait absorbé. Cliquer sur l'AUTRE tracé pour fusionner - ou clic droit si c'est le seul tracé à côté.",
            "Les deux tracés doivent être à moins de la distance fusion l'un de l'autre pour que la fusion se fasse.",
        },
        controls = {
            "distance fusion: écart maximal entre les deux tracés pour qu'ils fusionnent.",
            "divergence: jusqu'où ils peuvent s'écarter le long de la portion avant que la fusion s'arrête là.",
            "accrocher à: terrain, ou garder les points fusionnés sur la surface d'un pont / d'une rampe.",
        },
    },
    ["junction"] = {
        what = {
            "L'outil carrefour travaille sur un carrefour à la fois. Effacer retire l'ancien câblage des virages dans le carrefour et raccourcit les voies jusqu'à des bouts propres; construire pose de nouveaux virages - le modèle X ou T propre au mod là où il convient à toutes les routes, virage par virage sinon (ou rien, selon le réglage avancé). Effacer + construire fait les deux en une seule étape d'annulation. Les carrefours sont numérotés sur la carte et les numéros restent avec la sauvegarde. C'est une BETA: les carrefours routiers simples en X et en T sont ce qu'il fait bien aujourd'hui; les chemins agricoles à double sens, les Y et les carrefours de biais sont encore à venir. Le désactiver dans la boîte de paramètres (section BETA) et son bouton disparaît.",
        },
        how = {
            "Viser un carrefour: la carte dit lequel et de quel type. Clic gauche le verrouille.",
            "Choisir l'action sur la carte: effacer, construire, ou effacer + construire.",
            "Clic droit l'exécute. Une annulation retire tout.",
            "Clic gauche ailleurs déplace le verrou vers un autre carrefour. Clic droit sans rien à faire le libère; Échap range l'outil.",
        },
        controls = {
            "action: effacer, construire, ou effacer + construire.",
            "routes traversantes: en effaçant: gardées (les routes qui traversent tout droit restent) ou effacées aussi.",
            "forme: en construisant: mod (le X ou T propre au mod) ou lisser (virages plus ronds).",
            "doit passer: les véhicules auxquels chaque nouveau virage doit convenir.",
            "avancé: les rayons et contrôles derrière la construction; fermé par défaut.",
        },
    },
    ["name"] = {
        what = {
            "Nommer attache une étiquette à un point pour en faire une destination / un marqueur nommé sur la carte, comme on nomme les cibles AutoDrive.",
        },
        how = {
            "Cliquer le point à nommer.",
            "Taper le nom dans la boîte qui s'ouvre et valider.",
        },
        controls = {
            "boîte de nom: la saisie de texte du jeu de base, ouverte au clic.",
        },
    },
    ["delete"] = {
        what = {
            "Supprimer retire des points et les liaisons qui passent par eux - un point ou un parcours entier entre carrefours par clic, ou tout ce qui est sélectionné.",
        },
        how = {
            "Cliquer un point: il est retiré (ou son parcours, selon la carte).",
            "Avec une sélection, un clic gauche ne fait rien - clic droit supprime la sélection, Échap l'efface.",
            "Tout peut être annulé (Q).",
        },
        controls = {
            "supprime: un point, ou le parcours entier. Grisé tant qu'une sélection existe.",
        },
    },
}
