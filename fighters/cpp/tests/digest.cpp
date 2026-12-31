#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Digest) {
    EXPECT_EQ(digest(1, 100, 3), 0x096af1d8u);
    EXPECT_EQ(digest(9, 100, 3), 0x26031f4cu);
    EXPECT_EQ(digest(2026, 100, 3), 0xe3742221u);
}
