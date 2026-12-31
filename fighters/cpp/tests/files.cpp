#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Files) {
    EXPECT_EQ(files(1, 20, 0), 0x8540c784u);
    EXPECT_EQ(files(9, 20, 0), 0x49280aa7u);
    EXPECT_EQ(files(2026, 20, 0), 0xf8275eeeu);
}
