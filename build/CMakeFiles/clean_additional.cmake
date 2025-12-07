# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "src/launcher/CMakeFiles/astranova_autogen.dir/AutogenUsed.txt"
  "src/launcher/CMakeFiles/astranova_autogen.dir/ParseCache.txt"
  "src/launcher/astranova_autogen"
  )
endif()
