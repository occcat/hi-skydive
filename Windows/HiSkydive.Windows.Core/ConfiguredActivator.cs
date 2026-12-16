using System.Diagnostics;

namespace HiSkydive.Windows.Core;

public sealed class ConfiguredActivator : ISkydiveActivator
{
    public Task ActivateAsync(
        ActivationConfig config,
        CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        config.Validate();

        if (config.Mode == ActivationMode.Disabled)
        {
            return Task.CompletedTask;
        }

        var startInfo = new ProcessStartInfo
        {
            UseShellExecute = true
        };

        if (config.Mode == ActivationMode.Uri)
        {
            startInfo.FileName = config.Target;
        }
        else
        {
            startInfo.FileName = config.Target;
        }

        Process.Start(startInfo);
        return Task.CompletedTask;
    }
}
