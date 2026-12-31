#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Bigint) {
    EXPECT_EQ(bigint(1, 5, 2), 0xb8b10f3du);
    EXPECT_EQ(bigint(9, 5, 2), 0x0821646cu);
    EXPECT_EQ(bigint(2026, 5, 2), 0x9079bbb2u);
}
