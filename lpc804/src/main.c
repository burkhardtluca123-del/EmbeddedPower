/*
 * Copyright (c) 2022-2026, Erich Styger
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "platform.h"
#include "board.h"
#include "peripherals.h"
#include "pin_mux.h"
#include "clock_config.h"
#include "application.h"

int main(void) {
  /* Init board hardware. */
  BOARD_InitBootPins();
  BOARD_InitBootClocks();
  BOARD_InitBootPeripherals();

  // default (all commented out): 15 Mhz
  //CLOCK_SetFroOscFreq(kCLOCK_FroOscOut24M);   // 12 MHz
  //CLOCK_SetFroOscFreq(kCLOCK_FroOscOut18M);   // 9 MHz
  //CLOCK_SetCoreSysClkDiv(2U);                 // 7.5 MHz
  //CLOCK_SetCoreSysClkDiv(4U);                 // 3.75 MHz
  //CLOCK_SetCoreSysClkDiv(10U);                // 1.5 MHz
  SystemCoreClock = CLOCK_GetCoreSysClkFreq();

  APP_Run();
  return 0 ;
}
