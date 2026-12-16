/* SPDX-License-Identifier: BSD-2-Clause */
/* Minimal test harness that reports in TAP version 13. */
#ifndef TICKPATH_TESTS_HARNESS_H
#define TICKPATH_TESTS_HARNESS_H

#include <stdio.h>
#include <stdlib.h>

struct test {
	const char *name;
	void (*fn)(void);
};

#define TEST(fn) { #fn, fn }

/* Failed expectations in the test that is currently running. */
static int test_failures;

#define EXPECT(cond) \
	do { \
		if (!(cond)) { \
			printf("# %s:%d: expected %s\n", __FILE__, __LINE__, \
			       #cond); \
			test_failures++; \
		} \
	} while (0)

static inline int run_tests(const struct test *tests, size_t n)
{
	size_t failed = 0;

	printf("TAP version 13\n1..%zu\n", n);
	for (size_t i = 0; i < n; i++) {
		test_failures = 0;
		tests[i].fn();
		if (test_failures)
			failed++;
		printf("%sok %zu %s\n", test_failures ? "not " : "", i + 1,
		       tests[i].name);
	}
	return failed ? EXIT_FAILURE : EXIT_SUCCESS;
}

#define RUN_TESTS(tests) run_tests(tests, sizeof(tests) / sizeof((tests)[0]))

#endif
