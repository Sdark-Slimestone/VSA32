#include "vsa.h"

int arr[4] = {10, 20, 30, 40};

int main(void) {
  if (vsa_lt(5, 10) != 1)
    return 1;
  if (vsa_lt(10, 5) != 0)
    return 2;
  if (vsa_eq(7, 7) != 1 || vsa_ne(7, 8) != 1)
    return 3;
  if (vsa_sel_lt(3, 4, 11, 22) != 11)
    return 4;
  if (vsa_add_if_lt(2, 9, 100, 5) != 105)
    return 5;
  if (vsa_add_if_lt(9, 2, 100, 5) != 100)
    return 6;

  /* APB 预取：arr 四元素求和 = 100 */
  vsa_srwr(64, (int)arr);
  vsa_srwr(65, 4);
  vsa_srwr(66, 4);
  vsa_srwr(67, 2);
  vsa_pfstrm(0);
  int s = 0;
  for (int i = 0; i < 4; i++)
    s += vsa_mova(0);
  vsa_wait(8);
  if (s != 100)
    return 7;

  /* SREG 读写回环 */
  vsa_srwr(2, 1234);
  if (vsa_srrd(2) != 1234)
    return 8;

  return 0;
}
