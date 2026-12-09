STYLE="STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame."
BG="BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject."
NOBG="Fill the whole image edge to edge, no magenta background."
GRID="Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024."
out=[];n=[0]
def P(title,fname,body,bg=BG,attach="raw_dragon.png",note=None):
    n[0]+=1
    out.append(f"### {n[0]}. {title} (новый чат + прикрепи {attach})\nСохрани как: `{fname}`\n")
    if note: out.append(note+"\n")
    out.append("```\n"+STYLE+"\n"+body+"\n"+bg+"\n```\n")
H=lambda t: out.append(f"\n## {t}\n")
H("Часть 1. Предметы на ленте")
items=[("Сырьё","items_raw","raw gold nugget, raw silver ore, iron ore chunk, copper ore, coal lump, raw ruby, raw sapphire, raw emerald, raw amethyst, raw diamond, pale white-blue crystal shard, sulfur rock, obsidian shard, single red dragon scale (rounded, glossy, with overlapping ridges, clearly a reptile scale, not a leaf), old bone, cave mushroom"),
("Слитки и обработанное","items_processed","gold ingot, silver ingot, iron ingot, copper ingot, steel ingot, cut ruby, cut sapphire, cut emerald, cut amethyst, cut diamond, gold coin, silver coin, gold wire coil, bundle of iron nails, molten gold drop, polished obsidian"),
("Сокровища","items_treasure","golden crown, silver tiara, golden goblet, jeweled ring, ruby necklace, gold bracelet, royal scepter, jeweled sword, knight shield, golden helmet, small treasure chest, gold cat statue, jeweled egg, golden key, pocket watch, music box"),
("Редкие и легендарные","items_legendary","red dragon egg, blue dragon egg, golden dragon egg, ancient rune stone, enchanted amulet, wizard ring, cursed crown with dark purple glow, phoenix feather, star crystal, moon pearl, king's seal, magic lamp, crystal skull, ancient coin, golden harp, holy grail"),
("Новогодние (ивент)","items_newyear","gingerbread coin, candy-cane ingot, snowflake crystal, frozen ruby, golden christmas ornament, snow globe, golden gift box, star tree topper, ice crown, frosted goblet, holly ring, festive bell, small sled with gold, golden snowman statue, jeweled mittens, ice dragon egg")]
for t,f,l in items:
    P(f"Предметы: {t}",f+".png",GRID+"\nITEMS in order (left to right, top to bottom): "+l+".")
    if f=="items_raw":
        n[0]+=0
        out.append("### 1а. Исправление для уже готовой items_raw.png (новый чат + прикрепи items_raw.png)\nСохрани как: `items_raw.png` (заменит старую)\n")
        out.append("```\nEdit the attached sprite sheet. Keep all other items exactly the same, same size, positions and style.\nONLY CHANGE two items: 1) third row, third item: recolor it to a pale white-blue crystal shard (not gold). 2) fourth row, second item: replace the green leaf with a single red dragon scale, rounded and glossy with overlapping ridges, clearly a reptile scale.\n"+BG+"\n```\n")
