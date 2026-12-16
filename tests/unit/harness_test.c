// SPDX-License-Identifier: BSD-2-Clause
/* Tests for the test harness itself. */
#include "harness.h"

static void expect_true_passes(void)
{
	EXPECT(1 + 1 == 2);
}

/*
 * A harness that never fails is worthless, so check that a false
 * expectation is counted. Its diagnostic line in the output is expected.
 */
static void expect_false_is_counted(void)
{
	int recorded;

	EXPECT(1 + 1 == 3);
	recorded = test_failures;
	test_failures = 0;
	EXPECT(recorded == 1);
}

static const struct test tests[] = {
	TEST(expect_true_passes),
	TEST(expect_false_is_counted),
};

int main(void)
{
	return RUN_TESTS(tests);
}
