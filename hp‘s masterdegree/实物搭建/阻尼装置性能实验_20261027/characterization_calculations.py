"""Reproduce experimental sizing examples; no hardware data is synthesized."""
from pathlib import Path
import json
import math


def main():
    radius=0.10
    mass=20.0
    speed=20.0
    energy=.5*mass*speed**2
    cases=[]
    for distance in (30.,35.,40.):
        stop_time=2*distance/speed
        torque=energy/distance/2*radius
        omega0=speed/radius
        # Analytic integral of constant torque against linearly falling speed.
        side_energy=torque*omega0*stop_time/2
        assert math.isclose(side_energy,energy/2,rel_tol=1e-12)
        cases.append(dict(stop_distance_m=distance,total_initial_energy_J=energy,
                          uniform_deceleration_time_s=stop_time,
                          ideal_parallel_side_tension_N=energy/distance/2,
                          ideal_side_torque_Nm=torque,
                          symmetric_side_energy_J=side_energy,
                          side_initial_power_W=torque*omega0,
                          side_average_power_W=side_energy/stop_time))
    rpm_table=[]
    for rpm in (100,300,600,1000,1900,2000):
        omega=rpm*2*math.pi/60
        rpm_table.append(dict(rpm=rpm,omega_rad_s=omega,
                              rope_speed_at_r0p1_m_s=omega*radius,
                              power_at_8Nm_W=8*omega,
                              three_turn_window_s=180/rpm))
    falling=[]
    for suspended_mass in (1.,2.,5.):
        falling.append(dict(mass_kg=suspended_mass,
                            quasi_static_torque_at_r0p1_Nm=suspended_mass*9.80665*radius,
                            potential_energy_at_1m_J=suspended_mass*9.80665))
    # Check the falling-mass inverse dynamics against Newton/Euler equations.
    m,J,alpha=2.,.01,3.
    tension=m*(9.80665-radius*alpha)
    tau_by_balance=tension*radius-J*alpha
    tau_by_formula=m*9.80665*radius-(J+m*radius**2)*alpha
    assert math.isclose(tau_by_balance,tau_by_formula,rel_tol=1e-12)
    free_fall_speed=math.sqrt(2*9.80665)
    result=dict(date='2026-10-27',kind='design calculations only, NOT measured results',
                confirmed_hardware=dict(mass_kg=mass,entry_speed_m_s=speed,
                                        approx_radius_m=radius,approx_stop_distance_m=[30,40],
                                        no_gearbox=True,no_moving_pulley=True,command_range_V=[0,5],
                                        actual_rated_current_A=None,actual_brake_rated_torque_Nm=None),
                ideal_parallel_uniform_deceleration_examples=cases,
                speed_and_power_examples=rpm_table,
                target_test_bench_point=dict(torque_Nm=10,rpm=2000,
                                            mechanical_power_W=10*2000*2*math.pi/60,
                                            power_with_25pct_margin_W=1.25*10*2000*2*math.pi/60,
                                            note='Test bench capacity target, not permission to operate the unknown brake here'),
                steady_matrix=dict(speeds_rpm=[100,300,600,1000,1900],
                                   current_fraction_sequence=[0,.10,.25,.50,.75,1,.75,.50,.25,.10,0],
                                   repetitions=3,windows_per_device=165,windows_two_devices=330,
                                   note='Only execute points inside confirmed electrical/mechanical/thermal limits'),
                falling_weight_examples=falling,
                one_meter_lossless_fall_upper_bound=dict(speed_m_s=free_fall_speed,
                                                        rpm_at_r0p1=free_fall_speed/radius*60/(2*math.pi)),
                available_equipment=dict(speed_controlled_motor=True,drum=True,force_gauge=True,
                                         force_gauge_user_reported_range='20 kg; kgf-equivalent display to be verified',
                                         force_gauge_range_N_assuming_kgf=20*9.80665,
                                         force_gauge_computer_export=False,force_gauge_update_rate_Hz=None,
                                         recording='Fixed camera and manual steady-state readings',
                                         first_test='Low-speed traction with fixed 90 degree measuring pulley'),
                available_equipment_speed_examples=[dict(rope_speed_m_s=x,brake_rpm=x/radius*60/(2*math.pi)) for x in (.2,.5,1.)],
                gauge_example=dict(note='Illustration, NOT measured data',read_N=80,zero_N=5,
                                   rope_tension_N=75/math.sqrt(2),assembly_resisting_torque_Nm=75/math.sqrt(2)*radius,
                                   rope_speed_m_s=.5,mechanical_power_W=75/math.sqrt(2)*.5),
                gauge_range_examples=[dict(gauge_rating_N=x,rope_limit_with_1p5_margin_N=x/(1.5*math.sqrt(2))) for x in (100,200,500)],
                user_20kgf_gauge=dict(assumption='Range and readings interpreted as kgf; verify instrument unit',
                                     full_scale_N=20*9.80665,
                                     ideal_full_scale_rope_force_N=20*9.80665/math.sqrt(2),
                                     rope_force_with_1p5_margin_N=20*9.80665/(1.5*math.sqrt(2)),
                                     assembly_torque_with_1p5_margin_Nm=20*9.80665/(1.5*math.sqrt(2))*radius,
                                     Nm_per_net_kgf_at_r0p1=9.80665/math.sqrt(2)*radius,
                                     note='Preload and bracket tare consume physical range; slow display is not shock measurement'),
                user_kgf_examples=[dict(net_reading_kgf=q,rope_tension_N=q*9.80665/math.sqrt(2),
                                        assembly_torque_Nm=q*9.80665/math.sqrt(2)*radius) for q in (2,5,8,10,12)],
                assumptions=['Equal sharing is an approximation; lateral offset may cause unequal energy.',
                             'Simple force estimates ignore cable projection, rolling loss and transient inertia.',
                             'Rated current, temperature limits and pulse energy remain unknown.'],
                checks=['Analytic side-energy integral passed','Falling-mass inverse dynamics identity passed'])
    out=Path(__file__).with_name('实验台架计算核查.json')
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(dict(energy_J=energy,reference_rpm=speed/radius*60/(2*math.pi),
                          motor_power_target_with_margin_W=result['target_test_bench_point']['power_with_25pct_margin_W'],
                          steady_windows_per_device=165,checks=result['checks']),ensure_ascii=False,indent=2))


if __name__=='__main__':
    main()
