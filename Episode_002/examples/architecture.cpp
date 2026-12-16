// Original, self-contained teaching example. No CRT needed for inspection builds.
extern "C" __declspec(noinline) unsigned pointer_bytes() {
    return sizeof(void*);
}
extern "C" __declspec(noinline) int add_values(int a, int b) {
    return a + b;
}
extern "C" int entry() {
    return add_values(20, 22) + pointer_bytes();
}
