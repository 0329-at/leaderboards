#include <openssl/evp.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

uint32_t base64(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    uint8_t *data = need(n + 1), *text = need(n / 3 * 4 + 5), *back = need(n + 3);
    for (uint32_t i = 0; i < n; i++) data[i] = (uint8_t)(roll(&dice) >> 24);
    int len = EVP_EncodeBlock(text, data, (int)n);
    uint32_t answer = EVP_DecodeBlock(back, text, len) >= (int)n && !memcmp(data, back, n) ? fnv(text, (size_t)len) : 0;
    free(data);
    free(text);
    free(back);
    return answer;
}
