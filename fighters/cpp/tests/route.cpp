#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Route) {
    EXPECT_EQ(route(1, 50, 0), 0x0121baa8u);
    EXPECT_EQ(route(9, 50, 0), 0x40d3c8e8u);
    EXPECT_EQ(route(2026, 50, 0), 0x5f766293u);
}
