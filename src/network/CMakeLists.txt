# 通信层
add_library(Network_lib STATIC
    mqtt/mqttbackend.h      mqtt/mqttbackend.cpp
    # zmq/zeromqbackend.h     zmq/zeromqbackend.cpp
    http/httpserver.h       http/httpserver.cpp
    modbus/modbusbackend.h  modbus/modbusbackend.cpp
    backendfactory.h backendfactory.cpp
    idevicebackend.h

)

target_include_directories(Network_lib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

# 依赖存储层
target_link_libraries(Network_lib PUBLIC
    storage_lib
    Qt5::Network               # QUdpSocket、QHostAddress
    Qt5::Core
)