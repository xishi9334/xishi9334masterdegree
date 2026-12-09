#include "tension_pi.h"

#include <math.h>
#include <stddef.h>

static float clip(float value, float low, float high)
{
    return fminf(fmaxf(value, low), high);
}

void tension_pi_reset(TensionPIState *state)
{
    if (state != NULL) {
        state->integral_v = 0.0f;
        state->last_voltage_v = 0.0f;
    }
}

uint16_t tension_voltage_to_dac(float voltage_v)
{
    if (!isfinite(voltage_v)) {
        return 0;
    }
    /* Exact ideal relation: V = 5 * code / 65536. */
    float code = floorf(clip(voltage_v, 0.0f, 5.0f) * 65536.0f / 5.0f + 0.5f);
    return (uint16_t)clip(code, 0.0f, 65535.0f);
}

TensionPIOutput tension_pi_step(const TensionPIConfig *cfg,
    TensionPIState *state, float reference_n, float measured_n,
    float feedforward_v, float dt_s, bool enabled, bool sensor_valid)
{
    TensionPIOutput result = {0.0f, 0, false, false};
    if (cfg == NULL || state == NULL) {
        return result;
    }
    bool config_valid = isfinite(cfg->kp_v_per_n) && cfg->kp_v_per_n >= 0.0f
        && isfinite(cfg->ki_v_per_n_s) && cfg->ki_v_per_n_s >= 0.0f
        && isfinite(cfg->kaw_per_s) && cfg->kaw_per_s >= 0.0f
        && isfinite(cfg->voltage_min) && cfg->voltage_min >= 0.0f
        && isfinite(cfg->voltage_max) && cfg->voltage_max <= 5.0f
        && cfg->voltage_max >= cfg->voltage_min
        && isfinite(cfg->rise_v_per_s) && cfg->rise_v_per_s > 0.0f
        && isfinite(cfg->fall_v_per_s) && cfg->fall_v_per_s > 0.0f
        && isfinite(cfg->integrator_min_v) && isfinite(cfg->integrator_max_v)
        && cfg->integrator_min_v <= cfg->integrator_max_v;

    if (!config_valid || !sensor_valid || !isfinite(reference_n)
        || !isfinite(measured_n) || !isfinite(feedforward_v)
        || !isfinite(dt_s) || dt_s <= 0.0f || dt_s > 0.05f
        || !isfinite(state->integral_v) || !isfinite(state->last_voltage_v)) {
        tension_pi_reset(state);
        return result;
    }
    if (!enabled) {
        tension_pi_reset(state);
        result.valid = true;
        return result;
    }

    float error_n = reference_n - measured_n;
    float unsaturated_v = feedforward_v + cfg->kp_v_per_n * error_n
        + state->integral_v;
    float target_v = clip(unsaturated_v, cfg->voltage_min, cfg->voltage_max);
    float previous_v = clip(state->last_voltage_v,
        cfg->voltage_min, cfg->voltage_max);
    float command_v = clip(target_v,
        previous_v - cfg->fall_v_per_s * dt_s,
        previous_v + cfg->rise_v_per_s * dt_s);
    command_v = clip(command_v, cfg->voltage_min, cfg->voltage_max);

    /* Anti-windup includes both voltage saturation and the slew limiter. */
    state->integral_v = clip(state->integral_v + dt_s *
        (cfg->ki_v_per_n_s * error_n
        + cfg->kaw_per_s * (command_v - unsaturated_v)),
        cfg->integrator_min_v, cfg->integrator_max_v);
    state->last_voltage_v = command_v;

    result.voltage_v = command_v;
    result.dac_code = tension_voltage_to_dac(command_v);
    result.constrained = fabsf(command_v - unsaturated_v) > 1.0e-6f;
    result.valid = true;
    return result;
}
