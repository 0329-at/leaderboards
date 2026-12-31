#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Shapes) {
    EXPECT_EQ(shapes(1, 2000, 0), 0xe1c9c808u);
    EXPECT_EQ(shapes(9, 2000, 0), 0xf7de4a34u);
    EXPECT_EQ(shapes(2026, 2000, 0), 0x76c67dffu);
}
