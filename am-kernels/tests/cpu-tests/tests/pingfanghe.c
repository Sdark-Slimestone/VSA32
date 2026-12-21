#include "trap.h"

int main() {
    unsigned long long sum = 0;
    for (int i = 1; i <= 100; ++i) {
        sum += i * i;
    }
    check(sum == 338350ULL);
    return 0;
}