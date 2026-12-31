#include "backendfactory.h"
#include "modbus/modbusbackend.h"

IDeviceBackend *BackendFactory::createBackend(const DeviceConfig &config, QObject *parent)
{
    switch(config.protocol){
    case ProtocolType::ModbusTcp:
        return new ModbusBackend(config, parent);
    case ProtocolType::Mqtt:
        // return new MqttBackend(config, parent);
        return nullptr;
    default:
        return nullptr;
    }
}
