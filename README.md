# TD 3D - Arena

<p align="center"><img src="ReadmeImg/apercu.png" alt="Aperçu du jeu"></p>

L'objectif de ce TD est de passer de la 2D à la 3D, sur un petit jeu d'arène en vue de dessus, jouable sur mobile.
Le joueur se déplace au joystick, tape l'écran pour frapper les zombies qui le poursuivent, et ramasse les orbes lumineux qu'ils laissent derrière eux pour collecter des points.

Vous avez déjà vu en 2D les scènes, les scripts, les collisions, les signaux, l'interface, les tweens et le juice.
Ici, on ne s'occupe que de **ce qui change en 3D**.

## Structure du TD

Le TD est structuré en 3 boucles d'environ 1 h, avec le même rythme qu'au TD précédent :

| | |
|---|---|
| 🎓 **Capsule** | 10 min de présentation au tableau. |
| 🛠️ **Socle** | Ce que tout le monde doit avoir à la fin de la boucle. |
| ✨ **Juice pass** | On rend agréable ce qu'on vient de coder. |
| ✅ **Résultat** | Ce que vous devez voir en lançant le jeu (F5). |
| 🎯 **Défis bonus** | Facultatifs, pour celles et ceux qui ont fini, de ⭐ à ⭐⭐⭐. Repliés à la fin de chaque boucle. |

> 📌 **Ce qui est noté** : la [carte de juice](#2--carte-de-juice), avant tout. Les défis rapportent des points **en bonus**.

Les indices sont repliés : cliquez sur **💡 Indice** seulement si vous bloquez.

> 🚫 **Pas d'IA générative dans ce TD.** Je suis là pour répondre à vos questions, et la doc Godot (F1 dans l'éditeur, ou Ctrl+clic sur une fonction dans un script), le cours ainsi que vos voisins sont vos alliés.

> 🔒 **Comme au TD Shoot them up, on type tout** : `var speed: float = 6.0`, `func die() -> void:`, `for i: int in 3:`. Ni variable sans type, ni `:=`.

## Ce qui vous est fourni

