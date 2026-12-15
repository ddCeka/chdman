cmake_minimum_required(VERSION 3.20)
project(chdman LANGUAGES C CXX)

if(MINGW)
    set(CMAKE_CXX_STANDARD_LIBRARIES "${CMAKE_CXX_STANDARD_LIBRARIES} -static -static-libgcc -static-libstdc++ -Wl,-Bstatic")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_C_STANDARD 99)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

if(DEFINED ENV{PREFIX})
    list(APPEND CMAKE_PREFIX_PATH "$ENV{PREFIX}")
    set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY BOTH)
    set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE BOTH)
    set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE BOTH)
endif()

if(WIN32)
    set(ZLIB_USE_STATIC_LIBS ON)
endif()
find_package(ZLIB QUIET)
if(NOT ZLIB_FOUND)
    include(FetchContent)
    set(ZLIB_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    FetchContent_Declare(zlib
        URL https://github.com/madler/zlib/archive/refs/tags/v1.3.1.tar.gz
        DOWNLOAD_EXTRACT_TIMESTAMP TRUE)
    FetchContent_MakeAvailable(zlib)
    if(NOT TARGET ZLIB::ZLIB)
        add_library(ZLIB::ZLIB ALIAS zlibstatic)
    endif()
endif()

find_package(Threads REQUIRED)

if(UNIX AND NOT APPLE AND NOT ANDROID)
    find_library(UTIL_LIBRARY util REQUIRED)
endif()

file(GLOB LZMA_SOURCES CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/vendor/lzma/C/*.c)
add_library(lzma STATIC ${LZMA_SOURCES})
target_include_directories(lzma PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/vendor/lzma)
target_compile_definitions(lzma PUBLIC Z7_PPMD_SUPPORT Z7_ST)

find_package(FLAC QUIET)
if(TARGET FLAC::FLAC)
    set(CHDMAN_FLAC_LIB FLAC::FLAC)
else()
    find_path(FLAC_INCLUDE_DIR FLAC/stream_decoder.h)
    find_library(FLAC_LIBRARY FLAC)
    if(FLAC_INCLUDE_DIR AND FLAC_LIBRARY)
        add_library(flac_sys UNKNOWN IMPORTED)
        set_target_properties(flac_sys PROPERTIES
            IMPORTED_LOCATION "${FLAC_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${FLAC_INCLUDE_DIR}"
        )
        set(CHDMAN_FLAC_LIB flac_sys)
    else()
        set(BUILD_CXXLIBS OFF CACHE BOOL "" FORCE)
        set(BUILD_PROGRAMS OFF CACHE BOOL "" FORCE)
        set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
        set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
        set(BUILD_DOCS OFF CACHE BOOL "" FORCE)
        set(WITH_OGG OFF CACHE BOOL "" FORCE)
        set(INSTALL_MANPAGES OFF CACHE BOOL "" FORCE)
        set(INSTALL_PKGCONFIG_MODULES OFF CACHE BOOL "" FORCE)
        set(INSTALL_CMAKE_CONFIG_MODULE OFF CACHE BOOL "" FORCE)
        add_subdirectory(vendor/flac)
        set(CHDMAN_FLAC_LIB FLAC)
    endif()
endif()

find_package(zstd QUIET)
if(TARGET zstd::libzstd_static)
    set(CHDMAN_ZSTD_LIB zstd::libzstd_static)
elseif(TARGET zstd::libzstd_shared)
    set(CHDMAN_ZSTD_LIB zstd::libzstd_shared)
else()
    find_path(ZSTD_INCLUDE_DIR zstd.h)
    find_library(ZSTD_LIBRARY zstd)
    if(ZSTD_INCLUDE_DIR AND ZSTD_LIBRARY)
        add_library(zstd_sys UNKNOWN IMPORTED)
        set_target_properties(zstd_sys PROPERTIES
            IMPORTED_LOCATION "${ZSTD_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${ZSTD_INCLUDE_DIR}"
        )
        set(CHDMAN_ZSTD_LIB zstd_sys)
    else()
        set(ZSTD_BUILD_PROGRAMS OFF CACHE BOOL "" FORCE)
        set(ZSTD_BUILD_CONTRIB OFF CACHE BOOL "" FORCE)
        set(ZSTD_BUILD_TESTS OFF CACHE BOOL "" FORCE)
        set(ZSTD_BUILD_SHARED OFF CACHE BOOL "" FORCE)
        set(ZSTD_BUILD_STATIC ON CACHE BOOL "" FORCE)
        add_subdirectory(vendor/zstd/build/cmake)
        set(CHDMAN_ZSTD_LIB libzstd_static)
    endif()
endif()

find_package(utf8proc QUIET)
if(NOT TARGET utf8proc)
    find_path(UTF8PROC_INCLUDE_DIR utf8proc.h)
    find_library(UTF8PROC_LIBRARY utf8proc)
    if(UTF8PROC_INCLUDE_DIR AND UTF8PROC_LIBRARY)
        add_library(utf8proc UNKNOWN IMPORTED)
        set_target_properties(utf8proc PROPERTIES
            IMPORTED_LOCATION "${UTF8PROC_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${UTF8PROC_INCLUDE_DIR}"
        )
    else()
        set(UTF8PROC_INSTALL OFF CACHE BOOL "" FORCE)
        set(UTF8PROC_ENABLE_TESTING OFF CACHE BOOL "" FORCE)
        add_subdirectory(vendor/utf8proc)
    endif()
endif()

add_executable(chdman
    src/chdman.cpp

    src/util/chd.cpp
    src/util/chdcodec.cpp
    src/util/huffman.cpp
    src/util/flac.cpp
    src/util/avhuff.cpp
    src/util/aviio.cpp
    src/util/bitmap.cpp
    src/util/palette.cpp
    src/util/vbiparse.cpp
    src/util/hashing.cpp
    src/util/hash.cpp
    src/util/md5.cpp
    src/util/strformat.cpp
    src/util/path.cpp
    src/util/corefile.cpp
    src/util/corealloc.cpp
    src/util/corestr.cpp
    src/util/coreutil.cpp
    src/util/ioprocs.cpp
    src/util/ioprocsstream.cpp
    src/util/ioprocsfilter.cpp
    src/util/unicode.cpp
    src/util/timeconv.cpp
    src/util/cdrom.cpp
    src/util/dvdrom.cpp
    src/util/vecstream.cpp

    src/osd/osdcore.cpp
    src/osd/osdsync.cpp
    src/osd/strconv.cpp

    src/version.cpp
)

target_include_directories(chdman PRIVATE
    src
    src/util
    src/osd
    vendor
)

if(WIN32)
    target_sources(chdman PRIVATE
        src/osd/winfile.cpp
        src/osd/winptty.cpp
        src/osd/winsocket.cpp
        src/osd/windir.cpp
        src/osd/winutil.cpp
        src/osd/osdlib_win.cpp
    )
    target_compile_definitions(chdman PRIVATE
        CRLF=3
        UNICODE
        _UNICODE
        NOMINMAX
        WIN32_LEAN_AND_MEAN
        _CRT_SECURE_NO_WARNINGS
    )
else()
    target_sources(chdman PRIVATE
        src/osd/posixfile.cpp
        src/osd/posixsocket.cpp
        src/osd/posixptty.cpp
        src/osd/osdlib_mini.cpp
    )
    target_compile_definitions(chdman PRIVATE CRLF=2)
endif()

target_compile_definitions(chdman PRIVATE
    _FILE_OFFSET_BITS=64
    _GNU_SOURCE
)

if(CMAKE_CXX_BYTE_ORDER STREQUAL "LITTLE_ENDIAN")
    target_compile_definitions(chdman PRIVATE LSB_FIRST)
elseif(NOT CMAKE_CXX_BYTE_ORDER)
    include(TestBigEndian)
    test_big_endian(CHDMAN_BIG_ENDIAN)
    if(CHDMAN_BIG_ENDIAN EQUAL 0)
        target_compile_definitions(chdman PRIVATE LSB_FIRST)
    endif()
endif()

target_link_libraries(chdman PRIVATE
    ZLIB::ZLIB
    lzma
    ${CHDMAN_FLAC_LIB}
    ${CHDMAN_ZSTD_LIB}
    utf8proc
    Threads::Threads
)

if(UTIL_LIBRARY)
    target_link_libraries(chdman PRIVATE ${UTIL_LIBRARY})
endif()

if(WIN32)
    target_link_libraries(chdman PRIVATE ws2_32 shlwapi)
    if(MSVC)
        target_link_libraries(chdman PRIVATE Synchronization)
    endif()
endif()

install(TARGETS chdman RUNTIME DESTINATION bin)