H("Часть 2. Лента, пол, декор")
P("Куски конвейера","belts.png",GRID.replace("items","tiles")+"\nConveyor belt tiles for a top-down puzzle game, each tile exactly square, dark grey rubber belt with metal rivets and side rails. TILES in order: straight horizontal, straight vertical, corner up-right, corner right-down, corner down-left, corner left-up, T-splitter (one in, two out), merger (two in, one out), bridge crossing over another belt, start piece with a small hopper, end piece with a small funnel, broken belt with a gap and sparks, straight belt golden skin, straight belt lava-glow skin, straight belt ice skin, empty slot marked only by dashed yellow corner brackets.")
P("Пол пещеры","floor.png","Sheet of 16 square seamless floor tiles in a 4x4 grid, each tile fills its whole cell edge to edge and tiles seamlessly with copies of itself, 1024x1024. TILES: 4 grey cave stone, 2 cracked stone with faint lava glow, 2 stone with gold dust, 2 mossy stone, 2 dark obsidian, 2 small lava pool, 2 crystal-studded stone.",bg=NOBG)
P("Декор и препятствия","decor.png",GRID+"\nITEMS in order: stalagmite, rock pile, small gold coin pile, big gold coin pile, lava crack in the floor, glowing crystal cluster, wooden barrel, wooden crate, torch on a stand, skull on rocks, minecart rail piece, broken pickaxe, treasure sack, bones, mushroom cluster, steam vent.")
H("Часть 3. Станции (по одной на картинку)")
st=[("Вагонетка (источник)","st_minecart","a mine cart on short rails full of raw ore, with a small wooden chute"),
("Плавильня","st_furnace","a round stone smelting furnace with an open glowing fire mouth and a chimney"),
("Ювелирный стол","st_jeweler","a jeweler's wooden workbench with a magnifying lens, tiny tools and a gem"),
("Котёл слияния","st_mixer","a bubbling alchemy cauldron that fuses metal and gems, green-gold glow"),
("Монетный пресс","st_coinpress","a heavy iron coin press with a lever and a stack of gold coins"),
("Полировальный станок","st_polisher","a spinning polishing wheel machine with sparks"),
("Сундук-приёмник","st_chest","a big wooden treasure chest, lid open, gold inside"),
("Доска заказов","st_orders","a wooden notice board with pinned order scrolls"),
("Портал","st_portal","a stone archway portal with a swirling orange glow"),
("Гора золота 1 (крошечная)","st_hoard_1","a tiny pile of gold coins"),
("Гора золота 2","st_hoard_2","a medium pile of gold coins with a few gems"),
("Гора золота 3","st_hoard_3","a big pile of gold coins with a crown and goblets on top"),
("Гора золота 4 (огромная)","st_hoard_4","an enormous hoard of gold coins, crowns, goblets, swords and gems")]
for t,f,d in st: P(f"Станция: {t}",f+".png","Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.\nBUILDING: "+d+".")
H("Часть 4. Мастер-кадры персонажей")
for t,f,d in [("Имп-шахтёр","imp_miner_master","miner holding a pickaxe resting on the shoulder, small helmet with a lamp"),("Имп-ювелир","imp_jeweler_master","jeweler with a magnifying monocle, holding tiny tweezers"),("Имп-смазчик","imp_oiler_master","oiler holding an oil can at the chest, wearing goggles"),("Имп-носильщик","imp_carrier_master","carrier holding a big gold sack over the shoulder"),("Имп-бригадир","imp_foreman_master","foreman holding a clipboard, a whistle around the neck")]:
    P(f"{t}: мастер-кадр",f+".png","Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.\nCHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a "+d+".",attach="raw_dragon.png и imp_master2.png")
for t,f,d in [("Дракон-малыш","dragon_1_master","tiny baby dragon with a big head and small wings, curled up sleeping on a small pile of gold coins"),("Дракон-подросток","dragon_2_master","young dragon curled up sleeping on a medium pile of gold"),("Взрослый дракон","dragon_3_master","adult dragon curled up sleeping on a big pile of gold with a crown and goblets"),("Древний дракон","dragon_4_master","ancient huge dragon with long horns and a beard, sleeping on an enormous hoard")]:
    P(f"{t}: мастер-кадр",f+".png","Master character sheet: one single character centered, filling about 70% of the image, 1024x1024.\nCHARACTER: the same cute green dragon as in the reference, "+d+". Must read clearly at 128 pixels.")
H("Часть 5. Фоны локаций (формат 9:16)")
for t,f,d in [("Пещера","bg_cave","warm stone cave with lava pools and gold veins"),("Вулкан","bg_volcano","volcano interior with lava rivers and red glow"),("Ледник","bg_ice","ice glacier cave with blue crystals and snow"),("Подземное озеро","bg_lake","underground lake cave with glowing mushrooms and water"),("Небесный замок","bg_sky","sky castle treasury with a marble floor and clouds at the edges"),("Новогодняя пещера","bg_newyear","cozy winter cave with garlands and snow")]:
    P(f"Фон: {t}",f+".png","Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: "+d+". No characters, no conveyor belts, no buildings.",bg=NOBG)
