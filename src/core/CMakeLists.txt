# 业务逻辑层
add_library(Core_lib STATIC

    alarm/alarmmodule.h                     alarm/alarmmodule.cpp
    datastatistics/datastatisticsmodule.h   datastatistics/datastatisticsmodule.cpp
    devicemanager.h                         devicemanager.cpp
)

target_include_directories(Core_lib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

# 依赖消息层
target_link_libraries(Core_lib PUBLIC
    Network_lib
)