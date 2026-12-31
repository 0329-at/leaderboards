#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Markdown) {
    EXPECT_EQ(markdown(1, 40, 0), 0xadd0e289u);
    EXPECT_EQ(markdown(9, 40, 0), 0xcea4829bu);
    EXPECT_EQ(markdown(2026, 40, 0), 0x2030048cu);
}
