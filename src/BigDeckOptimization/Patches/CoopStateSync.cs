using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using HarmonyLib;
using MegaCrit.Sts2.Core.Logging;
using MegaCrit.Sts2.Core.Multiplayer;
using MegaCrit.Sts2.Core.Multiplayer.Game;
using MegaCrit.Sts2.Core.Multiplayer.Serialization;
using MegaCrit.Sts2.Core.Multiplayer.Transport;
using MegaCrit.Sts2.Core.Runs;

namespace BigDeckOptimization.Patches;

/// <summary>
/// The one message of <see cref="CoopStateSync"/>. The game gives every loaded mod's <see cref="INetMessage"/> types an id, by
/// name, on every player with the same mods (whether this mod is on or off: its DLL is loaded either way).
/// </summary>
public sealed class BigDeckStateCheckMessage : INetMessage
{
    /// <summary>Host to a client: state checks reuse the walks' outputs, or run the game's way.</summary>
    public const byte Fast = 1, Exact = 2;
    /// <summary>Client to the host: this player can't reuse them even with the host's setting; or it can again.</summary>
    public const byte Cannot = 3, Can = 4;

    public byte what;

    public bool ShouldBroadcast => false;
    public NetTransferMode Mode => NetTransferMode.Reliable;
    public LogLevel LogLevel => LogLevel.Debug;
    // Never held back while a peer changes screens: it only sets a flag here.
    public bool ShouldBuffer => false;

    public void Serialize(PacketWriter writer) => writer.WriteByte(what);

    public void Deserialize(PacketReader reader) => what = reader.ReadByte();

    public override string ToString() => $"{nameof(BigDeckStateCheckMessage)} {what}";
}

/// <summary>
/// Co-op players' state checks all reuse the listener walks' outputs (<see cref="ListenerCache.SnapshotWalksName"/>), or none
/// does: the host's setting, sent to each client and applied there for the session (the owner's design, v1.3.5; before it, a
/// "+exactsnap" tag in the join list kept players who differed from joining each other). Why they must match: the owner's rule
/// of 2026-11-17, a desync this mod could cause must never be reproducible. The reuse gives the game's own checksum unless its
/// premise is broken by another mod in a way its net misses; a player reusing and one not reusing would then differ at the same
/// point of every re-host.
/// <list type="bullet">
/// <item>The host decides: fast when it can reuse itself (<see cref="ListenerCache.SnapshotWalksAble"/>: its settings, the other
/// mods' patches, no fault) and no client said it can't. Sent to a client as it connects (before the lobby lets it in, and
/// again when it rejoins a run) and to all when it changes. During a run it only ever goes from fast to exact.</item>
/// <item>A client is exact until the host said fast. Told fast with its own option off, it switches the options the reuse needs
/// on for the session (<see cref="Config.Settings.FollowHost"/>), its saved choice untouched. Still unable (other mods' patches
/// in another order, a fault): it says so and the host puts everyone on exact.</item>
/// <item>Solo, and a co-op game with no other mod's code on the walks (nothing to reuse): unchanged.</item>
/// </list>
/// The other settings may differ between players: their results are the game's by construction, with no such premise.
///
/// How: a postfix on the two net services' constructors registers the message's handler (kept for the service's whole life: lobby,
/// loaded run, run, rejoin). It changes no game state and nothing checksummed. Not applied: co-op state checks are exact
/// (<see cref="MayReuse"/> knows no session). A switch made while players are connected reaches them a network delay later; the
/// checks in between differ only if the premise is also broken there, at a moment that depends on that delay.
/// </summary>
public static class CoopStateSync
{
    public const string Name = "CoopStateSync";

    public static bool Applied { get; private set; }

