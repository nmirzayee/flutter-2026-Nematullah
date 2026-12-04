# Practice 10: The Data Arrives Later: NOTES

## Level 1: order of events
Experiment in main() before runApp:

    print('A');
    Future.delayed(const Duration(seconds: 2), () => print('B'));
    print('C');
    final api = FakeApi();
    api.fetchStudents().then((l) => print('${l.length} students'));

**Predicted:** A, C, (first frame is drawn), then ~2 s later B, then `6 students`.

**Actual:** (fill in after running; I expect: A, C, first frame, B, 6 students)

Calling fetchStudents() three times in a row: the third prints
`Unhandled Exception: Instance of 'NoConnectionException'` (fill in the exact line you see).

With `sleep(const Duration(seconds: 2))` instead of `await Future.delayed`: the first frame is
delayed by 2 s. The loop is blocked, not waiting.

## Level 2: setState after dispose
Without the `mounted` guards, Back within 2 s gives (paste the first line of your console):

    setState() called after dispose(): ...

## Level 4: cancel()
- Version B **without** `_sub.cancel()`: Back at 7 → `setState() called after dispose()`, and the console
  keeps printing `tick 6 … tick 0` with nobody on screen. That is the leak.
- Version A (StreamBuilder, no cancel in my code): Back at 7 → the console stops at `tick 7`.
  StreamBuilder cancelled the subscription for me.
- Version B **with** `_sub.cancel()` in dispose: Back at 7 → console stops at `tick 7`.

## Level 5: the lost error
Un-awaited `_api.save(n); Navigator.pop(context);`: the second tap pops the screen as if it
worked, and the console says `Unhandled Exception: Bad state: server rejected 6`.
The user saw a success while the server said no.
