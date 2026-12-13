/*
 * Copyright (c) 2024-2026, Erich Styger
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "LowPower.h"
#include "leds.h"
#include "McuWait.h"
#include "McuLED.h"
#include "clock_config.h"
#include "fsl_smc.h"

static volatile bool lptmrFired = false;

/* Interrupt Service Routine for Low-Power Timer 0 */
void LPTMR0_IRQHandler(void) {
  __asm volatile("dsb");
  
  LPTMR0->CSR |= LPTMR_CSR_TCF_MASK; /* Clear compare flag */
  lptmrFired = true;
}

static void LP_StartLptmr(void) {
  lptmrFired = false;
  SIM->SCGC5 |= SIM_SCGC5_LPTMR_MASK;
  LPTMR0->CSR = 0U;
  LPTMR0->PSR = LPTMR_PSR_PBYP_MASK | LPTMR_PSR_PCS(1U); /* 1 kHz LPO clock */
  LPTMR0->CMR = LP_WAIT_TIME_MS - 1U;
  LPTMR0->CSR = LPTMR_CSR_TCF_MASK | LPTMR_CSR_TIE_MASK | LPTMR_CSR_TEN_MASK;
  NVIC_EnableIRQ(LPTMR0_IRQn);
}

#if LP_LOW_POWER_MODE==LP_WAIT_MODE
void LP_EnterWaitMode(void) {
  LP_StartLptmr();

  while (!lptmrFired) {
    __asm volatile("dsb");
    __asm volatile("wfi");
    __asm volatile("isb");
  }

  LPTMR0->CSR = 0U;
}
#endif

#if LP_LOW_POWER_MODE==LP_STOP_MODE
void LP_EnterStopMode(void) {
  status_t status;

  LP_StartLptmr();

  SMC_PreEnterStopModes();
  status = SMC_SetPowerModeStop(SMC, kSMC_PartialStop);
  SMC_PostExitStopModes();

  /* Restore CPU high-speed clock ( 80 MHz) after waking from STOP mode */
  BOARD_BootClockRUN();

  while (!lptmrFired) {
    __asm volatile("dsb");
    __asm volatile("wfi");
    __asm volatile("isb");
  }

  LPTMR0->CSR = 0U;
  (void)status;
}
#endif

void LP_EnterLowPowerMode(void) {
#if LP_LOW_POWER_MODE==LP_RUN_MODE
  /* nothing needed */
#elif LP_LOW_POWER_MODE==LP_WAIT_MODE
  LP_EnterWaitMode();
#elif LP_LOW_POWER_MODE==LP_STOP_MODE
  LP_EnterStopMode();
#endif
}

void LP_Init(void) {
  /* safety belt */
  for(int i = 0; i < 5; i++) {
    #if LEDS_CONFIG_HAS_BLUE_LED
      LEDS_Neg(LEDS_BLUE);
    #endif
    McuWait_Waitms(1000);
  }
  #if LEDS_CONFIG_HAS_BLUE_LED
    LEDS_Off(LEDS_BLUE);
  #endif
}
