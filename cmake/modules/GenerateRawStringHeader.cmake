# Function to generate C++ header files as strings from input header files
function(generate_raw_string_header INPUT_FILE OUTPUT_FILE VARIABLE_NAME)
  # Ensure output directory exists
  get_filename_component(OUTPUT_DIR ${OUTPUT_FILE} DIRECTORY)
  file(MAKE_DIRECTORY ${OUTPUT_DIR})

  # Read the ASCII content of the input file
  file(READ "${INPUT_FILE}" FILE_CONTENT)

  # Use a unique raw string delimiter that is unlikely to conflict with content
  set(DELIM "TTMLIR_STR_DELIM")

  # Write the header file content
  file(WRITE "${OUTPUT_FILE}" "// Auto-generated from ${INPUT_FILE} - Do not edit directly\n")
  # MSVC limits one literal to 16 KB. Adjacent literals are one string.
  string(LENGTH "${FILE_CONTENT}" CONTENT_LENGTH)
  set(CHUNK_SIZE 8000)
  file(APPEND "${OUTPUT_FILE}" "static constexpr char ${VARIABLE_NAME}[] = \"\\n\"")
  set(CHUNK_START 0)
  while(CHUNK_START LESS CONTENT_LENGTH)
    string(SUBSTRING "${FILE_CONTENT}" ${CHUNK_START} ${CHUNK_SIZE} CHUNK)
    file(APPEND "${OUTPUT_FILE}" "\nR\"${DELIM}(${CHUNK})${DELIM}\"")
    math(EXPR CHUNK_START "${CHUNK_START} + ${CHUNK_SIZE}")
  endwhile()
  file(APPEND "${OUTPUT_FILE}" ";\n")
  file(APPEND "${OUTPUT_FILE}" "static constexpr unsigned int ${VARIABLE_NAME}_len = sizeof(${VARIABLE_NAME}) - 1;\n")
endfunction()

if (CMAKE_SCRIPT_MODE_FILE)
  # Parse command line arguments
  if(NOT DEFINED INPUT_FILE OR NOT DEFINED OUTPUT_FILE OR NOT DEFINED VARIABLE_NAME)
      message(FATAL_ERROR \"Missing required arguments\")
  endif()

  generate_raw_string_header(${INPUT_FILE} ${OUTPUT_FILE} ${VARIABLE_NAME})
endif()
