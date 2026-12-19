using RAMP;

public sealed class Main : Script
{
    [EventHandler("playerJoining")]
    private void Joining([FromSource] int source, string name)
    {
        Print($"{name} joined as #{source}");
        Server.TriggerClientEvent("hello-cs:welcome", source, $"Welcome {name}, from C#!");
    }

    [EventHandler("hello-cs:ping", FromNetwork = true)]
    private void Ping([FromSource] int source, object? sent) => Server.TriggerClientEvent("hello-cs:pong", source, sent);

    [Command("hellocs")]
    private async Task Hello()
    {
        Print($"hello from C# to {Server.Players.Count} player(s), in one second...");
        await Delay(1000);
        Print($"...and the Lua example says: {Server.CallExport("hello", "greeting", "C#")[0]}");
    }

    [Export("greeting")]
    private string Greeting(string name) => $"Hello {name}, from C#";
}
