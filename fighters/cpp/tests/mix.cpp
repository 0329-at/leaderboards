#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Mix) {
    EXPECT_EQ(mix(1, 50, 0), 0x18d7f22cu);
    EXPECT_EQ(mix(9, 50, 0), 0xa3033a3cu);
    EXPECT_EQ(mix(2026, 50, 0), 0x8ba33c0du);
}
