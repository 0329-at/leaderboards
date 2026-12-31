#include <gtest/gtest.h>

#include "../jobs/kit.h"

TEST(Jobs, Vm) {
    EXPECT_EQ(vm(1, 50, 0), 0xdda98940u);
    EXPECT_EQ(vm(9, 50, 0), 0x7d1037e7u);
    EXPECT_EQ(vm(2026, 50, 0), 0x65ab6881u);
}
