# Pause medication during ROSC

**Status:** accepted

No drug is given while the patient has ROSC, so the running case screen hides the `Adrenalin` and `Amiodaron` cards during ROSC and shows them again with the `Reanimationswiederbeginn`. The Adrenalin `Zeitfenster` counts only time within a `Reanimationsabschnitt`: it pauses at ROSC and resumes where it stopped after the `Reanimationswiederbeginn`. A dose given 2 minutes before ROSC is therefore 2 minutes into its Zeitfenster after the rearrest, however long the ROSC lasted. For the same reason the Zeitfenster also stops at the end of the case.

The "Letzte Gabe" line keeps showing the wall-clock time of the dose and the real time since then, because it states when the dose was given.

**Considered options:** Letting the Zeitfenster run on through ROSC was rejected because it would turn the Adrenalin card overdue after every longer ROSC, calling for a dose that is not due by resuscitation time. Resetting it with the Reanimationswiederbeginn, so the first dose after a rearrest is due at once, was rejected because it is a separate clinical rule that has not been agreed on. Keeping the cards visible but disabled during ROSC was rejected because they draw attention to drugs that cannot be given.

**Consequences:** `adrenalinSeitLetzterGabe` is derived from the Reanimationsabschnitte, so a corrected `ROSC` or `Reanimationswiederbeginn` time also moves the Adrenalin Zeitfenster. The medication panels lose their `isRecordingEnabled` flag.
