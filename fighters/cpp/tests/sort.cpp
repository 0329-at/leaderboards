#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Sort) {
    EXPECT_EQ(sort(1, 100, 0), 0x4469fb69u);
    EXPECT_EQ(sort(9, 100, 0), 0xf1ab87d8u);
    EXPECT_EQ(sort(2026, 100, 0), 0xd0eca2f6u);
}
