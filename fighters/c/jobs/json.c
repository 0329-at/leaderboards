#include <cjson/cJSON.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

static cJSON *person(uint32_t *dice, uint32_t id) {
    char text[8];
    cJSON *out = cJSON_CreateObject();
    cJSON_AddNumberToObject(out, "id", id);
    word(dice, text);
    cJSON_AddStringToObject(out, "name", text);
    cJSON_AddNumberToObject(out, "score", roll(dice) >> 12);
    cJSON_AddBoolToObject(out, "good", roll(dice) >> 31 != 0);
    cJSON *tags = cJSON_AddArrayToObject(out, "tags");
    for (uint32_t n = roll(dice) >> 30; n; n--) {
        word(dice, text);
        cJSON_AddItemToArray(tags, cJSON_CreateString(text));
    }
    return out;
}

static uint32_t number(const cJSON *object, const char *key) {
    return (uint32_t)cJSON_GetNumberValue(cJSON_GetObjectItem(object, key));
}

uint32_t json(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    cJSON *people = cJSON_CreateArray();
    for (uint32_t id = 0; id < n; id++) cJSON_AddItemToArray(people, person(&dice, id));
    char *text = cJSON_PrintUnformatted(people);
    cJSON_Delete(people);
    people = cJSON_Parse(text);
    free(text);
    uint32_t total = 0;
    const cJSON *p;
    cJSON_ArrayForEach(p, people) {
        const char *name = cJSON_GetStringValue(cJSON_GetObjectItem(p, "name"));
        total = total * 31 + number(p, "id") + (uint32_t)strlen(name);
        total += (uint32_t)cJSON_GetArraySize(cJSON_GetObjectItem(p, "tags"));
        if (cJSON_IsTrue(cJSON_GetObjectItem(p, "good"))) total += number(p, "score");
    }
    cJSON_Delete(people);
    return total;
}
