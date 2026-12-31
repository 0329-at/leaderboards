#include "lade_runtime.h"

#include <stdio.h>
#include <stdlib.h>

extern lade_val_t cb_read_line(uint32_t _argc, const lade_val_t* _argv) {
  (void)_argc;
  (void)_argv;
  size_t cap = 128;
  size_t len = 0;
  char* buf = (char*)malloc(cap);
  if (!buf) return lade_undef();
  int ch;
  while ((ch = fgetc(stdin)) != EOF) {
    if (ch == '\n') break;
    if (len + 1 >= cap) {
      size_t next = cap * 2;
      char* grown = (char*)realloc(buf, next);
      if (!grown) {
        free(buf);
        return lade_undef();
      }
      buf = grown;
      cap = next;
    }
    buf[len++] = (char)ch;
  }
  if (ch == EOF && len == 0) {
    free(buf);
    return lade_undef();
  }
  if (len > 0 && buf[len - 1] == '\r') len--;
  lade_val_t out = lade_str_from_len(buf, len);
  free(buf);
  return out;
}

extern lade_val_t cb_write_line(uint32_t _argc, const lade_val_t* _argv) {
  if (_argc >= 1) {
    size_t len = 0;
    const char* s = lade_cstr_len(_argv[0], &len);
    if (len > 0) fwrite(s, 1, len, stdout);
  }
  fputc('\n', stdout);
  fflush(stdout);
  return lade_undef();
}

extern lade_val_t cb_write_file(uint32_t _argc, const lade_val_t* _argv) {
  if (_argc < 2) return lade_num(-1.0);
  const char* path = lade_cstr(_argv[0]);
  size_t len = 0;
  const char* data = lade_cstr_len(_argv[1], &len);
  FILE* fp = fopen(path, "wb");
  if (!fp) return lade_num(-1.0);
  size_t wrote = len > 0 ? fwrite(data, 1, len, fp) : 0;
  int err = fclose(fp);
  if (wrote != len || err != 0) return lade_num(-1.0);
  return lade_num(0.0);
}

extern lade_val_t cb_read_file(uint32_t _argc, const lade_val_t* _argv) {
  if (_argc < 1) return lade_str_empty_val();
  const char* path = lade_cstr(_argv[0]);
  FILE* fp = fopen(path, "rb");
  if (!fp) return lade_str_empty_val();
  size_t cap = 4096;
  size_t len = 0;
  char* buf = (char*)malloc(cap);
  if (!buf) {
    fclose(fp);
    return lade_str_empty_val();
  }
  for (;;) {
    if (len + 4096 > cap) {
      size_t next = cap * 2;
      char* grown = (char*)realloc(buf, next);
      if (!grown) {
        free(buf);
        fclose(fp);
        return lade_str_empty_val();
      }
      buf = grown;
      cap = next;
    }
    size_t n = fread(buf + len, 1, 4096, fp);
    len += n;
    if (n < 4096) break;
  }
  fclose(fp);
  lade_val_t out = lade_str_from_len(buf, len);
  free(buf);
  return out;
}

extern lade_val_t cb_remove_file(uint32_t _argc, const lade_val_t* _argv) {
  if (_argc < 1) return lade_num(-1.0);
  const char* path = lade_cstr(_argv[0]);
  return lade_num(remove(path) == 0 ? 0.0 : -1.0);
}