- **Les réglages du projet** : écran au format paysage **1280×720**, Input Map (`move_left`, `move_right`, `move_forward`, `move_back` : flèches et ZQSD), noms des couches de collision (`Layer Names > 3D Physics`), autoload `GameManager`.
- `KennyAssets/` : le personnage, ses animations (idle, run, jump) et ses tenues ([Kenney](https://kenney.nl), licence CC0).
- `Scenes/main.tscn` : l'arène (sol, murs, environnement).
- `Scenes/kenney_character.tscn` : le personnage Kenney prêt à l'emploi. Sa tenue se choisit avec la propriété `skin` (un matériau du dossier `Materials/`).
- `Scenes/player.tscn` : le Player, avec son modèle et son `AnimationTree` déjà réglé (idle ↔ run).
- `Scenes/hud.tscn` : le score, les PV et le **joystick virtuel**.
- `Scenes/enemy_spawner.tscn` : fait apparaître les ennemis, de plus en plus vite. Il tire au hasard dans sa liste `Enemy Scenes`, qu'il vous reste à remplir.
- `Scenes/attack_vfx.tscn` : l'effet de l'attaque (particules et zone de collision). Il démarre tout seul et se détruit tout seul.
- `Effects/spawn_fx.tscn` : l'effet d'apparition d'un ennemi (terre projetée et onde au sol). Il démarre tout seul et se détruit tout seul.
- `Scenes/blood_splat.tscn` : une tache de sang à poser au sol. Elle choisit une texture au hasard parmi 4, et chaque tache a son propre matériau.
- `Effects/Sounds/` : les sons.

| Script fourni | Ce que vous en utilisez |
|---|---|
| `GameManager` (autoload) | `GameManager.add_score(points)`, `GameManager.restart()`, le signal `player_life_changed(life)` |
| `TouchJoystick` | sa propriété `direction` : un `Vector2` de longueur 0 à 1 (x vers la droite, y vers le bas de l'écran) |
| `KenneyCharacter` | ses propriétés `mesh` (le `MeshInstance3D` du personnage) et `animation_player` |

## Mise en place (une seule fois)

1. Sur la page de ce dépôt, cliquez sur **Use this template > Create a new repository**. Propriétaire : votre compte GitHub. Visibilité : **Private**.
2. Dans votre nouveau dépôt, **Settings > Collaborators > Add people** : ajoutez `YannickMontes`.
3. Collez l'adresse de votre dépôt dans le **Google Sheet de la promo** (le lien est donné en cours).
4. Clonez votre dépôt.

Ouvrez ensuite le projet avec **Godot 4.6**.

---

# 1. La construction du jeu

## 1.1 Passer en 3D

🎓 **Capsule** :
- Le repère 3D de Godot : **Y vers le haut**, et l'avant est **-Z**. Attention, `Vector2.UP` vaut `(0, -1)` mais `Vector3.UP` vaut `(0, 1, 0)`.

<p align="center"><img src="ReadmeImg/repere_3d.png" alt="Le repère 3D de Godot" width="700"></p>

- `Node3D`, `Camera3D` (perspective, champ de vision), les lumières (`DirectionalLight3D`, ombres), les matériaux (`StandardMaterial3D`).
- `CharacterBody3D` et `move_and_slide()` : cette fois, on veut que le joueur **bute** contre les murs.
- Tourner un objet en 3D : `rotation.x`, `rotation.y`, `rotation.z`, en radians.

🛠️ **Socle**

1. Dans `Scenes/main.tscn`, ajoutez :
   - un `DirectionalLight3D`, incliné vers le sol, avec les ombres activées (`Shadow > Enabled`) ;
   - une `Camera3D` qui voit toute l'arène d'en haut, en biais. À vous de trouver sa position et son inclinaison : l'aperçu de la caméra (case *Preview* en haut de la vue 3D) vous aide ;
   - une instance de `Scenes/player.tscn`, au centre.
2. Dans `Scenes/player.tscn`, ajoutez au Player une `CollisionShape3D` en forme de **capsule**, qui entoure le personnage. Remontez-la pour qu'elle ne s'enfonce pas dans le sol.
3. Attachez un script `Scripts/player.gd` au Player, avec `class_name Player` :
   - une vitesse exportée ;
   - dans `_physics_process`, lisez la direction au clavier : c'est un `Vector2`, pensé pour l'écran ;
   - le personnage, lui, se déplace sur le sol, c'est-à-dire dans le plan X / Z du repère. Transformez cette direction en `Vector3`, dont le `y` (la hauteur) reste à 0 ;
   - multipliez-la par la vitesse, donnez le résultat à `velocity` et appelez `move_and_slide()`.
4. Le joystick : dans le Player, exportez une variable de type `TouchJoystick`, et reliez-la dans `main.tscn` au `Joystick` du HUD. Quand le joystick est touché, sa direction remplace celle du clavier.
5. Le personnage se tourne vers sa direction de marche : réglez la rotation **autour de Y** du nœud `Model` (et non du Player).
6. L'animation : l'`AnimationTree` fourni a deux conditions, `idle` et `running`. Mettez-les à jour selon que le joueur avance ou non.

<details><summary>💡 Indice : lire le clavier en une ligne</summary>

`Input.get_vector("gauche", "droite", "haut", "bas")` renvoie un `Vector2` déjà limité à une longueur de 1 (pas de diagonale trop rapide).

</details>

<details><summary>💡 Indice : du Vector2 au Vector3</summary>

Le `Vector2` du clavier et du joystick suit l'écran : `x` vers la droite, `y` vers le bas.

La caméra regarde l'arène de haut, depuis le côté +Z (voir le repère). Vu par la caméra :
- aller vers la droite de l'écran, c'est aller vers **+X** dans l'arène ;
- aller vers le bas de l'écran, c'est se rapprocher de la caméra, donc aller vers **+Z**.

Le `y` de l'écran ne correspond donc pas au `Y` de la 3D (la hauteur), mais au `Z`.

</details>

<details><summary>💡 Indice : l'angle d'une direction</summary>

`atan2(y, x)` renvoie l'angle (en radians) d'un vecteur. Le personnage doit regarder devant lui, ce qui équivaut à **+Z** dans le repère de Godot : cherchez quel angle autour de Y amène +Z sur votre direction, et dans quel ordre passer les deux composantes.

</details>

<details><summary>💡 Indice : régler l'AnimationTree</summary>

`animation_tree.set("parameters/conditions/nom", valeur)`. Le chemin exact s'affiche dans l'inspecteur quand vous survolez la condition.

</details>

✨ **Juice pass : une caméra et un personnage qui ont du poids**
- **Caméra qui suit avec retard** : un script `Scripts/game_camera.gd` (`class_name GameCamera`) sur la `Camera3D`. Au départ, il mémorise l'écart entre la caméra et le joueur. Puis, à chaque frame, la caméra se rapproche de « position du joueur + écart » **sans l'atteindre d'un coup**.
- **Rotation douce** : le personnage ne pivote plus instantanément, il tourne vers sa nouvelle direction en quelques frames.

<details><summary>💡 Indice : se rapprocher sans atteindre</summary>

`a.lerp(b, poids)` renvoie un point entre `a` et `b` : `0` donne `a`, `1` donne `b`, `0.5` le milieu. Appliqué à chaque frame avec un petit poids (multiplié par `delta`), on se rapproche de plus en plus lentement.

</details>

<details><summary>💡 Indice : tourner par le plus court chemin</summary>

Un `lerp` entre 170° et -170° fait presque un tour complet. `lerp_angle(de, vers, poids)` passe par le plus court chemin.

</details>

✅ **Résultat** : le personnage court dans l'arène au clavier et au joystick, regarde là où il va, s'arrête contre les murs, et la caméra le suit en douceur.

<details><summary>🎯 Défis bonus (facultatifs)</summary>

- ⭐ Changez la tenue du personnage.

  <details><summary>💡 Indice</summary>

  Regardez la propriété `skin` du `Model`, et les textures de `KennyAssets/Skins/`. Toutes les tenues utilisent le même dépliage UV : une texture peut remplacer l'autre.

  </details>

- ⭐⭐ Faites sauter le personnage (l'animation `jump` est fournie).
- ⭐⭐⭐ La caméra anticipe : elle regarde un peu devant le joueur, dans sa direction de marche.

</details>

---

## 1.2 La poursuite

🎓 **Capsule** :
- La direction d'un point A vers un point B : **B − A**, puis `normalized()`.
- Les couches de collision en 3D : même principe qu'en 2D (layer = « je suis », mask = « je détecte »), mais les `CharacterBody3D` se **bloquent** entre eux.
- Une hitbox : une `Area3D` enfant, qui détecte sans bloquer.

🛠️ **Socle**

1. Créez `Scenes/enemy.tscn` : une racine `CharacterBody3D` nommée **Enemy**, avec :
   - un enfant `Node3D` nommé **Model**, qui contient un `MeshInstance3D` **cube rouge** de 0,9 × 1,8 × 0,9 ;
   - une `CollisionShape3D` de la même taille ;
   - une `Area3D` nommée **Hitbox**, avec sa propre forme, un peu plus large.
2. Réglez les couches :

| Nœud | Layer (« je suis ») | Mask (« je détecte ») |
|---|---|---|
| Player | 2 Player | 1 World |
| Enemy | 3 Enemies | 1 World, 3 Enemies |
| Hitbox de l'ennemi | *aucun* | 2 Player |

3. Script `Scripts/enemy.gd` (`class_name Enemy`) : l'ennemi avance vers le joueur à vitesse constante, en restant au sol.
4. Si la Hitbox touche le Player : le Player perd 1 PV et l'ennemi disparaît.
5. Dans `player.gd`, ajoutez des PV et une fonction `take_damage(amount: int, source_position: Vector3)`. Prévenez le HUD avec le signal `GameManager.player_life_changed`. À 0 PV, la partie recommence : `GameManager.restart.call_deferred()`.
6. Dans `main.tscn`, ajoutez `enemy.tscn` à la liste `Enemy Scenes` du spawner.

<details><summary>💡 Indice : trouver le joueur</summary>

Le Player est dans le groupe `player` (onglet *Node > Groups*). `get_tree().get_first_node_in_group("nom")` renvoie le premier nœud d'un groupe.

</details>

<details><summary>💡 Indice : rester au sol</summary>

Si le joueur saute, ou si son centre n'est pas à la même hauteur, B − A pointe un peu vers le haut. Mettez le `y` de la direction à 0 **avant** de la normaliser.

</details>

✨ **Juice pass : un vrai zombie, et des coups qui se sentent**
- **Un modèle animé** : remplacez le cube par une instance de `kenney_character.tscn`, en tenue de zombie. Jouez son animation de course dès son apparition, et tournez son `Model` vers le joueur (même calcul qu'en 1.1).
- **Apparition** : l'ennemi sort du sol. Son `Model` grandit de rien jusqu'à sa taille normale, avec un léger dépassement, et l'effet `Effects/spawn_fx.tscn` se joue à ses pieds. Il ne poursuit le joueur qu'une fois sorti.
- **Hit flash** : quand le joueur est touché, son personnage devient blanc pendant un dixième de seconde. Créez un matériau blanc, *Unshaded*, et posez-le temporairement en **overlay** sur le `mesh` du personnage.
- **Knockback** : le joueur est repoussé à l'opposé de l'ennemi qui l'a touché, puis reprend progressivement sa vitesse normale.

<details><summary>💡 Indice : lancer une animation</summary>

`animation_player.play("nom")`. La liste des animations s'affiche dans l'onglet *Animation*, en bas de l'éditeur, quand l'`AnimationPlayer` est sélectionné.

</details>

<details><summary>💡 Indice : sortir du sol</summary>

- L'origine du modèle est à ses pieds : un `scale.y` qui passe de 0 à 1 le fait pousser vers le haut.
- Les courbes de tween du TD Shoot them up marchent aussi en 3D : `TRANS_BACK` dépasse un peu sa cible avant de s'y poser.
- `tween_callback()` appelle une fonction à la fin du tween : de quoi savoir quand l'ennemi peut partir.

</details>

<details><summary>💡 Indice : un matériau par-dessus un autre</summary>

`GeometryInstance3D` a une propriété `material_overlay` : ce matériau se dessine **par-dessus** le matériau normal, sans le remplacer. Remettez-la à `null` pour l'enlever.

</details>

<details><summary>💡 Indice : un recul qui s'amortit</summary>

Comme l'accélération du vaisseau au TD Shoot them up : une variable `knockback` (un `Vector3`) ajoutée à la vitesse, et qui revient vers zéro avec `move_toward`.

</details>

✅ **Résultat** : des zombies sortent du sol et poursuivent le joueur. Au contact, le joueur clignote en blanc, recule et perd un PV. À 0 PV, la partie recommence.

<details><summary>🎯 Défis bonus (facultatifs)</summary>

- ⭐ Tous les ennemis ne courent pas à la même vitesse.
- ⭐⭐ Les ennemis arrivent par vagues : une pause, puis plusieurs d'un coup.

  <details><summary>💡 Indice</summary>

  Le spawner est un script comme un autre : vous pouvez le modifier. Une vague, c'est une boucle `for`.

  </details>

- ⭐⭐⭐ Quand il est proche du joueur, l'ennemi s'arrête un instant, puis charge en ligne droite.

</details>

---

## 1.3 Frapper et ramasser

🎓 **Capsule** :
- Le raycast depuis la caméra : un rayon qui part de la caméra et passe par le point touché à l'écran.
- Les couches dans un raycast : on choisit ce que le rayon peut toucher.
- La lumière : `OmniLight3D` et matériau émissif.

🛠️ **Socle**

1. **L'attaque** : quand on touche l'écran (ou qu'on clique), lancez un rayon depuis la caméra, qui ne peut toucher que le sol (**World**) ou un ennemi (**Enemies**). Instanciez `attack_vfx.tscn` au point touché, au sol. Si le rayon touche un ennemi, frappez à ses pieds.
2. Dans `Scripts/attack_vfx.gd`, l'effet blesse les ennemis qui entrent dans sa zone : appelez leur fonction `take_damage(1)`. Réglez la couche de la zone pour qu'elle ne détecte que les ennemis.
3. **L'orbe** : créez `Scenes/orb.tscn`, une `Area3D` (layer **Orbs**, mask **Player**) avec :
   - une petite sphère au matériau **émissif** ;
   - une `OmniLight3D` de faible portée, qui éclaire le sol autour d'elle ;
   - une `CollisionShape3D`.
4. Dans `enemy.gd` :
   - des PV, réglables dans l'inspecteur (1 par défaut) ;
   - `take_damage(amount: int)` retire des PV, et appelle `die()` quand il n'en reste plus : c'est l'ennemi qui décide s'il meurt ;
   - `die()` fait apparaître un orbe à la position de l'ennemi, un peu au-dessus du sol, puis détruit l'ennemi.
5. Script `Scripts/orb.gd` :
   - si le joueur est à moins d'une certaine distance, l'orbe **flotte vers lui**, en accélérant ;
   - les points ne comptent **qu'au contact** du joueur : `GameManager.add_score()`, puis l'orbe disparaît.

<details><summary>💡 Indice : le tap</summary>

- `_unhandled_input(event)` reçoit les entrées que l'interface n'a pas prises : un doigt posé sur le joystick n'y arrive jamais.
- Un doigt posé est un `InputEventScreenTouch`, dont la propriété `pressed` vaut `true`. Le clic de la souris en devient un aussi (réglage `Emulate Touch From Mouse` du projet).

</details>

<details><summary>💡 Indice : le rayon</summary>

- `get_viewport().get_camera_3d()` renvoie la caméra active.
- `camera.project_ray_origin(position_écran)` donne le point de départ du rayon, `camera.project_ray_normal(position_écran)` sa direction.
- `PhysicsRayQueryParameters3D.create(départ, arrivée, masque)` prépare la requête. Le masque additionne les couches : la couche *n* vaut 2ⁿ⁻¹ (1, 2, 4, 8...).
- `get_world_3d().direct_space_state.intersect_ray(requête)` renvoie un `Dictionary` : vide si rien n'est touché, sinon il contient notamment `position` et `collider`.

</details>

<details><summary>💡 Indice : ajouter une scène pendant une collision</summary>

`die()` est appelée (via `take_damage`) depuis un signal de collision : ajouter une `Area3D` à ce moment-là provoque une erreur. Différez l'ajout avec `call_deferred`, et placez l'orbe avec `position` **avant** de l'ajouter (`global_position` n'existe pas tant que le nœud n'est pas dans l'arbre).

</details>

<details><summary>💡 Indice : accélérer vers le joueur</summary>

`move_toward(valeur, cible, pas)` marche aussi sur un simple `float` : faites monter la vitesse de l'orbe jusqu'à une vitesse maximale, **plus rapide que le joueur**.

</details>

✨ **Juice pass : que chaque coup compte**
- **Screen shake** par trauma, comme dans la partie Juice du TD Shoot them up. En 3D, décalez l'image avec les propriétés `h_offset` et `v_offset` de la caméra, plutôt que sa position.
- **Hitstop** à chaque mort d'ennemi et à chaque coup reçu.
- **Tache de sang** : à la mort, posez `blood_splat.tscn` au sol, sous l'ennemi, avec une rotation et une taille au hasard.
- **Tache qui s'efface** : dans `Scripts/blood_splat.gd`, la tache reste 5 s au sol, puis disparaît en fondu en 1 s, avant d'être détruite. Exportez les deux durées.
- **Mort animée** : au lieu de disparaître, l'ennemi bascule en arrière, s'enfonce dans le sol, puis est détruit. Le tout avec un seul tween.
- **Orbe vivant** : il apparaît en grossissant, avec un léger dépassement, puis flotte de haut en bas.

<details><summary>💡 Indice : la mort animée</summary>

- Pendant l'animation, l'ennemi ne doit plus poursuivre, ni toucher le joueur, ni être frappé une seconde fois : une variable `is_dead`, et la couche de collision à 0.
- Un tween enchaîne ses étapes : `tween_property` sur `rotation:x`, puis sur `position:y`, puis `tween_callback(queue_free)`.

</details>

<details><summary>💡 Indice : un fondu</summary>

- La transparence d'un matériau est l'alpha de sa couleur : la propriété `albedo_color:a`, de 1 (opaque) à 0 (invisible). Le matériau de la tache est déjà en mode transparent.
- Un tween peut attendre avant d'animer : `tween_interval(durée)`.
- Pourquoi chaque tache a-t-elle son propre matériau ? Essayez de voir ce qui se passerait sinon.

</details>

<details><summary>💡 Indice : flotter</summary>

`sin(temps)` oscille entre -1 et 1. Faites flotter un nœud enfant de l'orbe, pas l'orbe elle-même : sa zone de collision ne doit pas bouger.

</details>

✅ **Résultat** : un tap fait exploser l'impact au sol et tue les zombies de la zone. Ils basculent, laissent une tache de sang qui s'efface au bout de quelques secondes, et un orbe lumineux. L'orbe vient vers le joueur quand il s'en approche, et le score augmente au contact.

<details><summary>🎯 Défis bonus (facultatifs)</summary>

- ⭐ Installez le jeu sur votre téléphone (voir la 1.6 du TD Shoot them up), en paysage.
- ⭐⭐ Un second type d'ennemi, plus gros, plus lent, avec une autre tenue, qu'il faut frapper deux fois. Il apparaît moins souvent que le zombie de base.

  <details><summary>💡 Indice</summary>

  - Les PV sont déjà dans `Enemy` : pas besoin de nouveau script.
  - Pour le visuel, clic droit sur `enemy.tscn` > *New Inherited Scene* : la scène héritée garde le script et tous les nœuds, vous ne changez que ce qui diffère.
  - Le spawner tire au hasard dans sa liste : une scène présente deux fois sort deux fois plus souvent.

  </details>

- ⭐⭐ Un délai entre deux attaques, visible à l'écran.
- ⭐⭐⭐ Attaque chargée : plus on maintient le doigt, plus la zone d'impact est grande.

</details>

---

# 2. ✨ Carte de juice

Cochez ce que vous avez fait. Les effets « Libre » sont à inventer.

<div align="center">

| | Effet | Vu en | Fait |
|---|---|---|:---:|
| 🥉 | Caméra qui suit avec retard | 1.1 |  |
| 🥉 | Rotation douce du personnage | 1.1 |  |
| 🥉 | Zombie animé à la place du cube | 1.2 |  |
| 🥈 | Apparition de l'ennemi, qui sort du sol | 1.2 |  |
| 🥈 | Hit flash avec `material_overlay` | 1.2 |  |
| 🥈 | Knockback du joueur | 1.2 |  |
| 🥈 | Screen shake avec `h_offset` / `v_offset` | 1.3 |  |
| 🥈 | Hitstop | 1.3 |  |
| 🥈 | Tache de sang au sol, tournée au hasard | 1.3 |  |
| 🥈 | Tache qui s'efface en fondu | 1.3 |  |
| 🥇 | Mort animée par tween | 1.3 |  |
| 🥇 | Orbe qui apparaît et flotte | 1.3 |  |
| 🥇 | Un effet de votre invention | Libre |  |

</div>

---

# 3. 📋 Votre rendu (à compléter dans ce README)

- **Nom / Prénom** : …
- **Ma carte de juice** : dans la colonne **Fait** de la [carte de juice](#2--carte-de-juice), mettez ✅ si vous l'avez fait, ❌ sinon. Pour chaque ✅, indiquez ici où (script, fonction).
- **Mes défis bonus** : lesquels, et où.
