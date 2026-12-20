#pragma once

#include <QObject>

class ClimateController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double driverTemperature READ driverTemperature WRITE setDriverTemperature NOTIFY driverTemperatureChanged)
    Q_PROPERTY(double passengerTemperature READ passengerTemperature WRITE setPassengerTemperature NOTIFY passengerTemperatureChanged)
    Q_PROPERTY(bool syncEnabled READ syncEnabled WRITE setSyncEnabled NOTIFY syncEnabledChanged)
    Q_PROPERTY(int fanSpeed READ fanSpeed WRITE setFanSpeed NOTIFY fanSpeedChanged)
    Q_PROPERTY(bool acEnabled READ acEnabled WRITE setAcEnabled NOTIFY acEnabledChanged)
    Q_PROPERTY(bool autoEnabled READ autoEnabled WRITE setAutoEnabled NOTIFY autoEnabledChanged)
    Q_PROPERTY(bool defrostEnabled READ defrostEnabled WRITE setDefrostEnabled NOTIFY defrostEnabledChanged)
    Q_PROPERTY(bool recirculationEnabled READ recirculationEnabled WRITE setRecirculationEnabled NOTIFY recirculationEnabledChanged)
    Q_PROPERTY(int driverSeatLevel READ driverSeatLevel WRITE setDriverSeatLevel NOTIFY driverSeatLevelChanged)
    Q_PROPERTY(int passengerSeatLevel READ passengerSeatLevel WRITE setPassengerSeatLevel NOTIFY passengerSeatLevelChanged)

public:
    using QObject::QObject;

    double driverTemperature() const { return m_driverTemperature; }
    double passengerTemperature() const { return m_passengerTemperature; }
    bool syncEnabled() const { return m_syncEnabled; }
    int fanSpeed() const { return m_fanSpeed; }
    bool acEnabled() const { return m_acEnabled; }
    bool autoEnabled() const { return m_autoEnabled; }
    bool defrostEnabled() const { return m_defrostEnabled; }
    bool recirculationEnabled() const { return m_recirculationEnabled; }
    int driverSeatLevel() const { return m_driverSeatLevel; }
    int passengerSeatLevel() const { return m_passengerSeatLevel; }

    void setDriverTemperature(double value);
    void setPassengerTemperature(double value);
    void setSyncEnabled(bool enabled);
    void setFanSpeed(int speed);
    void setAcEnabled(bool enabled);
    void setAutoEnabled(bool enabled);
    void setDefrostEnabled(bool enabled);
    void setRecirculationEnabled(bool enabled);
    void setDriverSeatLevel(int level);
    void setPassengerSeatLevel(int level);

    Q_INVOKABLE void toggleHeating(bool driver);
    Q_INVOKABLE void toggleCooling(bool driver);

signals:
    void driverTemperatureChanged();
    void passengerTemperatureChanged();
    void syncEnabledChanged();
    void fanSpeedChanged();
    void acEnabledChanged();
    void autoEnabledChanged();
    void defrostEnabledChanged();
    void recirculationEnabledChanged();
    void driverSeatLevelChanged();
    void passengerSeatLevelChanged();

private:
    void updatePassengerTemperature(double value);
    void updateFanSpeed(int speed);

    double m_driverTemperature = 21.5;
    double m_passengerTemperature = 22.0;
    bool m_syncEnabled = false;
    int m_fanSpeed = 3;
    bool m_acEnabled = true;
    bool m_autoEnabled = false;
    bool m_defrostEnabled = false;
    bool m_recirculationEnabled = false;
    int m_driverSeatLevel = 0;
    int m_passengerSeatLevel = 0;
};
