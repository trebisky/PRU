# PRU - pulses

December 25, 2026

Merry Christmas!

This began as the working "split" demo, but we changed the
assembly language code to generate pulses using pretty
much the code I want to use in my focus stepper controller.

The trick to making this work was clearing the OE bit so that
the pin we selected for the pulses was configured for output!
In the old focus code, this was done by the ARM before launching
the PRU code, so it was easy for forget about in this standalone
experiment.

Works now.
