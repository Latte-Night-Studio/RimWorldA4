using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using Verse;

// True multi-storey support for RimWorld Alpha 4.
//
// Alpha 4 only keeps one Map alive at a time, so every storey is stored as a
// regular map file under Saves/LN_Floors/<chain>/f<level>.rim.  Stairs move the
// player's colonists to the requested storey and switch the active map with
// Application.LoadLevel("Gameplay").
//
// The first time a storey is requested, the current map is saved as the floor
// below, then the in-memory map is stripped down to terrain, roofs, walls and
// doors and saved as the new storey.  That gives a real upper storey that
// matches the floor below instead of a fake terrain overlay.

public class Building_LN_Stairs : Building
{
    public string floorChainId = "";
    public int floorLevel = 0;

    public override void ExposeData()
    {
        base.ExposeData();
        Scribe_Values.LookValue<string>(ref this.floorChainId, "lnFloorChain", "", false);
        Scribe_Values.LookValue<int>(ref this.floorLevel, "lnFloorLevel", 0, false);
    }

    public override void SpawnSetup()
    {
        base.SpawnSetup();
        if (string.IsNullOrEmpty(this.floorChainId))
        {
            LN_MultiFloor.InitializeStairs(this);
        }
    }

    public override IEnumerable<Command> GetCommands()
    {
        List<Command> commands = new List<Command>();
        List<Pawn> nearby = LN_MultiFloor.PawnsNear(this.Position);

        Command_Action up = new Command_Action();
        up.defaultLabel = Translator.Translate("LN_StairsGoUp");
        up.defaultDesc = Translator.Translate("LN_StairsGoUpDesc");
        up.icon = ContentFinder<Texture2D>.Get("UI/Commands/LN_StairsUp", true);
        up.hotKey = KeyCode.PageUp;
        up.action = delegate { LN_MultiFloor.TryTravel(this, 1); };
        if (nearby.Count == 0)
        {
            up.disabled = true;
            up.disabledReason = Translator.Translate("LN_StairsNoPawnsNearby");
        }
        commands.Add(up);

        if (this.floorLevel > 0)
        {
            Command_Action down = new Command_Action();
            down.defaultLabel = Translator.Translate("LN_StairsGoDown");
            down.defaultDesc = Translator.Translate("LN_StairsGoDownDesc");
            down.icon = ContentFinder<Texture2D>.Get("UI/Commands/LN_StairsDown", true);
            down.hotKey = KeyCode.PageDown;
            down.action = delegate { LN_MultiFloor.TryTravel(this, -1); };
            if (nearby.Count == 0)
            {
                down.disabled = true;
                down.disabledReason = Translator.Translate("LN_StairsNoPawnsNearby");
            }
            else if (!LN_MultiFloor.FloorExists(this.floorChainId, this.floorLevel - 1))
            {
                down.disabled = true;
                down.disabledReason = Translator.Translate("LN_StairsLowerFloorMissing");
            }
            commands.Add(down);
        }

        return commands;
    }

    public override string GetInspectString()
    {
        string text = base.GetInspectString();
        string floorLine = Translator.Translate("LN_StairsInspectFloor",
            new object[] { this.floorLevel + 1 });
        if (string.IsNullOrEmpty(text))
        {
            return floorLine;
        }
        return text + "\n" + floorLine;
    }
}

public class LN_MultiFloorMapComponent : MapComponent
{
    private int frames;

    // Saved with the map, so a regular save made on an upper storey keeps its
    // chain and level even when the file name does not encode them.
    public string chainId = "";
    public int level = 0;

    public override void ExposeData()
    {
        base.ExposeData();
        Scribe_Values.LookValue<string>(ref this.chainId, "lnFloorChain", "", false);
        Scribe_Values.LookValue<int>(ref this.level, "lnFloorLevel", 0, false);
    }

    public override void MapComponentUpdate()
    {
        this.frames++;
        if (this.frames == 2)
        {
            LN_MultiFloor.OnMapReady(this);
        }
    }
}

public static class LN_MultiFloor
{
    public const string FloorRoot = "LN_Floors";
    public const float TravelRadius = 8f;

