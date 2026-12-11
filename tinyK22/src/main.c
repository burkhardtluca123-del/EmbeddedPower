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
  //BOARD_InitBootClocks();
  BOARD_InitBootPeripherals();

  //BOARD_BootClockHSRUN();                            // 120 MHz
  BOARD_BootClockRUN();                                // 80 MHz    //Most efficient task-efficient
  //BOARD_BootClockRUN(); CLOCK_SetOutDiv(1,1,3,3);    // 40 MHz
  //BOARD_BootClockRUN(); CLOCK_SetOutDiv(3,3,3,3);    // 20 MHz
  //BOARD_BootClockVLPR();                             // 4 MHz
  SystemCoreClock = CLOCK_GetCoreSysClkFreq();

  APP_Run();
  return 0 ;
}
