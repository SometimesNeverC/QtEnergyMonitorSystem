add_library(Qqcustomplot_lib STATIC
    qcustomplot.h qcustomplot.cpp
)

target_include_directories(Qqcustomplot_lib
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

target_link_libraries(Qqcustomplot_lib PUBLIC
    Qt5::Core
)