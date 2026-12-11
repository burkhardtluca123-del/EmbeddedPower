/*
 * Copyright (c) 2024-2026, Erich Styger
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#ifndef LOWPOWER_H_
#define LOWPOWER_H_

/* clock modes, enable only one: */
#define LP_CLOCK_MODE_PLL_120_MHz   (1)
#define LP_CLOCK_MODE_PEE_10_MHz    (0)

/* low power modes */
#define LP_RUN_MODE   0   /* normal run mode (busy wait) */
#define LP_WAIT_MODE  1   /* wait mode with WFI */
#define LP_STOP_MODE  2   /* stop mode (partial stop) */

#define LP_WAIT_TIME_MS 1000U
#define LP_WAIT_TIME_US (LP_WAIT_TIME_MS * 1000U)

/* Select mode to test: set 1 for the desired mode */
#if 0
  #define LP_LOW_POWER_MODE   LP_RUN_MODE
#elif 0
  #define LP_LOW_POWER_MODE   LP_WAIT_MODE
#elif 1
  #define LP_LOW_POWER_MODE   LP_STOP_MODE
#endif

#define LP_CONFIG_USE_LP_TIMER    (1)

void LP_EnterLowPowerMode(void);
void LP_Init(void);

#endif /* LOWPOWER_H_ */