H("Часть 6. Интерфейс")
P("Иконки валют и ресурсов","ui_icons_currency.png",GRID.replace("items","icons")+"\nICONS in order: gold coin stack, red gem, energy lightning bolt, dragon rune stone, heart, star, key, order scroll, clock, golden chest key, event ticket, trophy, VIP crown, hourglass, fire streak, blue sleep potion bottle.")
P("Иконки бустеров и кнопок","ui_icons_actions.png",GRID.replace("items","icons")+"\nICONS in order: belt piece with a plus sign, undo arrow, blue sleep potion, magnifying glass, shuffle arrows, x2 lightning speed boost, magnet, bomb, play button, pause button, settings gear, shop cart, album book, map scroll, gift box, video play button.")
P("UI-кит: кнопки и панели","ui_kit.png","Mobile game UI kit sheet, every element separated by empty space, no text on any element, 1024x1024. ELEMENTS: wide wooden button, same button pressed, green confirm button, red cancel button, golden premium button, round icon button, wooden panel frame with iron corners and an empty center (for 9-slice scaling), parchment popup panel with wooden rods top and bottom, dark stone panel, empty progress bar, full gold progress bar, active tab, inactive tab, currency counter plate, close X button, red notification dot.")
P("Рамки карточек альбома","ui_card_frames.png","5 collectible card frames in a row, same size, empty center, no text, 1024x1024: common (stone grey), rare (blue steel), epic (purple with gems), legendary (gold with sparkles), cursed (dark purple with green glow).")
P("Сундуки","ui_chests.png","6 chests in a 3x2 grid, same size, 1024x1024: wooden chest closed, wooden chest open with glow, silver chest closed, silver chest open, golden chest closed, golden chest open with beams of light.")
P("Иконка приложения","app_icon.png","Mobile app icon, 1024x1024: close-up of the cute green dragon sleeping on gold coins, one eye slightly open and peeking, a small red imp with a hammer in the corner, warm golden glow, rich colors, composition fills the whole square.",bg=NOBG)
P("Дракон для логотипа","logo_dragon.png","Single sprite: the cute green dragon from the reference curled up asleep in a long flat pose, as if lying on top of a title text, with three small 'Z' sleep bubbles, 1024x1024.",note="Сам текст логотипа наложу шрифтом, Gemini часто ошибается в буквах.")
H("Часть 7. Рекламные скриншоты (формат 9:16)")
for t,f,d in [("Хук «почини ленту»","ad_fix","conveyor belts carry ore to furnaces and anvils, red imps work, a sleeping green dragon on a gold pile, one belt tile missing and marked with yellow corner brackets"),("Хук «не разбуди»","ad_wake","the dragon is waking up angry with smoke from its nostrils, a belt is jammed and items are piling up"),("Результат","ad_hoard","a huge golden hoard, the ancient dragon wearing a crown, many imps celebrating, confetti"),("Коллекции","ad_album","an album screen with rows of collectible treasure cards in gold frames, some locked"),("Ледник","ad_ice","ice glacier cave version of the factory with blue imps in scarves")]:
    P(f"Скриншот: {t}",f+".png","Vertical 9:16 mobile game screenshot, underground dragon treasury: "+d+". Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.",bg=NOBG)

