#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Life) {
    EXPECT_EQ(life(1, 16, 4), 0x63ecb126u);
    EXPECT_EQ(life(9, 16, 4), 0x0d6b5febu);
    EXPECT_EQ(life(2026, 16, 4), 0xcf00c721u);
}
