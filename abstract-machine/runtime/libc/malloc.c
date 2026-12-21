/* VSA32 libc: real heap allocator.
 *
 * Heap arena: fixed [0x81000000, 0x83000000) (32 MiB), above the static
 * image/stack region and below the virtual-window trap stack (0x87F00000).
 * Blocks have a 16-byte header so payloads are 16-byte aligned; block sizes
 * are multiples of 16 (minimum 32 = 16 header + 16 payload).  Free blocks live
 * on a doubly-linked first-fit free list; free() coalesces with both physical
 * neighbours, realloc() grows in place when the following block is free and
 * shrinks by splitting.  Single-threaded, no locks.
 */
#include <errno.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#define VSA_HEAP_START 0x81000000u
#define VSA_HEAP_END 0x83000000u
#define VSA_HEAP_SIZE (VSA_HEAP_END - VSA_HEAP_START)
#define VSA_HDR_SIZE 16u
#define VSA_MIN_BLOCK 32u

typedef struct vsa_block {
  uint32_t size;      /* total block size; bit0 = allocated */
  uint32_t prev_size; /* size of previous physical block (0 for first) */
  struct vsa_block *next;
  struct vsa_block *prev;
} vsa_block_t;

static vsa_block_t *vsa_free_list;
static int vsa_heap_ready;

static uint32_t vsa_bsize(vsa_block_t *b) { return b->size & ~1u; }

static void vsa_unlink(vsa_block_t *b) {
  if (b->prev)
    b->prev->next = b->next;
  else
    vsa_free_list = b->next;
  if (b->next)
    b->next->prev = b->prev;
  b->next = 0;
  b->prev = 0;
}

static void vsa_insert(vsa_block_t *b) {
  b->prev = 0;
  b->next = vsa_free_list;
  if (vsa_free_list)
    vsa_free_list->prev = b;
  vsa_free_list = b;
}

static void vsa_heap_init(void) {
  vsa_block_t *b = (vsa_block_t *)(uintptr_t)VSA_HEAP_START;
  b->size = VSA_HEAP_SIZE; /* free: bit0 clear */
  b->prev_size = 0;
  b->next = 0;
  b->prev = 0;
  vsa_free_list = b;
  vsa_heap_ready = 1;
}

static uint32_t vsa_need(size_t n) {
  uint32_t need;
  if (n > VSA_HEAP_SIZE - VSA_HDR_SIZE)
    return 0;
  need = (uint32_t)(n + VSA_HDR_SIZE + 15u) & ~15u;
  if (need < VSA_MIN_BLOCK)
    need = VSA_MIN_BLOCK;
  return need;
}

void *malloc(size_t n) {
  vsa_block_t *b;
  uint32_t need, bs;
  if (!vsa_heap_ready)
    vsa_heap_init();
  need = vsa_need(n);
  if (need == 0) {
    errno = ENOMEM;
    return 0;
  }
  for (b = vsa_free_list; b; b = b->next) {
    if (vsa_bsize(b) >= need)
      break;
  }
  if (!b) {
    errno = ENOMEM;
    return 0;
  }
  vsa_unlink(b);
  bs = vsa_bsize(b);
  if (bs - need >= VSA_MIN_BLOCK) {
    vsa_block_t *r = (vsa_block_t *)((unsigned char *)b + need);
    uint32_t rsize = bs - need;
    vsa_block_t *nb;
    r->size = rsize; /* free */
    r->prev_size = need;
    r->next = 0;
    r->prev = 0;
    nb = (vsa_block_t *)((unsigned char *)r + rsize);
    if ((uintptr_t)nb < VSA_HEAP_END)
      nb->prev_size = rsize;
    vsa_insert(r);
    b->size = need | 1u;
  } else {
    b->size = bs | 1u;
  }
  return (void *)(b + 1);
}