    // Current map context.  Used when the player builds a new staircase on an
    // upper storey: it joins the same chain and storey number.
    public static string CurrentChainId = "";
    public static int CurrentLevel = 0;

    private class PendingTravel
    {
        public string chainId = "";
        public int level = 0;
        public IntVec3 stairsCell = IntVec3.Invalid;
        public List<Pawn> pawns = new List<Pawn>();
    }

    private static PendingTravel pending;

    // ------------------------------------------------------------ public API

    public static void InitializeStairs(Building_LN_Stairs stairs)
    {
        if (stairs == null)
        {
            return;
        }

        if (CurrentLevel > 0 && !string.IsNullOrEmpty(CurrentChainId))
        {
            stairs.floorChainId = CurrentChainId;
            stairs.floorLevel = CurrentLevel;
        }
        else
        {
            stairs.floorChainId = NewChainId();
            stairs.floorLevel = 0;
        }

        try
        {
            EnsureChainFolder(stairs.floorChainId);
            WriteMetadata(stairs.floorChainId, stairs.floorLevel, "created");
        }
        catch (Exception e)
        {
            Log.Warning("[LN] Could not prepare staircase storage: " + e.Message);
        }
    }

    public static List<Pawn> PawnsNear(IntVec3 cell)
    {
        List<Pawn> result = new List<Pawn>();
        Faction colony = Faction.OfColony;
        if (colony == null)
        {
            return result;
        }

        foreach (Pawn pawn in Find.ListerPawns.AllPawns)
        {
            if (pawn == null || pawn.destroyed || !pawn.spawnedInWorld)
            {
                continue;
            }
            if (pawn.playerController == null)
            {
                continue;
            }
            if (pawn.Faction != colony)
            {
                continue;
            }
            if (!pawn.Position.WithinHorizontalDistanceOf(cell, TravelRadius))
            {
                continue;
            }
            result.Add(pawn);
        }

        return result;
    }

    public static bool FloorExists(string chainId, int level)
    {
        if (string.IsNullOrEmpty(chainId) || level < 0)
        {
            return false;
        }
        try
        {
            return File.Exists(FloorFilePath(chainId, level));
        }
        catch
        {
            return false;
        }
    }

    public static void TryTravel(Building_LN_Stairs stairs, int direction)
    {
        if (stairs == null || stairs.destroyed || direction == 0)
        {
            return;
        }

        try
        {
            Travel(stairs, direction);
        }
        catch (Exception e)
        {
            Log.Error("[LN] Stair travel failed: " + e);
            Messages.Message(Translator.Translate("LN_StairsTravelFailed"));
        }
    }

    public static void OnMapReady(LN_MultiFloorMapComponent component)
    {
        try
        {
            if (pending != null)
            {
                PendingTravel travel = pending;
                pending = null;

                CurrentChainId = travel.chainId;
                CurrentLevel = travel.level;
                if (component != null)
                {
                    component.chainId = travel.chainId;
                    component.level = travel.level;
                }

                SpawnTravelers(travel);

                if (travel.stairsCell.IsValid)
                {
                    Find.CameraMap.JumpTo(travel.stairsCell);
                }

                Messages.Message(Translator.Translate("LN_FloorArrived",
                    new object[] { travel.level + 1 }));
                Log.Message("[LN] Arrived on floor " + (travel.level + 1)
                    + " (" + Find.Map.info.fileName + "), travelers=" + travel.pawns.Count);
                return;
            }

            DetermineContext(component);
        }
        catch (Exception e)
        {
            Log.Error("[LN] Floor map initialisation failed: " + e);
        }
    }

    // -------------------------------------------------------------- travel

