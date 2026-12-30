using System;
using System.Threading.Tasks;
using BigDeckOptimization.Patches;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Multiplayer;
using MegaCrit.Sts2.Core.Multiplayer.Game;
using MegaCrit.Sts2.Core.Multiplayer.Game.Lobby;
using MegaCrit.Sts2.Core.Nodes.CommonUi;
using MegaCrit.Sts2.Core.Nodes.Screens.CharacterSelect;
using MegaCrit.Sts2.Core.Runs;

namespace BigDeckOptimization.Bench;

/// <summary>
/// CoopStateSync's script commands.
/// <c>coopsync fast|exact [timeout s]</c>: waits until this player's co-op state checks are so (the group's mode and what this
/// player can do), fails otherwise; logs a COOPSYNC line with the whole state either way.
/// <c>coopsync unable|able [CHARACTER]</c>: this player can't (can) reuse the listener walks from now on, as after a fault; with a
/// character, only the player playing it (coop4.ps1 gives its clients one script).
/// <c>joinpopup off-you|on-you|version &lt;shot&gt;</c>: the game's own error popup for a join refused over this mod's entry, in
/// the current language, captured (rendered sessions only), its text logged.
/// <c>cooploadready</c>: in the lobby of a loaded co-op run, ready once <c>players</c> are there (default 2).
/// </summary>
public static partial class AutoTest
{
    [ScriptCommand("coopsync")]
    private static async Task CoopSync(SceneTree tree, string arg)
    {
        string[] parts = arg.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        string what = parts.Length > 0 ? parts[0] : "";
        switch (what)
        {
            case "unable" or "able":
                if (parts.Length > 1 && !string.Equals(Me()?.Character.Id.Entry, parts[1], StringComparison.OrdinalIgnoreCase))
                {
                    Say($"  COOPSYNC {what}: not this player");
                    return;
                }
                CoopStateSync.UnableForTest = what == "unable";
                CoopStateSync.Changed();
                Say($"  COOPSYNC {what}: {CoopStateSync.Describe(CoopNet()).Text}");
                return;
            case "fast" or "exact":
                double timeout = parts.Length > 1 ? double.Parse(parts[1]) : 30;
                try
                {
                    await Until(tree, () => CoopStateSync.Describe(CoopNet()).Mode == what, timeout, "coopsync " + what);
                }
                finally
                {
                    Say($"  COOPSYNC wanted {what}: {CoopStateSync.Describe(CoopNet()).Text}");
                }
                return;
            default:
                throw new ArgumentException("coopsync fast|exact [timeout s] | coopsync unable|able [CHARACTER]");
        }
    }

    [ScriptCommand("joinpopup")]
    private static async Task JoinPopup(SceneTree tree, string arg)
    {
        string[] parts = arg.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        NetErrorInfo info = JoinMismatchBench.Refused(parts[0]);
        NErrorPopup popup = NErrorPopup.Create(info) ?? throw new InvalidOperationException("the game made no popup");
        NModalContainer.Instance!.Add(popup);
        await Frames(tree, 40);
        Say($"  JOINPOPUP {parts[1]}: {info.GetErrorString().Replace("\n", " / ")}");
        await Screenshot(tree, parts[1]);
        NModalContainer.Instance.Clear();
        await Frames(tree, 10);
    }

    private static INetGameService? CoopNet() =>
        RunManager.Instance.IsInProgress ? RunManager.Instance.NetService : _lobbyScreen?.Lobby?.NetService ?? LoadLobby()?.NetService;

    private static NMultiplayerLoadGameScreen? _loadScreen;

    private static LoadRunLobby? LoadLobby()
    {
        if (_loadScreen == null || !GodotObject.IsInstanceValid(_loadScreen) || !_loadScreen.IsInsideTree())
        {
            _loadScreen = (Engine.GetMainLoop() as SceneTree)?.Root is { } root ? FindLoadScreen(root) : null;
        }
        return _loadScreen == null ? null : AccessTools.Field(typeof(NMultiplayerLoadGameScreen), "_runLobby")?.GetValue(_loadScreen) as LoadRunLobby;
    }

    /// <summary>By C# type: Godot's FindChildren only knows the names of its own and [GlobalClass] types.</summary>
    private static NMultiplayerLoadGameScreen? FindLoadScreen(Node node)
    {
        if (node is NMultiplayerLoadGameScreen screen)
        {
            return screen;
        }
        foreach (Node child in node.GetChildren(true))
        {
            if (FindLoadScreen(child) is { } found)
            {
                return found;
            }
        }
        return null;
    }

    [ScriptCommand("cooploadready")]
    private static async Task CoopLoadReady(SceneTree tree, string arg)
    {
        int players = arg.Trim().Length > 0 ? int.Parse(arg.Trim()) : 2;
        await Until(tree, () => LoadLobby() is { } lobby && LobbyPlayerCount(lobby) >= players, 120, $"loaded run's lobby with {players} players");
        await Frames(tree, 30);
        LoadLobby()!.SetReady(true);
        Say($"  ready in the loaded run's lobby ({players} players)");
        _selector ??= PushSelector(new FirstCardsSelector());
    }
}
