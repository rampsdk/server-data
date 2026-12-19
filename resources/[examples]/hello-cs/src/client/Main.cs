using RAMP;

public sealed class Main : Script
{
    public Main() => Print($"hello from C# on the client, player {Client.PlayerId()} ({Client.GetPlayerName(-1)})");

    [Command("cshello")]
    private void Hello()
    {
        if (Client.PlayerPedId() is not { } ped)
        {
            Print("no ped yet");
            return;
        }
        var result = Client.InvokeNative("GET_ENTITY_COORDS", ped, false);
        Print(result is [object?[] { Length: 3 } at, ..] ? $"standing at {at[0]:0.0} {at[1]:0.0} {at[2]:0.0}" : "no coords");
    }
}
