#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Words) {
    EXPECT_EQ(words(1, 100, 0), 0x2cf3dbbau);
    EXPECT_EQ(words(9, 100, 0), 0xb3284208u);
    EXPECT_EQ(words(2026, 100, 0), 0xd96834a6u);
}
