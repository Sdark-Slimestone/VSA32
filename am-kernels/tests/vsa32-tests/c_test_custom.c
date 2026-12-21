int arr[4] = {10, 20, 30, 40};

extern int vsa_pred(int x);
extern int vsa_apb(int *p);
extern int vsa_rot(void);

int main(void) {
  if (vsa_pred(5) != 111)
    return 1;
  if (vsa_pred(20) != 222)
    return 2;
  if (vsa_apb(arr) != 100)
    return 3;
  if (vsa_rot() != 88)
    return 4;
  return 0;
}