H("Часть 8. Ивенты и новые локации")
for t,f,l in [("Хэллоуин","items_halloween","golden pumpkin, candy corn ingot, bat-wing coin, cursed skull goblet, witch hat with gems, ghost crystal, spider-web necklace, black cat statue, poison apple, cauldron of gold, jack-o-lantern crown, bone key, haunted mirror, candle with green flame, mummy scarab amulet, vampire ring"),
("День влюблённых","items_valentine","heart-shaped ruby, rose gold ingot, love letter with wax seal, heart locket, golden rose, cupid arrow, chocolate gold coin, pink diamond ring, heart crown, double goblet, kiss-print coin, heart music box, pearl heart necklace, love potion bottle, golden swan statue, heart key"),
("Весна и Пасха","items_spring","painted golden egg, jeweled easter egg, flower crown, emerald leaf, golden tulip, bird nest with gems, golden bunny statue, honey pot, butterfly brooch, rainbow crystal, spring bell, daisy ring, seed pouch, watering can of gold, green dragon egg with flowers, crystal raindrop"),
("Лето и пляж","items_summer","golden seashell, pearl, coral branch, pirate coin, treasure map, golden starfish, message in a bottle, sun amulet, golden crab statue, anchor of gold, sapphire wave crystal, golden sunglasses, coconut cup with gems, captain hat, golden trident, sea dragon egg"),
("Лунный Новый год","items_lunar","red envelope with gold, golden lantern, jade dragon statue, jade coin with square hole, golden fan, lucky cat statue, red silk knot, firecracker gold bar, porcelain vase, golden mandarin orange, jade bracelet, dragon pearl, golden chopsticks, tea cup with gems, imperial seal, golden koi fish")]:
    P(f"Предметы: {t} (ивент)",f+".png",GRID+"\nITEMS in order (left to right, top to bottom): "+l+".")
for t,f,d in [("Хэллоуин","bg_halloween","spooky cave with jack-o-lanterns, cobwebs, green candles and warm orange glow"),("День влюблённых","bg_valentine","warm cave decorated with red hearts, rose petals and golden ribbons"),("Весна","bg_spring","cave opening to a spring meadow with flowers, moss and painted eggs"),("Лето и пляж","bg_summer","sea cave with sand, shells, shallow turquoise water and a pirate shipwreck at the edge"),("Лунный Новый год","bg_lunar","cave decorated with red paper lanterns, jade statues and gold dragon ribbons")]:
    P(f"Фон: {t} (ивент)",f+".png","Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: "+d+". No characters, no conveyor belts, no buildings.",bg=NOBG)
for t,f,l in [("Вулкан","decor_volcano","basalt column, lava fountain, obsidian spike, ash pile, fire geyser, cooled lava rock, burning bush, molten gold puddle, charred bones, magma crystal, smoking crack, iron cage, fire torch, volcanic bomb, red mushroom, chain bridge post"),
("Ледник","decor_ice","ice stalagmite, snow pile, frozen chest, ice crystal cluster, frozen waterfall piece, snowman, icicle rock, frozen barrel, blue torch, mammoth tusk, ice block, frosted crate, sled, frozen gold pile, snowy pine, ice vent"),
("Подземное озеро","decor_lake","glowing blue mushroom cluster, water lily, small boat, wooden pier post, fishing net, coral rock, giant shell, glowing algae rock, frog statue, wet barrel, lantern on a pole, rope coil, crab, waterfall rock, reed bush, sunken chest"),
("Небесный замок","decor_sky","marble column, cloud puff, golden statue, fountain, banner pole, white marble crate, angel bell, golden throne, wind vane, floating crystal, marble vase, rainbow arch piece, golden lamp, griffin statue, flower urn, star pedestal")]:
    P(f"Декор локации: {t}",f+".png",GRID+"\nITEMS in order: "+l+".")
P("Баннеры ивентов","ui_event_banners.png","6 wide horizontal banner plates stacked vertically with space between them, no text, 1024x1024: new year (snow and garlands), halloween (pumpkins and bats), valentine (hearts and ribbons), spring (flowers and eggs), summer (shells and waves), lunar new year (red lanterns and jade).")
P("Значки ивентов и пропуска","ui_event_icons.png",GRID.replace("items","icons")+"\nICONS in order: snowflake medal, pumpkin medal, heart medal, flower medal, shell medal, lantern medal, golden season pass ticket, silver season pass ticket, lock, checkmark, bronze trophy, silver trophy, gold trophy, leaderboard podium, crossed hammers badge, sleeping dragon badge.")

API_NOTE="**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате."
EDIT="Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line."
def E(title,fname,base,change):
    n[0]+=1
    out.append(f"### {n[0]}. {title} (новый чат + прикрепи {base})\nСохрани как: `{fname}`\n")
    out.append("```\n"+EDIT+"\nONLY CHANGE: "+change+"\n"+BG+"\n```\n")
