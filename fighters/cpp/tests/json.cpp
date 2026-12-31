#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Json) {
    EXPECT_EQ(json(1, 20, 0), 0xf791ede3u);
    EXPECT_EQ(json(9, 20, 0), 0x3b2fa895u);
    EXPECT_EQ(json(2026, 20, 0), 0x23ed4cbau);
}
