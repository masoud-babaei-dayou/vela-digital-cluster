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
    clearModes();
    setAutoEnabled(false);
    updateFanSpeed(std::clamp(speed, 0, maxFanSpeed()));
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

    if (!enabled && m_maxAcEnabled)
        clearModes();
    m_acEnabled = enabled;
    emit acEnabledChanged();
}

void ClimateController::setAutoEnabled(bool enabled)
{
    if (m_autoEnabled == enabled)
        return;

    m_autoEnabled = enabled;
    if (enabled) {
        clearModes();
        updateFanSpeed(3);
    }
    emit autoEnabledChanged();
}

void ClimateController::clearModes()
{
    if (!m_ecoEnabled && !m_maxAcEnabled)
        return;

    m_ecoEnabled = false;
    m_maxAcEnabled = false;
    emit modeChanged();
}

void ClimateController::setMaxAcEnabled(bool enabled)
{
    if (m_maxAcEnabled == enabled)
        return;

    setAutoEnabled(false);
    m_ecoEnabled = false;
    m_maxAcEnabled = enabled;
    if (enabled)
        setAcEnabled(true);
    updateFanSpeed(enabled ? maxFanSpeed() : 3);
    emit modeChanged();
}

void ClimateController::setEcoEnabled(bool enabled)
{
    if (m_ecoEnabled == enabled)
        return;

    setAutoEnabled(false);
    m_maxAcEnabled = false;
    m_ecoEnabled = enabled;
    updateFanSpeed(enabled ? 2 : 3);
    emit modeChanged();
}

void ClimateController::setRearTemperature(double value)
{
    if (!std::isfinite(value))
        return;

    value = cabinTemperature(value);
    if (m_rearTemperature == value)
        return;

    m_rearTemperature = value;
    emit rearTemperatureChanged();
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
