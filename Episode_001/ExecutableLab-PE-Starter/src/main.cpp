// Same source for both architectures. No runtime library required.
volatile int seed = 40;
const char label[] = "ExecutableLab";
volatile const char* marker = label;
extern "C" int entry() {
    return seed + 2 - 42;
}
