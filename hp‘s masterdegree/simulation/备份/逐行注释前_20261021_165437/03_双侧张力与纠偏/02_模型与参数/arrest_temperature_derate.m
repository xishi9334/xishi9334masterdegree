function factor = arrest_temperature_derate(temperature,P)
%ARREST_TEMPERATURE_DERATE Linear placeholder between derate and trip.
if temperature <= P.brakeDerateStart_degC
    factor = 1;
elseif temperature >= P.brakeTripTemperature_degC
    factor = 0;
else
    factor = (P.brakeTripTemperature_degC-temperature)/ ...
        (P.brakeTripTemperature_degC-P.brakeDerateStart_degC);
end
end
