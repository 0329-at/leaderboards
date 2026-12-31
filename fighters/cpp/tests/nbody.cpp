#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Nbody) {
    EXPECT_EQ(nbody(1, 10, 0), 0x00347cb1u);
    EXPECT_EQ(nbody(9, 10, 0), 0x0034cda5u);
    EXPECT_EQ(nbody(2026, 10, 0), 0x0037d10cu);
}
