# The plasmoid, and the QML plugin that blurs what is behind the menu.
# Without the plugin (kpackagetool6 alone) the menu works the same, unblurred.
cmake_minimum_required(VERSION 3.22)
project(blackbird-launcher VERSION 0.2.0 LANGUAGES CXX)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(ECMQmlModule)

find_package(Qt6 6.6 REQUIRED COMPONENTS Gui Qml)
find_package(KF6WindowSystem 6.0 REQUIRED)

add_subdirectory(plugin)

set(PLASMOID_DIR ${KDE_INSTALL_DATADIR}/plasma/plasmoids/org.moissanite.blackbird.launcher)
install(FILES metadata.json DESTINATION ${PLASMOID_DIR})
install(DIRECTORY contents DESTINATION ${PLASMOID_DIR})
