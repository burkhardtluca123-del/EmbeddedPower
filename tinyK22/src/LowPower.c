/*
 * Copyright (c) 2024-2026, Erich Styger
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include "LowPower.h"
#include "leds.h"
#include "McuWait.h"
#include "McuLED.h"
#include "clock_config.h"
#include "fsl_smc.h"

/* Tick counter for SysTick (used in LP_WAIT_MODE) */
static volatile uint32_t msTicks = 0;

void SysTick_Handler(void) {
  msTicks++;
}

/* LPTMR0 Interrupt Handler (used in LP_STOP_MODE) */
void LPTMR0_IRQHandler(void) {
  LPTMR0->CSR |= LPTMR_CSR_TCF_MASK; /* Clear timer compare flag */
}

static void LP_InitTimer(void) {
  /* 1. SysTick for WAIT mode (fires every 1 ms) */
  SysTick_Config(SystemCoreClock / 1000U);

  /* 2. LPTMR0 for STOP mode (runs off 1 kHz LPO during deep sleep) */
  SIM->SCGC5 |= SIM_SCGC5_LPTMR_MASK;                   /* Enable clock gate to LPTMR */
  LPTMR0->CSR = 0;                                       /* Reset CSR */
  LPTMR0->PSR = LPTMR_PSR_PBYP_MASK | LPTMR_PSR_PCS(1);  /* Bypass prescaler, clock source = 1 kHz LPO */
  LPTMR0->CMR = LP_WAIT_TIME_MS - 1U;                    /* Set 1000 ms period */
  LPTMR0->CSR = LPTMR_CSR_TIE_MASK | LPTMR_CSR_TEN_MASK; /* Enable interrupt & start timer */
  NVIC_EnableIRQ(LPTMR0_IRQn);
}

#if LP_LOW_POWER_MODE==LP_WAIT_MODE
void LP_EnterWaitMode(void) {
  uint32_t start = msTicks;
  /* Sleep in WFI until 1000 ms SysTick interrupts have occurred */
  while ((msTicks - start) < LP_WAIT_TIME_MS) {
    __asm volatile("dsb");
    __asm volatile("wfi");
    __asm volatile("isb");
  }
}
#endif

#if LP_LOW_POWER_MODE==LP_STOP_MODE
void LP_EnterStopMode(void) {
  status_t status;

  /* Ensure LPTMR0 is running to wake us after 1000 ms */
  LPTMR0->CSR |= LPTMR_CSR_TEN_MASK;

  SMC_PreEnterStopModes();
  status = SMC_SetPowerModeStop(SMC, kSMC_PartialStop);
  SMC_PostExitStopModes();

  if (status != kStatus_Success) {
    for(;;) {} /* Safety loop if stop mode entry fails */
  }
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
  /* Initialize SysTick and LPTMR0 timer interrupts */
  LP_InitTimer();

  /* Safety belt delay */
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
