#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Matrix) {
    EXPECT_EQ(matrix(1, 8, 0), 0x1937b450u);
    EXPECT_EQ(matrix(9, 8, 0), 0x3716b440u);
    EXPECT_EQ(matrix(2026, 8, 0), 0x26c7cb53u);
}
