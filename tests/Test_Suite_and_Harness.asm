 +====================================+
 |   Test Suites and Test Harnesses   |
 +====================================+

 +==========+
 |Test Suite|
 +==========+

A collection of automated tests that checks whether different parts of
your game work correctly.

For your game, this could include tests for:

-   Pokémon catching and evolution.
-   Battle mechanics and AI.
-   PC depositing and withdrawing.
-   Saving and loading.
-   Custom moves and abilities.

A regression test suite also checks that new changes haven’t broken
previously working features.

 +============+
 |Test Harness|
 +============+

The infrastructure that allows those tests to run automatically.

In your game, test test harness uses Python and PyBoy to:

-   Start the ROM.
-   Set up specific game scenarios.
-   Simulate button presses.
-   Read and modify game memory.
-   Check whether the actual results match the expected results.
-   Report passes and failures.

 +--------------+
 |Simple analogy|
 +--------------+

Think of a school examination:

-   Test: An individual exam question.
-   Test suite: The entire examination paper.
-   Test harness: The system that administers and marks the examination.
-   Regression testing: Rechecking previous material to ensure nothing
    has been forgotten.

In short
--------

-   Test suite: What to test.
-   Test harness: How to run the tests.
-   Regression testing: Ensuring existing features still work after
    changes.

Together, they allow agents to verify changes to your game without having to manually play through the game every time and doesn't use tokens for the said test but results can be used for fixes
