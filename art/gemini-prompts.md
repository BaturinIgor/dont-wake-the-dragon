# «Не буди дракона!»: готовые промпты для Gemini (Nano Banana)

Каждый блок копируй целиком. Каждый промпт делай в **новом чате**: сначала прикрепи картинку-референс, потом вставь промпт. Сохраняй результат в папку **Дракон-арт/inbox** на рабочем столе под именем из строки «Сохрани как», потом пиши мне «обработай».

**Референсы** (лежат в папке Дракон-арт на рабочем столе):
- `raw_dragon.png` — сцена с драконом, задаёт стиль;
- `imp_master2.png` — мастер-кадр импа.

**Проверяй каждую картинку:** стиль как у референса, фон чисто пурпурный, ничего не обрезано по краям. Если не так, переделай в новом чате.

**Части 1–8** — новые картинки (прикрепляешь референс). **Части 9–13** — правки готовых мастер-кадров (позы, состояния дракона, скины, редкость, состояния станций): делай их после того, как сохранишь нужный мастер-кадр, прикрепляй только его.

**Порядок:** сначала 1, 2, 6, 7, 8, 9, 10, 15, 19, 27, 31 и 37–39, с ними я соберу играбельный прототип. Потом остальные мастер-кадры (22–30), потом всё по порядку номеров.

Всего промптов: 210 (1–194, 200–215 и доделки).

## Часть 1. Предметы на ленте

### 1. Предметы: Сырьё (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_raw.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): raw gold nugget, raw silver ore, iron ore chunk, copper ore, coal lump, raw ruby, raw sapphire, raw emerald, raw amethyst, raw diamond, pale white-blue crystal shard, sulfur rock, obsidian shard, single red dragon scale (rounded, glossy, with overlapping ridges, clearly a reptile scale, not a leaf), old bone, cave mushroom.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 1а. Исправление для уже готовой items_raw.png (новый чат + прикрепи items_raw.png)
Сохрани как: `items_raw.png` (заменит старую)

```
Edit the attached sprite sheet. Keep all other items exactly the same, same size, positions and style.
ONLY CHANGE two items: 1) third row, third item: recolor it to a pale white-blue crystal shard (not gold). 2) fourth row, second item: replace the green leaf with a single red dragon scale, rounded and glossy with overlapping ridges, clearly a reptile scale.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 2. Предметы: Слитки и обработанное (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_processed.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): gold ingot, silver ingot, iron ingot, copper ingot, steel ingot, cut ruby, cut sapphire, cut emerald, cut amethyst, cut diamond, gold coin, silver coin, gold wire coil, bundle of iron nails, molten gold drop, polished obsidian.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 3. Предметы: Сокровища (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_treasure.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): golden crown, silver tiara, golden goblet, jeweled ring, ruby necklace, gold bracelet, royal scepter, jeweled sword, knight shield, golden helmet, small treasure chest, gold cat statue, jeweled egg, golden key, pocket watch, music box.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 4. Предметы: Редкие и легендарные (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_legendary.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): red dragon egg, blue dragon egg, golden dragon egg, ancient rune stone, enchanted amulet, wizard ring, cursed crown with dark purple glow, phoenix feather, star crystal, moon pearl, king's seal, magic lamp, crystal skull, ancient coin, golden harp, holy grail.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 5. Предметы: Новогодние (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_newyear.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): gingerbread coin, candy-cane ingot, snowflake crystal, frozen ruby, golden christmas ornament, snow globe, golden gift box, star tree topper, ice crown, frosted goblet, holly ring, festive bell, small sled with gold, golden snowman statue, jeweled mittens, ice dragon egg.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 2. Лента, пол, декор

### 6. Куски конвейера (новый чат + прикрепи raw_dragon.png)
Сохрани как: `belts.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 tiles in a 4x4 grid with equal spacing, each item centered in its cell, all tiles the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
Conveyor belt tiles for a top-down puzzle game, each tile exactly square, dark grey rubber belt with metal rivets and side rails. TILES in order: straight horizontal, straight vertical, corner up-right, corner right-down, corner down-left, corner left-up, T-splitter (one in, two out), merger (two in, one out), bridge crossing over another belt, start piece with a small hopper, end piece with a small funnel, broken belt with a gap and sparks, straight belt golden skin, straight belt lava-glow skin, straight belt ice skin, empty slot marked only by dashed yellow corner brackets.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 7. Пол пещеры (новый чат + прикрепи raw_dragon.png)
Сохрани как: `floor.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sheet of 16 square seamless floor tiles in a 4x4 grid, each tile fills its whole cell edge to edge and tiles seamlessly with copies of itself, 1024x1024. TILES: 4 grey cave stone, 2 cracked stone with faint lava glow, 2 stone with gold dust, 2 mossy stone, 2 dark obsidian, 2 small lava pool, 2 crystal-studded stone.
Fill the whole image edge to edge, no magenta background.
```

### 8. Декор и препятствия (новый чат + прикрепи raw_dragon.png)
Сохрани как: `decor.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order: stalagmite, rock pile, small gold coin pile, big gold coin pile, lava crack in the floor, glowing crystal cluster, wooden barrel, wooden crate, torch on a stand, skull on rocks, minecart rail piece, broken pickaxe, treasure sack, bones, mushroom cluster, steam vent.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 3. Станции (по одной на картинку)

### 9. Станция: Вагонетка (источник) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_minecart.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a mine cart on short rails full of raw ore, with a small wooden chute.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 10. Станция: Плавильня (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_furnace.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a round stone smelting furnace with an open glowing fire mouth and a chimney.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 11. Станция: Ювелирный стол (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_jeweler.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a jeweler's wooden workbench with a magnifying lens, tiny tools and a gem.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 12. Станция: Котёл слияния (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_mixer.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a bubbling alchemy cauldron that fuses metal and gems, green-gold glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 13. Станция: Монетный пресс (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_coinpress.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a heavy iron coin press with a lever and a stack of gold coins.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 14. Станция: Полировальный станок (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_polisher.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a spinning polishing wheel machine with sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 15. Станция: Сундук-приёмник (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_chest.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a big wooden treasure chest, lid open, gold inside.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 16. Станция: Доска заказов (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_orders.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a wooden notice board with pinned order scrolls.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 17. Станция: Портал (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_portal.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a stone archway portal with a swirling orange glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 18. Станция: Гора золота 1 (крошечная) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_hoard_1.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a tiny pile of gold coins.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 19. Станция: Гора золота 2 (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_hoard_2.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a medium pile of gold coins with a few gems.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 20. Станция: Гора золота 3 (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_hoard_3.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: a big pile of gold coins with a crown and goblets on top.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 21. Станция: Гора золота 4 (огромная) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `st_hoard_4.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale as the anvil in the reference, 1024x1024.
BUILDING: an enormous hoard of gold coins, crowns, goblets, swords and gems.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 4. Мастер-кадры персонажей

