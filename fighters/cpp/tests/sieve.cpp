#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Sieve) {
    EXPECT_EQ(sieve(1, 1000, 0), 0x0e64703du);
    EXPECT_EQ(sieve(9, 1000, 0), 0xbe299b54u);
    EXPECT_EQ(sieve(2026, 1000, 0), 0x6be20e43u);
}
