#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Snapshots) {
    EXPECT_EQ(snapshots(1, 50, 0), 0xe171b969u);
    EXPECT_EQ(snapshots(9, 50, 0), 0x099ec980u);
    EXPECT_EQ(snapshots(2026, 50, 0), 0x1c7081bdu);
}
