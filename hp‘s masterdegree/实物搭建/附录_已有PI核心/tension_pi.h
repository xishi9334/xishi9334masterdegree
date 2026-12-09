#ifndef TENSION_PI_H
#define TENSION_PI_H

#include <stdbool.h>
#include <stdint.h>

/* All voltages refer to the controller's external 0--5 V input. */
typedef struct {
    float kp_v_per_n;
    float ki_v_per_n_s;
    float kaw_per_s;
    float voltage_min;
    float voltage_max;
    float rise_v_per_s;
    float fall_v_per_s; /* Positive magnitude. */
    float integrator_min_v;
    float integrator_max_v;
} TensionPIConfig;

typedef struct {
    float integral_v;
    float last_voltage_v;
} TensionPIState;

typedef struct {
    float voltage_v;
    uint16_t dac_code;
    bool constrained;
    bool valid;
} TensionPIOutput;

void tension_pi_reset(TensionPIState *state);

/* feedforward_v comes from the measured tension/speed map.
 * reference_n must already pass through a tension-reference slew limiter.
 * This function contains no ADC, SPI, GPIO or task scheduling code.
 * An invalid result requests a bench-level abort; the caller must stop the
 * pull motor and withhold the hardware watchdog heartbeat. */
TensionPIOutput tension_pi_step(const TensionPIConfig *cfg,
    TensionPIState *state, float reference_n, float measured_n,
    float feedforward_v, float dt_s, bool enabled, bool sensor_valid);

/* For a DAC with 2.5 V reference and external amplifier gain 2.
 * Calibrate the actual terminal voltage before connecting the brake. */
uint16_t tension_voltage_to_dac(float voltage_v);

#endif