void free(void *p) {
  vsa_block_t *b;
  uint32_t ps;
  vsa_block_t *nb;
  if (!p)
    return;
  b = (vsa_block_t *)p - 1;
  if ((b->size & 1u) == 0)
    return; /* double free: ignore */
  b->size &= ~1u;
  /* coalesce with the next physical block */
  nb = (vsa_block_t *)((unsigned char *)b + vsa_bsize(b));
  if ((uintptr_t)nb < VSA_HEAP_END && (nb->size & 1u) == 0) {
    uint32_t merged = vsa_bsize(b) + vsa_bsize(nb);
    vsa_block_t *nn;
    vsa_unlink(nb);
    b->size = merged;
    nn = (vsa_block_t *)((unsigned char *)b + merged);
    if ((uintptr_t)nn < VSA_HEAP_END)
      nn->prev_size = merged;
  }
  /* coalesce with the previous physical block */
  ps = b->prev_size;
  if (ps != 0) {
    vsa_block_t *pb = (vsa_block_t *)((unsigned char *)b - ps);
    if ((uintptr_t)pb >= VSA_HEAP_START && (pb->size & 1u) == 0) {
      uint32_t merged = ps + vsa_bsize(b);
      vsa_block_t *nn;
      vsa_unlink(pb);
      pb->size = merged;
      nn = (vsa_block_t *)((unsigned char *)pb + merged);
      if ((uintptr_t)nn < VSA_HEAP_END)
        nn->prev_size = merged;
      b = pb;
    }
  }
  vsa_insert(b);
}

void *realloc(void *p, size_t n) {
  vsa_block_t *b;
  uint32_t bs, oldpay, need;
  if (!p)
    return malloc(n);
  if (n == 0) {
    free(p);
    return 0;
  }
  if (n > VSA_HEAP_SIZE - VSA_HDR_SIZE) {
    errno = ENOMEM;
    return 0;
  }
  b = (vsa_block_t *)p - 1;
  bs = vsa_bsize(b);
  oldpay = bs - VSA_HDR_SIZE;
  need = vsa_need(n);
  if (n <= oldpay) {
    if (need != 0 && bs - need >= VSA_MIN_BLOCK) {
      vsa_block_t *r = (vsa_block_t *)((unsigned char *)b + need);
      uint32_t rsize = bs - need;
      vsa_block_t *nb;
      r->size = rsize;
      r->prev_size = need;
      r->next = 0;
      r->prev = 0;
      nb = (vsa_block_t *)((unsigned char *)r + rsize);
      if ((uintptr_t)nb < VSA_HEAP_END)
        nb->prev_size = rsize;
      b->size = need | 1u;
      vsa_insert(r);
    }
    return p;
  }
  /* try to grow into the next physical block when it is free */
  {
    vsa_block_t *nb = (vsa_block_t *)((unsigned char *)b + bs);
    if ((uintptr_t)nb < VSA_HEAP_END && (nb->size & 1u) == 0) {
      uint32_t total = bs + vsa_bsize(nb);
      if (total >= need) {
        vsa_unlink(nb);
        if (total - need >= VSA_MIN_BLOCK) {
          vsa_block_t *r = (vsa_block_t *)((unsigned char *)b + need);
          uint32_t rsize = total - need;
          vsa_block_t *nn;
          r->size = rsize;
          r->prev_size = need;
          r->next = 0;
          r->prev = 0;
          nn = (vsa_block_t *)((unsigned char *)r + rsize);
          if ((uintptr_t)nn < VSA_HEAP_END)
            nn->prev_size = rsize;
          b->size = need | 1u;
          vsa_insert(r);
        } else {
          vsa_block_t *nn = (vsa_block_t *)((unsigned char *)b + total);
          b->size = total | 1u;
          if ((uintptr_t)nn < VSA_HEAP_END)
            nn->prev_size = total;
        }
        return p;
      }
    }
  }
  {
    void *np = malloc(n);
    size_t cpy = oldpay < n ? oldpay : n;
    unsigned char *d, *s;
    if (!np)
      return 0;
    d = (unsigned char *)np;
    s = (unsigned char *)p;
    while (cpy--)
      *d++ = *s++;
    free(p);
    return np;
  }
}

void *calloc(size_t n, size_t size) {
  size_t total;
  void *p;
  unsigned char *q;
  if (size != 0 && n > (size_t)-1 / size) {
    errno = ENOMEM;
    return 0;
  }
  total = n * size;
  p = malloc(total);
  if (!p)
    return 0;
  q = (unsigned char *)p;
  while (total--)
    *q++ = 0;
  return p;
}

char *strdup(const char *s) {
  size_t n = 0;
  char *p;
  size_t i;
  while (s[n])
    n++;
  p = (char *)malloc(n + 1);
  if (!p)
    return 0;
  for (i = 0; i <= n; i++)
    p[i] = s[i];
  return p;
}

char *strndup(const char *s, size_t n) {
  size_t l = 0;
  char *p;
  size_t i;
  while (l < n && s[l])
    l++;
  p = (char *)malloc(l + 1);
  if (!p)
    return 0;
  for (i = 0; i < l; i++)
    p[i] = s[i];
  p[l] = 0;
  return p;
}
