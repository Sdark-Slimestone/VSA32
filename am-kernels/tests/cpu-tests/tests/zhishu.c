#include "trap.h"

int is_prime(int n) {
    if (n < 2) return 0;
    for (int i = 2; i * i <= n; ++i) {
        if (n % i == 0) return 0;
    }
    return 1;
}

int main() {
    unsigned long long sum = 0;
    for (int i = 2; i <= 100; ++i) {
        if (is_prime(i)) {
            sum += i;
        }
    }
    check(sum == 1060ULL);
    return 0;
}