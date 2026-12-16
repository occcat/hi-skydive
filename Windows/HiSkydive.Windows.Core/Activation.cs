namespace HiSkydive.Windows.Core;

public enum ActivationMode
{
    Disabled,
    Process,
    Uri
}

public sealed record ActivationConfig(
    ActivationMode Mode,
    string? Target)
{
    public static ActivationConfig Disabled { get; } =
        new(ActivationMode.Disabled, null);

    public void Validate()
    {
        if (Mode == ActivationMode.Disabled)
        {
            return;
        }

        if (string.IsNullOrWhiteSpace(Target))
        {
            throw new InvalidOperationException("Activation target is required.");
        }

        if (Mode == ActivationMode.Uri)
        {
            if (!Uri.TryCreate(Target, UriKind.Absolute, out var uri)
                || uri.Scheme is not ("http" or "https"))
            {
                throw new InvalidOperationException("Activation target must be an HTTP(S) URI.");
            }
        }
    }
}

public interface ISkydiveActivator
{
    Task ActivateAsync(ActivationConfig config, CancellationToken cancellationToken = default);
}