### 22. Имп-шахтёр: мастер-кадр (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `imp_miner_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.
CHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a miner holding a pickaxe resting on the shoulder, small helmet with a lamp.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 23. Имп-ювелир: мастер-кадр (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `imp_jeweler_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.
CHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a jeweler with a magnifying monocle, holding tiny tweezers.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 24. Имп-смазчик: мастер-кадр (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `imp_oiler_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.
CHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a oiler holding an oil can at the chest, wearing goggles.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 25. Имп-носильщик: мастер-кадр (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `imp_carrier_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.
CHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a carrier holding a big gold sack over the shoulder.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 26. Имп-бригадир: мастер-кадр (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `imp_foreman_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, facing right, slightly crouched pose, filling about 60% of the image, 1024x1024.
CHARACTER: the same small red imp as in the attached imp image (same head, horns, face, wings, tail, loincloth, proportions), as a foreman holding a clipboard, a whistle around the neck.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 27. Дракон-малыш: мастер-кадр (новый чат + прикрепи raw_dragon.png)
Сохрани как: `dragon_1_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, filling about 70% of the image, 1024x1024.
CHARACTER: the same cute green dragon as in the reference, tiny baby dragon with a big head and small wings, curled up sleeping on a small pile of gold coins. Must read clearly at 128 pixels.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 28. Дракон-подросток: мастер-кадр (новый чат + прикрепи raw_dragon.png)
Сохрани как: `dragon_2_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, filling about 70% of the image, 1024x1024.
CHARACTER: the same cute green dragon as in the reference, young dragon curled up sleeping on a medium pile of gold. Must read clearly at 128 pixels.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 29. Взрослый дракон: мастер-кадр (новый чат + прикрепи raw_dragon.png)
Сохрани как: `dragon_3_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, filling about 70% of the image, 1024x1024.
CHARACTER: the same cute green dragon as in the reference, adult dragon curled up sleeping on a big pile of gold with a crown and goblets. Must read clearly at 128 pixels.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 30. Древний дракон: мастер-кадр (новый чат + прикрепи raw_dragon.png)
Сохрани как: `dragon_4_master.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Master character sheet: one single character centered, filling about 70% of the image, 1024x1024.
CHARACTER: the same cute green dragon as in the reference, ancient huge dragon with long horns and a beard, sleeping on an enormous hoard. Must read clearly at 128 pixels.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 5. Фоны локаций (формат 9:16)

### 31. Фон: Пещера (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_cave.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: warm stone cave with lava pools and gold veins. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 32. Фон: Вулкан (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_volcano.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: volcano interior with lava rivers and red glow. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 33. Фон: Ледник (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_ice.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: ice glacier cave with blue crystals and snow. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 34. Фон: Подземное озеро (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_lake.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: underground lake cave with glowing mushrooms and water. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 35. Фон: Небесный замок (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_sky.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: sky castle treasury with a marble floor and clouds at the edges. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 36. Фон: Новогодняя пещера (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_newyear.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: cozy winter cave with garlands and snow. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```


## Часть 6. Интерфейс

### 37. Иконки валют и ресурсов (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_icons_currency.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 icons in a 4x4 grid with equal spacing, each item centered in its cell, all icons the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ICONS in order: gold coin stack, red gem, energy lightning bolt, dragon rune stone, heart, star, key, order scroll, clock, golden chest key, event ticket, trophy, VIP crown, hourglass, fire streak, blue sleep potion bottle.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 38. Иконки бустеров и кнопок (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_icons_actions.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 icons in a 4x4 grid with equal spacing, each item centered in its cell, all icons the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ICONS in order: belt piece with a plus sign, undo arrow, blue sleep potion, magnifying glass, shuffle arrows, x2 lightning speed boost, magnet, bomb, play button, pause button, settings gear, shop cart, album book, map scroll, gift box, video play button.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 39. UI-кит: кнопки и панели (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_kit.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Mobile game UI kit sheet, every element separated by empty space, no text on any element, 1024x1024. ELEMENTS: wide wooden button, same button pressed, green confirm button, red cancel button, golden premium button, round icon button, wooden panel frame with iron corners and an empty center (for 9-slice scaling), parchment popup panel with wooden rods top and bottom, dark stone panel, empty progress bar, full gold progress bar, active tab, inactive tab, currency counter plate, close X button, red notification dot.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 40. Рамки карточек альбома (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_card_frames.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
5 collectible card frames in a row, same size, empty center, no text, 1024x1024: common (stone grey), rare (blue steel), epic (purple with gems), legendary (gold with sparkles), cursed (dark purple with green glow).
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 41. Сундуки (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_chests.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
6 chests in a 3x2 grid, same size, 1024x1024: wooden chest closed, wooden chest open with glow, silver chest closed, silver chest open, golden chest closed, golden chest open with beams of light.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 42. Иконка приложения (новый чат + прикрепи raw_dragon.png)
Сохрани как: `app_icon.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Mobile app icon, 1024x1024: close-up of the cute green dragon sleeping on gold coins, one eye slightly open and peeking, a small red imp with a hammer in the corner, warm golden glow, rich colors, composition fills the whole square.
Fill the whole image edge to edge, no magenta background.
```

### 43. Дракон для логотипа (новый чат + прикрепи raw_dragon.png)
Сохрани как: `logo_dragon.png`

Сам текст логотипа наложу шрифтом, Gemini часто ошибается в буквах.

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single sprite: the cute green dragon from the reference curled up asleep in a long flat pose, as if lying on top of a title text, with three small 'Z' sleep bubbles, 1024x1024.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 7. Рекламные скриншоты (формат 9:16)

### 44. Скриншот: Хук «почини ленту» (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ad_fix.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 mobile game screenshot, underground dragon treasury: conveyor belts carry ore to furnaces and anvils, red imps work, a sleeping green dragon on a gold pile, one belt tile missing and marked with yellow corner brackets. Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.
Fill the whole image edge to edge, no magenta background.
```

### 45. Скриншот: Хук «не разбуди» (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ad_wake.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 mobile game screenshot, underground dragon treasury: the dragon is waking up angry with smoke from its nostrils, a belt is jammed and items are piling up. Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.
Fill the whole image edge to edge, no magenta background.
```

### 46. Скриншот: Результат (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ad_hoard.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 mobile game screenshot, underground dragon treasury: a huge golden hoard, the ancient dragon wearing a crown, many imps celebrating, confetti. Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.
Fill the whole image edge to edge, no magenta background.
```

### 47. Скриншот: Коллекции (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ad_album.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 mobile game screenshot, underground dragon treasury: an album screen with rows of collectible treasure cards in gold frames, some locked. Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.
Fill the whole image edge to edge, no magenta background.
```

### 48. Скриншот: Ледник (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ad_ice.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 mobile game screenshot, underground dragon treasury: ice glacier cave version of the factory with blue imps in scarves. Wooden UI bar on top with gem, gold and ingot counters, tool hotbar at the bottom.
Fill the whole image edge to edge, no magenta background.
```


## Часть 8. Ивенты и новые локации

### 49. Предметы: Хэллоуин (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_halloween.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): golden pumpkin, candy corn ingot, bat-wing coin, cursed skull goblet, witch hat with gems, ghost crystal, spider-web necklace, black cat statue, poison apple, cauldron of gold, jack-o-lantern crown, bone key, haunted mirror, candle with green flame, mummy scarab amulet, vampire ring.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 50. Предметы: День влюблённых (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_valentine.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): heart-shaped ruby, rose gold ingot, love letter with wax seal, heart locket, golden rose, cupid arrow, chocolate gold coin, pink diamond ring, heart crown, double goblet, kiss-print coin, heart music box, pearl heart necklace, love potion bottle, golden swan statue, heart key.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 51. Предметы: Весна и Пасха (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_spring.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): painted golden egg, jeweled easter egg, flower crown, emerald leaf, golden tulip, bird nest with gems, golden bunny statue, honey pot, butterfly brooch, rainbow crystal, spring bell, daisy ring, seed pouch, watering can of gold, green dragon egg with flowers, crystal raindrop.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 52. Предметы: Лето и пляж (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_summer.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): golden seashell, pearl, coral branch, pirate coin, treasure map, golden starfish, message in a bottle, sun amulet, golden crab statue, anchor of gold, sapphire wave crystal, golden sunglasses, coconut cup with gems, captain hat, golden trident, sea dragon egg.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 53. Предметы: Лунный Новый год (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `items_lunar.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order (left to right, top to bottom): red envelope with gold, golden lantern, jade dragon statue, jade coin with square hole, golden fan, lucky cat statue, red silk knot, firecracker gold bar, porcelain vase, golden mandarin orange, jade bracelet, dragon pearl, golden chopsticks, tea cup with gems, imperial seal, golden koi fish.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 54. Фон: Хэллоуин (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_halloween.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: spooky cave with jack-o-lanterns, cobwebs, green candles and warm orange glow. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 55. Фон: День влюблённых (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_valentine.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: warm cave decorated with red hearts, rose petals and golden ribbons. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 56. Фон: Весна (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_spring.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: cave opening to a spring meadow with flowers, moss and painted eggs. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 57. Фон: Лето и пляж (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_summer.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: sea cave with sand, shells, shallow turquoise water and a pirate shipwreck at the edge. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 58. Фон: Лунный Новый год (ивент) (новый чат + прикрепи raw_dragon.png)
Сохрани как: `bg_lunar.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game. The central 70% is an empty plain floor area with no objects; decoration only along the edges. LOCATION: cave decorated with red paper lanterns, jade statues and gold dragon ribbons. No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 59. Декор локации: Вулкан (новый чат + прикрепи raw_dragon.png)
Сохрани как: `decor_volcano.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order: basalt column, lava fountain, obsidian spike, ash pile, fire geyser, cooled lava rock, burning bush, molten gold puddle, charred bones, magma crystal, smoking crack, iron cage, fire torch, volcanic bomb, red mushroom, chain bridge post.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 60. Декор локации: Ледник (новый чат + прикрепи raw_dragon.png)
Сохрани как: `decor_ice.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order: ice stalagmite, snow pile, frozen chest, ice crystal cluster, frozen waterfall piece, snowman, icicle rock, frozen barrel, blue torch, mammoth tusk, ice block, frosted crate, sled, frozen gold pile, snowy pine, ice vent.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 61. Декор локации: Подземное озеро (новый чат + прикрепи raw_dragon.png)
Сохрани как: `decor_lake.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order: glowing blue mushroom cluster, water lily, small boat, wooden pier post, fishing net, coral rock, giant shell, glowing algae rock, frog statue, wet barrel, lantern on a pole, rope coil, crab, waterfall rock, reed bush, sunken chest.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 62. Декор локации: Небесный замок (новый чат + прикрепи raw_dragon.png)
Сохрани как: `decor_sky.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 items in a 4x4 grid with equal spacing, each item centered in its cell, all items the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ITEMS in order: marble column, cloud puff, golden statue, fountain, banner pole, white marble crate, angel bell, golden throne, wind vane, floating crystal, marble vase, rainbow arch piece, golden lamp, griffin statue, flower urn, star pedestal.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 63. Баннеры ивентов (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_event_banners.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
6 wide horizontal banner plates stacked vertically with space between them, no text, 1024x1024: new year (snow and garlands), halloween (pumpkins and bats), valentine (hearts and ribbons), spring (flowers and eggs), summer (shells and waves), lunar new year (red lanterns and jade).
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 64. Значки ивентов и пропуска (новый чат + прикрепи raw_dragon.png)
Сохрани как: `ui_event_icons.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 icons in a 4x4 grid with equal spacing, each item centered in its cell, all icons the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
ICONS in order: snowflake medal, pumpkin medal, heart medal, flower medal, shell medal, lantern medal, golden season pass ticket, silver season pass ticket, lock, checkmark, bronze trophy, silver trophy, gold trophy, leaderboard podium, crossed hammers badge, sleeping dragon badge.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 9. Позы и анимации импов

**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате.

### 65. Кузнец: hammer_up (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_hammer_up.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the hammer is raised high above the head, ready to strike
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 66. Кузнец: hammer_mid (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_hammer_mid.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the hammer is halfway down, in motion
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 67. Кузнец: hammer_hit (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_hammer_hit.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the hammer hits the anvil level, body leaning forward, eyes squinted
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 68. Кузнец: wipe (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_wipe.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: resting, wiping sweat from the forehead with the free hand, hammer lowered
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 69. Кузнец: cheer (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_cheer.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: jumping happily with both arms up, hammer held up high, big smile
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 70. Кузнец: scared (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_scared.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: frozen in fear, ears down, looking back over the shoulder, hammer clutched to the chest
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 71. Кузнец: sleep (новый чат + прикрепи imp_master2.png)
Сохрани как: `imp_smith_sleep.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: sitting and dozing, head down, hammer resting on the lap
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 72. Шахтёр: swing_up (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_swing_up.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the pickaxe is raised high behind the head
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 73. Шахтёр: swing_hit (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_swing_hit.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the pickaxe strikes down in front at ground level
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 74. Шахтёр: walk_0 (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_walk_0.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, left leg forward, pickaxe on the shoulder
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 75. Шахтёр: walk_1 (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_walk_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, right leg forward, pickaxe on the shoulder
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 76. Шахтёр: cheer (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_cheer.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: jumping happily, pickaxe raised up
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 77. Шахтёр: scared (новый чат + прикрепи imp_miner_master.png)
Сохрани как: `imp_miner_scared.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: frozen in fear, looking back over the shoulder
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 78. Ювелир: inspect (новый чат + прикрепи imp_jeweler_master.png)
Сохрани как: `imp_jeweler_inspect.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: holding a gem close to the monocle, inspecting it
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 79. Ювелир: place (новый чат + прикрепи imp_jeweler_master.png)
Сохрани как: `imp_jeweler_place.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: leaning forward, placing a gem with the tweezers
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 80. Ювелир: cheer (новый чат + прикрепи imp_jeweler_master.png)
Сохрани как: `imp_jeweler_cheer.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: holding a sparkling gem up high, delighted
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 81. Ювелир: scared (новый чат + прикрепи imp_jeweler_master.png)
Сохрани как: `imp_jeweler_scared.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: frozen in fear, gem hidden behind the back
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 82. Смазчик: pour (новый чат + прикрепи imp_oiler_master.png)
Сохрани как: `imp_oiler_pour.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: tilting the oil can forward, a thin stream of oil pouring down
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 83. Смазчик: walk_0 (новый чат + прикрепи imp_oiler_master.png)
Сохрани как: `imp_oiler_walk_0.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, left leg forward, can at the chest
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 84. Смазчик: walk_1 (новый чат + прикрепи imp_oiler_master.png)
Сохрани как: `imp_oiler_walk_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, right leg forward, can at the chest
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 85. Смазчик: scared (новый чат + прикрепи imp_oiler_master.png)
Сохрани как: `imp_oiler_scared.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: frozen in fear, hugging the oil can
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 86. Носильщик: walk_0 (новый чат + прикрепи imp_carrier_master.png)
Сохрани как: `imp_carrier_walk_0.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, left leg forward, sack on the shoulder
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 87. Носильщик: walk_1 (новый чат + прикрепи imp_carrier_master.png)
Сохрани как: `imp_carrier_walk_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: walking right, right leg forward, sack on the shoulder
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 88. Носильщик: drop (новый чат + прикрепи imp_carrier_master.png)
Сохрани как: `imp_carrier_drop.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: bending forward, dropping the sack down in front, coins spilling
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 89. Носильщик: tired (новый чат + прикрепи imp_carrier_master.png)
Сохрани как: `imp_carrier_tired.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: standing bent over, out of breath, sack on the ground
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 90. Бригадир: point (новый чат + прикрепи imp_foreman_master.png)
Сохрани как: `imp_foreman_point.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: pointing forward with the clipboard hand, commanding
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 91. Бригадир: whistle (новый чат + прикрепи imp_foreman_master.png)
Сохрани как: `imp_foreman_whistle.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: blowing the whistle, cheeks puffed
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 92. Бригадир: cheer (новый чат + прикрепи imp_foreman_master.png)
Сохрани как: `imp_foreman_cheer.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: throwing the clipboard up in joy
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 93. Бригадир: scared (новый чат + прикрепи imp_foreman_master.png)
Сохрани как: `imp_foreman_scared.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: frozen in fear, hiding behind the clipboard
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 10. Состояния дракона (по 6 на каждую стадию)

**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате.

### 94. Дракон-малыш: breath_in (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_breath_in.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest and belly inflated as it breathes in
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 95. Дракон-малыш: breath_out (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_breath_out.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest deflated, a small puff of smoke from the nostrils
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 96. Дракон-малыш: peek (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_peek.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still lying, one eye half open, peeking suspiciously
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 97. Дракон-малыш: angry (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_angry.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: head raised, both eyes wide open and angry, smoke from the nostrils, wings slightly spread
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 98. Дракон-малыш: happy (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_happy.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake and happy, smiling with closed eyes, tail wagging
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 99. Дракон-малыш: eat (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `dragon_1_eat.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake, munching a gold coin, cheeks full
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 100. Дракон-подросток: breath_in (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_breath_in.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest and belly inflated as it breathes in
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 101. Дракон-подросток: breath_out (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_breath_out.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest deflated, a small puff of smoke from the nostrils
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 102. Дракон-подросток: peek (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_peek.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still lying, one eye half open, peeking suspiciously
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 103. Дракон-подросток: angry (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_angry.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: head raised, both eyes wide open and angry, smoke from the nostrils, wings slightly spread
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 104. Дракон-подросток: happy (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_happy.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake and happy, smiling with closed eyes, tail wagging
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 105. Дракон-подросток: eat (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `dragon_2_eat.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake, munching a gold coin, cheeks full
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 106. Дракон-взрослый: breath_in (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_breath_in.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest and belly inflated as it breathes in
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 107. Дракон-взрослый: breath_out (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_breath_out.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest deflated, a small puff of smoke from the nostrils
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 108. Дракон-взрослый: peek (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_peek.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still lying, one eye half open, peeking suspiciously
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 109. Дракон-взрослый: angry (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_angry.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: head raised, both eyes wide open and angry, smoke from the nostrils, wings slightly spread
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 110. Дракон-взрослый: happy (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_happy.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake and happy, smiling with closed eyes, tail wagging
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 111. Дракон-взрослый: eat (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `dragon_3_eat.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake, munching a gold coin, cheeks full
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 112. Дракон-древний: breath_in (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_breath_in.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest and belly inflated as it breathes in
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 113. Дракон-древний: breath_out (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_breath_out.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still sleeping, chest deflated, a small puff of smoke from the nostrils
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 114. Дракон-древний: peek (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_peek.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: still lying, one eye half open, peeking suspiciously
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 115. Дракон-древний: angry (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_angry.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: head raised, both eyes wide open and angry, smoke from the nostrils, wings slightly spread
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 116. Дракон-древний: happy (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_happy.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake and happy, smiling with closed eyes, tail wagging
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 117. Дракон-древний: eat (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `dragon_4_eat.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: awake, munching a gold coin, cheeks full
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 11. Скины

**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате. Позы для скинов отдельно не нужны: я перекрашу готовые позы под скин в коде.

### 118. Скин импа: knight (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_knight.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: wearing a small steel knight helmet and chest armor
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 119. Скин импа: pirate (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_pirate.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: wearing a pirate bandana, eye patch and a striped shirt
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 120. Скин импа: wizard (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_wizard.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: wearing a blue wizard hat with stars and a short cape
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 121. Скин импа: santa (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_santa.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: wearing a red santa hat and a white fur collar
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 122. Скин импа: pumpkin (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_pumpkin.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: wearing a carved pumpkin helmet
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 123. Скин импа: golden (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_golden.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: the whole body is shiny gold metal, like a living gold statue
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 124. Скин импа: frost (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_frost.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: pale ice-blue skin with a knitted scarf and frost on the horns
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 125. Скин импа: shadow (новый чат + прикрепи imp_master2.png)
Сохрани как: `skin_imp_shadow.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: dark charcoal skin with glowing orange eyes
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 126. Скины молота (новый чат + прикрепи raw_dragon.png и imp_master2.png)
Сохрани как: `skin_hammers.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 16 hammers in a 4x4 grid with equal spacing, each item centered in its cell, all hammers the same size, every item clearly different from the others in shape and color (each must read clearly at 64 pixels), 1024x1024.
HAMMERS in order, all the same size and angle as the imp's hammer: iron, steel, golden, ruby-studded, ice crystal, lava rock, bone, wooden mallet, rune-engraved, dragon-head, candy cane, pumpkin, heart, seashell, jade, lightning.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 127. Скин дракона red: стадия 1 (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `skin_dragon_red_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to deep red with gold belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 128. Скин дракона red: стадия 2 (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `skin_dragon_red_2.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to deep red with gold belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 129. Скин дракона red: стадия 3 (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `skin_dragon_red_3.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to deep red with gold belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 130. Скин дракона red: стадия 4 (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `skin_dragon_red_4.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to deep red with gold belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 131. Скин дракона ice: стадия 1 (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `skin_dragon_ice_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to pale ice blue with white belly and frosty horns
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 132. Скин дракона ice: стадия 2 (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `skin_dragon_ice_2.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to pale ice blue with white belly and frosty horns
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 133. Скин дракона ice: стадия 3 (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `skin_dragon_ice_3.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to pale ice blue with white belly and frosty horns
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 134. Скин дракона ice: стадия 4 (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `skin_dragon_ice_4.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to pale ice blue with white belly and frosty horns
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 135. Скин дракона golden: стадия 1 (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `skin_dragon_golden_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to shiny gold
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 136. Скин дракона golden: стадия 2 (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `skin_dragon_golden_2.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to shiny gold
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 137. Скин дракона golden: стадия 3 (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `skin_dragon_golden_3.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to shiny gold
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 138. Скин дракона golden: стадия 4 (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `skin_dragon_golden_4.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to shiny gold
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 139. Скин дракона shadow: стадия 1 (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `skin_dragon_shadow_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to dark charcoal with glowing orange belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 140. Скин дракона shadow: стадия 2 (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `skin_dragon_shadow_2.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to dark charcoal with glowing orange belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 141. Скин дракона shadow: стадия 3 (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `skin_dragon_shadow_3.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to dark charcoal with glowing orange belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 142. Скин дракона shadow: стадия 4 (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `skin_dragon_shadow_4.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to dark charcoal with glowing orange belly
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 143. Скин дракона jade: стадия 1 (новый чат + прикрепи dragon_1_master.png)
Сохрани как: `skin_dragon_jade_1.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to jade green with red accents, lunar style
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 144. Скин дракона jade: стадия 2 (новый чат + прикрепи dragon_2_master.png)
Сохрани как: `skin_dragon_jade_2.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to jade green with red accents, lunar style
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 145. Скин дракона jade: стадия 3 (новый чат + прикрепи dragon_3_master.png)
Сохрани как: `skin_dragon_jade_3.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to jade green with red accents, lunar style
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 146. Скин дракона jade: стадия 4 (новый чат + прикрепи dragon_4_master.png)
Сохрани как: `skin_dragon_jade_4.png`

```
Edit the attached image. Keep exactly the same character design, colors, outlines, pixel size, proportions and all small details (horns, wings, tail, tools). Keep the same size and the same position in the frame; the feet stay on the same line.
ONLY CHANGE: change only the scale color to jade green with red accents, lunar style
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 12. Редкость предметов

**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате.

### 147. items_raw → golden (новый чат + прикрепи items_raw.png)
Сохрани как: `items_raw_golden.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: turn every item into shiny polished gold with small sparkles.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 148. items_raw → cursed (новый чат + прикрепи items_raw.png)
Сохрани как: `items_raw_cursed.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: give every item a dark tint with a faint green glow and small dark cracks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 149. items_raw → frozen (новый чат + прикрепи items_raw.png)
Сохрани как: `items_raw_frozen.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: cover every item with a thin layer of blue ice and frost.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 150. items_processed → golden (новый чат + прикрепи items_processed.png)
Сохрани как: `items_processed_golden.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: turn every item into shiny polished gold with small sparkles.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 151. items_processed → cursed (новый чат + прикрепи items_processed.png)
Сохрани как: `items_processed_cursed.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: give every item a dark tint with a faint green glow and small dark cracks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 152. items_processed → frozen (новый чат + прикрепи items_processed.png)
Сохрани как: `items_processed_frozen.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: cover every item with a thin layer of blue ice and frost.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 153. items_treasure → golden (новый чат + прикрепи items_treasure.png)
Сохрани как: `items_treasure_golden.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: turn every item into shiny polished gold with small sparkles.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 154. items_treasure → cursed (новый чат + прикрепи items_treasure.png)
Сохрани как: `items_treasure_cursed.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: give every item a dark tint with a faint green glow and small dark cracks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 155. items_treasure → frozen (новый чат + прикрепи items_treasure.png)
Сохрани как: `items_treasure_frozen.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: cover every item with a thin layer of blue ice and frost.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 156. items_legendary → golden (новый чат + прикрепи items_legendary.png)
Сохрани как: `items_legendary_golden.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: turn every item into shiny polished gold with small sparkles.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 157. items_legendary → cursed (новый чат + прикрепи items_legendary.png)
Сохрани как: `items_legendary_cursed.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: give every item a dark tint with a faint green glow and small dark cracks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 158. items_legendary → frozen (новый чат + прикрепи items_legendary.png)
Сохрани как: `items_legendary_frozen.png`

```
Edit the attached sprite sheet. Keep every item exactly the same shape, size and position in its cell.
ONLY CHANGE: cover every item with a thin layer of blue ice and frost.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 13. Состояния станций

**Правки мастер-кадра.** Каждый промпт в новом чате. Прикрепи ТОЛЬКО указанный мастер-кадр (без raw_dragon.png), всегда исходный мастер, а не предыдущую правку. Если поза скопировала мастер, переделай в новом чате.

### 159. Вагонетка: work (новый чат + прикрепи st_minecart.png)
Сохрани как: `st_minecart_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 160. Вагонетка: broken (новый чат + прикрепи st_minecart.png)
Сохрани как: `st_minecart_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 161. Вагонетка: lvl2 (новый чат + прикрепи st_minecart.png)
Сохрани как: `st_minecart_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 162. Вагонетка: lvl3 (новый чат + прикрепи st_minecart.png)
Сохрани как: `st_minecart_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 163. Плавильня: work (новый чат + прикрепи st_furnace.png)
Сохрани как: `st_furnace_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 164. Плавильня: broken (новый чат + прикрепи st_furnace.png)
Сохрани как: `st_furnace_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 165. Плавильня: lvl2 (новый чат + прикрепи st_furnace.png)
Сохрани как: `st_furnace_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 166. Плавильня: lvl3 (новый чат + прикрепи st_furnace.png)
Сохрани как: `st_furnace_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 167. Ювелирный стол: work (новый чат + прикрепи st_jeweler.png)
Сохрани как: `st_jeweler_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 168. Ювелирный стол: broken (новый чат + прикрепи st_jeweler.png)
Сохрани как: `st_jeweler_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 169. Ювелирный стол: lvl2 (новый чат + прикрепи st_jeweler.png)
Сохрани как: `st_jeweler_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 170. Ювелирный стол: lvl3 (новый чат + прикрепи st_jeweler.png)
Сохрани как: `st_jeweler_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 171. Котёл: work (новый чат + прикрепи st_mixer.png)
Сохрани как: `st_mixer_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 172. Котёл: broken (новый чат + прикрепи st_mixer.png)
Сохрани как: `st_mixer_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 173. Котёл: lvl2 (новый чат + прикрепи st_mixer.png)
Сохрани как: `st_mixer_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 174. Котёл: lvl3 (новый чат + прикрепи st_mixer.png)
Сохрани как: `st_mixer_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 175. Пресс: work (новый чат + прикрепи st_coinpress.png)
Сохрани как: `st_coinpress_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 176. Пресс: broken (новый чат + прикрепи st_coinpress.png)
Сохрани как: `st_coinpress_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 177. Пресс: lvl2 (новый чат + прикрепи st_coinpress.png)
Сохрани как: `st_coinpress_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 178. Пресс: lvl3 (новый чат + прикрепи st_coinpress.png)
Сохрани как: `st_coinpress_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 179. Полировка: work (новый чат + прикрепи st_polisher.png)
Сохрани как: `st_polisher_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 180. Полировка: broken (новый чат + прикрепи st_polisher.png)
Сохрани как: `st_polisher_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 181. Полировка: lvl2 (новый чат + прикрепи st_polisher.png)
Сохрани как: `st_polisher_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 182. Полировка: lvl3 (новый чат + прикрепи st_polisher.png)
Сохрани как: `st_polisher_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 183. Сундук: work (новый чат + прикрепи st_chest.png)
Сохрани как: `st_chest_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 184. Сундук: broken (новый чат + прикрепи st_chest.png)
Сохрани как: `st_chest_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 185. Сундук: lvl2 (новый чат + прикрепи st_chest.png)
Сохрани как: `st_chest_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 186. Сундук: lvl3 (новый чат + прикрепи st_chest.png)
Сохрани как: `st_chest_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 187. Доска заказов: work (новый чат + прикрепи st_orders.png)
Сохрани как: `st_orders_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 188. Доска заказов: broken (новый чат + прикрепи st_orders.png)
Сохрани как: `st_orders_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 189. Доска заказов: lvl2 (новый чат + прикрепи st_orders.png)
Сохрани как: `st_orders_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 190. Доска заказов: lvl3 (новый чат + прикрепи st_orders.png)
Сохрани как: `st_orders_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 191. Портал: work (новый чат + прикрепи st_portal.png)
Сохрани как: `st_portal_work.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it look busy: brighter glow, small smoke puffs and sparks.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 192. Портал: broken (новый чат + прикрепи st_portal.png)
Сохрани как: `st_portal_broken.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: make it broken: cracks, a loose plank, a dark smoke puff, no glow.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 193. Портал: lvl2 (новый чат + прикрепи st_portal.png)
Сохрани как: `st_portal_lvl2.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it: add iron reinforcements and brass details.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 194. Портал: lvl3 (новый чат + прикрепи st_portal.png)
Сохрани как: `st_portal_lvl3.png`

```
Edit the attached building sprite. Keep exactly the same building, shape, colors, size and position in the frame.
ONLY CHANGE: upgrade it further: gold trim, gems and a small red banner.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

## Доделки после партии 6–21

### 6a. Конвейер строго сверху (новый чат + прикрепи raw_dragon.png и belts.png)
Сохрани как: `belts_top.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference images: chunky dark outlines, warm cave lighting from top-left, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Redraw the conveyor tiles from the attached belt sheet, same style and colors, but STRICTLY TOP-DOWN (camera looking straight down): no rollers or side walls visible below the belt, every tile is a perfect square and the belt runs exactly to the tile edges so tiles connect seamlessly when placed side by side.
Sprite sheet: 4 tiles in a 2x2 grid, each tile filling its whole cell, 1024x1024.
TILES in order: 1) straight belt going UP with arrow chevrons pointing up; 2) T-splitter: belt enters from the BOTTOM edge and splits into two belts leaving through the LEFT and RIGHT edges, nothing leaves through the top edge, a small round brass gear hub in the middle, arrows point left and right; 3) bridge: a belt going UP passes under a short raised metal bridge carrying a belt going RIGHT, both belts reach their tile edges; 4) corner: belt enters from the BOTTOM edge and leaves through the RIGHT edge, arrows follow the curve.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 9a. Станция: Наковальня (новый чат + прикрепи raw_dragon.png и st_furnace.png)
Сохрани как: `st_anvil.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference images: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Single game building sprite for a top-down factory puzzle game, centered, filling about 70% of the image, same scale and style as the attached furnace, 1024x1024.
BUILDING: a heavy iron anvil on a thick tree-stump base, a big hammer leaning against it, a glowing orange-hot ingot lying on the anvil, a small water bucket beside it.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 32a. Фон: Вулкан, переделка (новый чат + прикрепи bg_cave.png)
Сохрани как: `bg_volcano.png` (старый уйдёт в _старое)

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, same pixel style, outline thickness and camera angle as the attached cave background. No text, no letters, no watermark, no frame.
Vertical 9:16 background for a top-down mobile puzzle game, same layout as the attached image: the central 70% is an empty plain floor area with no objects, decoration only along the edges. But the LOOK must be completely different from the attached cave: this is the INSIDE OF AN ACTIVE VOLCANO.
Floor: dark black-red basalt hexagon columns seen from above, thin glowing orange cracks between them.
Edges: wide bright rivers of flowing lava along the left and right sides, a glowing volcano crater opening at the top with red sky and rising sparks, black obsidian spikes, ash piles, small fire geysers, smoke wisps.
Colors: black, deep red, bright orange and yellow lava glow. No grey cave stone, no gold coins, no crystals.
No characters, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 41a. Открытый золотой сундук, переделка (новый чат + прикрепи ui_chests.png)
Сохрани как: `chest_gold_open.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the golden chests in the attached sheet. No text, no letters, no watermark, no frame.
Single sprite: the golden chest from the attached sheet, OPEN, full of gold coins and gems, with a warm golden glow inside the lid. NO light rays or beams, no sparkles outside the chest, no glow on the background. Centered, filling about 70% of the image, 1024x1024.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 39a. Значок уведомления и бейджи (новый чат + прикрепи ui_kit.png)
Сохрани как: `ui_badges.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached UI kit. No text, no letters, no watermark, no frame.
Sprite sheet of 4 game UI badges in a 2x2 grid, each badge BIG and filling most of its cell, 1024x1024: 1) round red notification dot with a thick dark outline and a white shine highlight; 2) round red badge with an empty white center circle (for a number); 3) golden star badge; 4) green round badge with a white check mark.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```


## Часть 15. «Поле 2.0»: живое поле, эффекты, карта

**Порядок:** сначала 200 (пол пещеры), 205, 206, 207, 208, потом 94–99 (дракон-малыш: дыхание, приоткрытый глаз, злой, довольный, ест), 65–67 (кузнец бьёт молотом), 72–73 (шахтёр), 82 (смазчик), 159 (вагонетка), 163 (плавильня), 215 (наковальня), затем 209–214, потом остальные полы 201–204.

### 200. Пол игрового поля: Пещера (новый чат + прикрепи bg_cave.png и raw_dragon.png)
Сохрани как: `board_cave.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Top-down floor texture for the puzzle board of a mobile game, viewed STRAIGHT DOWN (no perspective, no walls). Aspect ratio 3:4 (portrait), 1536x2048. warm stone cave floor: large worn flagstones of slate grey, thin gold veins in the cracks, a few small glowing lava cracks near the edges, scattered pebbles and gold dust. The floor must look like ONE continuous hand-painted surface, NOT a grid of identical tiles: no visible square grid, no repeating pattern, stones of different sizes. Keep it calm and slightly darker in the centre so belts and items placed on top stay readable; richer details and darker vignette only near the outer 10% of the edges. No characters, no objects taller than pebbles, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 201. Пол игрового поля: Вулкан (новый чат + прикрепи bg_volcano.png и raw_dragon.png)
Сохрани как: `board_volcano.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Top-down floor texture for the puzzle board of a mobile game, viewed STRAIGHT DOWN (no perspective, no walls). Aspect ratio 3:4 (portrait), 1536x2048. dark basalt hexagon floor with glowing orange lava seams between the stones, warm red glow, ash dust. The floor must look like ONE continuous hand-painted surface, NOT a grid of identical tiles: no visible square grid, no repeating pattern, stones of different sizes. Keep it calm and slightly darker in the centre so belts and items placed on top stay readable; richer details and darker vignette only near the outer 10% of the edges. No characters, no objects taller than pebbles, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 202. Пол игрового поля: Ледник (новый чат + прикрепи bg_ice.png и raw_dragon.png)
Сохрани как: `board_ice.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Top-down floor texture for the puzzle board of a mobile game, viewed STRAIGHT DOWN (no perspective, no walls). Aspect ratio 3:4 (portrait), 1536x2048. frozen cave floor: pale blue ice slabs with frost patterns over dark stone, little snow drifts at the edges, cold blue light. The floor must look like ONE continuous hand-painted surface, NOT a grid of identical tiles: no visible square grid, no repeating pattern, stones of different sizes. Keep it calm and slightly darker in the centre so belts and items placed on top stay readable; richer details and darker vignette only near the outer 10% of the edges. No characters, no objects taller than pebbles, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 203. Пол игрового поля: Подземное озеро (новый чат + прикрепи bg_lake.png и raw_dragon.png)
Сохрани как: `board_lake.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Top-down floor texture for the puzzle board of a mobile game, viewed STRAIGHT DOWN (no perspective, no walls). Aspect ratio 3:4 (portrait), 1536x2048. wet mossy cave floor: dark teal-green stone tiles with moss in the cracks, small puddles reflecting light, glowing blue mushrooms at the edges. The floor must look like ONE continuous hand-painted surface, NOT a grid of identical tiles: no visible square grid, no repeating pattern, stones of different sizes. Keep it calm and slightly darker in the centre so belts and items placed on top stay readable; richer details and darker vignette only near the outer 10% of the edges. No characters, no objects taller than pebbles, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 204. Пол игрового поля: Небесный замок (новый чат + прикрепи bg_sky.png и raw_dragon.png)
Сохрани как: `board_sky.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Top-down floor texture for the puzzle board of a mobile game, viewed STRAIGHT DOWN (no perspective, no walls). Aspect ratio 3:4 (portrait), 1536x2048. marble and gold castle floor in the clouds: white marble tiles with thin gold inlay lines, soft sky-blue light, wisps of cloud at the edges. The floor must look like ONE continuous hand-painted surface, NOT a grid of identical tiles: no visible square grid, no repeating pattern, stones of different sizes. Keep it calm and slightly darker in the centre so belts and items placed on top stay readable; richer details and darker vignette only near the outer 10% of the edges. No characters, no objects taller than pebbles, no conveyor belts, no buildings.
Fill the whole image edge to edge, no magenta background.
```

### 205. Рамка игрового поля (новый чат + прикрепи raw_dragon.png и board_cave.png)
Сохрани как: `board_frame.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
A rectangular frame that surrounds the puzzle board, seen straight from above: thick carved dark stone rim with gold trim and small gold rivets, a little gold coin pile and a small crystal on two corners, glowing lava crack along the bottom edge. Portrait 3:4, 1536x2048. The rim is about 6% of the width on every side, the WHOLE INSIDE of the frame is empty. Corners are decorated, the straight sides are plain and uniform so they can be stretched.
BACKGROUND: the empty inside of the frame and everything outside it is solid flat pure magenta #FF00FF. No gradient, no shadow on the background. Do not use pink or purple colors inside the frame.
```

### 206. Полотно ленты (бесшовная полоса) (новый чат + прикрепи raw_dragon.png и belts_top.png)
Сохрани как: `belt_strip.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
A perfectly seamless, tileable strip of conveyor belt seen STRAIGHT FROM ABOVE, running HORIZONTALLY from the left edge to the right edge of the image: dark rubber tread with raised horizontal ribs every 32 pixels, polished steel side rails with small brass rivets at top and bottom, a subtle highlight on the rails. Image 1024x256; the belt fills the full height; the left and right edges must match exactly so copies placed side by side join without a seam. No arrows, no chevrons, no rollers visible, no shadows outside the belt.
No magenta: the belt fills the whole image.
```

### 207. Клетки поля и подсветка (новый чат + прикрепи raw_dragon.png и board_cave.png)
Сохрани как: `board_slots.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 8 square overlay tiles in a 4x2 grid, each centered in its cell, all the same size, seen straight from above, 1024x512. In order: 1) empty build slot: a faint rounded square outline of small gold dots with soft glow, transparent middle; 2) the same slot glowing brightly gold (selected); 3) green glowing rounded square (good place); 4) red glowing rounded square with a small cross (can't place); 5) round gold pulse ring; 6) small stone pile that blocks a cell; 7) glowing tutorial target: gold ring with sparkles; 8) white hand pointer with index finger, cartoon, pointing down-left.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 208. Частицы и эффекты (новый чат + прикрепи raw_dragon.png)
Сохрани как: `fx_particles.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet of 16 small particle and effect sprites for a mobile game in a 4x4 grid, each centered in its cell, all the same size, 1024x1024. In order: 1) four-point golden sparkle star; 2) round soft golden glow dot; 3) orange fire spark; 4) small grey-white smoke puff; 5) brown dust puff; 6) spinning gold coin seen edge-on (thin); 7) gold coin tilted 45 degrees; 8) small red ruby glint; 9) blue magic sparkle; 10) white shine streak (diagonal glint); 11) lava ember (glowing orange blob); 12) small 'Z' sleep bubble, light blue, puffy; 13) red angry puff (cartoon anger mark); 14) golden light ray burst (sun rays) round; 15) green check glint; 16) heart-shaped golden sparkle.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 209. Тревога дракона: глаза (новый чат + прикрепи raw_dragon.png и dragon_1_master.png)
Сохрани как: `ui_dragon_eyes.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 4 icons in a 4x1 row, each centered, same size, 1024x256: big green dragon eye in a round dark stone socket with gold rim, in 4 states: 1) eye fully closed, calm, small 'z'; 2) eye one-third open, sleepy; 3) eye half open, worried, small sweat drop; 4) eye wide open, angry red glow, smoke puff.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 210. Заказы: табличка (новый чат + прикрепи raw_dragon.png и ui_kit.png)
Сохрани как: `ui_order_tag.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
A single small hanging wooden order tag for showing a requested item and a counter: rounded wooden plank hanging from two short chains, an empty round parchment circle on the left for the item, an empty space on the right for numbers, gold corner caps. Wide 2:1, 768x384, centered, nothing else.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 211. Победа: лента-заголовок и лучи (новый чат + прикрепи raw_dragon.png и ui_kit.png)
Сохрани как: `ui_victory.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 2 elements stacked vertically, each centered, 1024x1024. TOP: a wide red-and-gold festive ribbon banner for a title, with folded ends and small gold stars, the middle is EMPTY and flat (for text added later). BOTTOM: a round burst of soft golden light rays (sunburst) with a few sparkles, rays fading at the ends.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 212. Сундук открывается (3 кадра) (новый чат + прикрепи chest_gold.png)
Сохрани как: `chest_gold_anim.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Edit the attached golden chest into a 3-frame sprite sheet in a 3x1 row, 1536x512, every frame the SAME size, position and angle as the attached chest: 1) lid closed, chest slightly squashed down (anticipation), small sparkles leaking from the lid gap; 2) lid half open, bright golden light beams shining up from inside; 3) lid fully open, the chest full of gold coins and gems, strong light beams and sparkles above it. Keep the exact chest design and colors.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 213. Карта: медальоны уровней (новый чат + прикрепи raw_dragon.png и ui_kit.png)
Сохрани как: `map_nodes.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Sprite sheet: 6 round level medallions for a level map in a 3x2 grid, each centered, same size, 1024x683, carved and shiny, readable at 60 pixels. The CENTER of every medallion is an EMPTY flat area for a number. In order: 1) passed level: bronze-gold medallion with warm glow; 2) current level: big bright gold medallion with gem studs and a glowing aura; 3) locked level: dark grey stone medallion with a tiny padlock at the bottom; 4) hard level: gold medallion with a red gem border; 5) boss level: black-iron medallion with small dragon horns and red glow; 6) treasure level: medallion shaped like a chest lid with coins.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```

### 214. Карта: фон-тропа локации Пещера (новый чат + прикрепи bg_cave.png и raw_dragon.png)
Сохрани как: `map_cave.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Vertical 9:16 map background for the level map, 1080x1920, seen from above: a winding sandy-gold path snakes from the bottom to the top through a warm stone cave, with a few small bridges over lava cracks, mine carts, torches, crystals, gold piles and tiny imp workers along the path. The path itself is clear and wide (about 12% of the width) with nothing on it, so round level markers can be placed on it later. Rich, detailed, cozy.
Fill the whole image edge to edge, no magenta background.
```

### 215. Наковальня: работа (новый чат + прикрепи st_anvil.png)
Сохрани как: `st_anvil_work.png`

```
STYLE: crisp 16-bit pixel art for a cozy mobile game, exactly like the attached reference image: chunky dark outlines, warm cave lighting from top-left, top-down 3/4 camera angle, palette of warm gold, deep reds, slate grey stone and glowing orange lava. No text, no letters, no watermark, no frame.
Edit the attached anvil station. Keep the exact same size, position, angle and design. ONLY CHANGE: a glowing hot orange ingot lies on the anvil, bright sparks fly up, the metal glows.
BACKGROUND: solid flat pure magenta #FF00FF everywhere behind the subject. No gradient, no floor, no shadow on the background. Do not use pink or purple colors inside the subject.
```
