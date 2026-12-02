# Assemblies

Compiled C# libraries go here (`.dll`).

Alpha 4 runs on .NET 3.5 / Unity 4. When you add code:

1. Create a class library targeting **.NET Framework 3.5**.
2. Reference the game assemblies from `RimWorldWin_Data\Managed\`:
   - `Assembly-CSharp.dll`
   - `UnityEngine.dll`
3. Build the DLL into this folder.
4. Point a def at your class, e.g. `<thingClass>MyNamespace.MyBuilding</thingClass>`.

This folder is empty on purpose: the demo content uses only built-in game classes.
