import Testing
import WakeCore

@Test(arguments: ["Hi Skydive", "HI, SKY DIVE!", "High Sky-Dive", "  hi skydive.  "])
func wakeWords(_ text: String) { #expect(isWakePhrase(text)) }

@Test(arguments: ["", "hi", "high", "hey skydive", "Hi Skype", "hi skydiver", "skydive", "please say Hi Skydive", "hi skydive please", "Hi sky 7 dive"])
func unrelatedSpeech(_ text: String) { #expect(!isWakePhrase(text)) }
