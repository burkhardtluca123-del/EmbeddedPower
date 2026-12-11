/*
 * Copyright (c) 2023-2026, Erich Styger
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "platform.h"
#include "application.h"
#include "McuWait.h"
#include "McuRTOS.h"
#include "leds.h"
#include "SelectionSort.h"
#include "trigger.h"
#include "LowPower.h"

//#define ITERATIONS 7980 // kalibriert: tinyk22 @120 MHz -> ~100 ms
#define ITERATIONS 2046 // kalibriert: tinyk22 @80 MHz -> ~100 ms

static void blink(bool isStart) {
  /* measurement is during HIGH trigger signal */
  if (isStart) {
    Trigger_Assert(); /* put high */
    McuWait_WaitOSms(1);
  }
  #if LEDS_CONFIG_HAS_GREEN_LED
    LEDS_On(LEDS_GREEN);
  #elif LEDS_CONFIG_HAS_BLUE_LED
    LEDS_On(LEDS_BLUE);
  #endif
  McuWait_WaitOSms(1);
  #if LEDS_CONFIG_HAS_GREEN_LED
    LEDS_Off(LEDS_GREEN);
  #elif LEDS_CONFIG_HAS_BLUE_LED
    LEDS_Off(LEDS_BLUE);
  #endif
  if (!isStart) {
    Trigger_Deassert(); /* put low */
  }
}

static void startMarker(void) {
  blink(true);
}

static void stopMarker(void) {
  blink(false);
}

static void workerJob(void) {
  //startMarker();
  int arr[] = {0, 23, 14, 12, 9, 100, 22, 3, 5, 77, 20, 55, 100, 20, 70};

  Trigger_Assert(); // start of real work
  for(int i=0; i<ITERATIONS; i++) {
    selectionSort(arr, sizeof(arr)/sizeof(arr[0]));
  }
  Trigger_Deassert(); // end of real work

  //McuWait_WaitOSms(500);  //What is this? Should this be part of the job???
  //stopMarker();
}
#if McuLib_CONFIG_SDK_USE_FREERTOS
  static void blinky(void *pv) {
    for(;;) {
      workerJob();
      McuWait_WaitOSms(LP_WAIT_TIME_MS); /* to make the worker job a bit more clearly visible in the recording */
    }
  }
#else /* bare metal */
  static void bareMetal(void) {
    for(;;) {
      workerJob();

#if (LP_LOW_POWER_MODE == LP_RUN_MODE)
      McuWait_WaitOSms(LP_WAIT_TIME_MS); /* to make the worker job a bit more clearly visible in the recording */
#else
      LP_EnterLowPowerMode();
#endif
    }
  }
#endif /* McuLib_CONFIG_SDK_USE_FREERTOS */

void APP_Run(void) {
  PL_Init();
#if McuLib_CONFIG_SDK_USE_FREERTOS
  if (xTaskCreate(blinky, "blinky", 300/sizeof(StackType_t), NULL, tskIDLE_PRIORITY+1, NULL)!=pdPASS) {
    for(;;) {}
  }
  vTaskStartScheduler();
#else
  bareMetal();
#endif
  for(;;) {} /* should not get here */
}