H("Часть 9. Позы и анимации импов")
out.append(API_NOTE+"\n")
poses={"imp_master2.png":("imp_smith",[("hammer_up","the hammer is raised high above the head, ready to strike"),("hammer_mid","the hammer is halfway down, in motion"),("hammer_hit","the hammer hits the anvil level, body leaning forward, eyes squinted"),("wipe","resting, wiping sweat from the forehead with the free hand, hammer lowered"),("cheer","jumping happily with both arms up, hammer held up high, big smile"),("scared","frozen in fear, ears down, looking back over the shoulder, hammer clutched to the chest"),("sleep","sitting and dozing, head down, hammer resting on the lap")]),
"imp_miner_master.png":("imp_miner",[("swing_up","the pickaxe is raised high behind the head"),("swing_hit","the pickaxe strikes down in front at ground level"),("walk_0","walking right, left leg forward, pickaxe on the shoulder"),("walk_1","walking right, right leg forward, pickaxe on the shoulder"),("cheer","jumping happily, pickaxe raised up"),("scared","frozen in fear, looking back over the shoulder")]),
"imp_jeweler_master.png":("imp_jeweler",[("inspect","holding a gem close to the monocle, inspecting it"),("place","leaning forward, placing a gem with the tweezers"),("cheer","holding a sparkling gem up high, delighted"),("scared","frozen in fear, gem hidden behind the back")]),
"imp_oiler_master.png":("imp_oiler",[("pour","tilting the oil can forward, a thin stream of oil pouring down"),("walk_0","walking right, left leg forward, can at the chest"),("walk_1","walking right, right leg forward, can at the chest"),("scared","frozen in fear, hugging the oil can")]),
"imp_carrier_master.png":("imp_carrier",[("walk_0","walking right, left leg forward, sack on the shoulder"),("walk_1","walking right, right leg forward, sack on the shoulder"),("drop","bending forward, dropping the sack down in front, coins spilling"),("tired","standing bent over, out of breath, sack on the ground")]),
"imp_foreman_master.png":("imp_foreman",[("point","pointing forward with the clipboard hand, commanding"),("whistle","blowing the whistle, cheeks puffed"),("cheer","throwing the clipboard up in joy"),("scared","frozen in fear, hiding behind the clipboard")])}
names={"imp_smith":"Кузнец","imp_miner":"Шахтёр","imp_jeweler":"Ювелир","imp_oiler":"Смазчик","imp_carrier":"Носильщик","imp_foreman":"Бригадир"}
for base,(pref,lst) in poses.items():
    for k,d in lst: E(f"{names[pref]}: {k}",f"{pref}_{k}.png",base,d)
H("Часть 10. Состояния дракона (по 6 на каждую стадию)")
out.append(API_NOTE+"\n")
dst=[("breath_in","still sleeping, chest and belly inflated as it breathes in"),("breath_out","still sleeping, chest deflated, a small puff of smoke from the nostrils"),("peek","still lying, one eye half open, peeking suspiciously"),("angry","head raised, both eyes wide open and angry, smoke from the nostrils, wings slightly spread"),("happy","awake and happy, smiling with closed eyes, tail wagging"),("eat","awake, munching a gold coin, cheeks full")]
for s,sn in [(1,"Малыш"),(2,"Подросток"),(3,"Взрослый"),(4,"Древний")]:
    for k,d in dst: E(f"Дракон-{sn.lower()}: {k}",f"dragon_{s}_{k}.png",f"dragon_{s}_master.png",d)
H("Часть 11. Скины")
out.append(API_NOTE+" Позы для скинов отдельно не нужны: я перекрашу готовые позы под скин в коде.\n")
for k,d in [("knight","wearing a small steel knight helmet and chest armor"),("pirate","wearing a pirate bandana, eye patch and a striped shirt"),("wizard","wearing a blue wizard hat with stars and a short cape"),("santa","wearing a red santa hat and a white fur collar"),("pumpkin","wearing a carved pumpkin helmet"),("golden","the whole body is shiny gold metal, like a living gold statue"),("frost","pale ice-blue skin with a knitted scarf and frost on the horns"),("shadow","dark charcoal skin with glowing orange eyes")]:
    E(f"Скин импа: {k}",f"skin_imp_{k}.png","imp_master2.png",d)
