using HiSkydive.Windows.Core;
using Xunit;

namespace HiSkydive.Windows.Tests;

public class WakePhraseMatcherTests
{
    [Theory]
    [InlineData("Hi Skydive")]
    [InlineData("high skydive")]
    [InlineData("Hi, Sky Dive")]
    [InlineData("  HI SKYDIVE  ")]
    public void MatchesWakePhraseVariants(string phrase)
    {
        Assert.True(WakePhraseMatcher.IsWakePhrase(phrase));
    }

    [Theory]
    [InlineData("")]
    [InlineData("Skydive Hi")]
    [InlineData("Hi Skype")]
    [InlineData("Please say Hi Skydive")]
    public void RejectsOtherText(string phrase)
    {
        Assert.False(WakePhraseMatcher.IsWakePhrase(phrase));
    }
}
