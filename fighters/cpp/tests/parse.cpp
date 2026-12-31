#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Parse) {
    EXPECT_EQ(parse(1, 50, 2), 0x918887bdu);
    EXPECT_EQ(parse(9, 50, 2), 0x2f8d9551u);
    EXPECT_EQ(parse(2026, 50, 2), 0x8cbe556fu);
}
