# Build the pinned llama.cpp Vulkan backend once, then link it to llama.rn's
# ARM64 CPU variants. The backend and llama.rn share the same ggml symbols.
set(_vk_ggml "${RNLLAMA_LLAMA_CPP_DIR}/ggml")
set(Vulkan_INCLUDE_DIR "$ENV{POCKETPAL_VULKAN_HEADERS}")
set(Vulkan_GLSLC_EXECUTABLE "$ENV{POCKETPAL_GLSLC}")
set(SPIRV-Headers_DIR "$ENV{POCKETPAL_SPIRV_CMAKE}")

function(ggml_add_backend_library name)
    add_library(${name} STATIC ${ARGN})
    set_target_properties(${name} PROPERTIES POSITION_INDEPENDENT_CODE ON)
    target_include_directories(${name} PRIVATE
        "${_vk_ggml}/include" "${_vk_ggml}/src" "$ENV{POCKETPAL_SPIRV_INCLUDE}")
    target_compile_options(${name} PRIVATE -O2)
endfunction()

add_subdirectory("${_vk_ggml}/src/ggml-vulkan" "${CMAKE_CURRENT_BINARY_DIR}/pocketpal-vulkan")