    private static void Travel(Building_LN_Stairs stairs, int direction)
    {
        string chainId = stairs.floorChainId;
        int level = stairs.floorLevel;
        if (string.IsNullOrEmpty(chainId))
        {
            InitializeStairs(stairs);
            chainId = stairs.floorChainId;
            level = stairs.floorLevel;
        }
        if (level < 0)
        {
            level = 0;
        }

        int targetLevel = level + direction;
        if (targetLevel < 0)
        {
            return;
        }

        if (direction < 0 && !FloorExists(chainId, targetLevel))
        {
            Messages.Message(Translator.Translate("LN_StairsLowerFloorMissing"));
            return;
        }

        List<Pawn> travelers = PawnsNear(stairs.Position);
        if (travelers.Count == 0)
        {
            Messages.Message(Translator.Translate("LN_StairsNoPawnsNearby"));
            return;
        }

        List<IntVec3> oldPositions = new List<IntVec3>();
        foreach (Pawn pawn in travelers)
        {
            oldPositions.Add(pawn.Position);
        }

        if (!DetachPawns(travelers))
        {
            RespawnPawns(travelers, oldPositions);
            return;
        }

        bool targetExists = FloorExists(chainId, targetLevel);
        try
        {
            // Always persist the storey we are leaving before changing levels.
            SaveMapAs(chainId, level);

            if (!targetExists)
            {
                // The new storey starts as a copy of the current map.  Remove
                // every pawn and everything that would not exist on an upper
                // storey, then save the cleaned map.  The current map is
                // disposable here: the storey we are leaving was saved above.
                DespawnRemainingPawns();
                PrepareFloorInPlace(chainId, targetLevel, stairs.Position);
                SaveMapAs(chainId, targetLevel);
            }
        }
        catch (Exception e)
        {
            RespawnPawns(travelers, oldPositions);
            throw e;
        }

        pending = new PendingTravel();
        pending.chainId = chainId;
        pending.level = targetLevel;
        pending.stairsCell = stairs.Position;
        pending.pawns = travelers;

        Log.Message("[LN] Travelling from floor " + (level + 1) + " to floor "
            + (targetLevel + 1) + " of chain " + chainId
            + " (new floor=" + (!targetExists) + ")");

        MapInitParams.Clear();
        MapInitParams.mapToLoad = FloorSlot(chainId, targetLevel);
        Application.LoadLevel("Gameplay");
    }

    private static bool DetachPawns(List<Pawn> pawns)
    {
        foreach (Pawn pawn in pawns)
        {
            if (pawn == null || pawn.destroyed)
            {
                continue;
            }
            try
            {
                if (!pawn.spawnedInWorld)
                {
                    continue;
                }
                pawn.jobs.StopAll();
                pawn.DeSpawn();
            }
            catch (Exception e)
            {
                Log.Error("[LN] Could not detach " + pawn + ": " + e);
                return false;
            }
        }
        return true;
    }

    private static void DespawnRemainingPawns()
    {
        List<Pawn> remaining = new List<Pawn>(Find.ListerPawns.AllPawns);
        foreach (Pawn pawn in remaining)
        {
            if (pawn == null || pawn.destroyed)
            {
                continue;
            }
            try
            {
                if (!pawn.spawnedInWorld)
                {
                    continue;
                }
                pawn.jobs.StopAll();
                pawn.DeSpawn();
            }
            catch (Exception e)
            {
                Log.Warning("[LN] Could not remove pawn from floor template: " + e.Message);
            }
        }
    }

    private static void RespawnPawns(List<Pawn> pawns, List<IntVec3> positions)
    {
        Faction colony = Faction.OfColony;
        for (int i = 0; i < pawns.Count; i++)
        {
            Pawn pawn = pawns[i];
            if (pawn == null || pawn.destroyed)
            {
                continue;
            }
            try
            {
                if (pawn.spawnedInWorld)
                {
                    continue;
                }
                if (colony != null && pawn.Faction != colony)
                {
                    pawn.SetFactionDirect(colony);
                }
                IntVec3 cell = i < positions.Count ? positions[i] : pawn.Position;
                GenSpawn.Spawn(pawn, cell, IntRot.north);
            }
            catch (Exception e)
            {
                Log.Error("[LN] Could not return " + pawn + " to the old floor: " + e);
            }
        }
    }

    private static void SpawnTravelers(PendingTravel travel)
    {
        if (travel == null)
        {
            return;
        }

        Faction colony = Faction.OfColony;
        int spawned = 0;
        foreach (Pawn pawn in travel.pawns)
        {
            if (pawn == null || pawn.destroyed)
            {
                continue;
            }
            try
            {
                if (colony != null && pawn.Faction != colony)
                {
                    pawn.SetFactionDirect(colony);
                }
                IntVec3 cell = FindSpawnCell(travel.stairsCell);
                GenSpawn.Spawn(pawn, cell, IntRot.north);
                spawned++;
            }
            catch (Exception e)
            {
                Log.Error("[LN] Could not spawn " + pawn + " on the new floor: " + e);
            }
        }
        Log.Message("[LN] Spawned " + spawned + " traveler(s) near " + travel.stairsCell);
    }

