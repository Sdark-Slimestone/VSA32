#ifndef VSA_ASSERT_H
#define VSA_ASSERT_H
void vsa_assert_fail(const char *expr, const char *file, int line)
    __attribute__((__noreturn__));
#ifdef NDEBUG
#define assert(x) ((void)0)
#else
#define assert(x) ((x) ? (void)0 : vsa_assert_fail(#x, __FILE__, __LINE__))
#endif
#endif
