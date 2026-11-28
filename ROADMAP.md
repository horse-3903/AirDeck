# Roadmap

Where AirDeck is heading across the [PC server](https://github.com/horse-3903/AirDeck-PC) and the [Android app](https://github.com/horse-3903/AirDeck-Mobile). Each repo has its own `ROADMAP.md` with the near-term work. Nothing here is a promise, and the order changes as things are tried.

## Direction

AirDeck today turns a phone into a gamepad. The longer goal is a software-defined controller that adapts to how a person plays, instead of making them adapt to a fixed layout.

The research question: can a standard smartphone give reliable, eyes-free game control by combining personalised touch interpretation, relative gesture recognition and software-generated tactile feedback?

More layouts, themes and presets do not change what the product does. The ideas below are chosen because a physical controller cannot do them.

## Three systems

### AirDeck Sense

Personalised touch interpretation and grip-relative control.

- **Self-learning ergonomics** - learn thumb rest positions and reach, frequently missed buttons, accidental double presses, stick directional bias, grip changes over a long session, and trigger overshoot. Propose control positions, sizes, hitboxes, dead zones and curves. Visible layout changes need approval between sessions. Everything runs locally, with no AI service. It also helps players with limited mobility, tremors or restricted thumb reach.
- **Intent-aware touch** - estimate which control the player meant from the touch trajectory, landing history, velocity, contact area and calibrated reach. If someone always lands just below B, learn the offset. Clear touches always win, and an uncertain guess falls back to normal hit-testing.
- **Eyes-free relative controller** - no fixed buttons. Resting thumbs set the origins, a left thumb drag is the left stick, right thumb swipes map to the face buttons, a two-finger hold is a trigger, tilt steers, and an extra finger is a bumper. The target is play without looking at the phone.

### AirDeck Haptics

Simulate the behaviour of physical parts, not just forward rumble.

- **Virtual detents and boundaries** - ticks at trigger thresholds, stick dead-zone entry and exit, directional boundaries and gear positions.
- **Event-driven haptics** - cues from button actuation and release, input velocity, gesture accepted or rejected, and game events where telemetry exists.
- **A haptic mixer** - combine these with game rumble, rank competing effects, and respect each phone's actuator. A phone motor cannot produce real resistance, so these are perceptual cues, not force feedback.

### AirDeck Studio

Turn the layout editor into a way to build controllers.

- **Visual input graph** - connect input nodes (touch, gyro, accelerometer, microphone, keyboard, game telemetry) through processing nodes (curves, filters, thresholds, gesture recognition, state machines, mixers) to outputs (gamepad, keyboard, mouse, haptics, layout changes).
- **Composable multi-device controllers** - several devices form one logical controller, such as a racing rig from old phones, a tablet dashboard beside a gamepad, or two people on one pad.
- **Adaptive layouts** - switch the layout by gameplay context, for example on foot, driving, flying or in a menu, through telemetry, input sequences or manual switching.

## Priorities

| Feature | Novelty | Difficulty | Priority |
|---|---|---|---|
| Intent-aware touch | High | Medium | Very high |
| Eyes-free relative gestures | Very high | Medium to high | Very high |
| Haptic simulation engine | High | Medium | Very high |
| Self-learning ergonomics | High | Medium | High |
| Multi-device fusion | High | Medium to high | High |
| Visual controller programming | Very high | High | High |
| Adaptive game-state layouts | Moderate | High | Medium |
| Automatic game profiles | Low | Medium | Medium |
| AI-generated layouts | Low to moderate | Medium | Low |
| More controller presets | Low | Low | Low |

The ratings are about how distinctive an implementation could be, not proof that anything is a world first.

## Prior art to check

Several of these ideas have been studied or shipped, so the original part has to be a better method, not the idea itself. Names below came from a review and have not been verified here, so read the sources before citing them.

- Xbox Touch Adaptation Kit and Steam Input action sets: runtime layout switching by game state.
- A 2018 paper, Smart Controller: Introducing a Dynamic Interface Adapted to the Gameplay.
- A 2015 paper on a mobile controller adapted to gameplay and user behaviour using machine learning.
- PadCorrect: touch correction research.

Remapping tools already cover single operations, so Studio's contribution would be the architecture and its link to generated touch interfaces. A proper literature and patent check is needed before claiming anything is new.

## How to test it

To show a new input method works, compare a conventional virtual controller with the adaptive one.

| Metric | Wanted result |
|---|---|
| Missed button presses | Fewer |
| Accidental activations | Fewer |
| Time spent looking at the phone | Lower |
| Input latency | No meaningful regression |
| Analog tracking error | Lower |
| Task completion time | Faster |
| Calibration time | Minimal |
| Fatigue | Lower |

Publish the method, results, source and the test tools. The round-trip latency readout on the [PC roadmap](https://github.com/horse-3903/AirDeck-PC/blob/main/ROADMAP.md) is the first piece of that harness.