    /// <summary>One net service's state (held by it: no reference back, so a finished session's objects can go).</summary>
    private sealed class Session
    {
        public bool IsHost;
        /// <summary>Host: what it decided. Client: what the host last said (null: nothing yet, exact).</summary>
        public bool? Fast;
        /// <summary>Host: what the clients were last told (null: nothing, or this mod is off).</summary>
        public bool? Told;
        /// <summary>Host: the clients connected (NetHostGameService.ConnectedPeers has another type on each game version).</summary>
        public readonly HashSet<ulong> Peers = new();
        /// <summary>Host: the clients that said they can't.</summary>
        public readonly HashSet<ulong> Cannot = new();
        /// <summary>Client: it told the host it can't.</summary>
        public bool SaidCannot;
        /// <summary>This player's state checks can reuse, as last worked out (<see cref="Fresh"/>).</summary>
        public bool Able;
        public int Epoch = -1;
        public long At;
    }

    private static readonly ConditionalWeakTable<INetGameService, Session> _sessions = new();

    private static int _mainThread;
    private static bool _updating;
    private static bool _deferred;

#if BENCH
    /// <summary><c>coopsync unable</c>: this player can't reuse the walks, as after a fault.</summary>
    internal static bool UnableForTest { get; set; }
    public static long Sent { get; private set; }
    public static long Received { get; private set; }
#endif

    public static void Apply(Harmony harmony)
    {
        _mainThread = Environment.CurrentManagedThreadId;
        PatchGuard.Patch(harmony, Constructor(typeof(NetHostGameService)), postfix: new HarmonyMethod(typeof(CoopStateSync), nameof(HostCreated)));
        PatchGuard.Patch(harmony, Constructor(typeof(NetClientGameService)), postfix: new HarmonyMethod(typeof(CoopStateSync), nameof(ClientCreated)));
        Applied = true;
    }

    private static ConstructorInfo Constructor(Type type)
    {
        ConstructorInfo[] all = type.GetConstructors(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic);
        return all.Length == 1 ? all[0] : throw new PatchSkippedException($"{type.Name} has {all.Length} constructors: co-op state checks stay exact");
    }

