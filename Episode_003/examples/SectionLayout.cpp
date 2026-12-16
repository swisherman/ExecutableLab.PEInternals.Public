// ExecutableLab - PE Internals
// Episode 003: PE Sections and Memory Layout

extern "C" {

    volatile int initializedValue = 40;

    const char readOnlyMessage[] =
        "ExecutableLab - Section Layout";

    const char* volatile messagePointer =
        readOnlyMessage;

    volatile unsigned char zeroInitializedBuffer[8192];

    __declspec(noinline)
    int calculateValue() {
        return initializedValue + 2;
    }

    int entry() {
        zeroInitializedBuffer[0] = 1;
        zeroInitializedBuffer[8191] = 2;

        return calculateValue() - 42
            + zeroInitializedBuffer[0]
            + zeroInitializedBuffer[8191]
            - 3
            + (*messagePointer == 'E' ? 0 : 1);
    }
}
