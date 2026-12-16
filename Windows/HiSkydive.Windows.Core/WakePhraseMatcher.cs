using System.Text;

namespace HiSkydive.Windows.Core;

public static class WakePhraseMatcher
{
    public static bool IsWakePhrase(string? phrase)
    {
        if (string.IsNullOrWhiteSpace(phrase))
        {
            return false;
        }

        var words = Normalize(phrase);
        if (words.Count == 0)
        {
            return false;
        }

        if (words[0] != "hi" && words[0] != "high")
        {
            return false;
        }

        return words.Skip(1).SequenceEqual(new[] { "skydive" })
            || words.Skip(1).SequenceEqual(new[] { "sky", "dive" });
    }

    private static List<string> Normalize(string phrase)
    {
        var words = new List<string>();
        var current = new StringBuilder();

        foreach (var character in phrase.ToLowerInvariant())
        {
            if (char.IsLetterOrDigit(character))
            {
                current.Append(character);
            }
            else if (current.Length > 0)
            {
                words.Add(current.ToString());
                current.Clear();
            }
        }

        if (current.Length > 0)
        {
            words.Add(current.ToString());
        }

        return words;
    }
}
