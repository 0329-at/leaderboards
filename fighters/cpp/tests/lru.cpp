#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Lru) {
    EXPECT_EQ(lru(1, 10, 200), 0xf352ff62u);
    EXPECT_EQ(lru(9, 10, 200), 0x8b90ff8eu);
    EXPECT_EQ(lru(2026, 10, 200), 0x72c6d165u);
}
