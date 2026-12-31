// 协议工厂类
#ifndef BACKENDFACTORY_H
#define BACKENDFACTORY_H

#include "idevicebackend.h"

class BackendFactory
{

public:
    static IDeviceBackend *createBackend(const DeviceConfig &config,QObject *parent = nullptr);

};

#endif // BACKENDFACTORY_H
