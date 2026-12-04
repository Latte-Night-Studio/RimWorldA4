# Latte Night Starter v0.2.1

Виправлення завантаження Royal bed і Blasting charge.

## Що виправлено

У v0.2.0 Royal bed (`LN_RoyalBed`) і Blasting charge (`LN_BlastingCharge`) не завантажувалися з помилкою:

```
Failed to find inheritance parent named LN_BuildingBase for ThingDef.
```

Причина: у RimWorld Alpha 4 наслідування `Name`/`ParentName` працює **лише в межах одного XML-файлу**. Базовий деф `LN_BuildingBase` був в `Buildings_Starter.xml`, а приклади — в `Buildings_VanillaExamples.xml`.

Тепер файл прикладів має власний базовий деф `LN_ExampleBuildingBase`. Royal bed, Blasting charge і Studio banner завантажуються без помилок.

Також `tools/validate-mod.ps1` тепер перевіряє, що `ParentName` посилається на `Name` у тому самому файлі, і не пропускає таку помилку знову.

## Встановлення

1. Розпакуйте zip у папку `Mods` гри:
   `C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods\`
2. Увімкніть **Latte Night Starter** у `Options` → `Mods`.
3. Виберіть **uk-UA** у `Options` → `Language`.
4. Перезапустіть гру.

Якщо v0.2.0 уже встановлено, замініть папку `Mods\LatteNightStarter` вмістом цього архіву.