    private static IntVec3 FindSpawnCell(IntVec3 center)
    {
        Map map = Find.Map;
        IntVec3 size = map.info.Size;

        for (int radius = 0; radius <= 12; radius++)
        {
            for (int dx = -radius; dx <= radius; dx++)
            {
                for (int dz = -radius; dz <= radius; dz++)
                {
                    if (radius > 0 && Math.Abs(dx) != radius && Math.Abs(dz) != radius)
                    {
                        continue;
                    }
                    int x = center.x + dx;
                    int z = center.z + dz;
                    if (x < 0 || z < 0 || x >= size.x || z >= size.z)
                    {
                        continue;
                    }
                    IntVec3 cell = new IntVec3(x, 0, z);
                    if (!map.pathGrid.Walkable(cell))
                    {
                        continue;
                    }
                    if (CellHasPawn(cell))
                    {
                        continue;
                    }
                    return cell;
                }
            }
        }

        return center;
    }

    private static bool CellHasPawn(IntVec3 cell)
    {
        foreach (Thing thing in Find.Map.thingGrid.ThingsListAt(cell))
        {
            if (thing is Pawn)
            {
                return true;
            }
        }
        return false;
    }

    // ------------------------------------------------------- floor creation

    private static void PrepareFloorInPlace(string chainId, int level, IntVec3 stairsCell)
    {
        Map map = Find.Map;
        bool wasGenerating = map.generating;
        map.generating = true;
        try
        {
            StripNonStructure();
            ClearDesignations();
            ClearZones();
            SpawnStairs(chainId, level, stairsCell);

            RegionAndRoomUpdater.RebuildAllRegions();
            map.pathGrid.RecalculateAllPerceivedPathCosts();
            map.mapDrawer.RegenerateEverythingNow();

            Log.Message("[LN] Prepared new floor " + (level + 1)
                + " of chain " + chainId);
        }
        finally
        {
            map.generating = wasGenerating;
        }
    }

    private static void StripNonStructure()
    {
        List<Thing> doomed = new List<Thing>();
        foreach (Thing thing in Find.ListerThings.AllThings)
        {
            if (thing == null || thing.destroyed)
            {
                continue;
            }
            if (thing is Pawn)
            {
                continue;
            }
            if (thing is Building_Door)
            {
                continue;
            }

            EntityType type = thing.def.eType;
            if (type == EntityType.Wall || type == EntityType.Door)
            {
                continue;
            }

            doomed.Add(thing);
        }

        foreach (Thing thing in doomed)
        {
            if (thing == null || thing.destroyed)
            {
                continue;
            }
            try
            {
                thing.Destroy(DestroyMode.Vanish);
            }
            catch (Exception e)
            {
                Log.Warning("[LN] Could not remove " + thing + " from the new floor: " + e.Message);
            }
        }

        Log.Message("[LN] Stripped " + doomed.Count + " non-structural thing(s) from the new floor");
    }

    private static void ClearDesignations()
    {
        List<Designation> designations = new List<Designation>(Find.DesignationManager.allDesignations);
        foreach (Designation designation in designations)
        {
            try
            {
                Find.DesignationManager.RemoveDesignation(designation);
            }
            catch
            {
            }
        }
    }

    private static void ClearZones()
    {
        List<Zone> zones = new List<Zone>(Find.ZoneManager.ZonesOfType<Zone>());
        foreach (Zone zone in zones)
        {
            try
            {
                Find.ZoneManager.DeregisterZone(zone);
            }
            catch
            {
            }
        }
    }

