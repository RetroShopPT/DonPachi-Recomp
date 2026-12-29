# The SDK is supplied locally. An empty path keeps plain SDL builds unchanged.
set(DONPACHI_SPARKLE_FRAMEWORK "" CACHE PATH "Local Sparkle 2 macOS framework")
if(DONPACHI_SPARKLE_FRAMEWORK)
    if(NOT EXISTS "${DONPACHI_SPARKLE_FRAMEWORK}/Headers/Sparkle.h")
        message(FATAL_ERROR "Sparkle 2 SDK headers missing")
    endif()
    target_compile_definitions(donpachi PRIVATE DONPACHI_WITH_SPARKLE=1)
    target_link_libraries(donpachi PRIVATE "${DONPACHI_SPARKLE_FRAMEWORK}")
    set_target_properties(donpachi PROPERTIES BUILD_WITH_INSTALL_RPATH YES
                          INSTALL_RPATH "@executable_path/../Frameworks")
endif()
