#include "ClimateController.h"

#include <algorithm>
#include <cmath>

static double cabinTemperature(double value)
{
    return std::round(std::clamp(value, 16.0, 30.0) * 2) / 2;
}

void ClimateController::setDriverTemperature(double value)
{
    if (!std::isfinite(value))
        return;

    value = cabinTemperature(value);
    if (m_driverTemperature == value)
        return;

    m_driverTemperature = value;
    if (m_syncEnabled)
        updatePassengerTemperature(value);
    emit driverTemperatureChanged();
}

void ClimateController::setPassengerTemperature(double value)
{
    if (!std::isfinite(value))
        return;

    setSyncEnabled(false);
    updatePassengerTemperature(cabinTemperature(value));
}

void ClimateController::updatePassengerTemperature(double value)
{
    if (m_passengerTemperature == value)
        return;

    m_passengerTemperature = value;
    emit passengerTemperatureChanged();
}

void ClimateController::setSyncEnabled(bool enabled)
{
    if (m_syncEnabled == enabled)
        return;

    m_syncEnabled = enabled;
    if (enabled)
        updatePassengerTemperature(m_driverTemperature);
    emit syncEnabledChanged();
}

void ClimateController::setFanSpeed(int speed)
{
    setAutoEnabled(false);
    updateFanSpeed(std::clamp(speed, 0, 5));
}

void ClimateController::updateFanSpeed(int speed)
{
    if (m_fanSpeed == speed)
        return;

    m_fanSpeed = speed;
    emit fanSpeedChanged();
}

void ClimateController::setAcEnabled(bool enabled)
{
    if (m_acEnabled == enabled)
        return;

    m_acEnabled = enabled;
    emit acEnabledChanged();
}

void ClimateController::setAutoEnabled(bool enabled)
{
    if (m_autoEnabled == enabled)
        return;

    m_autoEnabled = enabled;
    if (enabled)
        updateFanSpeed(3);
    emit autoEnabledChanged();
}

void ClimateController::setDefrostEnabled(bool enabled)
{
    if (m_defrostEnabled == enabled)
        return;

    m_defrostEnabled = enabled;
    emit defrostEnabledChanged();
}

void ClimateController::setRecirculationEnabled(bool enabled)
{
    if (m_recirculationEnabled == enabled)
        return;

    m_recirculationEnabled = enabled;
    emit recirculationEnabledChanged();
}

void ClimateController::setDriverSeatLevel(int level)
{
    level = std::clamp(level, -3, 3);
    if (m_driverSeatLevel == level)
        return;

    m_driverSeatLevel = level;
    emit driverSeatLevelChanged();
}

void ClimateController::setPassengerSeatLevel(int level)
{
    level = std::clamp(level, -3, 3);
    if (m_passengerSeatLevel == level)
        return;

    m_passengerSeatLevel = level;
    emit passengerSeatLevelChanged();
}

void ClimateController::toggleHeating(bool driver)
{
    const int level = driver ? m_driverSeatLevel : m_passengerSeatLevel;
    const int next = level == 3 ? 0 : std::max(0, level) + 1;

    if (driver)
        setDriverSeatLevel(next);
    else
        setPassengerSeatLevel(next);
}

void ClimateController::toggleCooling(bool driver)
{
    const int level = driver ? m_driverSeatLevel : m_passengerSeatLevel;
    const int next = level == -3 ? 0 : std::min(0, level) - 1;

    if (driver)
        setDriverSeatLevel(next);
    else
        setPassengerSeatLevel(next);
}