P("Скины молота","skin_hammers.png",GRID.replace("items","hammers")+"\nHAMMERS in order, all the same size and angle as the imp's hammer: iron, steel, golden, ruby-studded, ice crystal, lava rock, bone, wooden mallet, rune-engraved, dragon-head, candy cane, pumpkin, heart, seashell, jade, lightning.",attach="raw_dragon.png и imp_master2.png")
for k,d in [("red","change only the scale color to deep red with gold belly"),("ice","change only the scale color to pale ice blue with white belly and frosty horns"),("golden","change only the scale color to shiny gold"),("shadow","change only the scale color to dark charcoal with glowing orange belly"),("jade","change only the scale color to jade green with red accents, lunar style")]:
    for s in (1,2,3,4): E(f"Скин дракона {k}: стадия {s}",f"skin_dragon_{k}_{s}.png",f"dragon_{s}_master.png",d)
H("Часть 12. Редкость предметов")
out.append(API_NOTE+"\n")
REDIT="Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell."
for base in ["items_raw","items_processed","items_treasure","items_legendary"]:
    for k,d in [("golden","turn every item into shiny polished gold with small sparkles"),("cursed","give every item a dark tint with a faint green glow and small dark cracks"),("frozen","cover every item with a thin layer of blue ice and frost")]:
        n[0]+=1
        out.append(f"### {n[0]}. {base} → {k} (новый чат + прикрепи {base}.png)\nСохрани как: `{base}_{k}.png`\n")
        out.append("```\n"+REDIT+"\nONLY CHANGE: "+d+".\n"+BG+"\n```\n")
H("Часть 13. Состояния станций")
out.append(API_NOTE+"\n")
SEDIT="Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame."
for f,t in [("st_minecart","Вагонетка"),("st_furnace","Плавильня"),("st_jeweler","Ювелирный стол"),("st_mixer","Котёл"),("st_coinpress","Пресс"),("st_polisher","Полировка"),("st_chest","Сундук"),("st_orders","Доска заказов"),("st_portal","Портал")]:
    for k,d in [("work","make it look busy: brighter glow, small smoke puffs and sparks"),("broken","make it broken: cracks, a loose plank, a dark smoke puff, no glow"),("lvl2","upgrade it: add iron reinforcements and brass details"),("lvl3","upgrade it further: gold trim, gems and a small red banner")]:
        n[0]+=1
        out.append(f"### {n[0]}. {t}: {k} (новый чат + прикрепи {f}.png)\nСохрани как: `{f}_{k}.png`\n")
        out.append("```\n"+SEDIT+"\nONLY CHANGE: "+d+".\n"+BG+"\n```\n")
head=f"""# «Не буди дракона!»: готовые промпты для Gemini (Nano Banana)

Каждый блок копируй целиком. Каждый промпт делай в **новом чате**: сначала прикрепи картинку-референс, потом вставь промпт. Сохраняй результат в папку **Дракон-арт/inbox** на рабочем столе под именем из строки «Сохрани как», потом пиши мне «обработай».

**Референсы** (лежат в папке Дракон-арт на рабочем столе):
- `raw_dragon.png` — сцена с драконом, задаёт стиль;
- `imp_master2.png` — мастер-кадр импа.

**Проверяй каждую картинку:** стиль как у референса, фон чисто пурпурный, ничего не обрезано по краям. Если не так, переделай в новом чате.

**Части 1–8** — новые картинки (прикрепляешь референс). **Части 9–13** — правки готовых мастер-кадров (позы, состояния дракона, скины, редкость, состояния станций): делай их после того, как сохранишь нужный мастер-кадр, прикрепляй только его.

**Порядок:** сначала 1, 2, 6, 7, 8, 9, 10, 15, 19, 27, 31 и 37–39, с ними я соберу играбельный прототип. Потом остальные мастер-кадры (22–30), потом всё по порядку номеров.

Всего промптов: {n[0]}.
"""
open("/mnt/project-files/conveyor-game/gemini-prompts.md","w").write(head+"\n".join(out))
print(n[0])
