/* Host checks of numerical bounds, slew, saturation recovery and invalid
 * feedback. These are software checks, not validation of the physical loop. */
#include "tension_pi.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>

int main(void)
{
    TensionPIConfig cfg = {0.025f, 0.12f, 10.0f,
        0.0f, 4.0f, 1.0f, 2.0f, -1.0f, 1.0f};
    TensionPIState state = {0};
    const float dt = 0.002f;
    for (int i = 0; i < 5000; ++i) {
        float previous = state.last_voltage_v;
        TensionPIOutput out = tension_pi_step(&cfg, &state,
            100.0f, 0.0f, 10.0f, dt, true, true);
        assert(out.valid);
        assert(out.voltage_v >= 0.0f && out.voltage_v <= 4.0f);
        assert(out.voltage_v - previous <= cfg.rise_v_per_s * dt + 1e-5f);
        assert(fabsf(state.integral_v) <= 1.0f);
    }
    for (int i = 0; i < 2000; ++i) {
        float previous = state.last_voltage_v;
        TensionPIOutput out = tension_pi_step(&cfg, &state,
            0.0f, 10.0f, 0.0f, dt, true, true);
        assert(out.valid);
        assert(previous - out.voltage_v <= cfg.fall_v_per_s * dt + 1e-5f);
    }
    assert(state.last_voltage_v < 0.001f);
    assert(tension_voltage_to_dac(0.0f) == 0);
    assert(tension_voltage_to_dac(2.5f) == 32768);
    assert(tension_voltage_to_dac(4.0f) == 52429);
    TensionPIOutput invalid = tension_pi_step(&cfg, &state,
        10.0f, NAN, 1.0f, dt, true, false);
    assert(!invalid.valid && invalid.dac_code == 0);
    assert(state.integral_v == 0.0f && state.last_voltage_v == 0.0f);
    puts("PASS: bounds, slew, anti-windup recovery, DAC scaling, invalid input");
    return 0;
}
