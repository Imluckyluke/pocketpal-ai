"""Opt in to a Vulkan source build without modifying the npm package lock."""
from pathlib import Path


root = Path(__file__).resolve().parents[1]
cmake = root / "node_modules/llama.rn/android/src/main/rnllama/CMakeLists.txt"
source = cmake.read_text()
include_point = "include_directories(${RNLLAMA_INCLUDE_DIRS})"
link_point = "    target_link_libraries(${target_name} PRIVATE ${LOG_LIB} android)"
if source.count(include_point) != 1 or source.count(link_point) != 1:
    raise SystemExit("llama.rn build layout changed; review Vulkan integration")
if "pocketpal-android-vulkan.cmake" not in source:
    cmake.with_name("pocketpal-android-vulkan.cmake").write_text(
        (root / "scripts/android-vulkan.cmake").read_text()
    )
    source = source.replace(include_point, include_point + '''

if (ANDROID_ABI STREQUAL "arm64-v8a")
    include("${CMAKE_CURRENT_SOURCE_DIR}/pocketpal-android-vulkan.cmake")
endif()
''')
    source = source.replace(link_point, link_point + '''
    if (TARGET ggml-vulkan AND NOT ENABLE_OPENCL)
        target_compile_definitions(${target_name} PRIVATE GGML_USE_VULKAN)
        target_link_libraries(${target_name} PRIVATE ggml-vulkan)
    endif()
''')
    cmake.write_text(source)
