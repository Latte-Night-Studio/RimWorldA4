# Assemblies

`LatteNightStarter.dll` contains the multi-storey implementation:
`Building_LN_Stairs`, `LN_MultiFloorMapComponent` and `LN_MultiFloor`.

Build it from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File tools/build.ps1
```

Alpha 4 runs on .NET 3.5 / Unity 4, so the script uses
`C:\Windows\Microsoft.NET\Framework\v3.5\csc.exe` and references:

- `Assembly-CSharp.dll`
- `UnityEngine.dll`

from `RimWorldWin_Data\Managed\`. The compiled DLL is copied here and is
included in release packages. Point a def at a custom class with
`<thingClass>Building_LN_Stairs</thingClass>` (short names work in Alpha 4).
