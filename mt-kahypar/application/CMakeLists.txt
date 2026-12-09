add_executable(MtKaHyPar mt_kahypar.cc)
target_link_libraries(MtKaHyPar MtKaHyPar-BuildSources)

# dynpart alias
add_executable(dynpart mt_kahypar.cc)
target_link_libraries(dynpart MtKaHyPar-BuildSources)
set_target_properties(dynpart PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/application")

# additional installation target since installation-time renaming does not seem to be possible
add_executable(MtKaHyPar-CLI mt_kahypar.cc)
target_link_libraries(MtKaHyPar-CLI MtKaHyPar-BuildSources)
