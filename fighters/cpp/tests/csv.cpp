#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Csv) {
    EXPECT_EQ(csv(1, 20, 0), 0x1ab336bbu);
    EXPECT_EQ(csv(9, 20, 0), 0x0bbafe57u);
    EXPECT_EQ(csv(2026, 20, 0), 0x17b9509du);
}
