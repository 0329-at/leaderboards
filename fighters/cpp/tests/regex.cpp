#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Regex) {
    EXPECT_EQ(regex(1, 50, 0), 0x87205c18u);
    EXPECT_EQ(regex(9, 50, 0), 0x6b5d1a4eu);
    EXPECT_EQ(regex(2026, 50, 0), 0x09eb6b7fu);
}
