#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Squeeze) {
    EXPECT_EQ(squeeze(1, 200, 0), 0x49bb9b88u);
    EXPECT_EQ(squeeze(9, 200, 0), 0x5bc7375au);
    EXPECT_EQ(squeeze(2026, 200, 0), 0x42df79bau);
}