    private static void HostCreated(NetHostGameService __instance)
    {
        try
        {
            // The handlers live as long as the service and are held by it: a weak reference back keeps nothing else alive.
            var weak = new WeakReference<NetHostGameService>(__instance);
            var session = new Session { IsHost = true };
            _sessions.AddOrUpdate(__instance, session);
            __instance.RegisterMessageHandler<BigDeckStateCheckMessage>((message, sender) => Guarded(() =>
            {
                if (message.what is not (BigDeckStateCheckMessage.Cannot or BigDeckStateCheckMessage.Can) || !weak.TryGetTarget(out NetHostGameService? net))
                {
                    return;
                }
                Count(received: true);
                if (message.what == BigDeckStateCheckMessage.Cannot ? session.Cannot.Add(sender) : session.Cannot.Remove(sender))
                {
                    Log.Info($"[{ModEntry.Id}] {Name}: player {sender} {(message.what == BigDeckStateCheckMessage.Cannot ? "can't" : "can again")} reuse the listener walks in state checks");
                    UpdateHost(net, session);
                }
            }));
            __instance.ClientConnected += peer => Guarded(() =>
            {
                if (weak.TryGetTarget(out NetHostGameService? net))
                {
                    // Told alone below: not yet among those UpdateHost tells of a change.
                    UpdateHost(net, session);
                    session.Peers.Add(peer);
                    if (session.Told is { } fast)
                    {
                        Send(net, fast ? BigDeckStateCheckMessage.Fast : BigDeckStateCheckMessage.Exact, peer);
                    }
                }
            });
            __instance.ClientDisconnected += (peer, _) => Guarded(() =>
            {
                session.Peers.Remove(peer);
                if (session.Cannot.Remove(peer) && weak.TryGetTarget(out NetHostGameService? net))
                {
                    UpdateHost(net, session);
                }
            });
            UpdateHost(__instance, session);
        }
        catch (Exception e)
        {
            // Runs in the game's hosting code: never throws there. No session kept: this player's checks are exact.
            _sessions.Remove(__instance);
            Log.Warn($"[{ModEntry.Id}] {Name}: not set up for this co-op game, its state checks stay exact: {e}");
        }
    }

    private static void ClientCreated(NetClientGameService __instance)
    {
        try
        {
            var weak = new WeakReference<NetClientGameService>(__instance);
            var session = new Session();
            _sessions.AddOrUpdate(__instance, session);
            __instance.RegisterMessageHandler<BigDeckStateCheckMessage>((message, _) => Guarded(() =>
            {
                if (message.what is not (BigDeckStateCheckMessage.Fast or BigDeckStateCheckMessage.Exact) || !weak.TryGetTarget(out NetClientGameService? net))
                {
                    return;
                }
                Count(received: true);
                session.Fast = message.what == BigDeckStateCheckMessage.Fast;
                UpdateClient(net, session);
                Log.Info($"[{ModEntry.Id}] {Name}: the host's state checks are {(session.Fast == true ? "fast" : "exact")}, this player follows"
                    + (session.SaidCannot ? " (it can't reuse the listener walks: exact)" : Config.Settings.FollowingHost ? " (options off here, on for this co-op game)" : ""));
            }));
            __instance.Disconnected += _ => Guarded(() =>
            {
                session.Fast = null;
                session.SaidCannot = false;
                Config.Settings.FollowHost(false);
            });
        }
        catch (Exception e)
        {
            _sessions.Remove(__instance);
            Log.Warn($"[{ModEntry.Id}] {Name}: not set up for this co-op game, its state checks stay exact: {e}");
        }
    }

    /// <summary>
    /// Whether a state check may reuse walk outputs now, as far as co-op is concerned: always in solo; in co-op once the group is
    /// fast and this player still can. Asked once per state check. Never throws.
    /// </summary>
    public static bool MayReuse()
    {
        try
        {
            INetGameService? net = RunManager.Instance?.NetService;
            if (net == null || net.Type is not (NetGameType.Host or NetGameType.Client))
            {
                return true;
            }
            if (!_sessions.TryGetValue(net, out Session? session))
            {
                return false;
            }
            if (!Fresh(session))
            {
                // Another mod patched something since: this check uses the new answer, the others hear of it next frame (not from
                // inside a state check, whose switches a settings change would move).
                bool was = session.Able;
                Evaluate(session);
                if (was != session.Able)
                {
                    Defer();
                }
            }
            return session.Able && session.Fast == true;
        }
        catch
        {
            return false;
        }
    }

    /// <summary>
    /// This player's switches changed (<see cref="Config.Settings.ApplyAll"/>), something faulted (ListenerCache) or another mod
    /// patched something (<see cref="HarmonyWatch"/>, the next frame): the host decides again, a client says when it no longer
    /// can. Never throws.
    /// </summary>
    public static void Changed()
    {
        if (!Applied || _updating)
        {
            return;
        }
        if (Environment.CurrentManagedThreadId != _mainThread)
        {
            Defer();
            return;
        }
        Guarded(() =>
        {
            foreach ((INetGameService net, Session session) in _sessions.ToArray())
            {
                if (net is NetHostGameService { IsConnected: true } host)
                {
                    UpdateHost(host, session);
                }
                else if (net is NetClientGameService { IsConnected: true } client)
                {
                    UpdateClient(client, session);
                }
            }
        });
    }

    private static void Defer()
    {
        if (_deferred)
        {
            return;
        }
        _deferred = true;
        Godot.Callable.From(() =>
        {
            _deferred = false;
            Changed();
        }).CallDeferred();
    }

    private static void UpdateHost(NetHostGameService net, Session session)
    {
        Evaluate(session);
        bool fast = session.Able && session.Cannot.Count == 0;
        // A run's checks never go back to fast: the players would switch at different checks for nothing.
        if (fast && session.Fast == false && InRun(net))
        {
            fast = false;
        }
        bool changed = session.Fast != fast;
        session.Fast = fast;
        // With this mod off (every player's is then), nothing is said: a client that started with it off has no handler.
        bool? tell = CoopModeTag.Off ? null : fast;
        if (tell is { } said && session.Told != tell)
        {
            foreach (ulong peer in session.Peers)
            {
                Send(net, said ? BigDeckStateCheckMessage.Fast : BigDeckStateCheckMessage.Exact, peer);
            }
        }
        session.Told = tell;
        if (changed)
        {
            Log.Info($"[{ModEntry.Id}] {Name}: this co-op game's state checks are {(fast ? "fast" : "exact")}"
                + (fast ? "" : session.Able ? " (a player can't reuse the listener walks)" : " (the host's settings or mods)"));
        }
    }

    private static void UpdateClient(NetClientGameService net, Session session)
    {
        Evaluate(session);
        // Its own settings aren't enough: with the host's (also to learn whether a player that couldn't now can).
        if (!session.Able && (session.Fast == true || session.SaidCannot) && !Config.Settings.FollowingHost)
        {
            Follow(true, session);
        }
        if (session.Able == session.SaidCannot && net.IsConnected && (session.Fast == true || session.SaidCannot))
        {
            session.SaidCannot = !session.Able;
            Send(net, session.Able ? BigDeckStateCheckMessage.Can : BigDeckStateCheckMessage.Cannot, null);
        }
        if (Config.Settings.FollowingHost && (session.Fast != true || !session.Able))
        {
            Follow(false, session);
        }
    }

    private static void Follow(bool on, Session session)
    {
        bool was = _updating;
        _updating = true;
        try
        {
            Config.Settings.FollowHost(on);
        }
        finally
        {
            _updating = was;
        }
        Evaluate(session);
    }

    private static void Evaluate(Session session)
    {
        session.Epoch = HarmonyWatch.Epoch;
        session.At = Environment.TickCount64;
        session.Able = ListenerCache.SnapshotWalksAble;
#if BENCH
        session.Able &= !UnableForTest;
#endif
    }

    /// <summary>No mod patched anything since (each second without HarmonyWatch, as ListenerCache's own caches).</summary>
    private static bool Fresh(Session session) =>
        session.Epoch == HarmonyWatch.Epoch && (HarmonyWatch.Applied || Environment.TickCount64 - session.At < 1000);

    private static bool InRun(INetGameService net) =>
        RunManager.Instance is { IsInProgress: true } run && ReferenceEquals(run.NetService, net);

    private static void Send(INetGameService net, byte what, ulong? peer)
    {
        if (!net.IsConnected)
        {
            return;
        }
        var message = new BigDeckStateCheckMessage { what = what };
        if (peer is { } id)
        {
            net.SendMessage(message, id);
        }
        else
        {
            net.SendMessage(message);
        }
        Count(received: false);
    }

    private static void Count(bool received)
    {
#if BENCH
        if (received)
        {
            Received++;
        }
        else
        {
            Sent++;
        }
#endif
    }

    /// <summary>These run in the game's network code: nothing thrown there.</summary>
    private static void Guarded(Action action)
    {
        try
        {
            action();
        }
        catch (Exception e)
        {
            Log.Warn($"[{ModEntry.Id}] {Name}: {e}");
        }
    }

#if BENCH
    /// <summary>For the <c>coopsync</c> test command: the current net service's state ("none" without a session).</summary>
    internal static (string Mode, string Text) Describe(INetGameService? net)
    {
        if (net == null || !_sessions.TryGetValue(net, out Session? session))
        {
            return ("none", "no session");
        }
        string mode = session.Fast == true && session.Able ? "fast" : "exact";
        return (mode, $"{(session.IsHost ? "host" : "client")} {mode}, group {(session.Fast is { } fast ? fast ? "fast" : "exact" : "not told")}, able {session.Able}, "
            + $"following the host {Config.Settings.FollowingHost}, said it can't {session.SaidCannot}, players who can't {session.Cannot.Count}, sent {Sent}, received {Received}");
    }
#endif
}