    private static void SpawnStairs(string chainId, int level, IntVec3 cell)
    {
        ThingDef def = ThingDef.Named("LN_Stairs");
        if (def == null)
        {
            Log.Error("[LN] ThingDef LN_Stairs was not found.");
            return;
        }

        Thing thing = ThingMaker.MakeThing(def);
        Building_LN_Stairs stairs = thing as Building_LN_Stairs;
        if (stairs == null)
        {
            Log.Error("[LN] LN_Stairs does not use Building_LN_Stairs.");
            return;
        }

        stairs.floorChainId = chainId;
        stairs.floorLevel = level;
        Faction colony = Faction.OfColony;
        if (colony != null)
        {
            stairs.SetFactionDirect(colony);
        }
        GenSpawn.Spawn(stairs, cell, IntRot.north);
    }

    // ---------------------------------------------------------- persistence

    private static string NewChainId()
    {
        return "lnf_" + Guid.NewGuid().ToString("N").Substring(0, 8);
    }

    private static string ChainFolder(string chainId)
    {
        string root = Path.Combine(GenFilePaths.SaveGamesFolderPath, FloorRoot);
        return Path.Combine(root, chainId);
    }

    private static string FloorSlot(string chainId, int level)
    {
        return FloorRoot + "/" + chainId + "/f" + level.ToString();
    }

    private static string FloorFilePath(string chainId, int level)
    {
        return GenFilePaths.FilePathForSavegame(FloorSlot(chainId, level));
    }

    private static void EnsureChainFolder(string chainId)
    {
        Directory.CreateDirectory(ChainFolder(chainId));
    }

    private static void SaveMapAs(string chainId, int level)
    {
        EnsureChainFolder(chainId);

        // Keep the saved map's own context in sync with the file it is written
        // to, so a floor file can be loaded on its own and still knows which
        // chain and storey it belongs to.
        LN_MultiFloorMapComponent component = Find.Map.GetComponent<LN_MultiFloorMapComponent>();
        if (component != null)
        {
            component.chainId = chainId;
            component.level = level;
        }

        MapSaver.SaveToFile(Find.Map, FloorSlot(chainId, level));
        WriteMetadata(chainId, level, "saved");
    }

    private static void WriteMetadata(string chainId, int level, string action)
    {
        try
        {
            string path = Path.Combine(ChainFolder(chainId), "meta.txt");
            string line = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss")
                + " | " + action
                + " | level=" + level
                + " | map=" + FloorSlot(chainId, level)
                + Environment.NewLine;
            File.AppendAllText(path, line);
        }
        catch (Exception e)
        {
            Log.Warning("[LN] Could not write floor metadata: " + e.Message);
        }
    }

    // ------------------------------------------------------------- context

    private static void DetermineContext(LN_MultiFloorMapComponent component)
    {
        CurrentChainId = "";
        CurrentLevel = 0;

        Map map = Find.Map;
        if (map == null || map.info == null)
        {
            return;
        }

        string chainId;
        int level;
        if (TryParseFloorName(map.info.fileName, out chainId, out level))
        {
            CurrentChainId = chainId;
            CurrentLevel = level;
        }
        else if (component != null && !string.IsNullOrEmpty(component.chainId))
        {
            CurrentChainId = component.chainId;
            CurrentLevel = component.level;
        }
        else
        {
            foreach (Thing thing in Find.ListerThings.AllThings)
            {
                Building_LN_Stairs stairs = thing as Building_LN_Stairs;
                if (stairs != null && !string.IsNullOrEmpty(stairs.floorChainId))
                {
                    CurrentChainId = stairs.floorChainId;
                    CurrentLevel = stairs.floorLevel;
                    break;
                }
            }
        }

        if (component != null)
        {
            component.chainId = CurrentChainId;
            component.level = CurrentLevel;
        }
    }

    private static bool TryParseFloorName(string mapName, out string chainId, out int level)
    {
        chainId = "";
        level = 0;
        if (string.IsNullOrEmpty(mapName))
        {
            return false;
        }

        string[] parts = mapName.Replace('\\', '/').Split('/');
        if (parts.Length != 3 || parts[0] != FloorRoot)
        {
            return false;
        }
        if (!parts[2].StartsWith("f"))
        {
            return false;
        }

        int parsed;
        if (!int.TryParse(parts[2].Substring(1), out parsed))
        {
            return false;
        }

        chainId = parts[1];
        level = parsed;
        return true;
    }
}
