/* One test per job. A wrong answer stops the program. */
#include <stdio.h>

void test_base64(void);
void test_bigint(void);
void test_csv(void);
void test_dates(void);
void test_digest(void);
void test_files(void);
void test_json(void);
void test_life(void);
void test_lru(void);
void test_markdown(void);
void test_matrix(void);
void test_mix(void);
void test_nbody(void);
void test_parse(void);
void test_regex(void);
void test_route(void);
void test_shapes(void);
void test_sieve(void);
void test_snapshots(void);
void test_sort(void);
void test_squeeze(void);
void test_trees(void);
void test_vm(void);
void test_words(void);

int main(void) {
    test_base64();
    test_bigint();
    test_csv();
    test_dates();
    test_digest();
    test_files();
    test_json();
    test_life();
    test_lru();
    test_markdown();
    test_matrix();
    test_mix();
    test_nbody();
    test_parse();
    test_regex();
    test_route();
    test_shapes();
    test_sieve();
    test_snapshots();
    test_sort();
    test_squeeze();
    test_trees();
    test_vm();
    test_words();
    puts("24 tests passed");
    return 0;
}
