#include "trap.h"

int main() {
    volatile unsigned long long a = 0, b = 1, c;
    for (int i = 2; i <= 20; ++i) {
        c = a + b;
        a = b;
        b = c;
    }
    check(b == 6765ULL);
    return 0;
}