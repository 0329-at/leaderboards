#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Base64) {
    EXPECT_EQ(base64(1, 100, 0), 0x591991d7u);
    EXPECT_EQ(base64(9, 100, 0), 0xf282c169u);
    EXPECT_EQ(base64(2026, 100, 0), 0x0cf7e580u);
}
