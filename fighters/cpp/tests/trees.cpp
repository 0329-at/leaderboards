#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Trees) {
    EXPECT_EQ(trees(1, 4, 2), 0x1675ebf7u);
    EXPECT_EQ(trees(9, 4, 2), 0x176ad8afu);
    EXPECT_EQ(trees(2026, 4, 2), 0xa72148fcu);
}
