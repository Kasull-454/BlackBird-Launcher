ecm_add_qml_module(blackbirdplugin URI "org.moissanite.blackbird.private" GENERATE_PLUGIN_SOURCE)

target_sources(blackbirdplugin PRIVATE blurbehind.cpp blurbehind.h)
target_link_libraries(blackbirdplugin PRIVATE Qt6::Gui Qt6::Qml KF6::WindowSystem)

ecm_finalize_qml_module(blackbirdplugin DESTINATION ${KDE_INSTALL_QMLDIR})
