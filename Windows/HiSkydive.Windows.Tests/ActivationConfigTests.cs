using HiSkydive.Windows.Core;
using Xunit;

namespace HiSkydive.Windows.Tests;

public class ActivationConfigTests
{
    [Fact]
    public void DisabledConfigIsValid()
    {
        ActivationConfig.Disabled.Validate();
    }

    [Fact]
    public void AcceptsHttpsUri()
    {
        new ActivationConfig(ActivationMode.Uri, "https://chatgpt.com")
            .Validate();
    }

    [Theory]
    [InlineData("chatgpt.com")]
    [InlineData("file:///tmp/app.exe")]
    [InlineData("")]
    public void RejectsInvalidUri(string target)
    {
        Assert.Throws<InvalidOperationException>(
            () => new ActivationConfig(ActivationMode.Uri, target).Validate());
    }
}
