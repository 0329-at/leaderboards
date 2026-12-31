#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Dates) {
    EXPECT_EQ(dates(1, 20, 0), 0xcf77366du);
    EXPECT_EQ(dates(9, 20, 0), 0x10e41e19u);
    EXPECT_EQ(dates(2026, 20, 0), 0x02a64521u);
}
