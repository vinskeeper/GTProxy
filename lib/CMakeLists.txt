project(GTProxy-Library)

set(HTTPLIB_USE_NON_BLOCKING_GETADDRINFO OFF CACHE BOOL "" FORCE)
add_subdirectory(cpp-httplib)
add_subdirectory(enet)
