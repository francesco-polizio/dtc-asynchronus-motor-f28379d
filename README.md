# Direct Torque Control (DTC) of an Induction Motor – TI C2000 F28379D

Simulation and target/host embedded architecture for the speed control of a 50 kW VSI-fed induction motor using **Direct Torque Control (DTC)** with field weakening, developed in **MATLAB/Simulink R2024b** for the **Texas Instruments Delfino F28379D LaunchPad**.

> **Note:** This project runs in simulation (model-based target/host setup; no physical hardware tests included). Internal variable names, script comments, and Simulink annotations are in Italian.

---

## Overview & Control Objectives

The project implements a DTC-based variable-speed drive featuring:
- **Flux-first startup:** torque control is enabled only after the machine reaches rated flux magnetization.
- **Field weakening:** flux reduction to allow operation above rated speed.
- **Dynamic load test:** startup from zero to rated speed, acceleration up to 2× rated speed, and speed transition/reversal back to rated speed under a cubic speed-dependent load torque (sized to develop rated power at 2× rated speed).
- **Target/Host partitioning:** control algorithm structured for deployment on the **TI C2000 F28379D** microcontroller via ADC-synchronized interrupts and serial communication.

---

## Motor Nameplate Data

Parameters in `init.m` are derived from the nameplate ratings below (neglecting iron and mechanical losses, with assumed realistic values for rated efficiency, magnetizing current, and breakdown torque):

| Parameter | Value |
| :--- | :--- |
| Rated Power | 50 kW |
| Rated Voltage | 400 V |
| Rated Frequency | 50 Hz |
| Rated Speed | 985 rpm |
| Moment of Inertia | 0.3 kg·m² |
| DC-Link Voltage | 600 V |

---

## TI F28379D Target Architecture

The target Simulink model maps the control algorithm to the F28379D peripherals as follows:

- **PWM outputs:** VSI legs driven by `PWM1`, `PWM2`, and `PWM3` in **up/down mode** at a **10 kHz** sampling frequency.
- **ADC acquisition (12-bit, `0–4095`):**
  - Phase 1 current: `ADCINA2` (`-140 A` to `+140 A`)
  - Phase 2 current: `ADCINB2` (`-140 A` to `+140 A`)
  - Rotational speed: `ADCINC2` (`-2500 rpm` to `+2500 rpm`)
- **Timing & ISR:**
  - ADC Start of Conversion (`SOC`) triggered by `PWM1` counter equal to zero.
  - Control algorithm executed inside an Interrupt Service Routine (`ISR`) triggered by ADC End of Conversion (`EOC`).
- **Serial communication (`SCIA`):**
  - Speed reference and control enable acquired digitally in a synchronous **100 Hz** task.

---

## Repository Structure

```text
.
├── init.m                                  # Motor parameters derived from nameplate & control setup
├── models/
│   ├── MotoreAsincrono_DTC_VSI_c2000.slx   # Full induction motor + VSI + DTC simulation model
│   ├── DTC_F28379D_target.slx              # Target model configured for TI F28379D
│   └── DTC_F28379D_host.slx                # Host model for serial reference/enable interfacing
├── figures/                                # Exported Simulink diagrams and Scope screenshots
├── .gitignore                              # Excludes MATLAB/Simulink temporary & build files
└── LICENSE                                 # MIT License
