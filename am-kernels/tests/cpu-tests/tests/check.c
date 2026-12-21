#include <stdio.h>
int main(void) {
  int exit_code = 0;
{
  volatile signed char x=-128; volatile signed char y=-128;
  if ((signed char)(x+y)!=(signed char)0) {
  printf("line %d: %s: %d  %s  %d  ==  %d =>  %s (%d)\n",__LINE__,"signed char",0xffffff80,"+",0xffffff80,0x0,(signed char)(x+y)==0x0?"PASS":"FAIL",(signed char)(x+y));
  exit_code = 1;}}

  return exit_code;
}

